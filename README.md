# agent-home

Один источник правды для агентских скилов и глобальной памяти, а также Home Repo для работы сразу с несколькими проектами. Claude Code, Codex, OpenCode и Antigravity читают одни и те же файлы через симлинки, поэтому скил правится в одном месте. Запускай агента отсюда для общепользовательских и кросс-проектных задач; навигация и правила перехода в проекты собраны в [AGENTS.md](AGENTS.md) и [каталоге репозиториев](repos/README.md).

## Структура

```
agent-home/
├── AGENTS.md                 # точка входа и правила навигации по проектам
├── agents/codex/*.toml       # профили специализированных агентов Codex
├── skills/<name>/SKILL.md     # все скилы (папка = name в frontmatter)
├── memory/AGENTS.md           # глобальные правила для всех агентов
├── repos/README.md            # локальные проекты, пути и оговорки
├── team/<агент>/README.md     # общие рабочие папки 7 ботов Codync
├── scripts/sync.sh            # пересобрать симлинки (новая машина, после переезда)
└── container/                 # изолированное окружение с теми же скилами
```

## Как это подключено

| Инструмент | Скилы | Глобальные правила |
|---|---|---|
| Claude Code | `~/.claude/skills/<name>` → `agent-home/skills/<name>` | `~/.claude/CLAUDE.md` → `memory/claude-global.md` (копия без Codex-импортов) |
| Codex | `~/.codex/skills` → `agent-home/skills` | `~/.codex/AGENTS.md` → `memory/AGENTS.md` |
| OpenCode | `~/.agents/skills` → `agent-home/skills` | `~/.config/opencode/AGENTS.md` → `memory/AGENTS.md` |
| Antigravity | `~/.gemini/config/skills` → `agent-home/skills` | `~/.gemini/config/AGENTS.md` → `memory/AGENTS.md` |

Проектные скилы лежат в `<project>/.agents/skills/` — этот путь понимают все три инструмента, поэтому дублировать их в `agent-home` не нужно.

`specify init --integration codex` кладёт `speckit-*` в проект, но глобальные копии уже есть здесь, так что команды видны из любого каталога.

### Claude Code

`scripts/sync.sh` создаёт отдельную ссылку на каждый скил, агента (`~/.claude/agents/`) и команду (`~/.claude/commands/`), потому что в `~/.claude` есть и чужие файлы. Если там уже лежит настоящая папка с тем же именем, скрипт её не трогает и пишет `skip`.

- После добавления или удаления скила, команды или профиля агента запусти `sync.sh` и открой новую сессию.
- Субагенты в `agents/claude/` генерируются из `agents/codex/*.toml` (`scripts/claude-agents.py`); правь TOML.
- Проектные скилы Claude Code читает из `<project>/.claude/skills/`.
- Корневой `CLAUDE.md` подключает `AGENTS.md`.
- Глобальные правила Claude Code — `memory/claude-global.md`: `sync.sh` собирает его из `memory/AGENTS.md`, убирая строки `@…/.codex/…`. Правь `AGENTS.md` и запускай `sync.sh`.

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

`name` обязан совпадать с именем папки, иначе OpenCode скил не загрузит. У Codex, OpenCode и Antigravity новый скил появляется со следующего сообщения; для Claude Code сначала запусти `scripts/sync.sh`.

## Скилы доступности (AccessLint)

Пять скилов `accessibility-*` взяты из [AccessLint/skills](https://github.com/AccessLint/skills) (MIT, коммит `1e5d8da`): проверка веб-страниц по WCAG 2.2. Источник и локальные правки указаны в `LICENSE.txt` каждого скила.

| Скил | Для чего |
|---|---|
| `accessibility-scan` | автоматическая проверка одной страницы движком правил |
| `accessibility-inspect` | ручные проверки: клавиатура, фокус, имена, зум, reflow |
| `accessibility-audit` | аудит сайта по WCAG-EM с отчётом о соответствии |
| `accessibility-fix` | исправить найденное и перепроверить |
| `accessibility-diff` | какие проблемы добавило или убрало изменение |

Скилы запускают пакеты AccessLint из npm через `npx` (`@accesslint/chrome`, `@accesslint/cli`), поэтому нужны Node.js и Chrome. `accessibility-fix` и `accessibility-audit` также используют MCP-сервер AccessLint, а `accessibility-inspect` — браузерный MCP. Один раз на машине:

```bash
claude mcp add --scope user accesslint -- npx -y @accesslint/mcp@latest
claude mcp add --scope user chrome-devtools -- npx -y chrome-devtools-mcp@latest
```

Пример из любого проекта: «Проверь доступность http://localhost:3000 через accessibility-scan».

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

Генерирует `~/.config/opencode/commands/speckit.*.md` из установленного `specify` и копирует общие команды из `agent-home/commands/`. Доступны `/speckit.*`, `/project`, `/cross-repo` и `/home-add`. Скрипт идемпотентен — перезапускай после обновления Spec Kit или изменения команд Home Repo.

Минимальные команды Home Repo:

- `/project <проект> <задача>` — работа в одном проекте с чтением его инструкций.
- `/cross-repo <задача>` — координированная работа в нескольких репозиториях.
- `/home-add <что добавить>` — добавить общий навык, правило, документ или инструмент.

## Home Repo в Codex

Используй Skills вместо custom prompts. Вызови нужный навык через `$`:

- `$home-project` — задача в одном проекте.
- `$home-cross-repo` — задача между несколькими репозиториями.
- `$home-add` — добавить навык, правило, документ или инструмент в Home Repo.

Исходники навыков лежат в `skills/`; общие симлинки делают их доступными Codex, OpenCode и Antigravity.

Проект может оставаться в своей текущей папке Codex. Для работы в нём открой его чат и укажи `$home-project` или `$development-orchestrator` с задачей. В каталог `repos/README.md` добавляй проект, если хочешь быстро находить его из Home Repo в будущих задачах.

## Агенты Codex

Профили лежат в [`agents/codex/`](agents/codex/README.md), а `scripts/sync.sh` связывает их с `~/.codex/agents/`. Это роли для отдельных задач внутри сессии, а не постоянно запущенные процессы. У каждой роли узкая зона ответственности и ожидаемый результат; запускать всех сразу не требуется. Профили наследуют модель, права и подключённые инструменты родительской сессии. После добавления профиля открой новую сессию Codex, чтобы список ролей обновился.

## Оркестрация сложной разработки

Навык [`development-orchestrator`](skills/development-orchestrator/SKILL.md) задаёт работу главного агента: при каждом вызове составить качественный промпт, разложить запрос на цели и зависимые результаты, записать brief и критерии приёмки, а затем назначить профильным агентам только полезные независимые задания. Главный агент собирает изменения и проверяет полный сценарий. Протокол и шаблоны brief/checkpoint лежат в [`orchestration/`](orchestration/playbook.md). Локальные brief, задания и checkpoint хранятся в `.agent-runs/` и не попадают в Git.

Пример: `$development-orchestrator Согласуй API между TLC и роботом Socer, реализуй изменения, проверь оба проекта и дай отчёт по рискам.` Главный агент выбирает нужные роли по задаче; каждый специалист получает собственный контракт и возвращает доказательства результата.

## Docker / Podman

Скилы — это markdown, который агент читает с диска. Контейнер сам по себе не делает их «общими» и не защищает: он нужен для двух других вещей.

1. **Изолированный запуск агента** — `container/run.sh` собирает образ и монтирует `agent-home` внутрь только для чтения:

   ```bash
   ~/agent-home/container/run.sh ~/Labs
   ```

   Внутри entrypoint создаёт те же симлинки для Codex/OpenCode/Antigravity. Проект монтируется в `/work`.

2. **Скилы с инструментами** — сканеры, генераторы картинок и прочее ставятся в отдельные образы, а `SKILL.md` вызывает их через `podman run --rm ...`. Так версия инструмента фиксируется, а хост не засоряется.

`docker` на этой машине требует root (пользователь не в группе `docker`), поэтому `run.sh` по умолчанию берёт rootless `podman`. Если нужен именно docker: `sudo usermod -aG docker $USER` и перелогин.

## Рабочие места команды (`team/`)

Для 7 ботов Codync (`sun`, `mercury`, `venera`, `mars`, `terra`, `neptun`, `shadow`) в каталоге [`team/`](team/README.md) заведены общие рабочие папки `team/<агент>/`. Личные `cwd`/`workspace` каждого бота в Codync сохраняются для черновиков и локальных логов, чтобы автокоммиты не конфликтовали; в `team/<агент>/` хранятся общие заметки, спецификации, чек-листы, передачи и итоги работы для команды.

## Память

- `memory/AGENTS.md` — общие правила: читается каждым агентом в каждой сессии, поэтому держи его коротким.
- `<project>/AGENTS.md` — правила проекта, приоритетнее глобальных в OpenCode и Codex.
- `.specify/memory/constitution.md` — принципы конкретного проекта Spec Kit.
- `@/path/file.md` внутри `AGENTS.md` — Codex подставляет файл целиком; OpenCode такие ссылки не раскрывает, для него используй `instructions` в `opencode.json`.

## Бэкап

Перед первой перестройкой скилы и старый `AGENTS.md` сохранены в `/tmp/opencode/backup/`. Репозиторий версионируется git — коммить изменения после правок.
