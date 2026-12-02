;;; ==========================================================================
;;; @FILE:     TT_SYNC_DRAWING_LIST.lsp
;;; @MODULE:   text_tables
;;; @MODE:     [MCP-AUTO] / [INTERACTIVE-PICK]
;;; @PURPOSE:  Quet attribute khung ten (NO., DRAWINGNAME, REV) tren Layout/Model va tu dong dong bo sap xep bang ACAD_TABLE Drawing List
;;; @FUNCS:    mcp:sync-drawing-list, SYNC_DWG_LIST
;;; @DEPENDS:  scripts/lisp/_common/cad_mcp_lib.lsp
;;; ==========================================================================
(vl-load-com)

(defun _sdl:extract-sheet-num ( sNo / idx ch numStr )
  (setq idx 1 numStr "")
  (while (<= idx (strlen sNo))
    (setq ch (substr sNo idx 1))
    (if (and (>= (ascii ch) 48) (<= (ascii ch) 57))
      (setq numStr (strcat numStr ch))
    )
    (setq idx (1+ idx))
  )
  (if (> (strlen numStr) 0) (atoi numStr) 999999)
)

(defun mcp:sync-drawing-list ( tabName blkPattern outTxtPath / ss i vlaObj eff atts att tag
                                                               sNo sName sRev sheets tbl
                                                               curRows needRows addRows rowH
                                                               r item txtH al0 al1 al2 st0 st1 st2 f )
  (vl-load-com)
  (if (or (null tabName) (= tabName "")) (setq tabName (getvar "CTAB")))
  (setq sheets '())

  ;; 1. Thu thap thong tin tu cac block khung ten tren tab chi dinh
  (setq ss (ssget "_X" (list '(0 . "INSERT") (cons 410 tabName))))
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq vlaObj (vlax-ename->vla-object (ssname ss i))
              eff    (strcase (vla-get-EffectiveName vlaObj))
        )
        (if (and (if (boundp 'mcp:is-frame-block-p)
                   (mcp:is-frame-block-p vlaObj blkPattern)
                   (wcmatch eff (if (and blkPattern (/= blkPattern "")) (strcase blkPattern) "ATAD_FRAME,*FRAME*"))
                 )
                 (= (vla-get-HasAttributes vlaObj) :vlax-true))
          (progn
            (setq sNo "" sName "" sRev "0")
            (setq atts (vlax-safearray->list (vlax-variant-value (vla-GetAttributes vlaObj))))
            (foreach att atts
              (setq tag (strcase (vla-get-TagString att)))
              (cond
                ((or (= tag "NO.") (= tag "DWG.NO") (= tag "DRAWINGNO"))
                  (setq sNo (vl-string-trim " " (vla-get-TextString att))))
                ((or (= tag "DRAWINGNAME") (= tag "DRAWING_NAME"))
                  (setq sName (vl-string-trim " " (vla-get-TextString att))))
                ((or (= tag "REV") (= tag "REV."))
                  (setq sRev (vl-string-trim " " (vla-get-TextString att))))
              )
            )
            (if (> (strlen sNo) 0)
              (setq sheets (cons (list sNo sName sRev) sheets))
            )
          )
        )
        (setq i (1+ i))
      )
    )
  )

  ;; Sap xep tang dan theo so ban ve
  (setq sheets (vl-sort sheets (function (lambda (a b)
    (< (_sdl:extract-sheet-num (car a)) (_sdl:extract-sheet-num (car b)))
  ))))

  ;; 2. Cap nhat ACAD_TABLE tren tab chi dinh
  (setq ss (ssget "_X" (list '(0 . "ACAD_TABLE") (cons 410 tabName))))
  (if (and ss (> (length sheets) 0))
    (progn
      (setq tbl (vlax-ename->vla-object (ssname ss 0)))
      (vla-put-RegenerateTableSuppressed tbl :vlax-true)

      (setq curRows  (vla-get-Rows tbl)
            needRows (+ (length sheets) 3)
            rowH     (vla-GetRowHeight tbl 2)
            txtH     (vla-GetCellTextHeight tbl 2 0)
            al0      (vla-GetCellAlignment tbl 2 0)
            al1      (vla-GetCellAlignment tbl 2 1)
            al2      (vla-GetCellAlignment tbl 2 2)
            st0      (vla-GetCellTextStyle tbl 2 0)
            st1      (vla-GetCellTextStyle tbl 2 1)
            st2      (vla-GetCellTextStyle tbl 2 2)
      )
      (cond
        ((> needRows curRows)
          (setq addRows (- needRows curRows))
          (vla-InsertRows tbl (1- curRows) rowH addRows)
        )
        ((< needRows curRows)
          (vla-DeleteRows tbl (- curRows 1 (- curRows needRows)) (- curRows needRows))
        )
      )

      (setq r 2)
      (foreach item sheets
        (vla-SetRowHeight tbl r rowH)
        (vla-SetText tbl r 0 (nth 0 item))
        (vla-SetText tbl r 1 (nth 1 item))
        (vla-SetText tbl r 2 (nth 2 item))

        (vla-SetCellTextHeight tbl r 0 txtH)
        (vla-SetCellTextHeight tbl r 1 txtH)
        (vla-SetCellTextHeight tbl r 2 txtH)

        (vla-SetCellAlignment tbl r 0 al0)
        (vla-SetCellAlignment tbl r 1 al1)
        (vla-SetCellAlignment tbl r 2 al2)

        (vla-SetCellTextStyle tbl r 0 st0)
        (vla-SetCellTextStyle tbl r 1 st1)
        (vla-SetCellTextStyle tbl r 2 st2)
        (setq r (1+ r))
      )

      (vla-SetText tbl (1- needRows) 0 (strcat "DRAWING TOTAL: " (itoa (length sheets))))
      (vla-put-RegenerateTableSuppressed tbl :vlax-false)
      (vla-RecomputeTableBlock tbl :vlax-true)

      (if (and outTxtPath (> (strlen outTxtPath) 0))
        (progn
          (setq f (open outTxtPath "w"))
          (if f
            (progn
              (write-line (strcat "=== SYNCED DRAWING LIST [" tabName "] (" (itoa (length sheets)) " sheets) ===") f)
              (foreach item sheets
                (write-line (strcat "  " (nth 0 item) " | " (nth 1 item) " | " (nth 2 item)) f)
              )
              (close f)
            )
          )
        )
      )
      (princ (strcat "\n[SYNC_DWG_LIST] Cap nhat thanh cong " (itoa (length sheets)) " ban ve vao bang.\n"))
      (length sheets)
    )
    (progn
      (princ (strcat "\n[SYNC_DWG_LIST] Khong tim thay ACAD_TABLE hoac khung ten tren tab: " tabName "\n"))
      nil
    )
  )
)

(defun c:SYNC_DWG_LIST ( / pat )
  (setq pat (getstring T "\nTen/pattern block khung ten <AUTO (ATAD_FRAME/*FRAME*)>: "))
  (if (= pat "") (setq pat nil))
  (mcp:sync-drawing-list (getvar "CTAB") pat nil)
  (princ)
)

(princ "\n[TT_SYNC_DRAWING_LIST] Da nap lenh: SYNC_DWG_LIST\n")
(princ)
