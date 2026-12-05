# Lab 02｜Docker Networking（20 分鐘）

目標：理解 Bridge、Host、None、Container DNS、Port Mapping、Host 連線。

```bash
docker network ls
docker run --rm --network bridge alpine ip addr
docker run --rm --network host alpine ip addr
docker run --rm --network none alpine ip addr
```

Bridge 有獨立網路命名空間；Host 模式在原生 Linux 共用 Host 的網路命名空間；None 只有 Loopback。Docker Desktop 的 Host 模式需另行設定，行為與 Linux 不完全一致。本實驗以原生 Linux Docker Engine 為準。

## 自訂 Bridge 與服務名稱

```bash
docker network create df02-net
docker run -d --name df02-web --network df02-net nginx:alpine
docker run --rm --network df02-net alpine wget -T 3 -qO- http://df02-web
docker network inspect df02-net
docker port df02-web
```

預期：透過名稱成功取得網頁，即使沒有發布 Port。預設 `bridge` 沒有這種自動 Container 名稱解析；Compose 預設建立專案網路。`EXPOSE` 不會發布 Port；`-p 8080:80` 則會發布。若不指定 Host IP，預設通常發布到所有介面。只需要本機存取時用 `-p 127.0.0.1:8080:80`。

## Container 存取 Host

在第一個 Terminal 進入本 Lab 目錄，僅於隔離的教學 VM 啟動：

```bash
mkdir -p .host-demo
printf 'hello from host\n' > .host-demo/index.html
python3 -m http.server 18080 --bind 0.0.0.0 --directory .host-demo
```

在第二個 Terminal 執行：

```bash
# 預期失敗：localhost 是該 Container 自己
# 這是刻意的失敗案例，並非 Docker 壞掉
docker run --rm alpine wget -T 3 -qO- http://127.0.0.1:18080

# Linux Engine 透過 host-gateway 設定名稱
docker run --rm --add-host=host.docker.internal:host-gateway \
  alpine wget -T 3 -qO- http://host.docker.internal:18080

# Linux Host 網路模式的 localhost 即 Host localhost
docker run --rm --network host alpine wget -T 3 -qO- http://127.0.0.1:18080
```

Docker Desktop 通常自動提供 `host.docker.internal`；原生 Linux 可用 `--add-host` 或 Compose `extra_hosts: ["host.docker.internal:host-gateway"]`。若 Host 服務只監聽 Loopback，通常不能從 Linux Bridge 透過 Host Gateway 連線；檢查服務 Listening Address 與防火牆。

清理：第一個 Terminal 按 Ctrl+C 停止 HTTP Server，再執行：

```bash
docker stop df02-web
docker rm df02-web
docker network rm df02-net
```
