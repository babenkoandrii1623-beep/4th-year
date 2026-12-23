# Звіт — Практична робота №3

## Тема

Основи комп'ютерних мереж: OSI/TCP-IP, IPv4, CIDR, ARP, DNS, DHCP, routing, NAT, TCP/UDP, HTTP/HTTPS, firewall і load balancing.

## Мета

Розробити адресний план для блоку `10.20.0.0/16`, побудувати модель маршрутизації між клієнтом, серверною та прикладною мережами, налаштувати DNS-імена й підготувати сценарії пошуку мережевих проблем.

## Адресний план

| Network | Purpose | Gateway |
|---|---|---|
| `10.20.1.0/24` | Management | `10.20.1.1` |
| `10.20.2.0/24` | Servers | `10.20.2.1` |
| `10.20.10.0/24` | Kubernetes | `10.20.10.1` |
| `10.20.20.0/24` | Applications | `10.20.20.1` |
| `10.20.30.0/24` | Monitoring | `10.20.30.1` |

Для всіх підмереж використано префікс `/24`, маску `255.255.255.0` і 254 доступні адреси вузлів.

## Топологія

```text
Client 10.20.1.10
       |
Router 10.20.1.1
       |-- Server Network: 10.20.2.0/24, server 10.20.2.10
       |-- Application Network: 10.20.20.0/24
                       app01.lab.local 10.20.20.10
                       app02.lab.local 10.20.20.11
                       git.lab.local   10.20.20.12
```

## DNS

Підготовлено DNS-записи:

```text
app01.lab.local  A  10.20.20.10
app02.lab.local  A  10.20.20.11
git.lab.local    A  10.20.20.12
```

Для DHCP передбачено діапазон `10.20.1.100–10.20.1.200`, gateway `10.20.1.1` і DNS-сервер `10.20.1.1`.

## Перевірка маршрутизації

```bash
ip route
ip neigh
ping 10.20.1.1
ping 10.20.2.10
ping 10.20.20.10
```

На Router увімкнено IPv4 forwarding зі значенням `1`.

## Troubleshooting

| Проблема | Перевірка |
|---|---|
| Неправильний route | `ip route`, `ip route get <address>` |
| Неправильний DNS | `resolvectl status`, `dig`, `nslookup` |
| Firewall блокує трафік | `ufw status numbered`, `nft list ruleset` |
| Порт закритий | `ss -lntup`, `nc -vz <host> <port>` |
| Неправильний gateway | `ip route`, `ping <gateway>` |

## Висновок

Було розроблено адресний план IPv4 на основі CIDR, визначено окремі мережі для management, servers, Kubernetes, applications і monitoring. Побудовано модель Router з підключенням Client, Server Network та Application Network. Підготовлено DNS-записи, DHCP-параметри та набір команд для діагностики маршрутів, ARP, DNS, firewall і портів.
