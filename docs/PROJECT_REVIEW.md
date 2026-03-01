# Ouchi Eigo Log — プロジェクト棚卸し・レビューレポート

## 1. 現状の把握

### 1.1 ファイル構成と依存関係

```
OuchiEigoApp/
├── OuchiEigoApp.swift          # エントリ / ModelContainer 初期化
├── Models/                     # SwiftData @Model
│   ├── ChildProfile, InputLog, OutputLog, Material, Milestone
│   ├── InputCategory (enum), SchemaVersions (SchemaV1/V2, AppMigrationPlan)
├── ViewModels/                 # @Observable, 画面ごと
│   ├── HomeViewModel, ReportViewModel, LogViewModel
│   ├── TimerViewModel, MaterialViewModel, MilestoneViewModel
├── Services/                   # 共有ロジック
│   ├── InputLogService         # 集計・フィルタ・ストリーク等（Environment 注入）
│   └── MilestoneService        # バッジ付与判定
├── Views/
│   ├── ContentView             # Tab + Onboarding 分岐
│   ├── Home/                   # HomeView, ProgressGaugeView, QuickLogView, TimerView
│   ├── Log/                    # LogListView, AddLogSheet, *RowView
│   ├── Report/                 # ReportView, BalanceChartView, CalendarHeatmapView
│   ├── Settings/               # SettingsView, ChildProfileEditView, MaterialListView, MaterialEditSheet
│   ├── Onboarding/             # OnboardingView, *Page
│   └── Components/             # CategoryIcon, MilestoneToast
├── Helpers/
│   ├── Theme.swift             # AppTheme, CardStyle, InfoSectionStyle
│   ├── DateFormatters.swift    # AppDateFormatter
│   └── ModelContextExtensions.swift  # deleteAndSave
└── Resources/Assets.xcassets
```

- **依存の流れ**: App → ContentView（logService / milestoneVM 保持）→ 各 Tab（HomeView 等）は `@Environment(\.modelContext)`, `@Environment(\.inputLogService)` を利用。View は ViewModel を `@State` で持ち、ModelContext / InputLogService を VM に渡して refresh。
- **SwiftData**: SchemaV2 + AppMigrationPlan でマイグレーション対応済み。

### 1.2 アーキテクチャの一貫性

- **MVVM**: 一貫している。View は ViewModel を参照し、ビジネスロジック・永続化は VM / Service / Model 側。
- **例外・やや曖昧な箇所**:
  - **MaterialListView.swift**: `modelContext.deleteAndSave` のほか、お気に入りトグル時に `try? modelContext.save()` を View 内で実行（101行付近）。VM に移すと責務がより明確。
  - **LogListView**: 削除は `modelContext.deleteAndSave` で共通化済み。問題なし。
  - **OnboardingView**: プロフィール作成は `ChildProfile.createWithDefaults` に委譲済み。問題なし。

### 1.3 開発ルール・. cursor/rules

- **現状**: `.cursor/rules` および `AGENTS.md` 等の開発ルールファイルは**存在しない**。
- **推奨**: 下記「.cursor/rules の作成」に従い、逆算したルールを追加することを推奨。

---

## 2. コードレビュー

### 2.1 Swift / SwiftUI のベストプラクティスからの逸脱

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🟡 中 | **グローバルな UI 外観の書き換え**: `UITabBar.appearance()` を `onAppear` で設定しており、アプリ全体に影響する。テストや将来のテーマ切替で扱いづらい。 | `ContentView.swift` 67–74 行目 |
| 🟢 低 | **Form + scrollContentBackground(.hidden) + background**: 他画面と統一のため許容範囲。iPad で List が幅広になるが、現状は Portrait 前提で問題なし。 | 各 Form 利用 View |
| 🟢 低 | **ProgressGaugeView** の milestone / remainingText / gaugeProgress が View 内の private 計算プロパティのまま。テストでは別ファイルで同じロジックを複製している。ロジックを static 関数やヘルパーに切り出すとテストと View の一貫性が取りやすい。 | `ProgressGaugeView.swift` |

### 2.2 古い API・非推奨の書き方（iOS 17+）

- **onChange(of:)** は 2 引数クロージャ `{ _, newValue in }` を使用しており、**iOS 17 の書き方で問題なし**。
- **TabView** + `.tabItem` で iOS 17 対応済み。**Tab** (iOS 18) は未使用でよい。
- **@Observable** 利用で iOS 17+ として適切。
- 特段の非推奨 API は見当たらない。

### 2.3 メモリ・パフォーマンス

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🟢 低 | **TimerViewModel**: `NotificationCenter` の observer を `removeObserver` で解除しており、解放は適切。`[weak self]` 利用も問題なし。 | `TimerViewModel.swift` |
| 🟢 低 | **InputLogService**: `reload` で全件 fetch。ログが極端に増えた場合は FetchDescriptor の fetchLimit や predicate の検討余地あり。現状規模では許容。 | `InputLogService.swift` |
| 🟢 低 | **LazyVGrid / LazyHStack**: リスト系で Lazy 系を使用しており、スクロール性能は妥当。 | 各 View |

### 2.4 命名・責務の不明瞭さ

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🟢 低 | **MilestoneViewModel**: 実態は MilestoneService のラッパー＋トースト状態。名前は「表示用 VM」として許容範囲。 | `MilestoneViewModel.swift` |
| 🟢 低 | **periodCard** の「period」は今日/今週/今月の期間を指しており、問題なし。 | `HomeView.swift` |

---

## 3. 抜け漏れチェック

### 3.1 エラーハンドリング

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🔴 高 | **保存失敗がユーザーに伝わらない**: `try? context.save()` を全箇所で使用し、失敗時は無視。保存に失敗しても UI 上は成功したように見える。 | 各 ViewModel / Model / View（HomeViewModel, LogViewModel, TimerViewModel, MaterialViewModel, MilestoneService, ChildProfile, ModelContextExtensions, MaterialListView, ChildProfileEditView） |
| 🔴 高 | **ModelContainer 初期化失敗で fatalError**: 開発中は有効だが、リリースビルドではログ送信や復帰 UI を検討した方がよい。 | `OuchiEigoApp.swift` 18 行目 |
| 🟡 中 | **Fetch 失敗を空配列で握りつぶし**: `(try? context.fetch(...)) ?? []`。不具合時は空に見えて原因追いにくい。最低限ログは検討余地あり。 | `InputLogService.swift`, `MilestoneService.swift` |

### 3.2 ハードコードされた値

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🟢 低 | **デフォルト目標時間 2000**: 文言「おうち英語の目安は2000時間」と合わせて意図的。定数化するなら `AppConstants.goalHoursDefault` など一箇所にまとめると変更しやすい。 | `ChildProfile`, `InputLogService`, `OnboardingView`, `ChildProfileEditView`, `OnboardingProfilePage` |
| 🟢 低 | **ProgressGaugeView のティア [100, 500, …]**: マイルストーンと役割が似る。定数化または Milestone と揃えると保守しやすい。 | `ProgressGaugeView.swift` 36 行目 |
| 🟢 低 | **デフォルト教材名**: 「Peppa Pig」「トド英語」等。変更頻度は低いが、将来的に定数または設定に出す余地あり。 | `ChildProfile.swift` 53–57 行目 |

### 3.3 ダークモード・Dynamic Type

| 重大度 | 内容 | ファイル・該当箇所 |
|--------|------|----------------------|
| 🟡 中 | **ダークモード未対応**: `AppTheme` がライト用の色のみ（background, surface, textPrimary 等）。`Color.primary` 等のシステム色は使っておらず、ダーク時にコントラストや視認性が崩れる可能性。 | `Theme.swift` 全体 |
| 🟡 中 | **Dynamic Type 未活用**: `.font(.system(size: 15, weight: ...))` 等の固定サイズが多く、ユーザーの文字サイズ設定が効かない。重要なラベルは `.font(.body)` や `@ScaledMetric` の検討余地あり。 | 各 View |
| 🟢 低 | **ContentView の TabBar**: `UIColor(AppTheme.surface)` を直接設定。ダークモード時はシステムの TabBar 背景とずれる可能性。 | `ContentView.swift` 71 行目 |

### 3.4 iPad・横向き

- **project.yml**: iPad は `TARGETED_DEVICE_FAMILY: "1,2"` でサポート。向きは iPhone が Portrait、iPad が Portrait + Landscape。
- **レイアウト**: 固定 padding（20pt 等）や 1 カラムの VStack が中心。iPad で幅が広がった時の「余白だらけ」「リスト幅の最大化」等は未調整。**必須ではないが、余裕があれば iPad 用のレイアウト調整**（例: サイドバー、最大幅制限）があるとよい。

---

## 4. リリース前チェック

### 4.1 App Store 審査で引っかかりそうな点

| 重大度 | 内容 |
|--------|------|
| 🟢 低 | **児童向けコンテンツ**: お子様の記録アプリのため、App Store の「Kids」カテゴリや年齢レーティングの確認を推奨。現状は一般アプリとして問題なさそう。 |
| 🟢 低 | **データの永続化**: ローカルのみで、アカウント・課金・外部サーバー通信なし。審査上の特別な申告は通常不要。 |
| 🟢 低 | **クラッシュ**: `fatalError` は ModelContainer の初期化失敗時のみ。実機でストレージ破損等が起きない限り発生しにくいが、リリース前に「初回起動」「データなし状態」の動作確認を推奨。 |

### 4.2 Info.plist・パーミッション

- **GENERATE_INFOPLIST_FILE: YES** により、project.yml の `INFOPLIST_KEY_*` が反映される。
- **現状の記述**: 起動画面、向き、Display Name、Scene Manifest 等。**カメラ・マイク・フォトライブラリ・追跡**の使用はなし。**追加のパーミッション記述は不要**。
- 将来、音声録音や写真添付を入れる場合は、その時点で `NSMicrophoneUsageDescription` 等を追加する必要あり。

### 4.3 テスト

- **現状**: **OuchiEigoAppTests** にユニットテストが多数あり（InputLogService, ViewModels, Model のロジック、MilestoneService, Schema 等）。**UI テストは未実装。**
- **リリース前の最低限の提案**:
  1. **保存失敗時の挙動**: `context.save()` が throw した場合をモックで再現し、VM がエラーを保持して View が表示するかどうかのテスト（実装後に追加）。
  2. **スキーマ・マイグレーション**: 既存の SchemaVersionsTests に加え、V1 で作成したデータを V2 で読み出せることをインメモリで確認するテストがあると安心。
  3. **UI テスト**: オンボーディング完了 → ホーム表示まで 1 本あると、リグレッション防止に有効。accessibilityIdentifier を主要ボタンに付与すると実装しやすい。

---

## 5. 今すぐやるべき TOP3

1. **🔴 保存失敗のユーザー通知**  
   `try? context.save()` をやめ、`do { try context.save() } catch { ... }` でエラーを扱い、ViewModel や View で「保存できませんでした」等のメッセージを表示する。まずは **HomeViewModel.addQuickLog**, **LogViewModel.saveInputLog/saveOutputLog**, **ChildProfileEditView.save**, **TimerViewModel.saveLog** から対応すると影響が大きい。

2. **🟡 エラーハンドリングの共通化**  
   ModelContext の `save()` 失敗を一箇所で扱うヘルパー（例: `context.saveOrReturnError() -> Error?`）を用意し、各所でその結果に応じてトーストやアラートを出すようにすると、今後の追加画面でも一貫した挙動にできる。

3. **🟡 .cursor/rules の作成**  
   プロジェクトの前提（Swift 6, iOS 17, MVVM, SwiftData, 日本語 UI）と、命名・責務・エラー処理の基本方針を `.cursor/rules` にまとめる。未作成のため、上記レビューと既存コードから逆算したルールを別ファイルで作成することを推奨。

---

## 6. 重大度凡例

- **🔴 高**: 品質・信頼性に直結。リリース前に直したい。
- **🟡 中**: 保守性・アクセシビリティ・今後の拡張に影響。計画的に対応したい。
- **🟢 低**: 改善するとよいが、必須ではない。
