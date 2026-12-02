;;; ==========================================================================
;;; @FILE:     cad_mcp_lib.lsp
;;; @MODULE:   _common
;;; @MODE:     [LIB-FUNC]
;;; @PURPOSE:  Thu vien ham loi phi tuong tac dung chung cho moi du an CAD: DimStyle, LWPOLYLINE, Bubble truc, Linear Dim, Level Tag MIRROR, Downspout, STRU_BOLT/NUT 2-Pass, WIPEOUT, nhan dien dong khung ten va quet tong hop DWG 1-cham
;;; @FUNCS:    mcp:ensure-dimstyle, mcp:draw-lwpolyline, mcp:insert-grid-bubble, mcp:draw-linear-dim, mcp:insert-level-tag, mcp:draw-level-line, mcp:insert-downspout, mcp:set-stru-bolt-props, mcp:set-stru-nut-props, mcp:draw-wipeout-rect, mcp:is-frame-block-p, mcp:export-atad-frames, mcp:inspect-dwg-summary
;;; @DEPENDS:  None
;;; ==========================================================================
(vl-load-com)

;;; --- 1. DimStyle: Tao hoac kich hoat ATAD1-<scale> tu baseStyle ("ATAD1-1") ---
(defun mcp:ensure-dimstyle ( scaleNum baseStyle / doc scStr targetStyle a b c )
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (if (or (null baseStyle) (= baseStyle "")) (setq baseStyle "ATAD1-1"))
  (setq scStr (if (= (type scaleNum) 'STR)
                scaleNum
                (if (= (rem scaleNum 1.0) 0.0)
                  (itoa (fix scaleNum))
                  (rtos scaleNum 2 2)
                )
              )
        targetStyle (strcat "ATAD1-" scStr)
  )
  (if (tblsearch "DIMSTYLE" targetStyle)
    (vla-put-activeDimstyle doc (vla-item (vla-get-Dimstyles doc) targetStyle))
    (if (tblsearch "DIMSTYLE" baseStyle)
      (progn
        (vla-put-activeDimstyle doc (vla-item (vla-get-Dimstyles doc) baseStyle))
        (setvar "DIMSCALE" (atof scStr))
        (command "_.-DIMSTYLE" "_S" targetStyle)
        (setq a (getvar "DIMTXT") b (getvar "DIMTXSTY") c (getvar "DIMSCALE"))
        (if (> a 0.0) (setvar "TEXTSIZE" (* a c)))
        (if (tblsearch "STYLE" b) (setvar "TEXTSTYLE" b))
      )
    )
  )
  (if (tblsearch "DIMSTYLE" targetStyle) targetStyle nil)
)

;;; --- 2. Ve LWPOLYLINE chuan DXF (khong phu thuoc OSMODE) ---
(defun mcp:draw-lwpolyline ( pts closedP layerName colorOpt / dxf )
  (if (and pts (>= (length pts) 2))
    (progn
      (setq dxf (list '(0 . "LWPOLYLINE")
                      '(100 . "AcDbEntity")
                      (cons 8 (if layerName layerName (getvar "CLAYER")))
                      (cons 62 (if colorOpt colorOpt 256))
                      '(100 . "AcDbPolyline")
                      (cons 90 (length pts))
                      (cons 70 (if closedP 1 0))
                )
      )
      (foreach p pts
        (setq dxf (append dxf (list (list 10 (float (car p)) (float (cadr p))))))
      )
      (entmakex dxf)
    )
    nil
  )
)

;;; --- 3. Chen Bubble truc ATAD_GRIDLINE_TAG ---
(defun mcp:insert-grid-bubble ( pt txt sc layerName / ms o a )
  (vl-load-com)
  (setq ms (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object))))
  (setq o (vla-InsertBlock ms (vlax-3d-point (float (car pt)) (float (cadr pt)) 0.0)
                           "ATAD_GRIDLINE_TAG" (float sc) (float sc) (float sc) 0.0))
  (vla-put-Layer o (if layerName layerName "31 Drawing"))
  (if (= (vla-get-HasAttributes o) :vlax-true)
    (foreach a (vlax-safearray->list (vlax-variant-value (vla-GetAttributes o)))
      (if (= (strcase (vla-get-TagString a)) "SYMBOL")
        (vla-put-TextString a txt)
      )
    )
  )
  o
)

;;; --- 4. Ve Linear/Aligned Dim an toan voi _non ---
(defun mcp:draw-linear-dim ( p1 p2 pDimLine dimStyleName layerName / doc oldLay oldOsm )
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object))
        oldLay (getvar "CLAYER")
        oldOsm (getvar "OSMODE")
  )
  (if (and dimStyleName (tblsearch "DIMSTYLE" dimStyleName))
    (vla-put-activeDimstyle doc (vla-item (vla-get-Dimstyles doc) dimStyleName))
  )
  (if (and layerName (tblsearch "LAYER" layerName)) (setvar "CLAYER" layerName) (setvar "CLAYER" "21 Dim"))
  (setvar "OSMODE" 0)
  (command "_.DIMLINEAR"
           "_non" (list (float (car p1)) (float (cadr p1)) 0.0)
           "_non" (list (float (car p2)) (float (cadr p2)) 0.0)
           "_non" (list (float (car pDimLine)) (float (cadr pDimLine)) 0.0))
  (setvar "OSMODE" oldOsm)
  (setvar "CLAYER" oldLay)
  (entlast)
)

;;; --- 5. Chen ATAD_LEVEL_TAG & lat bang MIRROR (MIRRTEXT=0) neu flipP = T ---
(defun mcp:insert-level-tag ( pt lvl note sc flipP / ms o a tag oldMirr en resEn )
  (vl-load-com)
  (setq ms (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object))))
  (setq o (vla-InsertBlock ms (vlax-3d-point (float (car pt)) (float (cadr pt)) 0.0)
                           "ATAD_LEVEL_TAG" (float sc) (float sc) (float sc) 0.0))
  (vla-put-Layer o "0")
  (if (= (vla-get-HasAttributes o) :vlax-true)
    (foreach a (vlax-safearray->list (vlax-variant-value (vla-GetAttributes o)))
      (setq tag (strcase (vla-get-TagString a)))
      (cond
        ((= tag "LEVEL") (vla-put-TextString a lvl))
        ((= tag "NOTE")  (vla-put-TextString a (if note note "")))
      )
    )
  )
  (setq en (vlax-vla-object->ename o))
  (if flipP
    (progn
      (setq oldMirr (getvar "MIRRTEXT"))
      (setvar "MIRRTEXT" 0)
      (command "_.MIRROR" en ""
               "_non" (list (float (car pt)) (float (cadr pt)) 0.0)
               "_non" (list (+ (float (car pt)) 100.0) (float (cadr pt)) 0.0)
               "_Y")
      (setvar "MIRRTEXT" oldMirr)
      (setq resEn (entlast))
      (vlax-ename->vla-object resEn)
    )
    o
  )
)

;;; --- 6. Ve duong cao do LWPOLYLINE (thang hoac gay khuc) layer 32 Gridline, DRAWORDER _B ---
(defun mcp:draw-level-line ( pts / en )
  (setq en (mcp:draw-lwpolyline pts nil "32 Gridline" nil))
  (if en (command "_.DRAWORDER" en "" "_B"))
  en
)

;;; --- 7. Chen ong xoi mat dung TT-Dowspout 2021-12-07-D + Bring to Front ---
(defun mcp:insert-downspout ( x y leng dia / ms o p pName )
  (vl-load-com)
  (setq ms (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object))))
  (setq o (vla-InsertBlock ms (vlax-3d-point (float x) (float y) 0.0)
                           "TT-Dowspout 2021-12-07-D" 1.0 1.0 1.0 0.0))
  (vla-put-Layer o "31 Drawing")
  (if (= (vla-get-IsDynamicBlock o) :vlax-true)
    (foreach p (vlax-safearray->list (vlax-variant-value (vla-GetDynamicBlockProperties o)))
      (setq pName (vla-get-PropertyName p))
      (cond
        ((= pName "Leng")     (vl-catch-all-apply 'vla-put-Value (list p (vlax-make-variant (float leng) vlax-vbDouble))))
        ((= pName "Diameter") (vl-catch-all-apply 'vla-put-Value (list p (vlax-make-variant (float dia)  vlax-vbDouble))))
      )
    )
  )
  (command "_.DRAWORDER" (vlax-vla-object->ename o) "" "_F")
  o
)

;;; --- 8. Dynamic Block STRU_BOLT & STRU_NUT (2-Pass BAT BUOC: Bolt Size TRUOC, 2_PLATE_THK SAU) ---
(defun mcp:set-stru-bolt-props ( vlaObj boltSize plateThk / props p )
  (if (and vlaObj (= (vla-get-IsDynamicBlock vlaObj) :vlax-true))
    (progn
      (setq props (vlax-safearray->list (vlax-variant-value (vla-GetDynamicBlockProperties vlaObj))))
      (foreach p props
        (if (= (strcase (vla-get-PropertyName p)) "BOLT SIZE")
          (vl-catch-all-apply 'vla-put-Value (list p (vlax-make-variant boltSize vlax-vbString)))
        )
      )
      (foreach p props
        (if (= (strcase (vla-get-PropertyName p)) "2_PLATE_THK")
          (vl-catch-all-apply 'vla-put-Value (list p (vlax-make-variant (float plateThk) vlax-vbDouble)))
        )
      )
      T
    )
    nil
  )
)

(defun mcp:set-stru-nut-props ( vlaObj boltSize / props p )
  (if (and vlaObj (= (vla-get-IsDynamicBlock vlaObj) :vlax-true))
    (progn
      (setq props (vlax-safearray->list (vlax-variant-value (vla-GetDynamicBlockProperties vlaObj))))
      (foreach p props
        (if (= (strcase (vla-get-PropertyName p)) "BOLT SIZE")
          (vl-catch-all-apply 'vla-put-Value (list p (vlax-make-variant boltSize vlax-vbString)))
        )
      )
      T
    )
    nil
  )
)

;;; --- 9. Tao WIPEOUT hinh chu nhat sach (ve pline kin -> WIPEOUT _P _Y) ---
(defun mcp:draw-wipeout-rect ( p1 p2 layerName / pts plEn oldLay )
  (setq oldLay (getvar "CLAYER"))
  (if (and layerName (tblsearch "LAYER" layerName)) (setvar "CLAYER" layerName))
  (setq pts (list (list (car p1) (cadr p1))
                  (list (car p2) (cadr p1))
                  (list (car p2) (cadr p2))
                  (list (car p1) (cadr p2)))
        plEn (mcp:draw-lwpolyline pts T (getvar "CLAYER") nil)
  )
  (if plEn (command "_.WIPEOUT" "_P" plEn "_Y"))
  (setvar "CLAYER" oldLay)
  (entlast)
)

;;; --- 10. Nhan dien dong block khung ten & Auto-Discovery khung trong Model, sap xep trai->phai ---
(defun mcp:is-frame-block-p ( vlaObj blkPattern / eff isHit atts att tag )
  (setq eff   (strcase (vla-get-EffectiveName vlaObj))
        isHit nil
  )
  (cond
    ((and blkPattern (/= blkPattern ""))
      (setq isHit (wcmatch eff (strcase blkPattern)))
    )
    ((wcmatch eff "ATAD_FRAME,*FRAME*")
      (setq isHit T)
    )
    ((and (wcmatch eff "A$C*") (= (vla-get-HasAttributes vlaObj) :vlax-true))
      (setq atts (vlax-safearray->list (vlax-variant-value (vla-GetAttributes vlaObj))))
      (foreach att atts
        (setq tag (strcase (vla-get-TagString att)))
        (if (member tag '("DRAWINGNAME" "DRAWING_NAME" "NO." "DWG.NO" "DRAWINGNO"))
          (setq isHit T)
        )
      )
    )
  )
  isHit
)

(defun mcp:export-atad-frames ( blkPattern outTxtPath / ss i ent vlaObj eff ins sx minPt maxPt mn mx
                                                         atts att tag dwgNo dwgName scTxt lst f row patLabel )
  (vl-load-com)
  (setq patLabel (if (and blkPattern (/= blkPattern "")) blkPattern "AUTO_FRAME")
        ss (ssget "_X" '((0 . "INSERT") (410 . "Model")))
        lst '()
  )
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i)
              vlaObj (vlax-ename->vla-object ent)
              eff (strcase (vla-get-EffectiveName vlaObj))
        )
        (if (mcp:is-frame-block-p vlaObj blkPattern)
          (progn
            (setq ins (cdr (assoc 10 (entget ent)))
                  sx  (cdr (assoc 41 (entget ent)))
                  dwgNo "" dwgName "" scTxt ""
            )
            (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-GetBoundingBox (list vlaObj 'minPt 'maxPt))))
              (setq mn (vlax-safearray->list minPt)
                    mx (vlax-safearray->list maxPt))
              (setq mn ins mx ins)
            )
            (if (= (vla-get-HasAttributes vlaObj) :vlax-true)
              (foreach att (vlax-safearray->list (vlax-variant-value (vla-GetAttributes vlaObj)))
                (setq tag (strcase (vla-get-TagString att)))
                (cond
                  ((or (= tag "NO.") (= tag "DWG.NO") (= tag "DRAWINGNO")) (setq dwgNo (vla-get-TextString att)))
                  ((or (= tag "DRAWINGNAME") (= tag "DRAWING_NAME"))        (setq dwgName (vla-get-TextString att)))
                  ((= tag "SCALE")                                         (setq scTxt (vla-get-TextString att)))
                )
              )
            )
            (setq lst (cons (list (car mn) (cadr mn) (car mx) (cadr mx) sx eff dwgNo dwgName scTxt ent) lst))
          )
        )
        (setq i (1+ i))
      )
      (setq lst (vl-sort lst (function (lambda (a b) (< (car a) (car b))))))
    )
  )
  (if (and outTxtPath (> (strlen outTxtPath) 0))
    (progn
      (setq f (open outTxtPath "w"))
      (if f
        (progn
          (write-line (strcat "=== MODEL FRAMES (" patLabel "): " (itoa (length lst)) " ===") f)
          (foreach row lst
            (write-line (strcat (nth 5 row) " | No=" (nth 6 row) " | Scale=" (rtos (nth 4 row) 2 2)
                                " | BBox=(" (rtos (nth 0 row) 2 1) "," (rtos (nth 1 row) 2 1) ")->("
                                (rtos (nth 2 row) 2 1) "," (rtos (nth 3 row) 2 1) ") | Name=" (nth 7 row)) f)
          )
          (close f)
        )
      )
    )
  )
  lst
)

;;; --- 11. Quet tong hop 1-cham toan bo thong tin nen tang cua DWG (khong sua ban ve) ---
(defun mcp:inspect-dwg-summary ( outTxtPath blkPatternOpt
                                 / layCnt layDef layouts ssAll totalModel ssIns i ent d layName
                                   layMap pair vlaObj eff blkMap ssGrid pts p1 p2 dx dy len
                                   vGrids hGrids frames f row layLine blkLine cnt )
  (vl-load-com)
  (setq layCnt 0
        layDef (tblnext "LAYER" T)
  )
  (while layDef
    (setq layCnt (1+ layCnt)
          layDef (tblnext "LAYER")
    )
  )
  (setq layouts (layoutlist)
        ssAll   (ssget "_X" '((410 . "Model")))
        totalModel (if ssAll (sslength ssAll) 0)
        layMap  '()
        blkMap  '()
  )
  ;; Thong ke so luong entity theo Layer trong Model
  (if ssAll
    (progn
      (setq i 0)
      (while (< i totalModel)
        (setq d       (entget (ssname ssAll i))
              layName (cdr (assoc 8 d))
              pair    (assoc layName layMap)
        )
        (if pair
          (setq layMap (subst (cons layName (1+ (cdr pair))) pair layMap))
          (setq layMap (cons (cons layName 1) layMap))
        )
        (setq i (1+ i))
      )
      (setq layMap (vl-sort layMap (function (lambda (a b) (> (cdr a) (cdr b))))))
    )
  )
  ;; Thong ke Top Block EffectiveName trong Model
  (setq ssIns (ssget "_X" '((0 . "INSERT") (410 . "Model"))))
  (if ssIns
    (progn
      (setq i 0)
      (while (< i (sslength ssIns))
        (setq ent    (ssname ssIns i)
              vlaObj (vl-catch-all-apply 'vlax-ename->vla-object (list ent))
              eff    (if (not (vl-catch-all-error-p vlaObj))
                       (vl-catch-all-apply 'vla-get-EffectiveName (list vlaObj))
                       nil)
        )
        (if (or (null eff) (vl-catch-all-error-p eff))
          (setq eff (cdr (assoc 2 (entget ent))))
        )
        (setq pair (assoc eff blkMap))
        (if pair
          (setq blkMap (subst (cons eff (1+ (cdr pair))) pair blkMap))
          (setq blkMap (cons (cons eff 1) blkMap))
        )
        (setq i (1+ i))
      )
      (setq blkMap (vl-sort blkMap (function (lambda (a b) (> (cdr a) (cdr b))))))
    )
  )
  ;; Quet luoi truc chinh tren 32 Gridline (chieu dai >= 1000mm)
  (setq vGrids '() hGrids '()
        ssGrid (ssget "_X" '((0 . "LINE,LWPOLYLINE") (8 . "32 Gridline") (410 . "Model")))
  )
  (if ssGrid
    (progn
      (setq i 0)
      (while (< i (sslength ssGrid))
        (setq d (entget (ssname ssGrid i)))
        (if (= (cdr (assoc 0 d)) "LINE")
          (setq p1 (cdr (assoc 10 d))
                p2 (cdr (assoc 11 d)))
          (progn
            (setq pts (mapcar 'cdr (vl-remove-if-not '(lambda (x) (= (car x) 10)) d)))
            (setq p1 (car pts)
                  p2 (last pts))
          )
        )
        (if (and p1 p2)
          (progn
            (setq dx  (abs (- (car p2) (car p1)))
                  dy  (abs (- (cadr p2) (cadr p1)))
                  len (sqrt (+ (* dx dx) (* dy dy)))
            )
            (if (>= len 1000.0)
              (cond
                ((< dx 1.0)
                  (setq vGrids (cons (list (car p1) (min (cadr p1) (cadr p2)) (max (cadr p1) (cadr p2)) len) vGrids)))
                ((< dy 1.0)
                  (setq hGrids (cons (list (cadr p1) (min (car p1) (car p2)) (max (car p1) (car p2)) len) hGrids)))
              )
            )
          )
        )
        (setq i (1+ i))
      )
      (setq vGrids (vl-sort vGrids (function (lambda (a b)
        (if (< (abs (- (car a) (car b))) 0.5)
          (< (cadr a) (cadr b))
          (< (car a) (car b)))))))
      (setq hGrids (vl-sort hGrids (function (lambda (a b)
        (if (< (abs (- (car a) (car b))) 0.5)
          (< (cadr a) (cadr b))
          (< (car a) (car b)))))))
    )
  )
  ;; Auto-Discovery khung ten
  (setq frames (mcp:export-atad-frames blkPatternOpt nil))

  ;; Ghi bao cao ra outTxtPath
  (if (and outTxtPath (> (strlen outTxtPath) 0))
    (progn
      (setq f (open outTxtPath "w"))
      (if f
        (progn
          (write-line (strcat "=== DWG SUMMARY: " (getvar "DWGNAME") " ===") f)
          (write-line (strcat "CTAB=" (getvar "CTAB")
                              " | ModelEntities=" (itoa totalModel)
                              " | TableLayers=" (itoa layCnt)
                              " | ModelInserts=" (itoa (if ssIns (sslength ssIns) 0))) f)
          (setq layLine "")
          (foreach row layouts
            (setq layLine (if (= layLine "") row (strcat layLine ", " row)))
          )
          (write-line (strcat "Layouts (" (itoa (length layouts)) "): " layLine) f)

          (write-line "" f)
          (write-line (strcat "=== FRAMES (" (itoa (length frames)) ") ===") f)
          (foreach row frames
            (write-line (strcat "  " (nth 5 row) " | No=" (nth 6 row) " | Scale=" (rtos (nth 4 row) 2 2)
                                " | BBox=(" (rtos (nth 0 row) 2 1) "," (rtos (nth 1 row) 2 1) ")->("
                                (rtos (nth 2 row) 2 1) "," (rtos (nth 3 row) 2 1) ") | Name=" (nth 7 row)) f)
          )

          (write-line "" f)
          (write-line (strcat "=== MAIN GRIDLINES (32 Gridline, L>=1000mm): V="
                              (itoa (length vGrids)) ", H=" (itoa (length hGrids)) " ===") f)
          (setq cnt 0)
          (foreach row vGrids
            (if (< cnt 120)
              (write-line (strcat "  V: X=" (rtos (nth 0 row) 2 1)
                                  " | Y=[" (rtos (nth 1 row) 2 1) ".." (rtos (nth 2 row) 2 1) "]"
                                  " | L=" (rtos (nth 3 row) 2 1)) f)
            )
            (setq cnt (1+ cnt))
          )
          (setq cnt 0)
          (foreach row hGrids
            (if (< cnt 120)
              (write-line (strcat "  H: Y=" (rtos (nth 0 row) 2 1)
                                  " | X=[" (rtos (nth 1 row) 2 1) ".." (rtos (nth 2 row) 2 1) "]"
                                  " | L=" (rtos (nth 3 row) 2 1)) f)
            )
            (setq cnt (1+ cnt))
          )

          (write-line "" f)
          (write-line (strcat "=== MODEL LAYERS (" (itoa (length layMap)) " active) ===") f)
          (setq cnt 0)
          (foreach pair layMap
            (if (< cnt 50)
              (write-line (strcat "  " (car pair) " = " (itoa (cdr pair))) f)
            )
            (setq cnt (1+ cnt))
          )

          (write-line "" f)
          (write-line (strcat "=== TOP MODEL BLOCKS (" (itoa (length blkMap)) " unique, show top 30) ===") f)
          (setq cnt 0)
          (foreach pair blkMap
            (if (< cnt 30)
              (write-line (strcat "  " (car pair) " = " (itoa (cdr pair))) f)
            )
            (setq cnt (1+ cnt))
          )
          (close f)
        )
      )
    )
  )
  (list totalModel (length frames) (length vGrids) (length hGrids))
)

(princ "\n[cad_mcp_lib] Da nap thu vien ham dung chung (mcp:*).\n")
(princ)
