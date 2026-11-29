# Lazarus標準フォームの編集

`FBConsole.lpi` をLazarusで開き、プロジェクトインスペクタから対象ユニットを開いてF12を押します。
実際に使うフォームの `.pas` と同名の `.lfm` が、プロジェクト直下にあります。

| 画面 | フォームユニット |
| --- | --- |
| メインウィンドウ・ツリー | `ConsoleHostForm.pas` / `.lfm` |
| DBごとのコンソール・メニュー | `MainForm.pas` / `.lfm` |
| 対話型SQL | `SQLWindow.pas` / `.lfm` |
| テーブル | `TableWindow.pas` / `.lfm` |
| サーバー登録・ログイン | `ServerRegisterDialog.pas`、`LoginDialog.pas` |
| DB登録・新規作成 | `ConnectionDialog.pas`、`DatabaseCreateDialog.pas` |
| サーバー・DBプロパティ | `ServerPropertiesDialog.pas`、`DatabasePropertiesDialog.pas` |
| バックアップ・リストア | `BackupDialog.pas`、`RestoreDialog.pas` |
| オプション・ハイライト | `ConsoleOptionsForm.pas`、`HighlightOptionsForm.pas` |
| ユーザー情報 | `UserInfoDialog.pas` |
| メタデータ・情報一覧 | `MetadataWindow.pas`、`InspectorWindow.pas` |
| レコード・BLOB | `RecordWindow.pas`、`BlobViewer.pas` |
| 処理経過・About | `ServiceWindow.pas`、`AboutDialog.pas` |

すべてのフォームユニットに同名のLFMがあり、`{$R *.lfm}` で組み込みます。
`inherited Create(AOwner)` による通常のLCLリソース読み込みで部品を生成します。
コンポーネントは実フォームクラスの `published` フィールド、イベントはLFMの
`OnClick = Accept` などと対応するメソッドに接続されています。

## 編集手順

1. 対象フォームをF12で表示します。
2. 部品の移動・サイズ変更・Captionなどをオブジェクトインスペクタで編集します。
3. 新しい部品はコンポーネントパレットから追加します。
4. イベントタブでOnClickなどをダブルクリックし、作成されたメソッドへ処理を書きます。
5. 保存してビルド・実行します。配置反映用スクリプトや独自ローダーは不要です。

既存部品の削除・名前変更は、通常のLazarusプロジェクトと同じく、それを参照するコードも確認します。
DB接続、SQL結果、テーブル列、権限表、レコードのフィールドなど、データに依存する部分は
実行時に設定・生成します。テーマとフォントのユーザー設定も実行時に適用します。

旧方式の `forms/*Layout.pas` / `.lfm`、`FormLayouts.pas`、移行用スクリプトは削除済みです。
編集するのは上表のプロジェクト直下のファイルです。
旧ファイルは `output/legacy-form-tools-backup.zip` にバックアップしています。

## 確認

`python tools/check_form_resources.py` で21組のリソースと宣言を検査できます。
`tests/DesignerLayoutsTest.lpi` は、実クラスを通常のLCL読み込みで生成し、
publishedフィールドと生成済み部品が一致することを確認します。
