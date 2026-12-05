# Lab 06｜Docker 磁碟空間管理（15 分鐘）

```bash
df -h
docker system df
docker system df -v
docker ps -a --size
docker volume ls
docker info --format '{{.DockerRootDir}}'
```

常見空間來源：Images、已停止 Containers、Writable Layer、Named Volume、Build Cache、Logs、Bind Mount 資料。`docker system df` 不是完整的 Host 磁碟報告，不能單靠它判斷 Bind Mount 或 Log 的使用量。

## 建立小型測試資料並選擇性清理

```bash
docker run --name df06-waste --label course=docker-fundamentals-disk \
  alpine dd if=/dev/zero of=/waste.bin bs=1M count=8
docker ps -a --size --filter name=df06-waste
docker system df
docker rm df06-waste
docker system df
```

這個 Container 寫入 8 MiB 的 Writable Layer，指令完成後停止。移除它才釋放該層的資料。實際回收量視檔案系統、壓縮與共享層而定。

## 清理指令比較（閱讀即可，不要在共用環境直接執行）

| 指令 | 清理範圍 |
|---|---|
| `docker container prune` | 已停止 Container |
| `docker image prune` | Dangling Images |
| `docker image prune -a` | 未被 Container 引用的 Images |
| `docker builder prune` | 未使用的 Build Cache |
| `docker network prune` | 未被使用的自訂 Networks |
| `docker volume prune` | 未被引用的匿名 Volume（現代 Docker） |
| `docker volume prune -a` | 包含未被引用的 Named Volume（API 1.42+） |
| `docker system prune` | 已停止 Container、未使用 Network、Dangling Image、未使用 Build Cache；預設不清 Volume |
| `docker system prune --volumes` | 加上未被引用的匿名 Volume |

優先確認資源名稱、用途、備份，再定向刪除。未被引用不代表可以刪除，尤其可能保有下線服務的資料。不要手動刪除 `/var/lib/docker` 或其他 Docker 管理資料目錄。不同版本及 Storage Backend 可能略有差異，請確認 `--help` 及官方文件。
