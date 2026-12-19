# Лабораторна робота 1 - автоматизація за допомогою bash

Курс DevOps, ХНУРЕ. Виконав: Ткачов Данило, група ІСТ-23-1.

Кожне завдання - окремий bash-скрипт:

| Завдання | Скрипт | Що робить |
|---|---|---|
| 1 | [`task1-disk-space.sh`](task1-disk-space.sh) | перевіряє вільне місце на `/` та інших розділах (`df`) |
| 2 | [`task2-count-files.sh`](task2-count-files.sh) | рахує файли з заданим розширенням у директорії |
| 3 | [`task3-date-dir.sh`](task3-date-dir.sh) | створює директорію з іменем `YYYY-MM-DD` |
| 4 | [`task4-system-info.sh`](task4-system-info.sh) | виводить основну інформацію про систему |

## Запуск

```bash
git clone https://github.com/dxcv-06/devops-uni.git
cd devops-uni/lab1-bash
chmod +x *.sh        # дати права на виконання
./task1-disk-space.sh
```

Права на виконання також збережені в git (`100755`), тому після `git clone` скрипти
можна запускати одразу.

Скрипти перевірено в Ubuntu 24.04 LTS (WSL2, bash 5.2) від звичайного користувача `danylo`.
Усі скрипти проходять перевірку `shellcheck` без зауважень:

```bash
shellcheck *.sh
```

---

## Завдання 1. Перевірка дискового простору

**Умова:** перевірити використання дискового простору в кореневому розділі `/`. Якщо вільне
місце на будь-якому розділі менше 10 % (або іншого заданого порогу) - вивести попередження.
Використати `df`.

**Як працює:**

- поріг передається першим аргументом, за замовчуванням `10` (%); скрипт перевіряє, що це ціле число від 0 до 100;
- для кожного розділу викликається `df -P <точка монтування>`, з колонки `Use%` (`awk '{print $5}'`)
  береться відсоток зайнятого місця, вільне місце = `100 - Use%`;
- спочатку перевіряється корінь `/`, потім усі інші розділи зі списку `df -P` (крім службових `tmpfs`/`devtmpfs`);
- якщо вільного місця менше порогу - виводиться `WARNING`, скрипт завершується з кодом `2`
  (зручно для використання в cron або інших скриптах); якщо все добре - код `0`.

**Запуск:**

```bash
./task1-disk-space.sh        # поріг 10%
./task1-disk-space.sh 5      # поріг 5%
```

**Приклад виводу.** Для перевірки попередження в тестовій системі був змонтований невеликий
розділ `/data`, заповнений на 94 %:

```text
$ df -h
Filesystem      Size  Used Avail Use% Mounted on
/dev/loop0      3.9G  502M  3.2G  14% /
/dev/loop1       56M   49M  3.5M  94% /data
$ ./task1-disk-space.sh
Disk space check, threshold: 10% free
Root partition:
OK: / (/dev/loop0): 14% used, 86% free
Other partitions:
WARNING: low disk space on /data (/dev/loop1): 6% free, threshold 10%
Result: 1 partition(s) below 10% free space
(exit code: 2)
$ ./task1-disk-space.sh 5
Disk space check, threshold: 5% free
Root partition:
OK: / (/dev/loop0): 14% used, 86% free
Other partitions:
OK: /data (/dev/loop1): 94% used, 6% free
Result: all partitions have enough free space
(exit code: 0)
$ ./task1-disk-space.sh abc
Error: threshold must be an integer from 0 to 100
Usage: ./task1-disk-space.sh [threshold_percent]
(exit code: 1)
```

---

## Завдання 2. Кількість файлів з певним розширенням

**Умова:** скрипт приймає два аргументи - шлях до директорії та розширення файлу - і виводить
`Directory [path] has [N] files with extension .[ext].`

**Як працює:**

- перевіряє, що передано рівно два аргументи і що директорія існує;
- розширення можна передати як `txt`, так і `.txt` (крапка на початку прибирається через `${2#.}`);
- файли шукає `find "$dir" -maxdepth 1 -type f -name "*.$ext"`, кількість рахує `wc -l`;
- рахуються лише файли в самій директорії (без піддиректорій), пошук чутливий до регістру
  (`notes.TXT` не рахується як `.txt`).

**Запуск:**

```bash
./task2-count-files.sh <директорія> <розширення>
./task2-count-files.sh /var/log log
```

**Приклад виводу:**

```text
$ ls -R ~/test-dir
/home/danylo/test-dir:
a.txt
app.log
b.txt
notes.TXT
run.sh
sub

/home/danylo/test-dir/sub:
c.txt
$ ./task2-count-files.sh /home/danylo/test-dir txt
Directory /home/danylo/test-dir has 2 files with extension .txt.
$ ./task2-count-files.sh /home/danylo/test-dir .sh
Directory /home/danylo/test-dir has 1 files with extension .sh.
$ ./task2-count-files.sh /etc conf
Directory /etc has 15 files with extension .conf.
$ ./task2-count-files.sh /var/log log
Directory /var/log has 3 files with extension .log.
$ ./task2-count-files.sh /no/such/dir txt
Error: directory '/no/such/dir' does not exist
(exit code: 1)
$ ./task2-count-files.sh /etc
Usage: ./task2-count-files.sh <directory> <extension>
Example: ./task2-count-files.sh /var/log log
(exit code: 1)
```

---

## Завдання 3. Директорія з поточною датою

**Умова:** створити в поточному робочому каталозі директорію з іменем у форматі `YYYY-MM-DD`
(команда `date`). Якщо така директорія вже існує - вивести `Directory exists: [dirname]`.

**Як працює:**

- ім'я формується командою `date +%Y-%m-%d`;
- `[ -d "$dirname" ]` - директорія вже є, виводиться `Directory exists: ...`;
- якщо з таким іменем існує не директорія, а файл - виводиться помилка (код `1`);
- інакше директорія створюється через `mkdir` в поточному каталозі (`pwd`).

**Запуск** (директорія створюється там, звідки запущено скрипт):

```bash
cd ~/logs
~/devops-lab1-bash/task3-date-dir.sh
```

**Приклад виводу** (перший запуск створює директорію, другий - знаходить її):

```text
$ date +%Y-%m-%d
2026-11-22
$ ls -l
total 0
$ /home/danylo/devops-lab1-bash/task3-date-dir.sh
Directory created: /home/danylo/logs/2026-11-22
$ ls -l
total 4
drwxrwxr-x 2 danylo danylo 4096 Nov 22 17:37 2026-11-22
$ /home/danylo/devops-lab1-bash/task3-date-dir.sh
Directory exists: 2026-11-22
```

---

## Завдання 4. Діагностика системи

**Умова:** вивести ім'я хоста, IP-адреси та назви інтерфейсів (`ip address`, `grep`, `awk`),
версію ядра (`uname -r`), час роботи системи (`uptime`), поточного користувача (`whoami`).

**Як працює:**

- `hostname` - ім'я хоста;
- `ip -o address show` виводить кожну адресу одним рядком, `grep -E ' inet6? '` залишає рядки
  з IPv4/IPv6 адресами, `awk` друкує назву інтерфейсу, тип адреси та саму адресу;
- `uname -r` - версія ядра;
- `uptime -p` - час роботи у зручному вигляді, `uptime` - повний рядок з навантаженням;
- `whoami` - поточний користувач.

**Запуск:**

```bash
./task4-system-info.sh
```

**Приклад виводу:**

```text
$ ./task4-system-info.sh
===== System diagnostics =====
Hostname: dxcv
IP addresses:
  lo           inet   127.0.0.1/8
  lo           inet   10.255.255.254/32
  lo           inet6  ::1/128
  eth0         inet   172.30.29.171/20
  eth0         inet6  fe80::215:5dff:fe57:5e7c/64
Kernel version: 6.18.58.1-microsoft-standard-WSL2
Uptime: up 5 minutes
Uptime (full):  17:37:56 up 5 min,  0 user,  load average: 0.00, 0.00, 0.00
Current user: danylo
```

## Корисні посилання

- https://acode.com.ua/bash-in-linux/
- https://linuxconfig.org/bash-scripting-tutorial
