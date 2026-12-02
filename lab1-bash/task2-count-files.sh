#!/bin/bash
# Завдання 2. Підрахунок файлів з певним розширенням у директорії.
#
# Використання: ./task2-count-files.sh <шлях_до_директорії> <розширення>
# Приклад:      ./task2-count-files.sh /var/log log

if [ $# -ne 2 ]; then
    echo "Usage: $0 <directory> <extension>" >&2
    echo "Example: $0 /var/log log" >&2
    exit 1
fi

dir=$1
ext=${2#.}   # якщо розширення передали з крапкою (.txt), прибираємо її

if [ ! -d "$dir" ]; then
    echo "Error: directory '$dir' does not exist" >&2
    exit 1
fi

# -maxdepth 1 - рахуємо тільки файли в самій директорії, без піддиректорій
# -type f     - тільки звичайні файли
count=$(find "$dir" -maxdepth 1 -type f -name "*.${ext}" | wc -l)

echo "Directory $dir has $count files with extension .$ext."
