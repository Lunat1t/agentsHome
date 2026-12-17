# Архив скиллов (`skills-archive`)

Скиллы, перенесённые сюда, не попадают в `skills/` (и в контекст агентов при `sync.sh`), но сохранены полностью и обратимо.

Чтобы вернуть любой скилл в работу:

```bash
mv /home/bah/agent-home/skills-archive/<name> /home/bah/agent-home/skills/
/home/bah/agent-home/scripts/sync.sh
```

## Причины переноса (2026-11-23)

- **Неустановленные / устаревшие зависимости:**
  - `jev-desktop` — требует `TYPESAFE_API_KEY` и локальный клон `scripts/jev/`; заменён глобальным `agent-desktop`.
  - `sand3d` — требует Blender (`blender`) и Python-пакет `sand3d` (не установлены).
  - `galaxy-idea-tournament` — узкоспециализированный турнир из 8 агентов под архивный проект Galaxy.
- **Узкопрофильный UX/3D/видео/генеративный стек (вне текущих задач команды):**
  - `character-design-continuity`, `character-design-fal`, `character-design-omer`, `visual-identity`
  - `cinecode`, `stageshow`, `hallmark`, `interactive-web-build`
  - `gsap-performance`, `gsap-react`, `gsap-scrolltrigger`, `cinematic-gsap-lenis-motion-system`
  - `threejs-animation`, `threejs-fundamentals`, `threejs-interaction`, `threejs-react-three-fiber`
