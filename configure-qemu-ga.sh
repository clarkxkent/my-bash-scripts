
#!/usr/bin/env bash
set -Eeuo pipefail

CONFIG="/etc/qemu/qemu-ga.conf"
SERVICE="qemu-guest-agent"

# Проверка root
if [[ "$EUID" -ne 0 ]]; then
    echo "Ошибка: скрипт необходимо запускать от root."
    exit 1
fi

echo "[1/4] Запись конфигурации..."

install -d -m 755 /etc/qemu

cat > "$CONFIG" <<'EOF'
[general]
allow-rpcs=guest-sync-delimited,guest-sync,guest-ping,guest-info,guest-shutdown,guest-fsfreeze-status,guest-fsfreeze-freeze,guest-fsfreeze-freeze-list,guest-fsfreeze-thaw,guest-fstrim,guest-network-get-interfaces,guest-get-osinfo,guest-get-host-name,guest-get-time,guest-set-time
EOF

chmod 644 "$CONFIG"

echo "[2/4] Перезапуск службы..."

systemctl restart "$SERVICE"

echo "[3/4] Проверка состояния службы..."

if ! systemctl is-active --quiet "$SERVICE"; then
    echo "Ошибка: $SERVICE не запущен!"
    systemctl status "$SERVICE" --no-pager || true
    exit 1
fi

echo "Служба успешно запущена."

echo "[4/4] Итоговая конфигурация:"
echo

qemu-ga --dump-conf

echo
echo "Готово!"
