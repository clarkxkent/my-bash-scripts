
#!/usr/bin/env bash
set -Eeuo pipefail

COMMENT="SUBNET"

# Проверка root
if [[ "$EUID" -ne 0 ]]; then
    echo "Ошибка: запустите скрипт от root."
    exit 1
fi

# Проверка зависимостей
for cmd in curl python3 ufw; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Ошибка: не найдена команда $cmd."
        exit 1
    fi
done

echo "[1/4] Определение внешнего IPv4..."

IP=""

for URL in \
    "https://api.ipify.org" \
    "https://ipv4.icanhazip.com" \
    "https://checkip.amazonaws.com"
do
    IP=$(curl -4 -fsS --max-time 10 "$URL" 2>/dev/null | tr -d '[:space:]' || true)

    if [[ -n "$IP" ]] && python3 -c \
        'import ipaddress,sys; ipaddress.IPv4Address(sys.argv[1])' \
        "$IP" 2>/dev/null; then
        break
    fi

    IP=""
done

if [[ -z "$IP" ]]; then
    echo "Ошибка: не удалось определить внешний IPv4."
    exit 1
fi

echo "Внешний IP: $IP"

echo "[2/4] Вычисление подсети /24..."

NETWORK=$(python3 -c \
    'import ipaddress,sys; print(ipaddress.ip_network(sys.argv[1] + "/24", strict=False))' \
    "$IP")

echo "Подсеть: $NETWORK"

echo "[3/4] Проверка существующего правила..."

if ufw status | awk -v net="$NETWORK" '
    $2 == "DENY" {
        for (i = 1; i <= NF; i++) {
            if ($i == net) found = 1
        }
    }
    END { exit !found }
'; then
    echo "Правило для $NETWORK уже существует."
    echo "Изменения не требуются."
    exit 0
fi

echo "[4/4] Добавление правила UFW..."

ufw deny from "$NETWORK" comment "$COMMENT"

echo
echo "Готово!"
echo "Внешний IP: $IP"
echo "Заблокированная подсеть: $NETWORK"
echo
ufw status numbered
