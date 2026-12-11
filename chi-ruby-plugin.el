;;; chi-ruby-plugin.el --- Tiny yet powerful ruby macro plugin for Org-mode -*- lexical-binding: t; -*-

;; Copyright (C) 2026 chikuwatengu

;; Author: chikuwatengu
;; Version: 0.1.0-alpha
;; Package-Requires: ((emacs "28.1") (org "9.5"))
;; Keywords: outlines, wp, org, ruby, japanese
;; URL: https://github.com/chikuwatengu/chi-ruby-plugin.el

;;; Commentary:
;; ちいさくてかわいい、でも本格派の Org-mode 共通ルビプラグインです。
;; `my-ebook.el' と `masaistudio-site-generator.el' の双方（および単体の Org エクスポート）
;; に挿して使うことで、#+SETUPFILE: を書き忘れたファイルでも {{{r(...)}}} マクロが
;; 未定義エラーにならずに安全に動作するよう保証します。
;;
;; （今後のアップデートで、ルビ辞書検索エンジン本体および実験的ルビ記法パーサーも
;;   本プラグインへ集約統合していく予定です。）

;;; Code:

(require 'ox)

(defgroup chi-ruby-plugin nil
  "Org-mode 共通ルビプラグインの設定。"
  :group 'org-export
  :prefix "chi-ruby-plugin/")

(defcustom chi-ruby-plugin/default-dict-suffix "ルビ辞書.org"
  "ルビ辞書ファイルを自動探索する際のデフォルトのファイル名末尾。"
  :type 'string
  :group 'chi-ruby-plugin)

(defun chi-ruby-plugin--dispatch (key backend)
  "KEY に対応するルビ文字列を BACKEND（latex / html / text）向けに解決する。"
  (if (fboundp 'my-ebook--lookup-ruby)
      (my-ebook--lookup-ruby key chi-ruby-plugin/default-dict-suffix backend)
    ;; 単体動作時・未ロード時の安全なフォールバック（親文字_よみ -> 親文字(よみ)）
    (if (string-match "^\\([^_]+\\)_\\(.+\\)$" key)
        (format "%s(%s)" (match-string 1 key) (match-string 2 key))
      key)))

;; あらゆる Org エクスポートで {{{r(...)}}} が未定義エラーにならないようグローバル登録
(add-to-list 'org-export-global-macros
             '("r" . "(eval (chi-ruby-plugin--dispatch $1 org-export-current-backend))"))

(provide 'chi-ruby-plugin)
;;; chi-ruby-plugin.el ends here
