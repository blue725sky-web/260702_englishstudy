# AB-410 試験対策ノート（日本語）

Microsoft 認定試験 **AB-410: Building Intelligent Applications** の学習用ノートです。
Microsoft Learn の公式スタディガイドの出題範囲をもとに、内容を日本語で解説し直しています（逐語訳ではありません）。

- 出典：[Study guide for Exam AB-410](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ab-410)
- 対応する資格：Microsoft Certified: Intelligent Applications Builder Associate
- 出題範囲の基準日：**2026年12月18日版**（ページの最終更新 2026-11-19 時点で確認）
- 作成日：2026-12-16

> 試験は英語版が先に更新され、日本語などのローカライズ版は約8週間遅れて更新されます。
> 受験前に必ず公式スタディガイドの「Skills measured as of …」の日付と Change log を確認してください。

---

## 1. 試験の概要

| 項目 | 内容 |
|---|---|
| 試験名 | AB-410: Building Intelligent Applications |
| 合格ライン | 700点以上（1000点満点） |
| 主な対象 | Power Platform 上で、Copilot・エージェント・自然言語プロンプト・ローコードツールを使って AI を組み込んだアプリを作る人 |
| 出題の傾向 | 一般提供（GA）の機能が中心。ただしよく使われるプレビュー機能も出る可能性あり |
| 模擬試験 | AI Skills Navigator の Practice Assessment（[aka.ms/AB410-PA](http://aka.ms/AB410-PA)） |
| 試験環境の体験 | [Exam sandbox](https://aka.ms/examdemo) |

### 想定される受験者像
- Dataverse のデータモデル、モデル駆動型アプリ、キャンバスアプリを作れる
- キャンバスアプリ・モデル駆動型アプリ・Power Pages サイトにエージェントや Copilot 機能を組み込める
- クラウドフローとビジネスロジックを作れる
- 環境・セキュリティ管理者、ガバナンスチーム（責任ある AI、ALM）、ソリューションアーキテクト、業務部門と協力して開発を進める

### 前提として求められる知識
- Power Apps / Power Automate / Power Pages / Dataverse の **Copilot** を使った経験
- **Copilot Studio** でエージェントを作る方法の理解
- **AI Hub** の AI モデルとプロンプトの基礎知識
- 業務プロセスを「フロー」「エージェント」「アプリ」のどれで実現するか判断する力
- **Power Fx** を使ったローコード開発
- 環境のガバナンス、ロール、ポリシー、ソリューションのライフサイクル

---

## 2. 出題範囲と配点

| # | スキル領域 | 配点 | ノート |
|---|---|---|---|
| 1 | インテリジェントアプリの基盤を作る（Create a foundation for intelligent applications） | 25–30% | [01-foundation.md](./01-foundation.md) |
| 2 | インテリジェントアプリを作る（Create intelligent applications） | 25–30% | [02-apps.md](./02-apps.md) |
| 3 | ビジネスロジックと自動化を構築する（Build business application logic and automation） | **40–45%** | [03-logic-automation.md](./03-logic-automation.md) |
| – | 直前チェックリスト | – | [04-checklist.md](./04-checklist.md) |

**最も配点が大きいのは領域3（クラウドフロー、AI Hub のプロンプト、ビジネスロジック）です。** 学習時間もここに一番多く割り当てましょう。

---

## 3. 学習計画（8週間モデル）

1日1時間・週5日を想定しています。試験日に合わせて週数を伸び縮みさせてください。

| 週 | 内容 | ゴール |
|---|---|---|
| 1 | 全体像の把握、開発者環境（Developer 環境）の作成、Power Platform の Copilot を触る | 環境の種類と ALM の基本を説明できる |
| 2 | Dataverse：テーブル、列、リレーションシップ、ビュー、フォーム | テーブルを一から作成し、関連付けできる |
| 3 | Dataverse セキュリティ、プロンプト列・行の要約、ソリューションとパイプライン | セキュリティロールのアクセスレベルを説明できる |
| 4 | モデル駆動型アプリ：アプリデザイナー、フォーム／ビュー、グラフとダッシュボード、生成ページ | 1つのモデル駆動型アプリを公開できる |
| 5 | キャンバスアプリ：変数・コレクション、名前付き数式、UDF、コンポーネント、エラー処理、Monitor | キャンバスアプリからフローを呼び出せる |
| 6 | クラウドフロー：トリガー、コネクタ、承認、条件とループ、エラー処理 | try-catch 構成のフローを作れる |
| 7 | AI Hub のプロンプトと AI モデル、ビジネスルール、業務プロセスフロー、計算列／ロールアップ列／数式列 | プロンプトをアプリとフローの両方から呼び出せる |
| 8 | 模擬試験 → 弱点の復習 → [直前チェックリスト](./04-checklist.md) | 模擬試験で安定して80%以上 |

> **ハンズオンが最重要です。** 無料の Power Apps Developer Plan で個人用の開発者環境を作り、各ノートの「やってみよう」を実際に操作してください。

---

## 4. 公式リソース

- [Microsoft Power Platform のドキュメント](https://learn.microsoft.com/ja-jp/power-platform/)
- [Microsoft Copilot Studio のドキュメント](https://learn.microsoft.com/ja-jp/microsoft-copilot-studio/)
- [Power Apps のドキュメント](https://learn.microsoft.com/ja-jp/power-apps/)
- [Power Automate のドキュメント](https://learn.microsoft.com/ja-jp/power-automate/)
- [AI Builder のドキュメント](https://learn.microsoft.com/ja-jp/ai-builder/)
- [資格ページ：Intelligent Applications Builder Associate](https://learn.microsoft.com/en-us/credentials/certifications/intelligent-applications-builder-associate/)

> URL の `en-us` を `ja-jp` に変えると、公式の日本語版（一部は機械翻訳）を読めます。用語は英語版の画面表記で問われるため、**英語の機能名もセットで覚える**のがおすすめです。

## 注意
- このノートは学習補助用です。実際の試験問題を再現したものではありません。確認問題はすべてオリジナルです。
- 「要確認」と書いた箇所は、プレビュー機能や名称が変わりやすい機能です。公式ドキュメントで最新情報を確認してください。
