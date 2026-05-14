# P2Pool node template (variables-first)

Этот шаблон полностью параметризован через `.env`.

Без хардкода IP/доменов/кошельков: все важные части задаются переменными.

Даже внутренние bind-адреса и порты контейнеров вынесены в `.env.example`.

## Что внутри

- `docker-compose.yml` — `monerod + p2pool + web`
- `.env.example` — все основные переменные
- `deploy_remote.sh` — выкладка на сервер по SSH
- `deploy_localroot.sh` — быстрый деплой на `localroot`
- `status_remote.sh` — быстрый статус/прогресс
- `watch_logs_remote.sh` — живые логи
- `open_logs_window.ps1` — открыть отдельное окно логов (Windows)
- `web/index.html` — локальный dashboard

## Быстрый старт (локально)

1. Скопируй шаблон переменных:

```bash
cp .env.example .env
```

1. Заполни минимум:

- `STACK_NAME`
- `WALLET`
- порты при необходимости
- `P2POOL_SIDECHAIN` (`--mini`, `--nano` или пусто)

1. Запусти:

```bash
docker compose --env-file .env pull
docker compose --env-file .env up -d
```

## Деплой на Railway

Railway не поддерживает Docker Compose с готовыми образами. Разверните сервисы вручную как отдельные приложения в одном проекте Railway для приватной сети.

### Сервис 1: Monero Daemon (monerod)
- **Образ**: `ghcr.io/sethforprivacy/simple-monerod:latest`
- **Переменные окружения**:
  - `MONEROD_P2P_PORT=18080`
  - `MONEROD_RPC_PORT=18081`
  - `MONEROD_ZMQ_PORT=18083`
  - `MONEROD_OUT_PEERS=16`
  - `MONEROD_IN_PEERS=32`
  - `MONEROD_PRIORITY_NODE_1=nodes.hashvault.pro:18080`
  - `MONEROD_PRIORITY_NODE_2=p2pmd.xmrvsbeast.com:18080`
  - `MONEROD_EXTRA_FLAGS=--prune-blockchain --sync-pruned-blocks --fast-block-sync=1`
- **Том**: Прикрепите том к `/home/monero` для данных блокчейна.
- **Порты**: Railway выставит публично P2P порт (18080), но для приватной сети используйте внутренний URL (например, `monerod-production-xxxx.railway.internal`).

### Сервис 2: P2Pool
- **Образ**: `ghcr.io/sethforprivacy/p2pool:latest`
- **Переменные окружения**:
  - `WALLET=ВАШ_АДРЕС_КОШЕЛЬКА`
  - `P2POOL_STRATUM_INTERNAL_IP=0.0.0.0`
  - `P2POOL_STRATUM_INTERNAL_PORT=3333`
  - `P2POOL_P2P_INTERNAL_IP=0.0.0.0`
  - `P2POOL_P2P_INTERNAL_PORT=37888`
  - `MONEROD_RPC_INTERNAL_IP=monerod-production-xxxx.railway.internal` (замените на реальный внутренний URL monerod)
  - `MONEROD_RPC_INTERNAL_PORT=18081`
  - `MONEROD_ZMQ_INTERNAL_IP=monerod-production-xxxx.railway.internal`
  - `MONEROD_ZMQ_INTERNAL_PORT=18083`
  - `P2POOL_LOGLEVEL=3`
  - `P2POOL_SIDECHAIN=--mini`
  - `P2POOL_EXTRA_FLAGS=--no-igd`
- **Том**: Прикрепите том к `/home/p2pool/.p2pool` для данных P2Pool.
- **Команда**: 
  ```
  --host $MONEROD_RPC_INTERNAL_IP --rpc-port $MONEROD_RPC_INTERNAL_PORT --zmq-port $MONEROD_ZMQ_INTERNAL_PORT --wallet $WALLET --stratum $P2POOL_STRATUM_INTERNAL_IP:$P2POOL_STRATUM_INTERNAL_PORT --p2p $P2POOL_P2P_INTERNAL_IP:$P2POOL_P2P_INTERNAL_PORT --data-api /home/p2pool/.p2pool/api --loglevel $P2POOL_LOGLEVEL $P2POOL_SIDECHAIN $P2POOL_EXTRA_FLAGS
  ```

### Сервис 3: Web Dashboard
- **Dockerfile** (создайте в папке web или отдельно):
  ```
  FROM nginx:alpine
  COPY index.html /usr/share/nginx/html/
  COPY nginx.conf /etc/nginx/conf.d/default.conf
  ```
- **nginx.conf** (уже в папке web/):
  ```
  server {
      listen 80;
      root /usr/share/nginx/html;
      index index.html;
      location / {
          try_files $uri $uri/ =404;
      }
      location /api/ {
          proxy_pass http://p2pool-production-xxxx.railway.internal:37888/api/;  # замените на внутренний URL P2Pool
      }
  }
  ```
- **Файлы**: Загрузите `index.html` и `nginx.conf` в сервис.
- **Том**: Не нужен, данные API проксируются.

В Railway создайте проект, добавьте три сервиса (каждый с Docker образом или Dockerfile), настройте приватную сеть и тома. Веб будет доступен по URL Railway.

## Деплой на сервер

```bash
./deploy_remote.sh localroot /opt/p2pool-node-1
```

Или коротко (если хост именно `localroot`):

```bash
./deploy_localroot.sh /opt/p2pool-node-1
```

## Мониторинг

```bash
./status_remote.sh localroot /opt/p2pool-node-1
./watch_logs_remote.sh localroot /opt/p2pool-node-1
```

Windows (отдельное окно логов):

```powershell
./open_logs_window.ps1 -RemoteHost localroot -RemoteDir /opt/p2pool-node-1
```

## Как делать копии ноды (несколько инстансов)

### Вариант 1: копия папки

PowerShell:

```powershell
Copy-Item -Recurse -Force .\2 .\2-node-2
```

Дальше в `2-node-2/.env` поменяй:

- `STACK_NAME` (уникальный)
- `STRATUM_PORT`
- `P2POOL_P2P_PORT`
- `WEB_PORT`
- при необходимости `MONEROD_*_PORT`

### Вариант 2: одна папка, разные .env

Можно держать несколько env-файлов (`.env.node1`, `.env.node2`) и запускать по одному:

```bash
docker compose --env-file .env.node1 up -d
```

> Важно: для одновременных инстансов используй **уникальные порты** и **уникальный `STACK_NAME`**.
