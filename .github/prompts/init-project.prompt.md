---
mode: agent
description: Повний сценарій створення проєкту
---
# /init-project

Застосувати skill `init-project` і виконати його кроки послідовно.

1. `/git-init`
2. `/create-project`
3. `/create-build`
4. `/create-actions`
5. `/check`

Кроки виконуються лише послідовно. Якщо крок не пройшов перевірку – сценарій зупиняється, а користувач бачить причину. Підсумок записується в docs/ai-log.md.
