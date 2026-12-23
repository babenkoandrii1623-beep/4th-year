# Практична робота №2 — Linux Server Administration

## Студент

**Бабенко Андрій**

## Мета роботи

Створити та налаштувати віртуальну машину з Ubuntu Server, організувати безпечний доступ через SSH і перевірити базові компоненти Linux-сервера:

- користувачі та група `sudo`;
- SSH-ключі;
- вимкнена парольна SSH-аутентифікація;
- служби `systemd`;
- журнали `journalctl`;
- мережеві параметри;
- firewall `ufw`;
- listening ports.

> Цей каталог містить відтворювані скрипти та шаблон звіту. У цьому звіті використовуються текстові результати команд; скриншоти не є обов'язковими.

## Структура роботи

```text
practical-task-2-linux-server/
├── README.md
├── configs/
│   └── 99-linux-server-lab.conf.example
├── scripts/
│   ├── setup-server.sh
│   └── verify-server.sh
└── screenshots/
```

## Параметри VirtualBox

| Параметр | Значення |
| --- | --- |
| Операційна система | Ubuntu Server 64-bit |
| Назва VM | `ubuntu-server-lab` |
| Оперативна пам'ять | 2048 MB |
| Процесори | 2 |
| Диск | 25 GB, VDI, dynamically allocated |
| Мережа | NAT |

## Підготовка SSH-ключа

Ключ генерується на хостовій системі, а не всередині Git-репозиторію:

```powershell
ssh-keygen -t ed25519 -C "student01@ubuntu-server-lab"
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

У GitHub не потрібно завантажувати приватний ключ `id_ed25519`. Для налаштування сервера використовується тільки відкритий ключ із файлу `id_ed25519.pub`.

## Запуск налаштування сервера

Скопіюйте цей каталог у VM або відкрийте його там, зробіть скрипти виконуваними та передайте відкритий SSH-ключ через змінну середовища:

```bash
chmod +x scripts/setup-server.sh scripts/verify-server.sh
export SSH_PUBLIC_KEY='ssh-ed25519 AAAA... student01@ubuntu-server-lab'
sudo -E ./scripts/setup-server.sh student01
```

Скрипт:

1. встановлює `openssh-server` і `ufw`;
2. створює користувача `student01`, якщо його ще немає;
3. додає користувача до групи `sudo`;
4. встановлює відкритий SSH-ключ у `~/.ssh/authorized_keys`;
5. вимикає парольну SSH-аутентифікацію;
6. забороняє SSH-вхід для `root`;
7. дозволяє SSH у `ufw` та вмикає firewall;
8. перевіряє синтаксис конфігурації SSH перед перезапуском служби.

## Перевірка результату

Запустіть:

```bash
sudo ./scripts/verify-server.sh student01
```

Або виконайте команди окремо:

### Служба SSH

```bash
systemctl status ssh --no-pager
systemctl is-enabled ssh
```

Очікуваний результат: служба має статус `active (running)` і бути `enabled`.

### Журнали SSH

```bash
journalctl -u ssh --no-pager -n 50
```

У журналі мають бути записи запуску служби та SSH-підключень.

### Користувач і sudo

```bash
id student01
groups student01
sudo -l -U student01
```

Очікуваний результат: користувач входить до групи `sudo`.

### SSH-конфігурація

```bash
sudo sshd -t
sudo sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitrootlogin) '
```

Очікувані ключові значення:

```text
passwordauthentication no
pubkeyauthentication yes
kbdinteractiveauthentication no
permitrootlogin no
```

### Firewall

```bash
sudo ufw status verbose
```

Очікуваний результат: `Status: active`, а порт SSH дозволений.

### Listening ports

```bash
sudo ss -lntup
```

Очікуваний результат: SSH слухає TCP-порт `22` на адресі VM.

### Мережа

```bash
ip addr
ip route
```

У результаті потрібно показати IP-адресу мережевого інтерфейсу та маршрут за замовчуванням.

## Перевірка SSH з хостової системи

Після визначення IP-адреси VM:

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519" student01@VM_IP
```

Перевірка, що вхід лише за паролем вимкнений:

```powershell
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no student01@VM_IP
```

Ця команда має завершитися відмовою в автентифікації. Основний вхід має виконуватися через SSH-ключ.

## Матеріали для звіту

Після виконання перевірок вставте в цей файл текстові результати команд. Скриншоти для цього варіанта звіту не потрібні.

Щоб отримати всі результати одним блоком:

```bash
sudo ./scripts/verify-server.sh student01 | tee lab-results.txt
```

Після цього скопіюйте потрібні фрагменти з `lab-results.txt` у таблицю нижче або додайте файл `lab-results.txt` до цієї директорії.

| № | Перевірка | Результат |
| --- | --- | --- |
| 1 | `systemctl status ssh` | _вставити текстовий результат_ |
| 2 | `journalctl -u ssh` | _вставити текстовий результат_ |
| 3 | `ss -lntup` | _вставити текстовий результат_ |
| 4 | `ip addr` | _вставити текстовий результат_ |
| 5 | `ip route` | _вставити текстовий результат_ |
| 6 | `ufw status verbose` | _вставити текстовий результат_ |
| 7 | SSH-вхід за ключем | _написати успішний результат_ |
| 8 | Відмова у вході за паролем | _написати результат відмови_ |

## Висновок

У межах практичної роботи було створено Ubuntu Server VM, налаштовано SSH-доступ за ключем, вимкнено парольну автентифікацію, створено користувача з правами `sudo`, перевірено роботу `systemd`, системних журналів, мережі, firewall `ufw` та відкритих портів.

Перед здачею потрібно замінити позначки `_вставити текстовий результат_` на фактичні результати виконання команд.

## Безпека репозиторію

Ніколи не додавайте до Git:

- приватні SSH-ключі;
- паролі;
- файли `.vdi` та ISO-образи;
- секрети або токени;
- повні конфігурації з приватними даними.

