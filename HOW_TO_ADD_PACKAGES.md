# 如何在容器裡裝套件（sudo / apt）

預設容器有 `no-new-privileges` + `cap_drop: ALL` 安全設定，
所以 `sudo apt update` 會被擋。這是刻意的，不是壞掉。

## 方法一（推薦）：改 Dockerfile 再重建
把要裝的 apt 套件加進 Dockerfile 的 `apt-get install` 清單，
Python 套件加進 `requirements.txt`，然後 `docker compose up -d --build`。
ARM 交叉編譯器那組：`make toolchain`。

## 方法二：真的要在容器裡 sudo
```bash
docker compose -f docker-compose.yml -f docker-compose.sudo.yml up -d --build
docker exec -it wwlouis-engineering /bin/bash
sudo apt update
```
用完想恢復安全設定，改回 `docker compose up -d --build` 即可。
