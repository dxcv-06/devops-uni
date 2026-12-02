#!/bin/bash
# Завдання 1. Перевірка вільного місця на дисках за допомогою df.
#
# Спочатку перевіряється кореневий розділ "/", потім усі інші розділи.
# Якщо вільного місця менше за поріг (за замовчуванням 10%),
# виводиться попередження.
#
# Використання: ./task1-disk-space.sh [поріг_у_відсотках]

THRESHOLD=${1:-10}

# Поріг має бути цілим числом від 0 до 100
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]] || [ "$THRESHOLD" -gt 100 ]; then
    echo "Error: threshold must be an integer from 0 to 100" >&2
    echo "Usage: $0 [threshold_percent]" >&2
    exit 1
fi

warnings=0

# Перевіряє один розділ: $1 - точка монтування
check_partition() {
    local mount_point=$1
    local line device used free

    # df -P - POSIX-формат, кожен розділ в одному рядку
    line=$(df -P "$mount_point" | awk 'NR==2')
    device=$(echo "$line" | awk '{print $1}')
    used=$(echo "$line" | awk '{print $5}' | tr -d '%')
    free=$((100 - used))

    if [ "$free" -lt "$THRESHOLD" ]; then
        echo "WARNING: low disk space on $mount_point ($device): ${free}% free, threshold ${THRESHOLD}%"
        warnings=$((warnings + 1))
    else
        echo "OK: $mount_point ($device): ${used}% used, ${free}% free"
    fi
}

echo "Disk space check, threshold: ${THRESHOLD}% free"
echo "Root partition:"
check_partition /

echo "Other partitions:"
# Службові файлові системи в пам'яті (tmpfs, devtmpfs) не перевіряємо
others=0
while read -r mount_point; do
    check_partition "$mount_point"
    others=$((others + 1))
done < <(df -P -x tmpfs -x devtmpfs | awk 'NR>1 && $6 != "/" {print $6}')

if [ "$others" -eq 0 ]; then
    echo "  (no other partitions)"
fi

if [ "$warnings" -gt 0 ]; then
    echo "Result: $warnings partition(s) below ${THRESHOLD}% free space"
    exit 2
fi

echo "Result: all partitions have enough free space"
