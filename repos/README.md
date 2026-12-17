# Каталог проектов

Пути ниже проверены локально 14 ноября 2026 года. Это навигационные указатели,
а не утверждение, что все копии активны или синхронизированы с удалённым origin.
Перед работой сверяй каталог на диске, `git remote -v`, текущую ветку,
`git status` и инструкции проекта. Не читай секреты и не клонируй отсутствующий
проект, пока он не нужен задаче.

## Основные проекты

- **agent-home** (общие навыки и правила): `/home/bah/agent-home` — текущий Home
  Repo. Общие навыки лежат в `skills/`, глобальные правила — `memory/AGENTS.md`.
- **Amnesia** (исследование контекста и памяти агентов):
  `/home/bah/Documents/Codex/Amnesia` — origin
  `https://github.com/Lunat1t/Amnesia.git`. Сначала прочитай его `AGENTS.md`,
  устав и карту источников.
- **Galaxy** (отдельный прежний проект): `/home/bah/Galaxy` — origin
  `https://github.com/Lunat1t/GalaxyOS.git`. Состояние рабочей копии может быть
  неполным; проверь `git status` и проектные правила.
- **GalaxyHub** (база знаний и приложение): `/home/bah/GalaxyHub` — origin
  `git@github.com:Lunat1t/GalaxyHub.git`. Прочитай `AGENTS.md` и используй
  `galaxyhub_knowledge` для вопросов по индексированным материалам.
- **TLC / Socer Web** (образовательный веб-проект):
  `/home/bah/Documents/ChatGPT/Robots/socer-web` — origin
  `git@github.com:Lunat1t/TLC.git`. Не путать с LEGO-роботом Socer.
- **Asylnur** (управление пожарным роботом): `/home/bah/Asylnur` — origin
  `https://github.com/Lunat1t/Asylnur.git`. Перед изменениями прочитай его
  `AGENTS.md`; проектная копия может содержать локальные изменения.
- **Asylnur2** (детская казахская история и рисование): `/home/bah/Asylnur2` —
  локальная папка проекта; Git origin при проверке не обнаружен. Сверяй текущие
  файлы, публикацию и состояние отдельно.
- **Socer robot** (SPIKE Prime): `/home/bah/Robots/Socer` — origin
  `https://github.com/Lunat1t/SpikeSocer.git`. Это предпочтительная локальная
  копия; `/home/bah/Socer` — отдельный дубликат того же origin, не переключайся
  на него автоматически.
- **Solar** (переносимый инструментарий разработки): `/home/bah/Solar` — origin
  `git@github.com:Lunat1t/Solar.git`. Прочитай `AGENTS.md` и следуй проверкам
  проекта.
- **ReelMimic** (локальная студия генерации видео):
  `/home/bah/Documents/ChatGPT/Robots/reelmimic` — origin
  `https://github.com/edenfunf/reelmimic.git`. Прочитай `AGENTS.md` и `CLAUDE.md`;
  пользовательские проекты и ключи остаются вне Git.
- **agent-desktop** (Rust CLI и библиотека):
  `/home/bah/Documents/Codex/agent-desktop` — origin
  `https://github.com/vercel-labs/agent-desktop.git`. Другая копия находится в
  `/home/bah/Resume/agent-desktop`; используй основную, пока задача явно не
  указывает на вторую.

## Другие локальные проекты и копии

- **Modern Web Guidance** (руководства по современным веб-технологиям от
  Google Chrome): `/home/bah/modern-web-guidance-src` — origin
  `https://github.com/GoogleChrome/modern-web-guidance-src.git`.
- **LEGO SOCER** (SPIKE Prime, другая реализация): `/home/bah/Socer` — тот же
  origin `https://github.com/Lunat1t/SpikeSocer.git`, что и `/home/bah/Robots/Socer`.
  Это отдельная рабочая копия; проверь обе, если задача касается синхронизации.
- **BOOMERANG-FU-2** (внешний репозиторий):
  `/home/bah/Documents/ChatGPT/Robots/BOOMERANG-FU-2` — origin
  `https://github.com/GenniusXu/BOOMERANG-FU-2.git`. Не возобновляй эксперимент
  без нового запроса пользователя.
- **Antigravity workspace `eager-kepler`**:
  `/home/bah/Documents/antigravity/eager-kepler` — локальный репозиторий без origin.
- **Antigravity workspace `serene-meitner`**:
  `/home/bah/Documents/antigravity/serene-meitner` — локальный репозиторий без origin.
- **Amnesia working copy**: `/home/bah/Documents/ChatGPT/Amnesia` — локальная
  копия без настроенного origin, рядом существует основная копия в
  `/home/bah/Documents/Codex/Amnesia`; используй последнюю для актуальных задач.
- **Labs / lab4mazhenovtest**: `/home/bah/Labs/lab4mazhenovtest` — origin
  `https://github.com/danieeelmazhenov-boop/lab4mazhenovtest.git`.
- **Labs / lab5test**: `/home/bah/Labs/lab5test` — origin
  `https://github.com/danieeelmazhenov-boop/lab5test.git`.
- **Labs / student-cloud calculator**: `/home/bah/Labs/student-cloud/calculator` —
  origin не настроен.
- **Esp** (локальная папка проекта): `/home/bah/Esp` — общая папка, не Git-корень;
  найди нужный проект внутри неё перед работой.

## Не считать пользовательскими проектами

В каталог намеренно не включены кэши (`~/.codex`, `~/.cache`, `~/.local/share`),
загрузки и временные контекстные копии зависимостей/публичных репозиториев.
Например, Django, Flask и Requests под `~/Downloads/*contextbench/` — данные
эксперимента, а не репозитории для обычной разработки.
