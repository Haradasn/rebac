## OpenFGA ReBAC Sample

このフォルダには OpenFGA を使ってリレーショナル・ベースアクセス制御 (ReBAC) を実装する最小構成のサンプルをまとめています。  
ドキュメント共有ドメインを例に、組織→グループ→ドキュメントという階層を通じて閲覧権限が伝搬するモデルを定義し、ツプルデータを投入し、チェック API を呼ぶまでを `Makefile` と `curl` だけで再現できるようにしています。

### 構成ファイル

| ファイル | 役割 |
|---------|------|
| `model.fga` | OpenFGA DSL で書かれた Authorization Model。ユーザー、グループ、ドキュメント等のリレーションを定義。 |
| `model.json` | API に送信する JSON 形式のモデル（`model.fga` と内容は同等）。 |
| `data/tuples.json` | サンプルのツプルデータ。組織メンバー・グループメンバー・ドキュメント共有関係を格納。 |
| `scripts/*.sh` | ストア作成・モデル適用・ツプル投入・Check/ListObjects API 呼び出しを行う。 |
| `Makefile` | `make create-store / apply-model / seed / check / list-docs` を提供。 |
| `.env.example` | OpenFGA エンドポイントやトークンを定義する雛形。 |
| `package.json`, `tsconfig.json`, `src/index.ts` | TypeScript で OpenFGA SDK を呼び出す最小アプリ。 |

### 使い方

1. OpenFGA サーバーを起動  
   ```bash
   docker run --rm -p 8080:8080 openfga/openfga run
   ```
2. `.env` にエンドポイント情報を記述（例: `OPENFGA_API_URL=http://localhost:8080`）。  
3. ストア作成 → モデル適用 → ツプル投入 → 動作確認:
   ```bash
   make create-store                        # store_id を `store.id` に保存
   make apply-model                         # model_id を `.openfga-model` に保存
   make seed                                # tuples.json をまとめて投入
   SUBJECT=user:alice DOCUMENT=document:roadmap make check
   SUBJECT=user:alice make list-docs
   ```

スクリプトは Bearer Token が不要なローカル環境を想定しています。認証が必要な場合は `.env` に `OPENFGA_API_TOKEN` を設定するか、`scripts/util.sh` 内の `auth_header` 関数を適宜拡張してください。

### TypeScript クライアント

CLI スクリプトではなく SDK を使いたい場合は、同梱の TypeScript サンプルを利用できます。

```bash
npm install
# SUBJECT / DOCUMENT / RELATION は必要に応じて上書き可能
SUBJECT=user:alice DOCUMENT=document:roadmap npm run dev

# 本番想定のビルド → 実行
npm run build
node dist/index.js
```

`src/index.ts` は `.env` から `OPENFGA_API_URL` および `OPENFGA_API_TOKEN` をロードし、`store.id` と `.openfga-model`（または `OPENFGA_STORE_ID` / `OPENFGA_MODEL_ID`）を使って `check` と `listObjects` API を順番に呼び出します。OpenFGA トークンが必要な場合は `.env` に `OPENFGA_API_TOKEN=<token>` を記入してください。

### ドメインと権限モデル

- 組織 (`organization`) は複数のグループ (`group`) を持ち、グループは複数のユーザーを含む。  
- ドキュメント (`document`) はオーナーまたはグループに共有でき、グループに共有するとメンバー全員が `viewer` として伝搬。  
- 監査などのために、組織管理者 (`organization#admin`) にはドキュメントの `viewer` 権限が委譲される。

詳細は `model.fga` を参照してください。
