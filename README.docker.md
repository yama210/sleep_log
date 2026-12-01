# DockerでRails + MySQLを開発する

Ruby 3.4.13 / Rails 8.1.4.1 / MySQL 8.4系を使います。
PC側のRuby・Railsは使いません。Docker DesktopをLinuxコンテナモードで起動してください。
VS CodeやCodexは、このフォルダをPC側で開いて使えます。

## 初回：Railsアプリを生成する

自動でビルド・アプリ生成・Gemのインストール・DB準備・起動確認まで進める場合は、このフォルダで次を実行します。

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

途中で失敗した場合はその時点で停止します。以下は同じ作業を手動で行う手順です。

このフォルダでPowerShellから実行します。アプリの生成は最初の1回だけです。
現在あるDocker設定やa.mdは残ります。Railsアプリはまだ生成していません。

```powershell
docker compose build rails
docker compose run --rm --no-deps rails rails new . --name=sleep_log --database=mysql --skip-bundle --skip-git --skip-docker --skip-kamal --template=/app/docker/rails-template.rb
```

`--skip-docker` は本番用Dockerfileの生成を省く指定です。Docker内での実行には影響しません。
`--skip-kamal` はデプロイ設定の生成を省きます。
テンプレートでconfig/database.ymlをDockerのMySQL接続設定に置き換えます。

続いてGemのインストールとDB準備を行います。

```powershell
docker compose run --rm rails bundle install
docker compose run --rm rails bin/rails db:prepare
docker compose up -d
```

http://localhost:3000 を開きます。

## 日常の操作

```powershell
# 起動
docker compose up -d

# Railsのログ（Ctrl+Cでログ表示を終了）
docker compose logs -f rails

# マイグレーション
docker compose exec rails bin/rails db:migrate

# テスト
docker compose exec rails bin/rails test

# Railsコンソール
docker compose exec rails bin/rails console

# Gemfileを変更したとき
docker compose exec rails bundle install
docker compose restart rails

# MySQLのコンソール（パスワードはlocal_password）
docker compose exec db mysql -u sleep_log -p sleep_log_development

# 停止・コンテナ削除（DBとGemのボリュームは残る）
docker compose down
```

PC側で保存したコードは/appへのマウントを通じてRailsに反映されます。
Gemはbundleボリューム、DBはmysql_dataボリュームに保存されます。
DBポートはPC側に公開していません。Railsの公開先は127.0.0.1:3000です。

## 補足

- パスワードはローカル開発専用です。本番環境では使わないでください。
- MySQLの初期化SQLとMYSQL_*の初期化設定は、新しいDBボリュームの初回起動時に実行されます。
- `docker compose down -v` はDBを含むボリュームを削除するため、通常の停止には使いません。
- MySQL 8.4系の修正リリースを取得するには `docker compose pull db` の後に `docker compose up -d db` を実行します。
- Dockerfile.devを変更したときは `docker compose up -d --build` で再ビルドします。
- この構成にはブラウザを含めていません。Railsのシステムテストを実行する段階でブラウザ環境を追加します。
- 本番用Dockerfile・デプロイ構成は、デプロイ先が決まってから別途用意します。
