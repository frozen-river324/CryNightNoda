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

1. Подключите этот репозиторий к Railway (https://railway.app).
2. Railway автоматически обнаружит `docker-compose.yml` и развернёт сервисы.
3. В настройках проекта Railway установите переменные окружения (на основе `.env.example`):
   - `WALLET` — ваш адрес кошелька Monero (обязательно)
   - `STACK_NAME` — уникальное имя стека (по умолчанию `p2pool-node-1`)
   - Другие переменные по необходимости (порты, образы и т.д.)
4. Railway создаст тома для данных автоматически.
5. Веб-дашборд будет доступен по URL, предоставленному Railway.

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
