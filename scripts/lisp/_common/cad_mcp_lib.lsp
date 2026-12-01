;;; ==========================================================================
;;; cad_mcp_lib.lsp
;;; Thu vien ham AutoLISP phi tuong tac (headless / MCP-safe) dung chung cho moi du an CAD
;;; Nap DAU TIEN trong load_all_lisps.lsp de tat ca module va script tai su dung.
;;; Quy uoc: KHONG goi getpoint / entsel / nentsel trong cac ham (mcp:*)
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

;;; --- 10. Auto-Discovery khung ten ATAD_FRAME / block khung trong Model, sap xep trai->phai ---
(defun mcp:export-atad-frames ( blkPattern outTxtPath / ss i ent vlaObj eff ins sx minPt maxPt mn mx
                                                         atts att tag dwgNo dwgName scTxt lst f row )
  (vl-load-com)
  (if (or (null blkPattern) (= blkPattern "")) (setq blkPattern "ATAD_FRAME,A$Ce291ec07,A$Cad23af99"))
  (setq ss (ssget "_X" '((0 . "INSERT") (410 . "Model")))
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
        (if (wcmatch eff (strcase blkPattern))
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
          (write-line (strcat "=== MODEL FRAMES (" blkPattern "): " (itoa (length lst)) " ===") f)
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

(princ "\n[cad_mcp_lib] Da nap thu vien ham dung chung (mcp:*).\n")
(princ)
