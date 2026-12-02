# Лабораторна робота 2 — налаштування локальної ОС Linux за допомогою Ansible

Курс DevOps, ХНУРЕ. Виконав: Ткачов Данило, група ІСТ-23-1.

Проєкт `ansible-local/`: після перевстановлення системи одна команда

```bash
ansible-playbook local.yml -K
```

повертає Ubuntu до потрібного стану. Ansible керує тією ж машиною, на якій запущений,
через `ansible_connection=local`, без SSH.

Середовище: Ubuntu 24.04.5 LTS у WSL2 (systemd увімкнено), Ansible core 2.21 з офіційного PPA
(варіант А методички), ansible-lint 26.11 через pipx.

## Структура

```
lab2-ansible/                   # = ~/ansible-local
├── ansible.cfg                 # inventory, interpreter_python, become_method = sudo
├── inventory.ini               # [local] localhost ansible_connection=local
├── requirements.yml            # community.general, community.crypto, ansible.posix
├── local.yml                   # playbook: розділ 4 і задачі 5.1–5.8, handler Reload nginx
├── group_vars/
│   └── local.yml               # усі змінні проєкту
├── templates/
│   ├── ssh_config.j2           # ~/.ssh/config (5.3)
│   ├── nginx_dev.conf.j2       # сайт dev: listen 127.0.0.1:8080 (5.4)
│   ├── index.html.j2           # сторінка з ПІБ (5.4)
│   ├── bash_aliases.j2         # ~/.bash_aliases (5.6)
│   └── backup-home.sh.j2       # скрипт бекапу (5.7)
└── docs/                       # матеріали звіту (див. нижче)
```

## Що робить playbook

| Задача | Що налаштовано | Модулі | become |
|---|---|---|---|
| 4 | утиліти htop/curl/git/vim, каталог `~/projects` | `apt`, `file`, `debug` | частково |
| 5.1 | hostname `ws-tkachov` + `127.0.1.1` у `/etc/hosts`, часовий пояс Europe/Kyiv, локаль uk_UA.UTF-8 | `hostname`, `lineinfile`, `community.general.timezone`, `community.general.locale_gen` | так |
| 5.2 | `upgrade: safe`, `base_packages` однією задачею, видалення telnet/ftp, служба unattended-upgrades | `apt`, `service` | так |
| 5.3 | `~/.ssh` (0700), ключ `id_ed25519` (не перезаписується), `~/.ssh/config` (0600), публічний ключ через `register` + `debug` | `community.crypto.openssh_keypair`, `template` | ні |
| 5.4 | nginx, вимкнений сайт default, `/var/www/dev` (власник — користувач), сайт dev на `127.0.0.1:8080`, handler `Reload nginx`, перевірка `uri` (200) | `apt`, `file`, `template`, `service`, `uri` | так |
| 5.5 | каталоги `projects`, `bin`, `backups`; git `user.name`, `user.email`, `init.defaultBranch` | `file` + `loop`, `community.general.git_config` | ні |
| 5.6 | аліаси `ll`, `gs`, `update` у `~/.bash_aliases` | `template` | ні |
| 5.7 | `~/bin/backup-home.sh` (архів `~/projects` у `~/backups`, зберігає 7 останніх), cron щодня о 18:00 | `template`, `cron` | ні |
| 5.8 | ufw: вхідні заборонено, вихідні дозволено, файрвол увімкнено | `apt`, `community.general.ufw` | так |

Задачі змінюють систему з `become: true` лише там, де це потрібно, тому файли в домашньому
каталозі належать користувачу, а не root.

**Примітка до 5.5–5.8.** У тексті методички розписано лише задачі 5.1–5.4, хоча завдання згадує
«5.1–5.8». Тому 5.5–5.7 виконано за змінними (`dev_dirs`, `shell_aliases`, `git_user_*`) і
шаблонами (`bash_aliases.j2`, `backup-home.sh.j2`) з наведеної структури проєкту, а 5.8 — за
перевіркою `sudo ufw status`, яку методичка пропонує записати в `before.txt`.

**Особливість WSL.** WSL при кожному запуску перезаписує hostname і `/etc/hosts`, тому в 5.1 є
додаткова задача: вона записує `hostname` і `generateHosts = false` у `/etc/wsl.conf` (лише якщо
ядро — WSL). Після перезапуску WSL ім'я `ws-tkachov` зберігається.

## Запуск

```bash
ansible-galaxy collection install -r requirements.yml
ansible-playbook local.yml --syntax-check        # синтаксис
ansible-playbook local.yml --check --diff -K     # «сухий» прогін
ansible-playbook local.yml -K                    # реальний запуск
ansible-playbook local.yml -K                    # вдруге: changed=0
```

## Результати

### ansible --version і ansible-inventory --graph

[`docs/01-ansible-version-inventory.txt`](docs/01-ansible-version-inventory.txt):

```
ansible [core 2.21.5]
  config file = /home/dxcv/ansible-local/ansible.cfg
...
@all:
  |--@ungrouped:
  |--@local:
  |  |--localhost
```

### Стан системи до і після

| | До ([`before.txt`](docs/before.txt)) | Після ([`after.txt`](docs/after.txt)) |
|---|---|---|
| Static hostname | `dxcv` | `ws-tkachov` |
| Time zone | `Etc/UTC (UTC, +0000)` | `Europe/Kyiv (EET, +0200)` |
| `sudo ufw status` | `sudo: ufw: command not found` | `Status: active` |

### PLAY RECAP: перший і повторний запуск

Після кожної задачі playbook запускався двічі і робився коміт (`git log` у цій теці). Повний вивід
кожного запуску — у [`docs/runs/`](docs/runs/).

| Етап | Перший запуск | Повторний запуск |
|---|---|---|
| 4 | ok=4 changed=1 | ok=4 **changed=0** |
| 5.1 | ok=9 changed=5 | ok=9 **changed=0** |
| 5.2 | ok=13 changed=2 | ok=13 **changed=0** |
| 5.3 | ok=17 changed=3 | ok=17 **changed=0** |
| 5.4 | ok=27 changed=7 | ok=26 **changed=0** |
| 5.5–5.7 | ok=31 changed=5 | ok=31 **changed=0** |
| 5.8 | ok=34 changed=2 | ok=34 **changed=0** |

У всіх етапах `failed=0`, а повторний запуск нічого не змінює — playbook ідемпотентний. На етапі 5.4
у першому запуску на одну задачу більше (ok=27), бо спрацював handler `Reload nginx`; у повторному
запуску конфігурація не змінювалась і handler не викликався.

### Сторінка http://127.0.0.1:8080

![Сторінка dev-сайту](docs/page-8080.png)

Перевірка в самому playbook (задача 5.4, модуль `uri`):

```
TASK [Показати заголовок сторінки] *********
ok: [localhost] => {
    "msg": "<h1>ws-tkachov налаштовано через Ansible</h1>"
}
```

### ansible-lint

[`docs/ansible-lint.txt`](docs/ansible-lint.txt):

```
Passed: 0 failure(s), 0 warning(s) in 1 files processed of 1 encountered.
Last profile that met the validation criteria was 'production'.
```
