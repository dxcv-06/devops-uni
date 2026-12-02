# Лабораторна робота 2 — налаштування локальної ОС Linux за допомогою Ansible

Курс DevOps, ХНУРЕ. Виконав: Ткачов Данило, група ІСТ-23-1.

Проєкт `ansible-local/`: одна команда `ansible-playbook local.yml -K` перетворює свіжу Ubuntu 24.04
(WSL2) на налаштовану робочу станцію. Ansible працює з тією ж машиною через `ansible_connection=local`.

| Етап | Що налаштовано | Коміт |
|---|---|---|
| 4 | перший playbook (утиліти, `~/projects`) | `first local playbook` |
| 5.1 | hostname `ws-tkachov`, часовий пояс Europe/Kyiv, локаль uk_UA.UTF-8 | `5.1: ...` |
| 5.2 | safe upgrade, базові пакети, видалення telnet/ftp, unattended-upgrades | `5.2: ...` |
| 5.3 | `~/.ssh` (0700), ключ ed25519, `~/.ssh/config` з шаблону | `5.3: ...` |
| 5.4 | nginx: сайт `dev` на `127.0.0.1:8080`, handler `Reload nginx`, перевірка `uri` | `5.4: ...` |
| 5.5–5.7 | теки розробника, git config, `~/.bash_aliases`, бекап-скрипт + cron | `5.5-5.7: ...` |
| 5.8 | файрвол ufw: вхідні заборонено, вихідні дозволено | `5.8: ...` |

Задач 5.5–5.8 у тексті методички немає (є лише 5.1–5.4), тому їх виконано за змінними
(`dev_dirs`, `shell_aliases`, `git_user_*`) і шаблонами (`bash_aliases.j2`, `backup-home.sh.j2`) зі
структури проєкту, а файрвол — за перевіркою `ufw status` у `before.txt`.

Матеріали для звіту — у [`docs/`](docs/): `ansible --version` і `ansible-inventory --graph`,
стан системи до і після (`before.txt`, `after.txt`), вивід першого і повторного запуску кожного етапу
(`docs/runs/`, у повторних запусках `changed=0`).
