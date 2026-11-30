# CloudSecure WP Security 管理画面アクセス制限 拡張パッチ

**日本語** | [English](README.en.md)

WordPress プラグイン [CloudSecure WP Security](https://wordpress.org/plugins/cloudsecure-wp-security/) の「管理画面アクセス制限」機能を拡張する**非公式パッチ**です。

> [!IMPORTANT]
> これは開発元（CloudSecure / エックスサーバー株式会社）とは無関係の非公式パッチです。
> 開発元へのお問い合わせはしないでください。利用は自己責任でお願いします。

## はじめに

公式版の「管理画面アクセス制限」は、ログイン後に管理画面へアクセスしても 404 エラーになってしまうことがある仕様になっています。

この機能は、ログインに成功した接続元IPアドレスに 24 時間だけ `/wp-admin/` へのアクセスを許可する仕組みです。誰かがログインするたびに許可リスト（.htaccess）が作り直され、その時点で 24 時間以内にログインしていないIPアドレスは外されます。単独のユーザー・単一の環境での利用を想定した作りで、複数のユーザーや複数の環境（制作会社とクライアント、自宅と事務所など）から管理する使い方は想定されていません。

そのため、次のようなことが起こります。

- 制作者が 24 時間以上ログインしていない間にクライアントがログインすると、制作者のIPアドレスが許可リストから外れ、ログイン中でも管理画面が突然 404 になる
- 会員制サイトでは、会員（購読者）がログインしただけでもそのIPアドレスが許可され、許可リストも作り直される
- 常に許可したいIPアドレスを登録する手段がない

このパッチは、これらを解消するために、**WordPress の権限（ロール）に基づくログイン許可の記録**と、**許可する複数のIPアドレスの登録**を可能にするものです。

## 追加される設定

![パッチ適用後の「管理画面アクセス制限」設定画面](docs/images/settings-ja.png)

| 設定 | 内容 |
|---|---|
| 自動許可する権限グループ | ログイン時にIPを自動で許可するロールを選べます。WordPress標準のロールに加え、プラグインなどで追加したロールも選べます。選んでいないロールのログインでは .htaccess を書き換えません。新規の初期値は「管理者」のみ。 |
| 許可IPアドレス | ログイン履歴に関係なく、常に許可するIPアドレスを複数登録できます（IPv4 / IPv6、1行1件）。`203.0.113.10 # 自社` のように `#` の後ろにメモを書けます。 |
| 最終ログイン一覧 | 登録IPごとに最終ログイン日時とユーザー名を表示します。登録（またはログイン）から90日以上ログインのないIPは「削除候補」と表示します。 |

WP-CLI でも設定できます。

```bash
wp cldsec-wp-security enable restrict-admin-page --ips="203.0.113.10,198.51.100.20" --roles="administrator,editor"
```

### 注意

- 範囲指定（`192.168.0.0/24` など）には対応していません。単一のIPアドレスのみです。
- パッチ適用前の設定のままだと、従来どおり全ロールが対象です。設定画面で一度保存すると、選んだロールのみが対象になります。
- 保存した時点で許可リストが作り直されます。他の管理者は一度ログインし直す必要がある場合があります。
- 「最終ログイン」はパッチ適用後のログインから記録されます。

## 使い方

### ターミナルを使わない方法

パッチを当てた zip を [Releases](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases/latest) に置いています。ダウンロードして WordPress にアップロードするだけで使えます。

1. [最新の Release](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases/latest) を開きます。
2. タイトルに書かれた対応バージョンを確認します。お使いのサイトの CloudSecure WP Security より古いバージョン用の場合は、インストールしないでください（プラグインが古いバージョンに戻ってしまいます）。
3. 「Assets」の中の `cloudsecure-wp-security-<バージョン>-multi-ip.zip` をクリックしてダウンロードします。「Source code」はプラグインではないので使いません。
4. WordPress の管理画面で「プラグイン > 新規プラグインを追加」を開き、上部の「プラグインのアップロード」をクリックします。
5. ダウンロードした zip を選んで「今すぐインストール」をクリックします。
6. 「このプラグインはすでにインストールされています」と表示されたら、「現在のものをアップロードしたもので置き換える」をクリックします。
7. 「CloudSecure WP Security > 管理画面アクセス制限」を開いて、権限グループと許可IPアドレスを設定し、保存します。

> [!TIP]
> Mac の Safari では、ダウンロードした zip が自動で展開されてフォルダになることがあります。その場合は Safari の「設定 > 一般」で「ダウンロード後、"安全な"ファイルを開く」のチェックを外してからダウンロードし直すか、Chrome などほかのブラウザを使ってください。

> [!WARNING]
> 念のため、作業前に FTP やサーバーのファイルマネージャーでサイトのファイルを操作できることを確認しておいてください。万一管理画面に入れなくなった場合は、`wp-content/plugins/cloudsecure-wp-security` フォルダの名前を変えるとプラグインが止まり、管理画面に入れるようになります（その後 .htaccess に残った `# BEGIN restrict_admin_page` 〜 `# END restrict_admin_page` の部分も削除してください）。

### ターミナルで作る方法

macOS / Linux で `curl` `unzip` `zip` `patch` が使える環境が必要です。

```bash
git clone https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch.git
cd cloudsecure-wp-security-restrict-admin-patch
./build.sh
```

`dist/cloudsecure-wp-security-<バージョン>-multi-ip.zip` ができます。上の手順 4〜7 と同じようにアップロードしてください。

スクリプトは wordpress.org から公式版をダウンロードし、`patches/` のパッチを当てて zip を作ります。

## 公式版が更新されたら

公式版を更新すると、このパッチの変更は上書きされて消えます。

**ターミナルを使わない場合**：WordPress で公式版に更新したあと、[Releases](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases) にそのバージョン用の zip が出ていれば、上の手順でアップロードし直してください。まだ出ていない場合は、追加の設定（権限グループ・許可IPアドレス）が効かず、公式版と同じ動作になります。

**ターミナルを使う場合**：新しいバージョンにパッチが当たるか試してください。

```bash
./build.sh 1.4.20
```

- 成功した場合：できた zip で更新してください。
- 「パッチが当たりません」と出た場合：公式側で該当ファイルが変更されています。パッチの更新が必要です。

動作を確認したバージョンは [TESTED_VERSION](TESTED_VERSION) に書いてあります。

## ライセンス

CloudSecure WP Security と同じく GPL v2 以降です。[LICENSE.txt](LICENSE.txt) を参照してください。
