;;; ==========================================================================
;;; @FILE:     TT_DRAW_ROOF_BRACING.lsp
;;; @MODULE:   structure
;;; @MODE:     [LIB-FUNC]
;;; @PURPOSE:  Rai hang loat giang cheo chu X tren mat bang giang mai co lui nut an toan (150mm), ghi nhan ROD D.. va ve cap thanh chong doc HIDDEN
;;; @FUNCS:    mcp:draw-bracing-x-bay, mcp:draw-bracing-x-batch, mcp:draw-roof-strut
;;; @DEPENDS:  scripts/lisp/_common/cad_mcp_lib.lsp
;;; ==========================================================================
(vl-load-com)

;;; --- Helper: Dam bao layer ton tai truoc khi ve ---
(defun _drb:ensure-layer ( layName / )
  (if (not (tblsearch "LAYER" layName))
    (entmake (list '(0 . "LAYER")
                   '(100 . "AcDbSymbolTableRecord")
                   '(100 . "AcDbLayerTableRecord")
                   (cons 2 layName)
                   '(70 . 0)
                   '(62 . 7)
                   '(6 . "Continuous")))
  )
  layName
)

;;; --- 1. Ve 1 o giang chu X co lui nut khoi canh cot/keo (chuan TT_VE_GIANG_X) ---
(defun mcp:draw-bracing-x-bay ( p1 p2 offsetDir offsetDist layOpt
                                / xL xR yB yT off dir lay axL axR ayB ayT en1 en2 )
  (setq xL  (min (float (car p1))  (float (car p2)))
        xR  (max (float (car p1))  (float (car p2)))
        yB  (min (float (cadr p1)) (float (cadr p2)))
        yT  (max (float (cadr p1)) (float (cadr p2)))
        off (if offsetDist (float offsetDist) 150.0)
        dir (if (and offsetDir (/= offsetDir "")) (strcase offsetDir) "Y")
        lay (_drb:ensure-layer (if (and layOpt (/= layOpt "")) layOpt "34 Border (bold wide)_Bracing_Flashing"))
  )
  (cond
    ((= dir "Y")
      (setq axL xL axR xR ayB (+ yB off) ayT (- yT off))
    )
    ((= dir "X")
      (setq axL (+ xL off) axR (- xR off) ayB yB ayT yT)
    )
    (T
      (setq axL (+ xL off) axR (- xR off) ayB (+ yB off) ayT (- yT off))
    )
  )
  (if (and (< axL axR) (< ayB ayT))
    (progn
      (setq en1 (mcp:draw-lwpolyline (list (list axL ayB) (list axR ayT)) nil lay nil)
            en2 (mcp:draw-lwpolyline (list (list axL ayT) (list axR ayB)) nil lay nil)
      )
      (list en1 en2)
    )
    nil
  )
)

;;; --- 2. Ve hang loat cac o giang chu X + ghi chu ROD D.. tren layer 31 Drawing ---
(defun mcp:draw-bracing-x-batch ( bayList offsetDir offsetDist labelTxtOpt txtHOpt layOpt
                                  / doc oldErr oldOsm oldCmd oldRegen cnt bay res pA pB
                                    midX midY ang txtH txtLay )
  (vl-load-com)
  (setq doc      (vla-get-ActiveDocument (vlax-get-acad-object))
        oldOsm   (getvar "OSMODE")
        oldCmd   (getvar "CMDECHO")
        oldRegen (getvar "REGENMODE")
        oldErr   *error*
        cnt      0
        txtH     (if (and txtHOpt (> (float txtHOpt) 0.0)) (float txtHOpt) 250.0)
        txtLay   (_drb:ensure-layer "31 Drawing")
  )
  (defun *error* ( msg )
    (setvar "REGENMODE" oldRegen)
    (setvar "OSMODE"    oldOsm)
    (setvar "CMDECHO"   oldCmd)
    (if doc (vl-catch-all-apply 'vla-EndUndoMark (list doc)))
    (setq *error* oldErr)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (princ (strcat "\n[TT_DRAW_ROOF_BRACING ERROR] " msg "\n"))
    )
    (princ)
  )

  (setvar "CMDECHO" 0)
  (setvar "OSMODE" 0)
  (setvar "REGENMODE" 0)
  (vla-StartUndoMark doc)

  (foreach bay bayList
    (setq pA  (list (nth 0 bay) (nth 1 bay))
          pB  (list (nth 2 bay) (nth 3 bay))
          res (mcp:draw-bracing-x-bay pA pB offsetDir offsetDist layOpt)
    )
    (if res
      (progn
        (setq cnt (1+ cnt))
        (if (and labelTxtOpt (/= labelTxtOpt ""))
          (progn
            (setq midX (* 0.5 (+ (float (car pA))  (float (car pB))))
                  midY (* 0.5 (+ (float (cadr pA)) (float (cadr pB))))
                  ang  (atan (- (float (cadr pB)) (float (cadr pA)))
                             (max 1.0 (abs (- (float (car pB)) (float (car pA))))))
            )
            (if (> ang (* 0.5 pi))  (setq ang (- ang pi)))
            (if (< ang (* -0.5 pi)) (setq ang (+ ang pi)))
            (entmake (list '(0 . "TEXT")
                           '(100 . "AcDbEntity")
                           (cons 8 txtLay)
                           '(100 . "AcDbText")
                           (list 10 (+ midX (* 0.3 txtH)) (+ midY (* 0.8 txtH)) 0.0)
                           (cons 40 txtH)
                           (cons 1 labelTxtOpt)
                           (cons 50 ang)
                           '(72 . 1)
                           '(73 . 2)
                           (list 11 (+ midX (* 0.3 txtH)) (+ midY (* 0.8 txtH)) 0.0)))
          )
        )
      )
    )
  )

  (vla-EndUndoMark doc)
  (setvar "REGENMODE" oldRegen)
  (setvar "OSMODE"    oldOsm)
  (setvar "CMDECHO"   oldCmd)
  (vl-catch-all-apply 'vla-Regen (list doc acActiveViewport))
  (setq *error* oldErr)
  cnt
)

;;; --- 3. Ve 1 thanh chong doc mai (cap duong song song layer HIDDEN) ---
(defun mcp:draw-roof-strut ( p1 p2 gapOpt layOpt
                             / x1 y1 x2 y2 dx dy len nx ny halfGap lay en1 en2 )
  (setq x1      (float (car p1))
        y1      (float (cadr p1))
        x2      (float (car p2))
        y2      (float (cadr p2))
        dx      (- x2 x1)
        dy      (- y2 y1)
        len     (sqrt (+ (* dx dx) (* dy dy)))
        halfGap (* 0.5 (if (and gapOpt (> (float gapOpt) 0.0)) (float gapOpt) 100.0))
        lay     (_drb:ensure-layer (if (and layOpt (/= layOpt "")) layOpt "HIDDEN"))
  )
  (if (> len 1.0)
    (progn
      (setq nx  (/ (- dy) len)
            ny  (/ dx len)
            en1 (mcp:draw-lwpolyline (list (list (+ x1 (* nx halfGap)) (+ y1 (* ny halfGap)))
                                           (list (+ x2 (* nx halfGap)) (+ y2 (* ny halfGap))))
                                     nil lay nil)
            en2 (mcp:draw-lwpolyline (list (list (- x1 (* nx halfGap)) (- y1 (* ny halfGap)))
                                           (list (- x2 (* nx halfGap)) (- y2 (* ny halfGap))))
                                     nil lay nil)
      )
      (list en1 en2)
    )
    nil
  )
)

(princ "\n[TT_DRAW_ROOF_BRACING] Da nap ham [LIB-FUNC]: mcp:draw-bracing-x-bay / mcp:draw-bracing-x-batch / mcp:draw-roof-strut\n")
(princ)
