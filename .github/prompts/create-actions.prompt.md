---
mode: agent
description: Створення ci.yml.
---
# /create-actions

**Умови запуску:** успішно виконана попередня команда сценарію.

**Що робить:**
1. Застосувати skill `github-actions`.

**Файли:** `.github/workflows/ci.yml`.

**Як перевірити:** перевірки 1–3 skill github-actions.

**Якщо помилка:** вказати рядок YAML з помилкою.

Команда ідемпотентна.
