# Практична робота №3 — Computer Networks

## Студент

Бабенко Андрій

## Мета

Побудувати відтворювану модель мережі з підмережами CIDR, маршрутизатором, DNS, DHCP, firewall і перевірками troubleshooting.

Модель запускається на Linux або WSL2 через network namespaces і не потребує VirtualBox. Скрипти не містять паролів, ключів або інших секретів.

## CIDR-план

Базовий блок: `10.20.0.0/16`.

| Підмережа | Призначення | Gateway |
|---|---|---|
| `10.20.1.0/24` | Management | `10.20.1.1` |
| `10.20.2.0/24` | Servers | `10.20.2.1` |
| `10.20.10.0/24` | Kubernetes | `10.20.10.1` |
| `10.20.20.0/24` | Applications | `10.20.20.1` |
| `10.20.30.0/24` | Monitoring | `10.20.30.1` |

Маска `/24` дорівнює `255.255.255.0`, у кожній підмережі доступно 254 адреси для вузлів.

## Топологія

```text
Client 10.20.1.10
        |
Management 10.20.1.0/24
        |
Router 10.20.1.1 / 10.20.2.1 / 10.20.20.1
        |---------------- Server 10.20.2.10
        |---------------- Applications Network
                                |-- app01.lab.local 10.20.20.10
                                |-- app02.lab.local 10.20.20.11
                                |-- git.lab.local  10.20.20.12
```

## Запуск

Потрібен Linux або WSL2 з правами `sudo` та командами `ip`, `ping` і `sysctl`.

```bash
chmod +x scripts/*.sh
sudo ./scripts/namespace-lab.sh
./scripts/cidr-plan.sh
sudo ./scripts/verify-lab.sh
```

Скрипт створює namespaces `lab-router`, `lab-client`, `lab-server` і `lab-app`.

## DNS і DHCP

Файл `configs/dnsmasq.conf.example` містить записи:

```text
app01.lab.local -> 10.20.20.10
app02.lab.local -> 10.20.20.11
git.lab.local   -> 10.20.20.12
```

DHCP-діапазон для Management Network: `10.20.1.100–10.20.1.200`, gateway `10.20.1.1`, DNS `10.20.1.1`.

## Перевірки

```bash
sudo ip netns exec lab-client ip route
sudo ip netns exec lab-client ping -c 2 10.20.1.1
sudo ip netns exec lab-client ping -c 2 10.20.2.10
sudo ip netns exec lab-client ping -c 2 10.20.20.10
sudo ip netns exec lab-router sysctl net.ipv4.ip_forward
```

## Troubleshooting

```bash
# route
sudo ip netns exec lab-client ip route

# DNS
resolvectl status
dig app01.lab.local

# firewall
sudo ufw status numbered

# port
ss -lntup
nc -vz 10.20.20.10 80

# default gateway
sudo ip netns exec lab-client ip route replace default via 10.20.1.1
```

## Очищення

```bash
sudo ./scripts/cleanup-lab.sh
```

