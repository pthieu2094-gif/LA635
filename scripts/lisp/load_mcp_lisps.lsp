;;; ==========================================================================
;;; @FILE:     load_mcp_lisps.lsp
;;; @MODULE:   root
;;; @MODE:     [MCP-AUTO]
;;; @PURPOSE:  Nap nhanh toan bo cac file AutoLISP loi [LIB-FUNC]/[MCP-AUTO] cho AI/MCP (tu do thu muc scripts/lisp len toi da 6 cap, khong gioi han so file)
;;; @FUNCS:    CAD_LOAD_MCP
;;; @DEPENDS:  None
;;; ==========================================================================
(vl-load-com)

(defun _lisp:find-base-dir ( / found cur cand step parent )
  (cond
    ((and (boundp '*CAD_LISP_DIR*) *CAD_LISP_DIR*
          (vl-file-directory-p (strcat *CAD_LISP_DIR* "\\_common")))
      *CAD_LISP_DIR*
    )
    ((setq found (or (findfile "load_mcp_lisps.lsp") (findfile "load_all_lisps.lsp")))
      (setq *CAD_LISP_DIR* (vl-filename-directory found))
    )
    (T
      (setq cur  (vl-string-right-trim "\\/" (getvar "DWGPREFIX"))
            step 0
            found nil
      )
      (while (and (< step 6) (not found) cur (> (strlen cur) 3))
        (setq cand (strcat cur "\\scripts\\lisp"))
        (if (or (findfile (strcat cand "\\load_mcp_lisps.lsp"))
                (findfile (strcat cand "\\load_all_lisps.lsp")))
          (setq found cand)
          (progn
            (setq parent (vl-filename-directory cur))
            (if (or (null parent) (= parent cur))
              (setq cur nil)
              (setq cur (vl-string-right-trim "\\/" parent))
            )
          )
        )
        (setq step (1+ step))
      )
      (if found (setq *CAD_LISP_DIR* found))
      found
    )
  )
)

(defun c:CAD_LOAD_MCP ( / baseDir coreFiles rel fullPath count )
  (setq baseDir (_lisp:find-base-dir))
  (if (or (null baseDir) (= baseDir ""))
    (princ "\n[CAD_LOAD_MCP ERROR] Khong tim thay thu muc scripts\\lisp.\n")
    (progn
      (setq coreFiles '(
        "_common\\cad_mcp_lib.lsp"
        "cad_cleanup\\clean_all_exploded_hatch.lsp"
        "layers_views_print\\ZoomModelToLayout.lsp"
        "layers_views_print\\TT_LAYON_ALL.lsp"
        "architecture\\TT_DRAW_GRID_SYSTEM.lsp"
        "structure\\TT_DRAW_FASCIA_TRUSS.lsp"
        "structure\\TT_SET_STRU_BOLT_M12.lsp"
        "structure\\TT_DRAW_ROOF_BRACING.lsp"
        "text_tables\\TT_SYNC_DRAWING_LIST.lsp"
      ))
      (setq count 0)
      (foreach rel coreFiles
        (setq fullPath (strcat baseDir "\\" rel))
        (if (findfile fullPath)
          (if (vl-catch-all-error-p (vl-catch-all-apply 'load (list fullPath)))
            (princ (strcat "\n  [LOI] Khong nap duoc: " rel))
            (setq count (1+ count))
          )
          (princ (strcat "\n  [THIEU] Khong tim thay: " rel))
        )
      )
      (princ (strcat "\n[CAD_LOAD_MCP] Da nap " (itoa count) "/" (itoa (length coreFiles)) " file loi MCP.\n"))
    )
  )
  (princ)
)

;; Tu dong nap ngay khi file load_mcp_lisps.lsp duoc goi
(c:CAD_LOAD_MCP)
(princ)
