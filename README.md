# FBConsole

Firebird 2.1 / 2.5 / 3 / 4 / 5のWindows / Linux向けデータベース管理ツールです。Lazarus / Free Pascalで開発しています。

**0.3.80（開発版）** — 作成 164SYSTEMS / 開発支援 OpenAI Codex

## 0.3.80の変更

- 接続先の世代とシステム表・列を検出し、Firebird 2.1～5に対応。
- 旧版のUDF、シーケンス、監視情報、ユーザー管理、サービス処理を分岐。
- Firebird 4のBLOBメタデータ取得時のFPC 3.2.2バッファ問題に互換接続クラスで対応。
- 21種類の実フォームをLazarus標準のPascalユニット＋LFMへ移行。部品とイベントを実クラスに持ち、通常のLCL読み込みで生成します。
- 日本語ガイドを59ページへ更新。各種ダイアログの実画面とツールバーのアイコン説明を掲載。
- Linux Qt6 / Lazarus 4.4のSQLツールバーを水平表示に調整。
- 自動コミットでSQLが途中失敗した場合は、未確定の先行更新をロールバック。ロールバック失敗時は後続SQLを停止します。

[LFMの編集方法](forms/README.md)、[日本語ユーザーズガイド](docs/FBConsole_UsersGuide_ja_0.3.80.pdf)、[検証記録](docs/compatibility-0.3.80.md)を参照してください。
WindowsではFirebird 2.1.7、2.5.9、3.0.14、4.0.7、5.0.4でSQL・テーブル編集とサービス操作を確認。
LinuxではUbuntu 26.04 / Qt6でビルド・起動とFirebird 5.0.4のSQL・テーブル回帰を確認しています。
## Ubuntu 26.04 LTS（amd64）用パッケージ

[FBConsole 0.3.80-1 をダウンロード（.deb）](https://github.com/trip350z/FBConsole/raw/main/packages/ubuntu/fbconsole_0.3.80-1_amd64.deb) ・ [SHA-256](packages/ubuntu/SHA256SUMS.txt)

ダウンロード先で次のコマンドを実行し、アプリ一覧から FBConsole を起動します。

```bash
sudo apt install ./fbconsole_0.3.80-1_amd64.deb
```

DB接続にはFirebirdクライアントが必要です。未導入の場合は `sudo apt install libfbclient2` で導入できます。
パッケージの削除には `sudo apt remove fbconsole` を使います。

このソースからビルドしたLinux版の設定先は `~/.config/fbconsole/`（XDG_CONFIG_HOME指定時はその配下のfbconsole）です。
旧版から移行する場合はアプリを終了し、既存の設定をバックアップしてから旧config内のconnections.iniとoptions.iniをコピーしてください。
日本語ガイドは `/usr/share/doc/fbconsole/` にあります。
再ビルドにはLazarus、FPC、Qt6 LCL、libqt6pas6、Python 3とPillow、binutils、dpkgが必要です。
`./build-deb.sh` を実行するとプロジェクトの親ディレクトリに.debが生成されます。

## 0.3.80のダウンロード

[開発版リリース](https://github.com/trip350z/FBConsole/releases/tag/v0.3.80)から取得できます。

| ファイル | 内容 |
| --- | --- |
| [Windowsセットアップ](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/FBConsole-0.3.80-win64-SetupBuilder.exe) | SetupBuilder製の日本語ウィザード。本体・日本語ガイド・検証記録・ライセンスを同梱 |
| [Windows ZIP](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/FBConsole-0.3.80-win64.zip) | インストール不要のWindows 64ビット版 |
| [Linux Qt6版](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/FBConsole-0.3.80-linux-x86_64-qt6.tar.gz) | Linux x86_64 / Qt6版。ガイド等を同梱 |
| [ソースプロジェクト](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/FBConsole-0.3.80-source.zip) | 標準Lazarusプロジェクトと21フォーム、回帰テスト |
| [日本語ガイド](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/FBConsole_UsersGuide_ja_0.3.80.pdf) | 実画面を含む59ページ |
| [SHA256SUMS.txt](https://github.com/trip350z/FBConsole/releases/download/v0.3.80/SHA256SUMS.txt) | 各配布ファイルのSHA-256 |

Firebirdクライアントは別途必要です。Windowsは64ビット版fbclient.dllを指定します。
LinuxはQt6、libQt6Pas.so.6、Firebirdクライアント等が必要です。
上記のWindows版とLinux tar.gz版の設定は実行フォルダーのconfigに保存するため、書き込み可能な場所へ配置してください。

Windowsセットアップはインストール先とショートカットを選べます。
任意の日本語フォルダーへのインストール、再インストール時の設定保持、アンインストールを確認済みです（ウィザードの画面操作は未確認）。
自動コミット修正はFirebird 5.0.4 / Linuxで6ケースを実行し、Windowsでは本体とテストのコンパイルを確認しました。

ローカル配布物は `output/FBConsole-native-forms-*`、セットアップは `output/installer/FBConsole-0.3.80-win64-SetupBuilder.exe` です。
`./build-installer.ps1` で隣接するSetupBuilderを使って生成します。同じ出力EXE・payloadがある場合は先に別名へ移してから実行します。

## 旧版

[0.3.79 UI更新1](https://github.com/trip350z/FBConsole/releases/tag/v0.3.79-ui1)と
[0.3.79](https://github.com/trip350z/FBConsole/releases/tag/v0.3.79)は過去のリリースです。
自動コミットの途中失敗に関する今回の修正は含まれません。

## UI更新1の変更

- 淡い配色と、上部ツールバー・WORKペインの角丸枠。
- 47種類のシンプルなモノクロ操作アイコン。接続状態の印は緑（接続）／赤（未接続）。
- コンソールメニューにオプションとハイライト設定を追加。コミット方法、画面／SQLフォント、要素別の色・文字スタイルを保存できます。
- カラム・索引・各種制約・トリガーのタブ、列幅、行間、日本語の見出しを調整。
- パーミッションを対象ごとの権限表に変更。GRANT/ADMIN OPTIONとカラム単位の範囲を区別します。
- メタデータ抽出時の存在しないシステム列参照を修正。

Windowsでビルド、設定の保存・復元、Firebird 5のテスト用DBで権限表・SQL・テーブルCRUDの回帰テストを確認しています。

![カラムのプロパティ](docs/screenshots/property-columns.png)

![パーミッション](docs/screenshots/table-permissions.png)

## 主な機能

- ローカル・リモートのサーバー登録と接続
- 複数DBへの同時接続と、ツリーによる操作対象の切り替え
- テーブル、ビュー、ルーチン、シーケンス、トリガー、権限などの参照
- 対話型SQL、履歴、クエリビルダー、実行計画、CSV出力
- 複数文SQLとSET TERMの実行
- 主キーを持つ通常テーブルの編集とBLOB内容の参照
- DB作成・削除、バックアップ・リストア、スイープ、検証
- ユーザー管理、サーバーログ、各種プロパティ表示

## Windowsで使う

0.3.80のZIP版は書き込み可能なフォルダーへ展開して **FBConsole.exe** を実行します。接続設定でFirebirdの64ビット版 **fbclient.dll** を指定してください。Firebirdクライアントは別途用意します。

セットアップは、ワークスペースのSetupBuilder（Inno Setupを利用）で作成しています。

## Linuxで使う

公開バイナリはUbuntu 26.04 / x86_64 / Qt6でビルドしています。Qt6、LazarusのQt6バインディング **libQt6Pas.so.6** とFirebird 5クライアントが必要です。

```sh
tar -xzf FBConsole-0.3.79-linux-x86_64-qt6.tar.gz
cd FBConsole-0.3.79-linux-x86_64-qt6
./FBConsole-0.3.79
```

接続設定で **libfbclient.so** のパスを指定してください。WSL 2ではWSLgなどのGUI環境が必要です。WSLg上では、明示指定がない場合にX11バックエンドを使用します。

依存関係は `ldd ./FBConsole-0.3.79` で確認できます。別のディストリビューションや古い環境で起動できない場合は、その環境でソースからビルドしてください。

## 接続設定と操作ガイド

初回起動時の接続先は空です。設定はLinuxのdeb版では上記のユーザー設定先、それ以外の配布版では実行ファイルの隣の **config/connections.ini** に保存します。パスワードは保存しません。リモートDBのパスはサーバー上のパスを指定します。

[日本語ユーザーズガイド](docs/FBConsole_UsersGuide_ja_0.3.80.pdf)に、画面と操作手順を掲載しています。

## コンソールのオプション

「コンソール → オプション」で対話型SQLの自動／手動コミット、引用符外の識別子の大文字化、画面フォントを設定できます。コミットの初期値は手動で、未確定SQLがある間はコミット方法の変更を止めます。自動コミットでは、SQLまたはスクリプトが正常終了した時点で確定します。エラー時は手動でコミット／ロールバックしてください。言語は現在Japaneseのみです。

「コンソール → ハイライト・オプション」でSQLの要素別の前景・背景色、太字・斜体・下線、SQLフォントをプレビュー付きで変更できます。設定は対話型SQLとテーブルのSQL文表示へ反映します。引用符内の文字列・識別子とコメントは大文字化しません。

設定はLinuxのdeb版では上記のユーザー設定先、それ以外の配布版では実行ファイルの隣の **config/options.ini** に保存します。「適用」は保存して開いたまま、「OK」は保存して閉じます。「キャンセル」は最後に適用してからの変更を破棄します。テーブル画面の編集トランザクションは独立しています。

## テーブルのプロパティとパーミッション

プロパティ内のカラム・インデックス・各種制約・トリガーは、余白と行間を広げ、内容に合わせた列幅と日本語の見出しで表示します。列幅は手動でも調整できます。長いカラム定義やSQLはセル／行のヒントでも確認できます。

パーミッションは対象ごとに **Object / Select / Delete / Insert / Update / Reference / Execute / Member Of** を横並びで表示します。明示的に付与された権限を `Y`、GRANT OPTION付きの付与を鍵印で示します。権限または再付与の範囲にカラム指定がある場合は `Y*` とし、対象カラムと付与者をヒントで確認できます。Member Ofには、その対象が直接所属するロールを表示し、ADMIN OPTIONがあれば鍵印を付けます。同名のユーザーとロールは別の対象として扱います。ロールから継承する実効権限の展開は行いません。

[Firebird 5の権限メタデータ](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref-appx04-userprivs.html)に沿って表示しています。

## ソースからビルド

Lazarus / Free Pascal、LCL、SynEdit、Printer4Lazarusを使用します。

WindowsではLazarusで **FBConsole.lpi** を開いてビルドします。**build-windows.ps1** のツールパスを環境に合わせて実行する方法もあります。

LinuxではLCLのQt6ユニットとバインディングを用意して、次を実行します。

```sh
sh build-linux.sh qt6
```

生成先は **bin/** です。GTK2向けは `sh build-linux.sh gtk2` でビルドできます（0.3.80のGUI検証はQt6）。
フォームはプロジェクト直下の同名 `.pas` / `.lfm` をF12で切り替えて編集します。部品の追加とイベント編集も通常のLazarusと同じです。独自の配置反映処理や生成スクリプトは使用しません。[編集手順](forms/README.md)を参照してください。

## 現在の制限

- SQL実行中のキャンセルとバックグラウンド実行は未対応です。
- SQL結果の初期取得は最大1,000行です。全件取得にはデータ量に応じた時間とメモリを使います。
- 配列型の専用表示・編集とLimboトランザクション回復は未対応です。
- 一部のFirebird 5型は文字列で取得し、編集や型としての集計に制限があります。
- メタデータ抽出は全属性と依存順を再現する復元用DDLではありません。
- テーブル画面の編集トランザクションは対話型SQLと独立しています。
- Windowsセットアップを最後まで操作する確認と、各Linuxディストリビューションでの動作確認は未実施です。

## 参考資料

画面と操作の参考にIBConsole / IBOConsoleを使用しています。[参照元と機能対応](IBCONSOLE-REFERENCE.md)も参照してください。
