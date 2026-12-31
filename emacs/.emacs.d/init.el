;;; package -- Summary ;; -*- lexical-binding: t; -*-
;; Suppress only missing lexical-binding cookie warnings.
(add-to-list 'warning-suppress-types
             '(files missing-lexbind-cookie))
;;; Commentary:
;;
;;; Author: Sameer Ghanekar
;;

;; Identify the current Emacs instance type.
;; Use this variable for Daemon-specific configuration.
(defvar my/emacs-daemon-p (daemonp)
  "Non-nil when Emacs is running as a daemon.")

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Load it if it exists (don’t error if missing)
(when (file-exists-p custom-file)
  (load custom-file))

;; Treat files under these paths as trusted so Flymake/eglot backends
;; are allowed to run. Directory entries must end with a slash;
;; they match every file beneath them.
(setq trusted-content '("~/Projects/"))

;; A directory containing a file named .project is treated as a project root
(setq project-vc-extra-root-markers '(".project"))

;;; Code:
;;===== 1. PACKAGE BOOTSTRAP  (built-in package.el + use-package) =====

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

;;======================= 2. STARTUP PERFORMANCE ======================

;; Raise GC threshold while loading, restore to sane value after
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold  16000000
                  gc-cons-percentage 0.1)))

;; Bigger subprocess reads — clangd sends large JSON payloads
(setq read-process-output-max (* 4 1024 1024))

;;========================== 3. CORE SETTINGS =========================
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

;;============================ Theme Starts ===========================
(use-package batppuccin)
(load-theme 'batppuccin-mocha)

(defvar my/theme-current 'dark
  "Current theme variant.")
;; (load-theme 'doom-gruvbox-light t)
;; (defvar my/theme-current 'light
;;   "Current doom-one theme variant.")

(defun my/apply-comment-color ()
  (set-face-attribute 'font-lock-comment-face nil
                      :foreground "#F38BA8")
  (set-face-attribute 'font-lock-comment-delimiter-face
		      nil :foreground "#F38BA8")
  (set-face-attribute 'font-lock-doc-face nil
		      :foreground "#F38BA8")
)
(add-hook 'after-load-theme-hook #'my/apply-comment-color)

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
(my/apply-comment-color)

;; Theme Ends ==

;;========================= Font Configuration ========================
(add-to-list 'default-frame-alist
             '(font . "JetBrainsMono Nerd Font-14"))
(set-face-attribute 'default nil
                    :font "JetBrainsMono Nerd Font-14"
                    :weight 'normal)
(set-fontset-font t 'symbol "JetBrainsMono Nerd Font" nil 'append)

(use-package nerd-icons
  :ensure t)
(use-package nerd-icons-dired
  :hook
  (dired-mode . nerd-icons-dired-mode))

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

;; ----- Appearance -----
;; Make vertical window separators look nicer in terminal Emacs
(set-display-table-slot standard-display-table 'vertical-border (make-glyph-code ?│))

;;============================= Dashboard =============================
;; use-package with package.el:
(use-package dashboard
  :ensure t
  :config
  (dashboard-setup-startup-hook))

(setq dashboard-display-icons-p t)     ; display icons on both GUI and terminal
(setq dashboard-icon-type 'nerd-icons) ; use `nerd-icons' package
(setq dashboard-set-heading-icons t)
(setq dashboard-set-file-icons t)
;; Set the title
(setq dashboard-banner-logo-title "I am the OS now !!!")
;; Set the banner
(setq dashboard-startup-banner 'logo)
;; Emacs Daemon configuration
(when my/emacs-daemon-p
  (setq initial-buffer-choice 'dashboard-open))
;;---

(add-to-list 'auto-mode-alist '("\\.service\\'" . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.socket\\'"  . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.timer\\'"   . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.mount\\'"   . systemd-mode))
(add-to-list 'auto-mode-alist '("\\.target\\'"  . systemd-mode))

;;Custom moved to custom.el

;;===================== 1. File Type Associations =====================
(add-to-list 'auto-mode-alist '("\\.h\\'"   . c++-mode))
(add-to-list 'auto-mode-alist '("\\.hpp\\'" . c++-mode))
(add-to-list 'auto-mode-alist '("\\.cgi\\'" . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pm\\'"  . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pl\\'"  . cperl-mode))
(add-to-list 'auto-mode-alist '("\\.pl\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.cgi\\'" . web-mode))
(add-to-list 'auto-mode-alist '("/Makefile[^/]*\\'" . makefile-mode))

;; Emacs uses Tree-sitter for syntax parsing and syntax highlighting
;; in supported programming languages.  treesit-font-lock-level
;; determines how much syntactic information Tree-sitter uses for
;; fontification.
(defvar treesit-font-lock-level)
(setq treesit-font-lock-level 4)

(defun insert-current-date ()
  "Insert current date in ISO format."
  (interactive)
  (insert (upcase(format-time-string "%d%b%Y"))))


;;========================== Basic UI cleanup =========================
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
(with-eval-after-load 'hideshow
  (define-key hs-minor-mode-map
    (kbd "C-c -")
    #'hs-toggle-hiding))
(setq hs-isearch-open t)        ;; Searching opens folded blocks
(setq hs-hide-comments-when-hiding-all nil)
;;Every file reopens at the last cursor position.
(save-place-mode 1)

;;=========================== Eglot + clangd ==========================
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

(setq eglot-inlay-hints-mode nil)
(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (eglot-inlay-hints-mode -1)))

(setq eglot-stay-out-of '(imenu))

;; Bash LSP
(add-to-list 'eglot-server-programs
             '((sh-mode bash-ts-mode) . ("bash-language-server" "start")))
;; Automatically start Eglot
(add-hook 'sh-mode-hook 'eglot-ensure)
(add-hook 'bash-ts-mode-hook 'eglot-ensure)

;; Always visit files by their real (symlink-resolved) path so clangd's
;; paths match the entries in compile_commands.json.
(setq find-file-visit-truename t)

;;============================ Company mode ===========================
(use-package company)
(add-hook 'after-init-hook 'global-company-mode)


;;====================== Navigation (definition) ======================
(global-set-key (kbd "M-.") #'xref-find-definitions)
(global-set-key (kbd "M-,") #'xref-go-back)
;; ---------- xref ----------
(setq xref-search-program 'ripgrep)

;;======== 11. FLYMAKE  (built-in; eglot feeds it diagnostics) ========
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


;;================ Clean Eldoc (no minibuffer resizing) ===============
(setq eldoc-echo-area-use-multiline-p nil)
(setq eldoc-idle-delay 1)
(setq max-mini-window-height 10)
(global-eldoc-mode 1)

;; (use-package eldoc-box
;;   :hook (eglot-managed-mode . eldoc-box-hover-mode))

;;; End of minimal config

;;======================== 15. QUALITY OF LIFE ========================

;; (use-package rainbow-delimiters
;;   :hook (prog-mode . rainbow-delimiters-mode))

(use-package hl-todo
  :hook (prog-mode . hl-todo-mode)
  :custom
  (hl-todo-keyword-faces
   '(
     ("TODO"		.	"#ff9900")
     ("WARNING"		.	"#ff9900")
     ("WARN\\|warn"	.	"#ff9900")
     ("FIXME\\|fixme"	.	"#ff4444")
     ("CASE"		.	"#ff4444")
     ("FAIL"		.	"#ff4444")
     ("ERROR\\|error"	.	"#ff4444")
     ("HACK\\|hack"	.	"#cc44ff")
     ("NOTE\\|note"	.	"#44aaff")
     ("IMP"	        .	"#44aaff")
     ("PERF"		.	"#00cc88")
     ("FIX\\|FIXED"	.	"#00cc88")
     ("PASS"	        .	"#00cc88")
     )))

(use-package avy
  :bind
  (("C-j"   . avy-goto-char-timer)
   ("M-g l" . avy-goto-line)))

(use-package expand-region
  :bind ("C-=" . er/expand-region))

;;========================== Markdown support =========================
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

;;======================== Color code highlight =======================
(use-package rainbow-mode
  :ensure t
  :hook ((css-mode html-mode web-mode prog-mode conf-mode)  . rainbow-mode))

;;================================ Git ================================
(use-package git)
(use-package git-gutter)

;;======= Use different modes in html files like js, css or perl ======
(use-package polymode)

;;=========== Copy to system clipboard with emacs shortcuts ===========
(declare-function xclip-mode "xclip")
(use-package xclip
  :ensure t
  :config
  (xclip-mode 1)) ; Forces terminal Emacs to pipe M-w directly to your OS clipboard

;;================= Create single line comment banner =================
(use-package banner-comment
  :commands (banner-comment)
  :bind ("C-c h" . banner-comment))


;;=================== Doxymacs - Doxygen integration ==================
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

;;======================= Org mode configuration ======================
;; Core Org-mode (built-in)
(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         ("C-c l" . org-store-link))
  :custom
  ;; Directory & Agenda
  (org-directory "~/org")
  (org-agenda-files '("~/org/inbox.org"
		      "~/org/tasks.org"
		      "~/org/projects.org"))
  (org-agenda-window-setup 'current-window)

  ;; Clean Editing & Display
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-ellipsis " ▾")
  (org-return-follows-link t)
  (org-src-fontify-natively t)
  (org-log-done 'time) ; Record CLOSED timestamp on completion

  ;; Professional Workflow States
  (org-todo-keywords
   '((sequence "TODO(t)" "NEXT(n)" "WAITING(w@/!)" "|" "DONE(d)" "CANCELED(c@)")))

  ;; Fast Capture Templates
  (org-capture-templates
   '(("t" "Task" entry (file "~/org/inbox.org")
      "* TODO %?\n  %i\n  %a")
     ("n" "Note" entry (file "~/org/notes.org")
      "* %? :note:\n  %U\n  %i")))

  ;; Refiling (Move items from inbox.org -> tasks.org up to 2 levels deep)
  (org-refile-targets '(("~/org/tasks.org" :maxlevel . 2)))
  (org-outline-path-complete-in-steps nil)
  (org-refile-use-outline-path 'file))

(setq org-log-into-drawer t)
(setq org-log-done 'time)
(setq org-log-reschedule 'time)
(setq org-log-redeadline 'time)

;; Modern Circle Glyphs, Checkboxes, Tags, Tables & Agenda Styling
(use-package org-modern
  :ensure t
  :custom
  (org-modern-star 'replace)
;; Optional: override the default "◉○◈◇✳" if you want strictly circles
  (org-modern-replace-stars "◉○●◈◇✳◦") ; Level 1-4: filled/empty circles
  (org-modern-hide-stars 'leading)
  (org-modern-todo t)
  (org-modern-checkbox '((?X . "󰄲") (?- . "󰡖") (?\s . "󰄱"))) ; Delete this line if not using a Nerd Font
  :config
  (global-org-modern-mode 1))

;;; init.el ends here
