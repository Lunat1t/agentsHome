# agent-home

Один источник правды для агентских скилов и глобальной памяти. Codex, OpenCode и Antigravity читают одни и те же файлы через симлинки, поэтому скил правится в одном месте.

## Структура

```
agent-home/
├── skills/<name>/SKILL.md     # все скилы (папка = name в frontmatter)
├── memory/AGENTS.md           # глобальные правила для всех агентов
├── scripts/sync.sh            # пересобрать симлинки (новая машина, после переезда)
└── container/                 # изолированное окружение с теми же скилами
```

## Как это подключено

| Инструмент | Скилы | Глобальные правила |
|---|---|---|
| Codex | `~/.codex/skills` → `agent-home/skills` | `~/.codex/AGENTS.md` → `memory/AGENTS.md` |
| OpenCode | `~/.agents/skills` → `agent-home/skills` | `~/.config/opencode/AGENTS.md` → `memory/AGENTS.md` |
| Antigravity | `~/.gemini/config/skills` → `agent-home/skills` | `~/.gemini/config/AGENTS.md` → `memory/AGENTS.md` |

Проектные скилы лежат в `<project>/.agents/skills/` — этот путь понимают все три инструмента, поэтому дублировать их в `agent-home` не нужно.

`specify init --integration codex` кладёт `speckit-*` в проект, но глобальные копии уже есть здесь, так что команды видны из любого каталога.

## Добавить скил

```bash
mkdir -p ~/agent-home/skills/my-skill
$EDITOR ~/agent-home/skills/my-skill/SKILL.md
```

Минимум:

```markdown
---
name: my-skill
description: Когда и зачем использовать этот скил (1–1024 символа)
---
Инструкции.
```

`name` обязан совпадать с именем папки, иначе OpenCode скил не загрузит. Новый скил появляется у агентов со следующего сообщения — перезапуск не нужен.

## Проверка

```bash
~/agent-home/scripts/sync.sh          # идемпотентно, только симлинки
find ~/agent-home/skills -maxdepth 2 -name SKILL.md | wc -l
```

## Spec Kit в новом проекте

```bash
~/agent-home/scripts/specify-init.sh ~/path/to/project
```

Создаёт `.specify/` (шаблоны, скрипты, конституция) и не плодит копии скилов: `speckit-*` читаются глобально из `~/.codex/skills`.

## Слэш-команды OpenCode

```bash
~/agent-home/scripts/opencode-commands.sh
```

Генерирует `~/.config/opencode/commands/speckit.*.md` из установленного `specify`, поэтому команды `/speckit.specify`, `/speckit.plan` и остальные доступны в любом проекте. Скрипт идемпотентен — перезапускай после обновления spec-kit.

## Docker / Podman

Скилы — это markdown, который агент читает с диска. Контейнер сам по себе не делает их «общими» и не защищает: он нужен для двух других вещей.

1. **Изолированный запуск агента** — `container/run.sh` собирает образ и монтирует `agent-home` внутрь только для чтения:

   ```bash
   ~/agent-home/container/run.sh ~/Labs
   ```

   Внутри entrypoint создаёт те же симлинки для Codex/OpenCode/Antigravity. Проект монтируется в `/work`.

2. **Скилы с инструментами** — сканеры, генераторы картинок и прочее ставятся в отдельные образы, а `SKILL.md` вызывает их через `podman run --rm ...`. Так версия инструмента фиксируется, а хост не засоряется.

`docker` на этой машине требует root (пользователь не в группе `docker`), поэтому `run.sh` по умолчанию берёт rootless `podman`. Если нужен именно docker: `sudo usermod -aG docker $USER` и перелогин.

## Память

- `memory/AGENTS.md` — общие правила: читается каждым агентом в каждой сессии, поэтому держи его коротким.
- `<project>/AGENTS.md` — правила проекта, приоритетнее глобальных в OpenCode и Codex.
- `.specify/memory/constitution.md` — принципы конкретного проекта Spec Kit.
- `@/path/file.md` внутри `AGENTS.md` — Codex подставляет файл целиком; OpenCode такие ссылки не раскрывает, для него используй `instructions` в `opencode.json`.

## Бэкап

Перед первой перестройкой скилы и старый `AGENTS.md` сохранены в `/tmp/opencode/backup/`. Репозиторий версионируется git — коммить изменения после правок.
