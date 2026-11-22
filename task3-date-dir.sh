#!/bin/bash
# Завдання 3. Створення директорії з іменем у форматі поточної дати.
#
# Директорія створюється в поточному робочому каталозі.
# Формат імені: YYYY-MM-DD (наприклад, 2025-10-23).
#
# Використання: ./task3-date-dir.sh

dirname=$(date +%Y-%m-%d)

if [ -d "$dirname" ]; then
    echo "Directory exists: $dirname"
elif [ -e "$dirname" ]; then
    # існує щось інше з таким іменем (наприклад, звичайний файл)
    echo "Error: '$dirname' exists but is not a directory" >&2
    exit 1
else
    mkdir "$dirname"
    echo "Directory created: $(pwd)/$dirname"
fi
