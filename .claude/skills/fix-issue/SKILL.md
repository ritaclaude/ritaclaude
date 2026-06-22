---
name: fix-issue
description: GitHub Issue を調査・修正・PR 作成する標準ワークフロー。Issue 番号を引数に指定して呼び出す（例: /fix-issue 42）
disable-model-invocation: true
---

GitHub Issue を修正する: $ARGUMENTS

## ワークフロー

1. **Issue の確認**
   ```bash
   gh issue view $ARGUMENTS
   ```
   Issue の詳細、ラベル、コメントを読み込む。

2. **根本原因の特定**
   - 問題の再現手順を確認する
   - 関連するコードを調査する（サブエージェントを使って大規模調査を隔離する）

3. **実装**
   - 最小限の変更で修正する
   - 既存のパターン・規約に従う
   - 要求範囲外の変更を加えない

4. **検証**
   - 修正を検証するテストを記述・実行する
   - リンターを通す
   - 型チェックを実行する（TypeScript/Go 等の場合）

5. **コミット・PR**
   ```bash
   git add -p  # 変更を確認しながらステージング
   git commit -m "fix: <Issue の内容を簡潔に>"
   git push -u origin HEAD
   gh pr create --draft --title "fix: <タイトル>" --body "Closes #$ARGUMENTS"
   ```

## 完了条件
- テストがパスする
- リンターエラーがない
- PR がドラフトで作成されている
- Issue 番号が PR 本文に `Closes #<番号>` 形式で含まれている
