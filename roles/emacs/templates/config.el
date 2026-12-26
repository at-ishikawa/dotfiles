;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; auto-dark loads the theme and follows OS light/dark changes over D-Bus.
(setq doom-theme nil)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Fish isn't POSIX; Emacs subprocesses need a POSIX shell, terminals can keep fish.
(setq shell-file-name (executable-find "bash"))
(setq-default explicit-shell-file-name (executable-find "fish"))
(setq eat-shell (executable-find "fish"))

;; Markdown preview (SPC m p toggles grip-mode). Pin go-grip: it renders
;; locally, while the `grip' fallback uploads the file to the GitHub API.
;; Leave `grip-real-time-refresh' off; it writes FILE.md.temp.md beside the
;; file, which then shows up in git status.
(after! grip-mode
  (setq grip-command 'go-grip))

;; The packages below come from https://github.com/at-ishikawa/emacs-packages
;; (see packages.el). Doom's `use-package!' doesn't defer by default, so
;; `:demand t' only makes the startup loading explicit.

;; Doom workspaces in the tab bar, and restore the last session once at startup.
(use-package! workspace-tabs
  :demand t
  :config
  (workspace-tabs-mode +1)
  (workspace-tabs-enable-session-restore))

;; Claude sessions and plain shells are both eat buffers; group them separately
;; in a per-window tab-line, C-x <left>/<right> cycling, and C-x B narrowing.
(use-package! eat-tab-groups
  :demand t
  :config
  (setq eat-tab-groups-buffer-list-function #'workspace-tabs-buffer-list)
  (eat-tab-groups-mode +1)
  ;; Doom hides non-file buffers from SPC , and keeps them out of workspaces.
  (add-hook 'eat-mode-hook #'workspace-tabs-adopt-buffer))

(setq tab-line-switch-cycling t)
(after! eat
  (define-key eat-mode-map (kbd "C-x <right>") #'tab-line-switch-to-next-tab)
  (define-key eat-mode-map (kbd "C-x <left>")  #'tab-line-switch-to-prev-tab)

  ;; Claude Code hides the terminal cursor; show Emacs's cursor in eat-emacs-mode
  ;; so point is visible, and give control back to the program in input modes.
  (defun my/eat-show-cursor-a (&rest _)
    (let ((hidden (eq eat--cursor-blink-type eat-invisible-cursor-type)))
      (setq-local eat-invisible-cursor-type '(box nil nil))
      (when hidden (eat--set-cursor nil :invisible))))
  (defun my/eat-restore-cursor-a (&rest _)
    (let ((hidden (eq eat--cursor-blink-type eat-invisible-cursor-type)))
      (kill-local-variable 'eat-invisible-cursor-type)
      (when hidden (eat--set-cursor nil :invisible))))
  (advice-add 'eat-emacs-mode :after #'my/eat-show-cursor-a)
  (advice-add 'eat-semi-char-mode :after #'my/eat-restore-cursor-a)
  (advice-add 'eat-char-mode :after #'my/eat-restore-cursor-a))

;; C-M-c replaces the default `exit-recursive-edit' binding; use C-] (abort-recursive-edit) instead.
(use-package! claude-code
  :bind-keymap ("C-M-c" . claude-code-command-map)
  :init
  ;; On by default, it hides height-only resizes from Claude, so Claude keeps
  ;; drawing for the old height and the screen garbles.
  (setq! claude-code-optimize-window-resize nil)
  :config
  (claude-code-mode)
  (require 'claude-code-extras)
  (add-hook 'claude-code-start-hook #'workspace-tabs-adopt-buffer)
  (add-hook 'claude-code-start-hook #'eat-tab-groups-mark-claude-session)
  (add-hook 'claude-code-process-environment-functions
            #'claude-code-extras-keep-transcripts-env))

;; VS Code-style multiple-cursors keys (Doom binds none outside evil).
;; Needs the `multiple-cursors' module in init.el.
(use-package! mc-vscode
  :demand t
  :config
  (mc-vscode-mode +1))

;; recentf.el has no autoload for it, and Doom loads recentf lazily.
(autoload 'recentf-open-files "recentf" nil t)
(map! "C-c C-r" #'recentf-open-files)

;; After C-x o, keep pressing o (O goes back); same for other repeatable keys.
;; `other-frame-repeat' does the same for C-x 5 o.
(repeat-mode +1)
(use-package! other-frame-repeat :demand t)

;; Switch theme live when the OS light/dark setting changes (DARK) (LIGHT).
(use-package! auto-dark
  :defer t
  :init
  (setq! auto-dark-themes '((doom-one) (leuven)))
  ;; auto-dark asks before loading a theme not yet marked safe; Doom only loads
  ;; themes from its own config, so trust them all.
  (setq! custom-safe-themes t)
  (defun my/auto-dark-init-h ()
    (auto-dark-mode +1)
    (remove-hook 'server-after-make-frame-hook #'my/auto-dark-init-h)
    (remove-hook 'after-init-hook #'my/auto-dark-init-h))
  ;; A daemon has no D-Bus session until its first frame.
  (add-hook (if (daemonp) 'server-after-make-frame-hook 'after-init-hook)
            #'my/auto-dark-init-h -95))
