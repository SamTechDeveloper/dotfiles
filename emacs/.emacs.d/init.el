;;; package -- Summary ;; -*- lexical-binding: t; -*-
;;; Commentary:
;;
;;; Author: Sameer Ghanekar
;;

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Load it if it exists (don’t error if missing)
(when (file-exists-p custom-file)
  (load custom-file))

;; Treat files under these paths as trusted so Flymake/eglot backends
;; are allowed to run. Directory entries must end with a slash;
;; they match every file beneath them.
(setq trusted-content '("~/Projects/"))

;;; Code:
;;; ============================================================
;;; 1. PACKAGE BOOTSTRAP  (built-in package.el + use-package)
;;; ============================================================

(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))
(package-initialize)

;; Bootstrap use-package on first run
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;;; ============================================================
;;; 2. STARTUP PERFORMANCE
;;; ============================================================

;; Raise GC threshold while loading, restore to sane value after
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold  16000000
                  gc-cons-percentage 0.1)))

;; Bigger subprocess reads — clangd sends large JSON payloads
(setq read-process-output-max (* 4 1024 1024))

;;; ============================================================
;;; 3. CORE SETTINGS
;;; ============================================================
(add-to-list 'file-coding-system-alist
             '("\\(^\\|/\\)[^./]+\\'" . utf-8))
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

;; Guard UI calls — terminal Emacs doesn't have scroll-bar-mode etc.
(when (fboundp 'menu-bar-mode)   (menu-bar-mode   -1))
(when (fboundp 'tool-bar-mode)   (tool-bar-mode   -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(when (fboundp 'tooltip-mode)    (tooltip-mode    -1))

;; (use-package auto-complete)
;; (global-auto-complete-mode t)

(require 'which-func)
(which-function-mode t)

(require 'use-package)
(setq use-package-always-ensure t)  ;; Auto-install packages

;; Theme Starts ==
(use-package batppuccin)
(load-theme 'batppuccin-mocha)

(defvar my/theme-current 'dark
  "Current theme variant.")
;; (load-theme 'doom-gruvbox-light t)
;; (defvar my/theme-current 'light
;;   "Current doom-one theme variant.")

;; (defun my/apply-comment-color ()
;;   (set-face-attribute 'font-lock-comment-face nil
;;                       :foreground "coral1"))
;; (add-hook 'after-load-theme-hook #'my/apply-comment-color)

(defun my/toggle-theme ()
  "Toggle between dark and light."
  (interactive)
  ;; disable all active themes first
  (mapc #'disable-theme custom-enabled-themes)

  (if (eq my/theme-current 'dark)
      (progn
	(load-theme 'batppuccin-latte t)
        (setq my/theme-current 'light))
    (progn
      ;;(my/apply-comment-color)
      (load-theme 'batppuccin-mocha t)
      (setq my/theme-current 'dark))))

(global-set-key (kbd "<f8>") #'my/toggle-theme)
(setq my/theme-current 'dark)
;; Apply once on startup
;;(my/apply-comment-color)

;; Theme Ends ==

;; ----- Appearance -----
;; Make vertical window separators look nicer in terminal Emacs
(set-display-table-slot standard-display-table 'vertical-border (make-glyph-code ?│))

;;=========================
;;Font Configuration
;;=========================
(add-to-list 'default-frame-alist
             '(font . "JetBrainsMono Nerd Font-14"))
(set-face-attribute 'default nil
                    :font "JetBrainsMono Nerd Font-14"
                    :weight 'normal)
(set-fontset-font t 'symbol "JetBrainsMono Nerd Font" nil 'append)

(use-package nerd-icons
  :ensure t)

(use-package doom-modeline
  :ensure t
  :hook (after-init . doom-modeline-mode)

  :custom
  ;; LSP/Eglot segment: shows server state and a connected indicator.
  (doom-modeline-lsp t)
  ;; Show the LSP state as an icon instead of text.
  (doom-modeline-lsp-icon nil)
  ;; Line:column in the modeline (column is 1-based, not 0-based).
  (doom-modeline-column-zero-based nil)
  ;; Show file encoding (UTF-8 / LF) at the right.
  (doom-modeline-buffer-encoding t)
  ;; Icons for major mode and buffer state.
  (doom-modeline-major-mode-icon t)
  ;; Hide minor-mode lighters to keep the line short.
  (doom-modeline-minor-modes nil)
  ;; Max characters of the git branch name.
  (doom-modeline-vcs-max-length 20)
  ;; Show only the buffer/file name instead of the full path.
  (doom-modeline-buffer-file-name-style 'buffer-name)
  ;; Modern modal-state icon.
  (doom-modeline-modal-modern-icon t)
  ;; Display misc information on all mode lines.
  (doom-modeline-display-misc-in-all-mode-lines t))

(add-to-list 'auto-mode-alist '("\\.service\\'" . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.socket\\'"  . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.timer\\'"   . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.mount\\'"   . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.target\\'"  . systemd-mode))

;;Custom moved to custom.el

;; 1. File Type Associations
(add-to-list 'auto-mode-alist '("\\.h\\'"   . c++-mode))
(add-to-list 'auto-mode-alist '("\\.hpp\\'" . c++-mode))
(add-to-list 'auto-mode-alist '("\\.cgi\\'" . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pm\\'"  . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pl\\'"  . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pl\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.cgi\\'" . web-mode))
(add-to-list 'auto-mode-alist '("/Makefile[^/]*\\'" . makefile-mode))

;; 2. Multicolored Highlight Function
(defun my-apply-highlights ()
  "This will add specific colors to different developer tags."
  (font-lock-add-keywords nil
			  '(("\\<\\(FIXME\\|XXX\\|DOUBT\\|TESTING\\|BUG\\|error\\):" 1 '(:foreground "#FF3131" :weight bold) t)
			    ("\\<\\(WARN\\|warn\\):"        1 '(:foreground "yellow" :weight bold) t)
			    ("\\<\\(TODO\\|FIX\\|FIXED\\|BUG_FIX\\):"        1 '(:foreground "green" :weight bold) t)
			    ("\\<\\(NOTE\\|INFO\\|info\\):"        1 '(:foreground "cyan" :weight bold) t))))

;; 3. Activate for C, C++, and Perl
(add-hook 'c-mode-hook     'my-apply-highlights)
(add-hook 'c++-mode-hook   'my-apply-highlights)
(add-hook 'cperl-mode-hook 'my-apply-highlights)
(add-hook 'perl-mode-hook  'my-apply-highlights)

(defvar treesit-font-lock-level)
(setq treesit-font-lock-level 4)

(defun insert-current-date ()
  "Insert current date in ISO format."
  (interactive)
  (insert (upcase(format-time-string "%d%b%Y"))))

;;; Minimal C/C++ terminal setup for Emacs 29.3

;; ----------------------------
;; Basic UI cleanup
;; ----------------------------
(setq inhibit-startup-screen t)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(show-paren-mode 1)
(column-number-mode 1)
(setq mode-line-compact 'long) ; Emacs 28+: collapse spacing when the window is narrow
;;Restore old mouse select behaviour
(xterm-mouse-mode -1)
(add-hook 'prog-mode-hook #'hs-minor-mode)

;; ----------------------------
;; Eglot + clangd
;; ----------------------------
(require 'eglot)
(add-to-list 'eglot-server-programs '((c++-mode c-mode) "clangd"))
(add-hook 'c-mode-hook 'eglot-ensure)
(add-hook 'c++-mode-hook 'eglot-ensure)
(add-hook 'c-mode-common-hook #'eglot-ensure)

(with-eval-after-load 'eglot
  ;; Semantic tokens: CC Mode font-lock does the coloring.
  ;; On-type formatting: stops clangd reformatting code on RET.
  (setq eglot-ignored-server-capabilities
        '(:semanticTokensProvider
          :documentOnTypeFormattingProvider)))

;; ;; Ignore clangd's semantic tokens; CC Mode font-lock does the coloring.
;; ;; clangd marks inactive #if/#ifdef regions as "comment" semantic tokens,
;; ;; which eglot paints with eglot-semantic-comment.
;; (with-eval-after-load 'eglot
;;   (add-to-list 'eglot-ignored-server-capabilities
;;                :semanticTokensProvider))

(setq eglot-inlay-hints-mode nil)
(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (eglot-inlay-hints-mode -1)))

(setq eglot-stay-out-of '(imenu))

;; Always visit files by their real (symlink-resolved) path so clangd's
;; paths match the entries in compile_commands.json.
(setq find-file-visit-truename t)

;; ----------------------------
;; Company mode
;; ----------------------------
(use-package company)
(add-hook 'after-init-hook 'global-company-mode)

;; ----------------------------
;; Navigation (definition)
;; ----------------------------
(global-set-key (kbd "M-.") #'xref-find-definitions)
(global-set-key (kbd "M-,") #'xref-go-back)

;;; ============================================================
;;; 11. FLYMAKE  (built-in; eglot feeds it diagnostics)
;;; ============================================================
;;(use-package flymake)

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("M-n"   . flymake-goto-next-error)
              ("M-p"   . flymake-goto-prev-error)
              ("C-c e" . flymake-show-buffer-diagnostics)))

;;Show diagnostics as symbols in the left margin instead of the fringe.
(setq flymake-indicator-type 'margins)

;;   :custom
;;   (flymake-fringe-indicator-position 'right-fringe))

;; ----------------------------
;; Clean Eldoc (no minibuffer resizing)
;; ----------------------------
(setq eldoc-echo-area-use-multiline-p nil)
(setq eldoc-idle-delay 2)
(setq max-mini-window-height 10)
(global-eldoc-mode 1)

;; (use-package eldoc-box
;;   :hook (eglot-managed-mode . eldoc-box-hover-mode))

;;; End of minimal config


;;; ============================================================
;;; 15. QUALITY OF LIFE
;;; ============================================================

;; (use-package rainbow-delimiters
;;   :hook (prog-mode . rainbow-delimiters-mode))

(use-package hl-todo
  :hook (prog-mode . hl-todo-mode)
  :custom
  (hl-todo-keyword-faces
   '(("TODO"  . "#ff9900")
     ("FIXME" . "#ff4444")
     ("CASE"  . "#ff4444")
     ("HACK"  . "#cc44ff")
     ("NOTE"  . "#44aaff")
     ("PERF"  . "#00cc88"))))

(use-package avy
  :bind
  (("C-j"   . avy-goto-char-timer)
   ("M-g l" . avy-goto-line)))

(use-package expand-region
  :bind ("C-=" . er/expand-region))

;; --- Markdown support ---
(defvar markdown-command)
(defvar markdown-fontify-code-blocks-natively)
(defvar markdown-hide-markup)
(use-package markdown-mode
  :ensure t                                  ; auto-install from MELPA if missing
  :mode (("\\.md\\'"       . gfm-mode)       ; GitHub-flavored mode for .md files
         ("\\.markdown\\'" . markdown-mode))
  :init
  ;; Program used to turn Markdown into HTML for preview/export.
  ;; "--from=gfm" makes pandoc parse GitHub-flavored Markdown.
  (setq markdown-command "pandoc --from=gfm --to=html5")
  :config
  ;; Syntax-highlight fenced code blocks using each language's own major mode.
  (setq markdown-fontify-code-blocks-natively t)
  ;; Show bold/italic/link text without the surrounding markup characters.
  (setq markdown-hide-markup t)
  (setq markdown-xhtml-header-content
      "<style>
         table {
           border-collapse: collapse;
           margin: 1em 0;
         }
         th, td {
           border: 1px solid #888;
           padding: 6px 12px;
         }
         th {
           background-color: rgba(128, 128, 128, 0.15);
         }
       </style>"))

(defvar shr-table-horizontal-line)
(defvar shr-table-vertical-line)
(defvar shr-table-corner)
;; ASCII table borders. These come from the primary monospace font, so
;; their pixel widths match the text and the columns stay aligned.
;; (Replaces the earlier ─ │ ┼ settings.)
;; (setq shr-table-horizontal-line ?-
;;       shr-table-vertical-line   ?|
;;       shr-table-corner          ?+)
;; Force shr to render with your fixed-pitch font only. Pixel alignment
;; then degenerates into plain character alignment.
;; WARNING: this is global, so eww and every other shr-based buffer
;; are affected too.
;; (setq shr-use-fonts nil)

(with-eval-after-load 'shr
  (setq shr-table-horizontal-line ?─
        shr-table-vertical-line ?│
        shr-table-corner ?┼))

;; Local copy of water.css, stored next to init.el.
(defconst my/water-css-url
  (concat "file://" (expand-file-name "water.css" user-emacs-directory))
  "N:file:// URL of the local water.css stylesheet.")

;; markdown-preview (C-c C-c p) exports an HTML file and opens it via file://,
;; so a file:// stylesheet link works.
(setq markdown-css-paths (list my/water-css-url))

;; markdown-preview-mode (live, in browser) serves the page over http://localhost.
(setq markdown-preview-stylesheets (list my/water-css-url))

;; Browser settings for markdown and all others.
(setq browse-url-browser-function 'browse-url-generic
      browse-url-generic-program "brave-browser")

;; ---
(use-package rainbow-mode
  :ensure t
  :hook ((css-mode html-mode web-mode prog-mode conf-mode)  . rainbow-mode))

(use-package git)
(use-package git-gutter)

(use-package polymode)

(declare-function xclip-mode "xclip")
(use-package xclip
  :ensure t
  :config
  (xclip-mode 1)) ; Forces terminal Emacs to pipe M-w directly to your OS clipboard

(use-package banner-comment
  :commands (banner-comment)
  :bind ("C-c h" . banner-comment))

;; ==========================================
;; Doxymacs - Doxygen integration
;; ==========================================
(defvar c-mode-base-map)
(use-package doxymacs
  :ensure t

  ;; Enable Doxymacs automatically in C/C++ buffers.
  :hook (c-mode-common-hook . doxymacs-mode)

  ;; Doxymacs keybindings.
  :bind (:map c-mode-base-map
              ("C-c d ?" . doxymacs-lookup)
              ("C-c d r" . doxymacs-rescan-tags)
              ("C-c d RET" . doxymacs-insert-command)
              ("C-c d f" . doxymacs-insert-function-comment)
              ("C-c d i" . doxymacs-insert-file-comment)
              ("C-c d ;" . doxymacs-insert-member-comment)
              ("C-c d m" . doxymacs-insert-blank-multiline-comment)
              ("C-c d s" . doxymacs-insert-blank-singleline-comment)
              ("C-c d @" . doxymacs-insert-grouping-comments)))

;; Org mode configuration
(use-package org
  :custom
  ;; Edit settings
  (org-auto-align-tags nil)
  (org-tags-column 0)
  (org-catch-invisible-edits 'show-and-error)
  (org-special-ctrl-a/e t)
  (org-insert-heading-respect-content t)

  ;; Styling: hide markup, render entities, folded-heading ellipsis
  (org-hide-emphasis-markers t)
  (org-pretty-entities t)
  (org-agenda-tags-column 0)
  (org-ellipsis "…"))

;; Heading bullets, checkboxes, tables, etc.
(use-package org-modern
  :ensure t
  :after org
  :custom
  ;; Glyph pairs per heading level: (folded . unfolded).
  ;; Using circles for both removes the arrow look.
  (org-modern-fold-stars '(("●" . "●") ("○" . "○") ("◆" . "◆") ("◇" . "◇")))
  :hook (org-mode . org-modern-mode))

(with-eval-after-load 'org (global-org-modern-mode))

;; Add frame borders and window dividers
(modify-all-frames-parameters
 '((right-divider-width . 40)
   (internal-border-width . 40)))
(dolist (face '(window-divider
                window-divider-first-pixel
                window-divider-last-pixel))
  (face-spec-reset-face face)
  (set-face-foreground face (face-attribute 'default :background)))
(set-face-background 'fringe (face-attribute 'default :background))

(setq
 ;; Edit settings
 org-auto-align-tags nil
 org-tags-column 0
 org-fold-catch-invisible-edits 'show-and-error
 org-special-ctrl-a/e t
 org-insert-heading-respect-content t

 ;; Org styling, hide markup etc.
 org-hide-emphasis-markers t
 org-pretty-entities t
 org-agenda-tags-column 0
 org-ellipsis "…")

(global-org-modern-mode)

;;; init.el ends here
