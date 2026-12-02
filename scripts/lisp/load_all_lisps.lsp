;;; ==========================================================================
;;; @FILE:     load_all_lisps.lsp
;;; @MODULE:   root
;;; @MODE:     [MCP-AUTO]
;;; @PURPOSE:  Nap day du toan bo thu vien AutoLISP (8 module .lsp/.vlx) cho hoa vien thao tac tay tren AutoCAD
;;; @FUNCS:    CAD_LOAD_ALL, CAD_LOAD_MCP, LA635_LOAD
;;; @DEPENDS:  None
;;; ==========================================================================
(vl-load-com)

(defun _lisp:resolve-dir ( / found cur cand step parent )
  (cond
    ((and (boundp '*CAD_LISP_DIR*) *CAD_LISP_DIR*
          (vl-file-directory-p (strcat *CAD_LISP_DIR* "\\_common")))
      *CAD_LISP_DIR*
    )
    ((setq found (or (findfile "load_all_lisps.lsp") (findfile "load_mcp_lisps.lsp")))
      (setq *CAD_LISP_DIR* (vl-filename-directory found))
    )
    (T
      (setq cur  (vl-string-right-trim "\\/" (getvar "DWGPREFIX"))
            step 0
            found nil
      )
      (while (and (< step 6) (not found) cur (> (strlen cur) 3))
        (setq cand (strcat cur "\\scripts\\lisp"))
        (if (or (findfile (strcat cand "\\load_all_lisps.lsp"))
                (findfile (strcat cand "\\load_mcp_lisps.lsp")))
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

(defun c:CAD_LOAD_ALL ( / baseDir modules mod modPath count fList f fullPath )
  (setq baseDir (_lisp:resolve-dir))
  (if (not baseDir)
    (setq baseDir (getvar "DWGPREFIX"))
  )

  (setq modules '(
    "_common"
    "cad_cleanup"
    "layers_views_print"
    "blocks"
    "architecture"
    "structure"
    "annotation"
    "text_tables"
  ))

  (setq count 0)
  (princ "\n--- [CAD_LIB] DANG NAP HE THONG AUTOLISP ---")

  (foreach mod modules
    (setq modPath (strcat baseDir "\\" mod))
    (if (vl-file-directory-p modPath)
      (progn
        ;; Load tat ca file .lsp
        (setq fList (vl-directory-files modPath "*.lsp" 1))
        (foreach f fList
          (setq fullPath (strcat modPath "\\" f))
          (if (vl-catch-all-error-p (vl-catch-all-apply 'load (list fullPath)))
            (princ (strcat "\n  [LOI] Khong nap duoc: " f))
            (setq count (1+ count))
          )
        )
        ;; Load tat ca file .vlx
        (setq fList (vl-directory-files modPath "*.vlx" 1))
        (foreach f fList
          (setq fullPath (strcat modPath "\\" f))
          (if (vl-catch-all-error-p (vl-catch-all-apply 'load (list fullPath)))
            (princ (strcat "\n  [LOI] Khong nap duoc: " f))
            (setq count (1+ count))
          )
        )
      )
    )
  )
  (princ (strcat "\n=== [CAD_LIB] HOAN TAT NAP " (itoa count) " CONG CU AUTOLISP SAN SANG SU DUNG ==="))
  (princ "\nGo lenh CAD_LOAD_ALL (full) hoac CAD_LOAD_MCP (nhanh) de nap lai bat cu luc nao.\n")
  (princ)
)

(defun c:CAD_LOAD_MCP ( / baseDir mcpFile )
  (setq baseDir (_lisp:resolve-dir))
  (if (not baseDir)
    (setq baseDir (getvar "DWGPREFIX"))
  )
  (setq mcpFile (strcat baseDir "\\load_mcp_lisps.lsp"))
  (if (findfile mcpFile)
    (load mcpFile)
    (princ (strcat "\n[CAD_LOAD_MCP] Khong tim thay file: " mcpFile "\n"))
  )
  (princ)
)

(defun c:LA635_LOAD () (c:CAD_LOAD_ALL))

;; Tu dong nap ngay khi file load_all_lisps.lsp duoc goi
(c:CAD_LOAD_ALL)
(princ)
