# Lab 03｜Volume 與檔案權限（25 分鐘）

請先從 Repo 根目錄進入 `labs/03-storage`。

## Bind Mount

```bash
docker run -d --name df03-web -p 127.0.0.1:8082:80 \
  -v "$PWD/html:/usr/share/nginx/html:ro" nginx:alpine
curl -fsS http://127.0.0.1:8082/
docker inspect df03-web --format '{{json .Mounts}}'
# 預期失敗：唯讀掛載
docker exec df03-web touch /usr/share/nginx/html/test.txt
docker stop df03-web
docker rm df03-web
```

`-v host-path:container-path:ro` 為唯讀 Bind Mount。`--mount type=bind,source=...,target=...,readonly` 語意更明確；來源不存在時 `--mount` 預設報錯，而 `-v` 的 Bind Mount 可自動建立來源目錄。掛載會遮蔽原本目錄內容。

## Named Volume

```bash
docker volume create df03-data
docker run --rm -v df03-data:/data alpine sh -c 'echo persistent > /data/demo.txt'
docker run --rm --mount type=volume,source=df03-data,target=/data alpine cat /data/demo.txt
docker volume inspect df03-data
```

兩次執行建立了不同 Container，資料仍保留。tmpfs 則是非持久化的記憶體型掛載（可能受 swap 影響），停止後不保留資料。

```bash
docker run --rm --tmpfs /scratch alpine sh -c 'echo temp > /scratch/demo.txt; cat /scratch/demo.txt'
```

## 權限故障排除（一般非 root 的 Linux 使用者）

```bash
id
mkdir -p data
chmod 755 data
ls -ldn data
# 預期 Permission denied（假設 Host UID 不是 10001）
docker run --rm --user 10001:10001 -v "$PWD/data:/data" alpine touch /data/test.txt
# 改為與 Host 使用者相同的 UID/GID
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD/data:/data" alpine touch /data/test.txt
ls -ln data
```

數字 UID/GID 決定一般 Linux 檔案權限；掛載成功不保證能寫入。也可以依 Image 文件調整目錄擁有者及最小必要權限，不應任意 `chmod -R 777`。有些 Image 需特定 UID，不能隨意覆寫 `--user`。Rootless Docker、User Namespace、SELinux、Docker Desktop 可能有額外行為；本課不深入。

清理（僅刪除本 Lab 的測試資料）：

```bash
docker volume rm df03-data
rm -f data/test.txt
rmdir data
```

思考：持久化不等於備份；如果 Volume 已刪除，重建 Container 能否救回資料？
