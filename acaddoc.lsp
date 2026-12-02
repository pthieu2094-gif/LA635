;;; ==========================================================================
;;; ACADDOC.LSP - TU DONG NAP THU VIEN AUTOLISP KHI MO BAN VE
;;; ==========================================================================
(vl-load-com)
(setq _cad_loader (strcat (getvar "DWGPREFIX") "scripts\\lisp\\load_all_lisps.lsp"))
(if (findfile _cad_loader)
  (load _cad_loader)
)
(princ)
