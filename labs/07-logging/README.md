# Lab 07｜Log 查詢、匯出與輪替（15 分鐘）

使用 Lab 05 的 Compose 專案。從 Repo 根目錄進入 `labs/05-compose`，確認服務仍在運作。

```bash
docker compose ps
curl -fsS http://127.0.0.1:8080/
curl -fsS http://127.0.0.1:8080/
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/not-found

docker compose logs --tail 20 web
docker compose logs --since 10m -t web
docker compose logs --no-color web 2>&1 | grep '404'
docker compose logs --no-color -t > compose.log 2>&1
```

單一 Container 也可操作：

```bash
WEB_ID=$(docker compose ps -q web)
docker logs --tail 20 -t "$WEB_ID"
docker logs --since 1h "$WEB_ID" 2>&1 | less
docker logs --since 24h -t "$WEB_ID" > web.log 2>&1
docker logs -t "$WEB_ID" 2>&1 | gzip > web.log.gz
docker logs -f --tail 10 "$WEB_ID"
# Ctrl+C 退出追蹤，不會停止容器
```

`docker logs` 讀取 Logging Driver 可提供的 stdout/stderr 記錄，並非 Container 內所有檔案；已輪替刪除的內容無法用此指令找回。匯出前確認時間範圍及時區，保留時間戳記。正式環境應妥善處理可能含敏感資料的日誌。

若應用程式自行寫入檔案，使用 `docker cp`：

```bash
docker run --name df07-file alpine sh -c 'echo "file-based log" > /tmp/app.log'
docker cp df07-file:/tmp/app.log ./app.log
docker rm df07-file
cat app.log
```

## Log Rotation

查看 `compose.yaml` 的 `logging` 設定：`json-file`、`max-size: "10m"`、`max-file: "3"`。名目保留量約 30 MB／Container；不包含程式自行寫入的 Log 或其他開銷。使用 `local` Driver 也是具備預設輪替的選擇。

```bash
docker inspect "$WEB_ID" --format '{{json .HostConfig.LogConfig}}'
docker info --format '{{.LoggingDriver}}'
```

修改既有服務的 Logging Driver / Options 後需重新建立 Container；Daemon 全域設定亦不會自動套用到既有 Container。不要直接修改或截斷 Docker 管理的 Log 檔案。課堂不必刻意灌滿磁碟來驗證輪替。

## 清理與最後驗收

先保留匯出的 Log，再執行 `docker compose down`。此操作保留 Named Volume。只有確定不再需要本 Lab 的計數器資料時，才執行 `docker compose down -v`（本專案資料將被刪除）。
