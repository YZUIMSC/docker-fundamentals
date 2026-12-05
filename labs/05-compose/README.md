# Lab 05｜閱讀 Compose、部署及更新服務（25 分鐘）

此範例包含兩個真正互相依賴的服務：Nginx Reverse Proxy (`web`) 與 Python HTTP 計數器 (`app`)。計數器以 SQLite 儲存在 Named Volume；不需外部資料庫或套件。網路與資料掛載使用前面所學概念。

```mermaid
flowchart LR
    C[Client:8080] --> W[web:80 Nginx]
    W --> A[app:8000 Python]
    A --> V[(counter-data)]
```

## 先閱讀再部署

開啟 [compose.yaml](compose.yaml)，找出 `services`、`image` / `build`、`ports`、`volumes`、`environment`、`restart`、`logging`。檢查 [nginx.conf](nginx.conf) 如何使用 `app:8000`。另外認識其他專案可能出現的 `command`、`entrypoint`、`env_file`、`networks`、`network_mode`、`extra_hosts`、`user`、`privileged`、`cap_add`。

問題：哪個服務對 Host 發布 Port？資料放在哪？設定檔是否唯讀？兩個服務如何通訊？為何 app 不必發布 Port？`depends_on` 只保證啟動順序，不保證應用已就緒。

從 Repo 根目錄進入 `labs/05-compose`：

```bash
cp .env.example .env
docker compose config -q
docker compose config --services
docker compose config --images
docker compose config
docker compose up -d --build
docker compose ps
curl -fsS http://127.0.0.1:8080/health
curl -fsS http://127.0.0.1:8080/
curl -fsS http://127.0.0.1:8080/
```

首次啟動若遇到 502，等待數秒並重試。預期計數器遞增。不要在正式環境直接公開 `docker compose config` 輸出，可能含已展開的機密設定。`.env` 提供 Compose 插值，只有明確傳入 `environment` 或 `env_file` 等設定的變數才會進入 Container。

## 更新 Image 並保留資料

在實務上先檢查 Release Notes、資料相容性及備份，然後針對已發布的 Image 執行 `docker compose pull web`，再 `docker compose up -d`。`pull` 不會自動替換既有 Container；`restart` 也不會套用新 Image 或新的 Compose 設定。

本 Lab 以可控制的本機 build 示範 v1 → v2（版本差異僅為顯示字串）：

```bash
docker compose ps -q app
# 觀察更新前的 count
curl -fsS http://127.0.0.1:8080/
sed -i 's/^APP_VERSION=v1$/APP_VERSION=v2/' .env
docker compose up -d --build
docker compose ps -q app
# 若剛好發生 DNS 快取或啟動暫態，等待約 5 秒再試
curl -fsS http://127.0.0.1:8080/
```

預期：app Container ID 改變、顯示 v2，count 繼續遞增。`docker compose down` 後再次 `up -d` 也應保留資料（同一專案名稱及相同 Volume 設定）。`down -v` 則會移除本專案所管理的 Named Volume，請勿在更新時使用。

課堂驗收：能修改 `.env` 中的 Port，執行 `docker compose up -d` 並用新 Port 存取；能解釋何者需重建、何者需保留。接續 Lab 07 前請將 Port 恢復為 8080 並重新 `up -d`。

**先保留服務供 Lab 07 使用，不要先清理。**
