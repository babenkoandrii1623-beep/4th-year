# Звіт
## Практична робота №2 — Linux Server Administration

### Виконав

Студент 4 курсу: **Бабенко Андрій**

### Мета роботи

Налаштувати Ubuntu Server у VirtualBox, створити користувача з правами `sudo`, організувати SSH-доступ за ключем, вимкнути парольну автентифікацію, перевірити служби `systemd`, журнали, мережу, firewall і відкриті порти.

## 1. Середовище виконання

| Параметр | Значення |
|---|---|
| Назва VM | `ubuntu-server-lab` |
| Операційна система | Ubuntu Server 64-bit |
| ISO-образ | `ubuntu-26.04.1-live-server-amd64.iso` |
| Оперативна пам'ять | 2048 MB |
| Процесори | 2 |
| Віртуальний диск | 25 GB, VDI, dynamically allocated |
| Мережа | NAT |

## 2. Користувач і sudo

Створено користувача `student01` і додано його до групи `sudo`:

```bash
sudo adduser student01
sudo usermod -aG sudo student01
id student01
groups student01
sudo -l -U student01
```

Користувач `student01` має адміністративні права та може виконувати команди через `sudo`.

## 3. SSH-ключі

На клієнтському комп'ютері створено ключову пару:

```powershell
ssh-keygen -t ed25519 -C "student01@ubuntu-server-lab"
```

Відкритий ключ додано до `/home/student01/.ssh/authorized_keys`:

```bash
mkdir -p /home/student01/.ssh
chmod 700 /home/student01/.ssh
chmod 600 /home/student01/.ssh/authorized_keys
chown -R student01:student01 /home/student01/.ssh
```

Приватний ключ не додається до Git-репозиторію.

## 4. Налаштування SSH

Створено файл `/etc/ssh/sshd_config.d/99-linux-server-lab.conf`:

```text
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PermitRootLogin no
UsePAM yes
```

Конфігурацію перевірено та службу перезапущено:

```bash
sudo sshd -t
sudo systemctl restart ssh
sudo sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitrootlogin) '
```

Очікувані активні параметри:

```text
passwordauthentication no
pubkeyauthentication yes
kbdinteractiveauthentication no
permitrootlogin no
```

## 5. Перевірка systemd та журналів

```bash
systemctl status ssh --no-pager
systemctl is-enabled ssh
journalctl -u ssh --no-pager -n 50
```

SSH-служба має статус `active (running)` і бути увімкненою для автоматичного запуску. У журналі містяться записи запуску служби та SSH-підключень.

## 6. Налаштування firewall

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status verbose
```

Firewall працює в активному стані, вхідні з'єднання за замовчуванням заборонені, а SSH дозволений через TCP-порт `22`.

## 7. Мережа і listening ports

```bash
sudo ss -lntup
ip addr
ip route
```

У списку listening ports присутній SSH-сервер на TCP-порті `22`. Команди `ip addr` та `ip route` показують IP-адресу мережевого інтерфейсу і маршрут за замовчуванням через NAT VirtualBox.

## 8. Перевірка SSH-доступу

Підключення за ключем:

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519" student01@VM_IP
```

Парольний спосіб перевірено окремо:

```powershell
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no student01@VM_IP
```

Основний вхід виконується за SSH-ключем, а парольна SSH-аутентифікація вимкнена.

## 9. Матеріали репозиторію

Для відтворення налаштувань підготовлено:

```text
scripts/setup-server.sh
scripts/verify-server.sh
configs/99-linux-server-lab.conf.example
```

Скрипт `setup-server.sh` встановлює SSH і UFW, створює користувача, додає SSH-ключ, налаштовує SSH та firewall. Скрипт `verify-server.sh` перевіряє користувача, sudo, SSH, журнали, UFW, порти та мережеві параметри.

## Висновок

У результаті виконання практичної роботи отримано базово захищений Ubuntu Server. Налаштовано користувача з правами `sudo`, SSH-доступ за ключем, заборонено парольну автентифікацію та root-вхід через SSH. Додатково перевірено роботу SSH-служби, системних журналів, мережі, firewall `ufw` і listening ports.
