;;; ==========================================================================
;;; @FILE:     clean_all_exploded_hatch.lsp
;;; @MODULE:   cad_cleanup
;;; @MODE:     [LIB-FUNC] / [INTERACTIVE-PICK]
;;; @PURPOSE:  Quet va xoa sach cac doan LINE cheo ngan sinh ra do hatch bi explode trong vung bbox chi dinh
;;; @FUNCS:    mcp:clean-exploded-hatch-in-bbox, CLEAN_EXPLODED_HATCH, SCAN_ALL_EXPLODED_HATCH
;;; @DEPENDS:  None
;;; ==========================================================================
(vl-load-com)

(defun mcp:clean-exploded-hatch-in-bbox ( xMin xMax yMin yMax layerOpt maxLenOpt
                                          / doc oldErr started layStr maxLen ss i e ed
                                            p10 p11 x1 y1 x2 y2 dx dy len ratio hasBbox
                                            delList cnt )
  (vl-load-com)
  (setq doc     (vla-get-ActiveDocument (vlax-get-acad-object))
        oldErr  *error*
        started nil
        layStr  (if (and layerOpt (/= layerOpt "")) layerOpt "31 Drawing,22 Hatch")
        maxLen  (if (and maxLenOpt (> (float maxLenOpt) 15.0)) (float maxLenOpt) 350.0)
        hasBbox (and xMin xMax yMin yMax)
        delList '()
        cnt     0
  )
  (defun *error* ( msg )
    (if started (vl-catch-all-apply 'vla-EndUndoMark (list doc)))
    (setq *error* oldErr)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (princ (strcat "\n[CLEAN_EXPLODED_HATCH ERROR] " msg "\n"))
    )
    (princ)
  )

  (setq ss (ssget "_X" (list '(0 . "LINE") (cons 8 layStr) '(410 . "Model"))))
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq e   (ssname ss i)
              ed  (entget e)
              p10 (cdr (assoc 10 ed))
              p11 (cdr (assoc 11 ed))
              x1  (car p10) y1 (cadr p10)
              x2  (car p11) y2 (cadr p11)
        )
        (if (or (not hasBbox)
                (and (>= (min x1 x2) (float xMin)) (<= (max x1 x2) (float xMax))
                     (>= (min y1 y2) (float yMin)) (<= (max y1 y2) (float yMax))))
          (progn
            (setq dx  (abs (- x1 x2))
                  dy  (abs (- y1 y2))
                  len (distance p10 p11)
            )
            (if (and (> len 15.0) (< len maxLen) (> dx 15.0) (> dy 15.0))
              (progn
                (setq ratio (/ dx dy))
                (if (and (>= ratio 0.6) (<= ratio 1.6))
                  (setq delList (cons e delList)
                        cnt     (1+ cnt))
                )
              )
            )
          )
        )
        (setq i (1+ i))
      )
    )
  )

  (if delList
    (progn
      (vla-StartUndoMark doc)
      (setq started T)
      (foreach e delList
        (if (entget e) (entdel e))
      )
      (vla-EndUndoMark doc)
      (setq started nil)
    )
  )

  (setq *error* oldErr)
  cnt
)

(defun c:CLEAN_EXPLODED_HATCH ( / p1 p2 xMin xMax yMin yMax cnt )
  (vl-load-com)
  (setq p1 (getpoint "\nChon goc thu nhat cua vung can don hatch explode: "))
  (if p1
    (setq p2 (getcorner p1 "\nChon goc doi dien cua vung can don: "))
  )
  (if (and p1 p2)
    (progn
      (setq xMin (min (car p1) (car p2))
            xMax (max (car p1) (car p2))
            yMin (min (cadr p1) (cadr p2))
            yMax (max (cadr p1) (cadr p2))
            cnt  (mcp:clean-exploded-hatch-in-bbox xMin xMax yMin yMax nil nil)
      )
      (princ (strcat "\n[CLEAN_EXPLODED_HATCH] Da xoa " (itoa cnt) " doan LINE hatch bi explode.\n"))
    )
    (princ "\nDa huy thao tac.\n")
  )
  (princ)
)

(defun c:SCAN_ALL_EXPLODED_HATCH () (c:CLEAN_EXPLODED_HATCH))

(princ "\n[clean_all_exploded_hatch] Da nap lenh: CLEAN_EXPLODED_HATCH / mcp:clean-exploded-hatch-in-bbox\n")
(princ)
