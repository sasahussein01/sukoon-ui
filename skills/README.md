# Sukoon Skills Catalog — كتالوج مهارات سكون

Embedded 2026-12-26 (v69). Every pack below is an **unmodified upstream copy**
with its LICENSE preserved and a `SOURCE.md` (source URL, commit, stars).
Only permissive licenses (MIT / Apache-2.0 / BSD-3-Clause) are embedded.
No-license or unclear-license skills are **link-only** (bottom), never copied.

## Reading order — ترتيب القراءة الإلزامي

Before building any app with Sukoon, an AI agent MUST read, in order:

1. `SUKOON_AGENT_PLAYBOOK.md` (this folder) — how all skills combine with Sukoon identity.
2. `../DESIGN.md` — Sukoon tokens + rationale (google-design-md format).
3. **Plan**: `superpowers/brainstorming` → `mattpocock/grilling` (or `grill-with-docs`) → `superpowers/writing-plans`.
4. **Design**: `design-director-pro/SKILL.md` + anti-slop-deep + audit + pre-ship; `hallmark/SKILL.md`.
5. **Build**: `addyosmani/frontend-ui-engineering`, `flutter-official/*`, `dart-official/*` as relevant.
6. **Verify**: `superpowers/test-driven-development`, `superpowers/systematic-debugging`,
   `superpowers/verification-before-completion`, `addyosmani/code-review-and-quality`.
7. **Anti-slop gate**: design-director-pro audit score **≤ 5/30** + hallmark floor checks. No ship above the gate.

## Embedded packs

| Pack | Source | Stars (Dec 2026) | License | When to read |
|---|---|---|---|---|
| design-director-pro | user-supplied, vendor inside | — | per-vendor (see folder) | Always, before any UI. Anti-slop core |
| superpowers (8 skills) | github.com/obra/superpowers | ~344k | MIT | Brainstorm → plan → TDD → debug → verify |
| mattpocock (8 skills) | github.com/mattpocock/skills | ~357k | MIT | Grilling requirements, domain model, spec, implement, code-review |
| addyosmani (8 skills) | github.com/addyosmani/agent-skills | ~127k | MIT | Spec, frontend engineering, a11y, performance, shipping |
| hallmark | github.com/Nutlope/hallmark | ~73k | MIT | Anti-AI-slop design gates, refuses AI-generated look |
| flutter-official (7 skills) | github.com/flutter/agent-plugins | official | BSD-3-Clause | Architecture, responsive, layout fixes, tests, routing, l10n |
| dart-official (3 skills) | github.com/dart-lang/skills | official | BSD-3-Clause | Static analysis, runtime errors, unit tests |
| google-design-md | github.com/google-labs-code/design.md | ~30k | Apache-2.0 | DESIGN.md token format spec (reference) |

## Already inside design-director-pro/vendor (dedupe — do not re-copy)

frontend-design (anthropics/skills, Apache-2.0, ~212k stars, ~1.3M installs),
impeccable (Apache-2.0), taste-skill (MIT), ui-ux-pro-max (MIT),
emil-kowalski animation (MIT), awesome-design-md (MIT).
Read them at `design-director-pro/references/vendor/`.

## Link-only (license unclear / no LICENSE file — NOT embedded)

| Skill | Source | Why link-only |
|---|---|---|
| web-design-guidelines, react-best-practices | github.com/vercel-labs/agent-skills (~36k stars, ~1M installs) | MIT stated in README/frontmatter but **no LICENSE file** in repo; redistribution terms not formal. Install upstream: `npx skills add vercel-labs/agent-skills` |
| find-skills | github.com/vercel-labs/skills (~4.9M installs) | Discovery tool, not needed offline inside the library; install upstream |
| design-mobile-apps | designed-by-ai/skills (~2M installs) | License not verified permissive at embed time; link via skills.sh |

Popularity figures: skills.sh leaderboard + GitHub, December 2026 snapshots.
Stars/installs measure adoption, not quality; selection above weights
relevance to calm app design + end-to-end program building.

## sukoon-composition (v71, original)

`skills/sukoon-composition/SKILL.md` — Peek-grade composition in Sukoon identity: animated hero, full `SukoonHeroFlow` with states, dialog v2, `SukoonCompositionAuditV2` thresholds, screenshot critique loop. Mandatory before home/landing/flagship screens, after design-director-pro in reading order.


## Design intelligence (v71) — read the pattern library first

Before designing any screen: `skills/sukoon-patterns/SKILL.md` +
`skills/sukoon-patterns/references/` per app type (finance, music,
agent, tracking, dialog, wallet). 90/9/1 color law, locked rhythm,
decision trees, mandatory screenshot critique (redesign > 5/30),
build from intelligence primitives (`SukoonRhythmScaffold`,
`SukoonAccentGuard`, shelves/dock/tool tree), and gate with
`python3 tool/slop_code_checker.py <dart files>`.

## v73 expansion — 14 more packs, 184 skills (embedded 2026-12-28)

Same license gate: permissive only (MIT/Apache-2.0), unmodified
skill files, LICENSE + SOURCE.md (upstream + commit) in each pack.
Images/binaries/.git excluded. Read the pack that matches the task:

| Pack | Upstream | License | Skills | When to read |
|---|---|---|---|---|
| android-official | github.com/android/skills | Apache-2.0 | 46 | Android/Compose, edge-to-edge, performance, Play |
| firebase-official | github.com/firebase/agent-skills | Apache-2.0 | 15 | Firebase auth/firestore/rules/crashlytics |
| supabase-official | github.com/supabase/agent-skills | MIT | 2 | Supabase + Postgres best practices |
| cloudflare-official | github.com/cloudflare/skills | Apache-2.0 | 25 | Workers, web-perf, durable objects |
| cloudflare-security-audit | github.com/cloudflare/security-audit-skill | MIT | 1 | Security audit workflow |
| expo-official | github.com/expo/skills | MIT | 23 | Expo/React Native mobile |
| callstack-mobile | github.com/callstackincubator/agent-skills | MIT | 9 | React Native best practices/upgrades |
| mobile-agent-skills | github.com/leotyndale/mobile-agent-skills | MIT | 10 | Flutter audit, crash triage, release readiness |
| ios-agent-skills | github.com/koshkinvv/ios-agent-skills | MIT | 9 | iOS/SwiftUI |
| anti-slop-extra | github.com/miqdadbadjuber/anti-slop | MIT | 7 | Extra anti-slop UI/layout/copy checks |
| flutter-mobile-dev | github.com/shammarafzal/claude-flutter-mobile-app-development-skill | MIT | 1 | Flutter app development |
| playwright-skill | github.com/lackeyjb/playwright-skill | MIT | 1 | Browser testing |
| prisma-official | github.com/prisma/skills | MIT | 11 | Prisma/Postgres |
| context-engineering | github.com/muratcankoylan/Agent-Skills-for-Context-Engineering | MIT | 24 | Context/memory for agents |

Link-only (not copied): openai/skills, browserbase/skills,
clerk/skills (no root LICENSE file), trailofbits/skills
(CC-BY-SA, not permissive), anthropics/skills beyond the
frontend-design already vendored in design-director-pro
(per-skill licenses), vercel-labs/agent-skills (as before).
