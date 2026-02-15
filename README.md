# 朝日記 (Morning Diary) - iOS Voice Diary App

朝起きてすぐに音声で日記を記録し、Google Docsに保存するiOSアプリです。

## 機能

### 1. アラーム連携
- アプリ内アラーム設定（曜日繰り返し対応）
- 通知タップで朝日記フローを自動起動
- iOSショートカットAppとの連動ガイド付き

### 2. 気分チェック
- アラーム起動時に最初に気分を5段階で選択
- 最高 / 良い / 普通 / 悪い / 最悪

### 3. ニュースピックアップ
- 最新ニュースを重要度・話題性の高い順に5つ表示
- News API連携（日本のトップヘッドライン）
- カテゴリ・ソース・公開時刻を表示

### 4. 音声日記
- Apple Speech Frameworkによる日本語音声認識
- リアルタイム文字起こし表示
- 録音・停止の直感的なUI

### 5. Google Docs連携
- OAuth 2.0によるGoogleアカウント認証
- 日記を自動でGoogle Docsに保存
- 同じ日の日記は同一ドキュメントに追記

### 6. 日記履歴
- ローカルでの日記保存
- 月別グループ表示
- 日記詳細画面（気分・テキスト・ニュース）

## 画面フロー

```
アラーム通知 → 気分チェック → ニュース表示 → 音声日記録音 → 保存完了
```

## プロジェクト構成

```
MorningDiary/
├── MorningDiary/
│   ├── App/
│   │   ├── MorningDiaryApp.swift     # アプリエントリーポイント
│   │   ├── AppDelegate.swift          # 通知ハンドリング
│   │   └── AppState.swift             # アプリ状態管理
│   ├── Models/
│   │   ├── DiaryEntry.swift           # 日記エントリーモデル
│   │   ├── Mood.swift                 # 気分モデル
│   │   ├── NewsArticle.swift          # ニュース記事モデル
│   │   └── AlarmSchedule.swift        # アラームスケジュールモデル
│   ├── Views/
│   │   ├── ContentView.swift          # メインタブビュー
│   │   ├── HomeView.swift             # ホーム画面
│   │   ├── MorningFlowView.swift      # 朝日記フロー親画面
│   │   ├── MoodCheckView.swift        # 気分チェック画面
│   │   ├── NewsDisplayView.swift      # ニュース表示画面
│   │   ├── VoiceDiaryView.swift       # 音声日記画面
│   │   ├── SavingView.swift           # 保存中画面
│   │   ├── CompletionView.swift       # 完了画面
│   │   ├── DiaryHistoryView.swift     # 日記一覧・詳細画面
│   │   ├── AlarmSettingsView.swift    # アラーム設定画面
│   │   └── SettingsView.swift         # 設定画面
│   ├── ViewModels/
│   │   └── MorningFlowViewModel.swift # 朝日記フローViewModel
│   ├── Services/
│   │   ├── SpeechRecognitionService.swift  # 音声認識サービス
│   │   ├── GoogleAuthService.swift         # Google認証サービス
│   │   ├── GoogleDocsService.swift         # Google Docs APIサービス
│   │   ├── NewsService.swift               # ニュースAPIサービス
│   │   ├── AlarmService.swift              # アラーム管理サービス
│   │   └── DiaryStorageService.swift       # ローカル保存サービス
│   ├── Extensions/
│   │   └── NotificationName+Extensions.swift
│   └── Resources/
│       └── Info.plist
└── Package.swift
```

## セットアップ

### 必要な環境
- Xcode 15+
- iOS 17.0+
- Swift 5.9+

### APIキーの設定

1. **Google Cloud Console**でプロジェクトを作成し、Google Docs APIとGoogle Drive APIを有効化
   - OAuth 2.0 クライアントIDを作成
   - `GoogleAuthService.swift`の`clientId`を更新

2. **News API** (https://newsapi.org/) でAPIキーを取得
   - `NewsService.swift`の`apiKey`を更新

### ビルド手順

1. Xcodeでプロジェクトを開く
2. Signing & Capabilitiesで開発チームを設定
3. 実機またはシミュレータでビルド・実行

## iOSアラームとの連携方法

iOSの標準アラームアプリとは直接連携できないため、以下の方法で連動させます：

1. **ショートカットApp**を開く
2. **オートメーション** → **新規オートメーション作成**
3. **アラーム** → **停止された時** を選択
4. **アプリを開く** → **朝日記**を選択
5. 保存

これにより、iOSの標準アラームを止めた際に自動的に朝日記アプリが起動します。
