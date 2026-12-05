# Lab 04｜Dockerfile 與 Image Build（10 分鐘）

從 Repo 根目錄進入 `labs/04-dockerfile`。程式由講師提供；不需要學習 Python 語法。

閱讀 [Dockerfile](Dockerfile)：`FROM` 指定 Base Image、`WORKDIR` 工作目錄、`COPY` 複製原始碼、`RUN` 建置時執行、`USER` 降低執行權限、`EXPOSE` 宣告 Port、`CMD` 設定預設啟動指令。`ARG` 是 build-time 變數，`ENV` 可供程式在 runtime 使用。

```bash
docker build -t df-counter:v1 .
docker run -d --name df04-app -p 127.0.0.1:8083:8000 df-counter:v1
curl -fsS http://127.0.0.1:8083/
curl -fsS http://127.0.0.1:8083/
docker image history df-counter:v1
docker build -t df-counter:v1 .
```

預期：回應顯示 `version=v1` 與遞增的 `count`。再次 Build 時，可觀察 Build Cache 重用情形。`.dockerignore` 可排除不需要送入 Build Context 的檔案。此處未掛載持久化資料，移除 Container 時會失去計數器。

清理：`docker stop df04-app && docker rm df04-app`。
