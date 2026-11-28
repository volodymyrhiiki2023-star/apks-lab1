---
name: init-project
description: "Повний сценарій створення проєкту"
disable-model-invocation: true
---
# /init-project

1. `/git-init`
2. `/create-project`
3. `/create-build`
4. `/create-actions`
5. `/check`

Кроки виконуються лише послідовно. Якщо крок не пройшов перевірку – сценарій зупиняється, а користувач бачить причину. Підсумок записується в docs/ai-log.md.
