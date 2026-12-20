# open-latest codex ver.

Windows で Codex の最終回答を Markdown に自動保存し、秀丸エディタで前後の回答を読み返すためのツールです。全プロジェクトの回答をユーザー共通のフォルダにまとめます。

## セットアップ

Codex CLI の `Stop` フックと PowerShell 7 を使います。保存スクリプトは `ConvertFrom-Json -DateKind` に対応したバージョンが必要です。動作確認には PowerShell 7.6.11 を使用しました。自動保存だけなら秀丸エディタは不要です。

1. この README があるフォルダでターミナルを開き、次のコマンドを実行します。

   ```powershell
   pwsh -NoProfile -File .\install.ps1
   ```

2. Codex CLI を再起動し、`/hooks` を開きます。
3. `Stop` に登録されたコマンドが自分の `.codex\save-answer.ps1` を実行することを確認し、信頼します。
4. Codex に短い質問をして、回答が完了したらエクスプローラーのアドレスバーに `%USERPROFILE%\.codex\answers` を入力します。日時付きファイルと `latest.md` に同じ回答が入っていれば設定完了です。

## 保存されるファイル

```text
%USERPROFILE%\.codex\
├── hooks.json              フックの登録設定
├── save-answer.ps1         回答を保存するスクリプト
└── answers\                最初の保存時に作成
    ├── 261220-142149.md    2026年12月20日 14時21分49秒の回答
    ├── 261220-142149-01.md 同じ秒に保存した次の回答
    └── latest.md           最後に保存した回答
```

ファイル名には PC のローカル時刻を `yyMMdd-HHmmss` 形式で使います。保存のたびに履歴を追加し、`latest.md` を更新します。複数のセッションを使っている場合も、最新の回答は全セッションで共通です。

保存対象は有効化後に `Stop` フックが受け取る最終回答の本文です。質問、途中経過、空の回答は保存しません。過去の会話の取り込みや履歴の自動削除は行いません。回答に機密情報が含まれる場合は、保存先の共有や同期にご注意ください。

## 秀丸エディタで履歴を読む

秀丸エディタの「マクロ登録」で次の 2 ファイルを登録します。よく使う場合は「キー割り当て」でそれぞれにショートカットを設定すると便利です。

| マクロ | 動作 |
| --- | --- |
| [codex_prev.mac](codex_prev.mac) | ファイル名順でひとつ前の Markdown を開く |
| [codex_next.mac](codex_next.mac) | ファイル名順でひとつ後の Markdown を開く |

どちらも同じタブでファイルを開き直します。履歴フォルダの外から実行すると、ファイル名順の末尾にあるファイル（通常は `latest.md`）を開きます。

フォルダ内のすべての `.md` が移動対象です。`latest.md` からひとつ前に戻ると、同じ回答の日時付きファイルが表示されることがあります。また、同じ秒の連番付きファイルは、ファイル名順と保存順が異なることがあります。

## 困ったとき

- **起動時に `install.ps1` が見つからない**場合は、次のように実際の配置先を絶対パスで指定します。

  ```powershell
  pwsh -NoProfile -File "C:\work\codex-answer-explorer\install.ps1"
  ```

- **`Already exists` が出る**場合は、既存の `hooks.json` または `save-answer.ps1` の内容が異なります。インストーラーは既存設定を上書きせず停止します。既存のフックを残す場合は、設定をバックアップし、[install.ps1](install.ps1) の `$body` を `save-answer.ps1` として保存して、`$config` の `Stop` 項目を既存設定に手動で追加してください。
- **回答が保存されない**場合は、`/hooks` でフックが有効かつ信頼済みか確認します。ターミナルで `pwsh -NoProfile -Command "Get-Command ConvertFrom-Json -Syntax"` を実行し、`-DateKind` が表示されることも確認してください。
- **保存を停止する**には、Codex CLI の `/hooks` で該当の `Stop` フックを無効にします。保存済みの回答は残ります。

## Codex の設定先を変更している場合

[install.ps1](install.ps1) は既定で `$HOME\.codex` を使います。別の場所を使っている場合は、インストール時に `-CodexHome "D:\CodexHome"` のように指定し、両方のマクロの先頭にある `$dir` もその配下の `answers` に合わせてください。

参考資料は [Codex 公式のフックガイド](https://developers.openai.com/codex/hooks/) です。
