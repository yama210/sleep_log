# sleep_log

睡眠を記録し、AIによる分析と提案を受けるためのアプリです。現在は開発環境の構築まで完了しています。

開発環境は Ruby 3.4.13、Rails 8.1.4.1、MySQL 8.4系です。RubyとRailsはコンテナ内で動きます。

## 初回セットアップ

Docker DesktopをLinuxコンテナモードで起動し、リポジトリのルートでPowerShellから実行します。

```powershell
docker compose up -d --build
```

イメージをビルドし、RailsとMySQLを起動します。Railsは起動時に必要なGemをインストールし、DBを準備します。`docker compose logs -f rails` で起動を確認してから [http://localhost:3000](http://localhost:3000) を開きます。

## 日常の開発

| 操作 | コマンド |
| --- | --- |
| 起動 | `docker compose up -d` |
| 停止 | `docker compose down` |
| Railsのログ | `docker compose logs -f rails` |
| マイグレーション | `docker compose exec rails bin/rails db:migrate` |
| テスト | `docker compose exec -e RAILS_ENV=test rails bundle exec rspec` |
| Railsコンソール | `docker compose exec rails bin/rails console` |
| 開発イメージの再ビルド | `docker compose up -d --build` |

VS CodeやCodexではPC側のフォルダを開きます。保存したコードはコンテナに反映されます。

`docker compose down` の後も、MySQLのデータとインストール済みのGemはDockerボリュームに残ります。`docker compose down -v` を実行すると両方が削除されます。ComposeのDB認証情報はローカル開発専用です。
