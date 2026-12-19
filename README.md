# Мои Bash Скрипты (My Bash Scripts)

Набор полезных Bash-скриптов для автоматизации настройки системы, конфигурации серверов и повседневных задач DevOps.

## 🚀 Быстрый запуск

Вы можете запускать скрипты напрямую из терминала одной командой без предварительного клонирования репозитория с помощью `curl` или `wget`.

### 1. Генерация ключа ssh ed25519 для безопасного подключения к серверу
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/ssh_keygen.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/ssh_keygen.sh)
```
**Через irm для PowerShell:**
```bash
irm https://raw.githubusercontent.com/clarkxkent/my-bash-scripts/main/ssh_keygen.ps1 | iex
```

### 2. Настройка SSH (Интерактивный режим)
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/config_ssh.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/config_ssh.sh)
```
*Скрипт поддерживает как интерактивный ввод (задаст вопросы в терминале), так и передачу аргументов: `bash <(...) [порт] "[ключ]"`.*

### 3. Установка и настройка Fail2Ban
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/install_f2b.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/install_f2b.sh)
```

### 4. Настройка безопасного DNS (systemd-resolved)
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/resolvectl.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/resolvectl.sh)
```

### 5. Настройка QEMU-GA (qemu-guest-agent)
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/configure-qemu-ga.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/configure-qemu-ga.sh)
```

### 6. Блокировка подсети сервера от сканеров Reality (ufw)
**Через curl:**
```bash
bash <(curl -Ls https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/block-own-subnet.sh)
```
**Через wget:**
```bash
bash <(wget -qO- https://github.com/clarkxkent/my-bash-scripts/raw/refs/heads/main/block-own-subnet.sh)
```

---

## 🛠️ Описание скриптов

### 1. Генерация ключа SSH (`ssk_keygen.sh`)
Скрипт для генерации приватного ключа SSH в формате ED25519 для защищённого подключения по протоколу SSH.
* **Что он делает:**
  * Запрашивает комментарий/Email для ключа (по умолчанию подставляет user@hostname).
  * Запрашивает имя файла (по умолчанию id_ed25519).
  * Создает директорию .ssh, если она отсутствует (с ограничением прав 700 в Unix-системах).
  * Генерирует пара ключей с помощью ssh-keygen.
  * Выводит публичный ключ в консоль и копирует его в буфер обмена.

### 2. Защита и настройка SSH (`config_ssh.sh`)
Скрипт автоматизирует базовую конфигурацию и защиту SSH-сервера.
* **Что он делает:**
  * Запрашивает новый порт и публичный SSH-ключ (с валидацией ввода).
  * Добавляет ключ в `authorized_keys` текущего пользователя.
  * Настраивает брандмауэр UFW (открывает новый порт, закрывает старый порт 22).
  * Отключает вход по паролю и запрещает root-доступ без ключа.
  * Отключает приветственные сообщения MOTD.

### 3. Защита от брутфорса (`install_f2b.sh`)
Скрипт для автоматической установки и интерактивной настройки службы Fail2Ban.
* **Что он делает:**
  * Запрашивает IP-адрес или подсеть для добавления в белый список (`ignoreip`).
  * Если ввод оставлен пустым, генерирует чистую конфигурацию без белого списка.
  * Проверяет наличие Fail2Ban в системе и устанавливает его при необходимости.
  * Конфигурирует правила защиты через безопасный файл `jail.local`.
  * Использует `ufw` в качестве основного механизма блокировки (`banaction`).
  * Включает защиту от повторных атак через рецидив-джейл (`recidive`).
  * Автоматически выводит актуальный статус запущенных джейлов.

### 4. Безопасный DNS (`resolvectl.sh`)
Скрипт для настройки приватного и защищенного резолва имен через `systemd-resolved`.
* **Что он делает:**
  * Переводит систему на использование надежных DNS-провайдеров (Google, Cloudflare, Quad9).
  * Включает проверку **DNSSEC** для защиты от подмены DNS-ответов.
  * Активирует режим **DNS-over-TLS (DoT)** для шифрования DNS-трафика.
  * Корректно связывает системный `/etc/resolv.conf` со службой `systemd-resolved`.
  * Делает автоматические бэкапы старых конфигураций и тестирует итоговое сетевое подключение.

### 5. Настройка QEMU-GA (`configure-qemu-ga.sh`)
Скрипт для ограничения прав qemu-guest-agent
* **Что он делает:**
  * Создаёт /etc/qemu/qemu-ga.conf, если файла нет.
  * Записывает указанную конфигурацию, полностью заменяя предыдущую.
  * Устанавливает права доступа 644.
  * Перезапускает qemu-guest-agent.
  * Проверяет состояние службы.
  * Выводит итоговую конфигурацию через qemu-ga --dump-conf

### 6. Блокировка подсети сервера от сканеров Reality (`block-own-subnet.sh`)
Скрипт для ограничения прав qemu-guest-agent
* **Что он делает:**
  * Определяет внешний IPv4-адрес хоста.
  * Вычисляет сеть /24 (например, 203.0.113.45 → 203.0.113.0/24).
  * Проверяет, существует ли уже правило deny from для этой подсети.
  * Если правила нет — добавляет его с комментарием.
  * Если правило уже существует — ничего не меняет.
  * Выводит обнаруженный IP, подсеть и результат.
    
---

## 📋 Системные требования

* **Операционная система:** Ubuntu / Debian (Linux).
* **Утилиты:** `curl` или `wget`, `bash`, `sudo` права, `ufw` (рекомендуется).

---

## ⚙️ Локальная установка и запуск

Если вы хотите склонировать весь репозиторий и изучить код локально:

1. Клонируйте репозиторий:
   ```bash
   git clone https://github.com
   ```
2. Перейдите в директорию:
   ```bash
   cd my-bash-scripts
   ```
3. Сделайте скрипты исполняемыми:
   ```bash
   chmod +x *.sh
   ```
4. Запустите нужный скрипт:
   ```bash
   ./ssh_keygen.sh
   # или
   ./config_ssh.sh
   # или
   ./install_f2b.sh
   # или
   ./resolvectl.sh
   ```

---

## ⚠️ Важное предупреждение (Disclaimer)

> [!WARNING]
> Всегда проверяйте код скриптов перед запуском на продакшн-серверах. Автор не несет ответственности за возможную потерю доступа к серверу из-за изменения настроек сети, портов SSH или конфигурации DNS.
