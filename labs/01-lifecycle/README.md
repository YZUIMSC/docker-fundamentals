# Lab 01｜Container 生命週期（15 分鐘）

目標：部署 Web Server，分辨停止、重啟、移除與重建。

```bash
docker pull nginx:alpine
docker image ls
docker run -d --name df01-web -p 127.0.0.1:8081:80 nginx:alpine
docker ps -a
curl -fsS http://127.0.0.1:8081/
docker inspect df01-web --format '{{.Id}} {{.Config.Image}} {{.State.Status}}'
docker exec df01-web sh -c 'echo writable-layer > /usr/share/nginx/html/marker.txt'
curl -fsS http://127.0.0.1:8081/marker.txt
```

```bash
docker stop df01-web
docker ps -a
docker start df01-web
docker restart df01-web
curl -fsS http://127.0.0.1:8081/marker.txt
# 預設送出 SIGKILL，僅在此測試容器示範
docker kill df01-web
docker start df01-web
curl -fsS http://127.0.0.1:8081/marker.txt
```

預期：Container ID 不變，marker.txt 仍存在。`stop` 先送出設定的停止訊號（通常 SIGTERM，亦可能因 Image 設定而異），等待逾時後強制終止；`kill` 預設直接 SIGKILL。應優先正常停止資料庫等服務。

```bash
docker stop df01-web
docker rm df01-web
docker run -d --name df01-web -p 127.0.0.1:8081:80 nginx:alpine
docker inspect df01-web --format '{{.Id}}'
curl -i http://127.0.0.1:8081/marker.txt
```

預期：ID 改變，HTTP 404。Container Writable Layer 隨舊 Container 移除；Image 本身未被修改。

清理：`docker stop df01-web && docker rm df01-web`。

思考：為何 `docker pull` 與 `docker restart` 不會讓正在使用舊 Image 的 Container 改用新 Image？
