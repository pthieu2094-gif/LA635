;;; ==========================================================================
;;; TT_SET_STRU_BOLT_M12.lsp
;;; Tong quat hoa tu update_b01_truss_bolts_m12.lsp & shift_b01_bolts_flush.lsp
;;; Chuan hoa STRU_BOLT (Bolt Size + 2_PLATE_THK theo thu tu 2-Pass) & STRU_NUT
;;; va kiem tra/dich flush neu con lech khoang ho 1.5mm.
;;; Commands:
;;;   FIX_FASCIA_BOLTS_M12             - Chon vung cua so / quet block de chuan hoa
;;;   (mcp:fix-truss-bolts-in-bbox ...) - Ham phi tuong tac cho MCP AutoCAD
;;; ==========================================================================
(vl-load-com)

(defun _fsb:get-prop ( vlaObj propName / res p )
  (setq res nil)
  (if (= (vla-get-IsDynamicBlock vlaObj) :vlax-true)
    (foreach p (vlax-safearray->list (vlax-variant-value (vla-GetDynamicBlockProperties vlaObj)))
      (if (= (strcase (vla-get-PropertyName p)) (strcase propName))
        (setq res (vlax-variant-value (vla-get-Value p)))
      )
    )
  )
  res
)

(defun mcp:fix-truss-bolts-in-ss ( ss boltSize plateThk shiftFromDefault / i ent ed vlaObj eff ins rot oldThk newPt
                                                                           updatedBolts updatedNuts )
  (if (or (null boltSize) (= boltSize "")) (setq boltSize "M12"))
  (if (null plateThk) (setq plateThk 6.5))
  (setq updatedBolts 0 updatedNuts 0)
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent    (ssname ss i)
              ed     (entget ent)
              vlaObj (vlax-ename->vla-object ent)
              eff    (strcase (vla-get-EffectiveName vlaObj))
              ins    (cdr (assoc 10 ed))
              rot    (cdr (assoc 50 ed))
        )
        (if (= (vla-get-IsDynamicBlock vlaObj) :vlax-true)
          (cond
            ((= eff "STRU_BOLT")
              (if shiftFromDefault
                (progn
                  (setq oldThk (_fsb:get-prop vlaObj "2_PLATE_THK"))
                  (if (and oldThk (> oldThk 15.0))
                    (progn
                      (setq newPt (list (car ins)
                                        (if (> (abs (- rot pi)) 1.0)
                                          (- (cadr ins) shiftFromDefault)
                                          (+ (cadr ins) shiftFromDefault)
                                        )
                                        0.0))
                      (vla-put-InsertionPoint vlaObj (vlax-3d-point newPt))
                    )
                  )
                )
              )
              (if (fboundp 'mcp:set-stru-bolt-props)
                (mcp:set-stru-bolt-props vlaObj boltSize plateThk)
              )
              (setq updatedBolts (1+ updatedBolts))
            )
            ((= eff "STRU_NUT")
              (if (fboundp 'mcp:set-stru-nut-props)
                (mcp:set-stru-nut-props vlaObj boltSize)
              )
              (setq updatedNuts (1+ updatedNuts))
            )
          )
        )
        (setq i (1+ i))
      )
    )
  )
  (list updatedBolts updatedNuts)
)

(defun mcp:fix-truss-bolts-in-bbox ( xmin xmax ymin ymax boltSize plateThk shiftFromDefault
                                     / ss i ent ins hitLst ssFiltered entRes res )
  (vl-load-com)
  (setq ss (ssget "_X" '((0 . "INSERT") (410 . "Model")))
        ssFiltered (ssadd)
  )
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i)
              ins (cdr (assoc 10 (entget ent)))
        )
        (if (and (>= (car ins) xmin) (<= (car ins) xmax)
                 (>= (cadr ins) ymin) (<= (cadr ins) ymax))
          (ssadd ent ssFiltered)
        )
        (setq i (1+ i))
      )
    )
  )
  (setq res (mcp:fix-truss-bolts-in-ss ssFiltered boltSize plateThk shiftFromDefault))
  (princ (strcat "\n[FIX_FASCIA_BOLTS] Updated STRU_BOLT=" (itoa (car res))
                 " | STRU_NUT=" (itoa (cadr res)) "\n"))
  res
)

(defun c:FIX_FASCIA_BOLTS_M12 ( / doc ss bSize pThk res )
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (princ "\nChon cac block STRU_BOLT / STRU_NUT can chuan hoa M12: ")
  (setq ss (ssget '((0 . "INSERT"))))
  (if ss
    (progn
      (setq bSize (getstring "\nBolt Size <M12>: "))
      (if (= bSize "") (setq bSize "M12"))
      (setq pThk (getreal "\n2_PLATE_THK (mm) <6.5>: "))
      (if (null pThk) (setq pThk 6.5))
      (vla-StartUndoMark doc)
      (setq res (mcp:fix-truss-bolts-in-ss ss bSize pThk nil))
      (vla-EndUndoMark doc)
      (princ (strcat "\nDa cap nhat STRU_BOLT=" (itoa (car res)) ", STRU_NUT=" (itoa (cadr res)) ".\n"))
    )
    (princ "\nKhong co doi tuong nao duoc chon.\n")
  )
  (princ)
)

(princ "\n[TT_SET_STRU_BOLT_M12] Da nap lenh: FIX_FASCIA_BOLTS_M12\n")
(princ)
