;;; ==========================================================================
;;; @FILE:     TT_LAYON_ALL.lsp
;;; @MODULE:   layers_views_print
;;; @MODE:     [MCP-AUTO]
;;; @PURPOSE:  Bat sang toan bo Layer (LAYON) va dat layer hien hanh ve 31 Drawing
;;; @FUNCS:    T5
;;; @DEPENDS:  None
;;; ==========================================================================
(defun c:T5()
  (command "layon")
  (command "clayer" "31 Drawing");SET LAYER 31
  (princ)
);END FUNTION