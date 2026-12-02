#!/bin/bash
# Завдання 4. Діагностика системи: основна інформація про хост.
#
# Використання: ./task4-system-info.sh

echo "===== System diagnostics ====="

echo "Hostname: $(hostname)"

echo "IP addresses:"
# ip -o виводить кожну адресу в одному рядку:
#   2: eth0    inet 172.20.0.2/16 brd ... scope global eth0
# grep залишає рядки з IPv4/IPv6 адресами,
# awk виводить назву інтерфейсу ($2), тип (inet/inet6, $3) і адресу ($4)
ip -o address show | grep -E ' inet6? ' | awk '{printf "  %-12s %-6s %s\n", $2, $3, $4}'

echo "Kernel version: $(uname -r)"

echo "Uptime: $(uptime -p)"
echo "Uptime (full): $(uptime)"

echo "Current user: $(whoami)"
