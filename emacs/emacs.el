;; -*- lexical-binding: nil; -*-
;;; emacs.el --- Configuration for my emacs

;;; Commentary:
;;; This package provides my customized Emacs configuration.
;;; It is meant to be a lighter Emacs configuration as I enjoy most of the
;;; defaults.
;;; Personal Documentation:
;;; Figured I would start this personal documentation section to
;;; ensure that I have one offline spot to view my reminders on some
;;; key emacs commands that I constantly forget due to inconsistent
;;; use.
;;; Lookup docs for var: C-h v <var>
;;; Find keybinding: C-h w <command>
;;; View all keybindings: C-h b
;;; Page through commands: C-x [pause for a sec] C-h n
;;; Then C-h n to keep paging
;;; Read emacs source code:
;;; M-x find-library <guess at source file name>
;;; C-x + is balance windows.
;;; So pressing C-x 3 twice followed by that will setup my windows how I want.
;;; Don't need projectile cause C-x p f is built in project-find-file.
;;; And find in project in C-x p g <search regex>.

;;; Code:

;; melpa
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("melpa-stable" . "https://stable.melpa.org/packages/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Backup dir dumping to ~/.emacs.d/backups instead of in same dir.
;; The veracrypt line is to prevent my encrypted journal from getting
;; dumped to unencrypted space in a backup.
(setq backup-directory-alist
      `(("/media/veracrypt1/" . nil)
	("." . ,(concat user-emacs-directory
                        "backups"))))
(setq auto-save-default nil)

(add-to-list 'default-frame-alist '(width . 85))

;; stops emacs from forcing me to type "yes" instead of hitting "y"
(setq use-short-answers t)

;; shift and arrow keys to navigate windows
(windmove-default-keybindings)

;; line numbers
(add-hook 'prog-mode-hook 'display-line-numbers-mode)

;; 80 column marker line
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

;; cursor line highlight
(global-hl-line-mode)

;; enable column numbers
(use-package simple
  :ensure nil
  :config (column-number-mode +1))

;; delete intermediate buffers when navigating dired
(use-package dired
  :ensure nil
  :config
  (setq delete-by-moving-to-trash t)
  (eval-after-load "dired"
    #'(lambda ()
        (put 'dired-find-alternate-file 'disabled nil)
        (define-key dired-mode-map (kbd "RET") #'dired-find-alternate-file))))

(fido-vertical-mode)

(use-package completion-preview
  :ensure nil
  :demand t
  :bind
  ( :map completion-preview-active-mode-map
    ("M-i" . completion-preview-insert-word)
    ("M-n" . completion-preview-next-candidate)
    ("M-p" . completion-preview-prev-candidate)
    ("M-<return>" . completion-preview-insert)
    ;; With TAB we effectively defer to the *Completions* buffer to
    ;; show more copmletion candidates at once.
    ("<tab>" . completion-preview-complete))
  :config
  (setq completion-preview-minimum-symbol-length 2)
  (global-completion-preview-mode 1))

;; scheme
(use-package geiser
  :ensure t)
(use-package geiser-mit
  :ensure t)
(use-package macrostep
  :ensure t)

(use-package macrostep-geiser
  :ensure t
  :after geiser-mode
  :config (add-hook 'geiser-mode-hook #'macrostep-geiser-setup))

(use-package macrostep-geiser
  :ensure t
  :after geiser-repl
  :config (add-hook 'geiser-repl-mode-hook #'macrostep-geiser-setup))

;; common lisp
(use-package slime
  :ensure t
  :after (slime-setup '(slime-fancy slime-quicklisp slime-asdf)))

;; Some other themes I liked: bubbleberry-theme forest-blue-theme
;; autumn-light-theme afternoon-theme soft-morning-theme acme-theme

(use-package rainbow-delimiters
  :ensure t
  :config
  (add-hook 'prog-mode-hook 'rainbow-delimiters-mode))

;; clojure
(use-package clojure-mode
  :ensure t)

(use-package cider
  :ensure t)

(use-package paredit
  :ensure t
  :after (clojure-mode)
  :config
  (autoload 'enable-paredit-mode "paredit"
    "Turn on pseudo-structural editing of Lisp code."
    t)
  (add-hook 'emacs-lisp-mode-hook       'enable-paredit-mode)
  (add-hook 'lisp-mode-hook             'enable-paredit-mode)
  (add-hook 'lisp-interaction-mode-hook 'enable-paredit-mode)
  (add-hook 'scheme-mode-hook           'enable-paredit-mode)
  (add-hook 'clojure-mode-hook               'enable-paredit-mode))

;; org mode stuff
(use-package htmlize
  :ensure t)

;; markdown stuff
(use-package markdown-mode
  :ensure t
  :custom (markdown-command "pandoc -f gfm -t html5 --standalone"))

;; just make treesitter do what is obviously correct
(use-package treesit
  :ensure nil
  :custom
  (treesit-enabled-modes '(typescript-ts-mode
			   tsx-ts-mode js-ts-mode
			   json-ts-mode css-ts-mode
			   mhtml-ts-mode
			   yaml-ts-mode
			   dockerfile-ts-mode
			   python-ts-mode
			   c-ts-mode c++-ts-mode))
  (treesit-auto-install-grammar 'always)
  (treesit-font-lock-level 4)
  :config
  ;; hook up js treesitter to the specialized javascript files
  (add-to-list 'auto-mode-alist '("\\.[cm]js\\'" . js-ts-mode)))

(use-package eglot
  :ensure nil
  :custom (eglot-autoshutdown t)
  :hook ((typescript-ts-mode tsx-ts-mode js-ts-mode
	  json-ts-mode css-ts-mode mhtml-ts-mode
	  yaml-ts-mode dockerfile-ts-mode
	  python-ts-mode
	  terraform-mode
	  c-ts-mode c++-ts-mode)
	 . eglot-ensure)
  :config
  ;; TS7 fixes but maybe I should just downgrade to TS6...
  (add-to-list 'eglot-server-programs
	       '((typescript-ts-mode tsx-ts-mode js-ts-mode)
		 . ("tsc" "--lsp" "--stdio")))
  (cl-defmethod eglot-register-capability
    (_server (_method (eql workspace/didChangeConfiguration)) _id &rest _)
    "TypeScript 7 registers this dynamically; eglot already sends it on connect."
    nil))

(use-package envrc
  :ensure t
  :config (envrc-global-mode +1))

(use-package feature-mode
  :ensure t)

(use-package flymake-kondor
  :ensure t
  :hook ((clojure-mode . flymake-kondor-setup)
         (clojure-mode . flymake-mode)))

(use-package apheleia
  :ensure t
  :custom
  (apheleia-formatters-respect-indent-level nil))

(use-package restclient
  :ensure t
  :mode ("\\.http\\'" . restclient-mode))

(use-package bruno
  :vc (:url "https://git.sr.ht/~nathanb/bruno-mode" :branch "main"))

;; godot
(use-package gdscript-mode
  :ensure t)

  ;; Always follow symlinks.
  ;; It's not dangerous to follow version controlled
  ;; symlinks by default now since git doesn't rely
  ;; on lockfiles like ancient VC systems did.
  (setq vc-follow-symlinks t)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(byte-compile-warnings '(not obsolete))
 '(display-fill-column-indicator-column 80)
 '(native-comp-async-report-warnings-errors 'silent)
 '(package-selected-packages '(cider clojure-mode))
 '(package-vc-selected-packages
   '((bruno :url "https://git.sr.ht/~nathanb/bruno-mode" :branch "main")))
 '(warning-supress-log-types '((comp) (bytecomp))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;;; emacs.el ends here
