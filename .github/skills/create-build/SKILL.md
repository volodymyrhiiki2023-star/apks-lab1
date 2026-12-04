---
name: create-build
description: "Конфігурація збірки та тест BasicAddition."
disable-model-invocation: true
---
# /create-build

**Умови запуску:** успішно виконана попередня команда сценарію.

**Що робить:**
1. Застосувати skill `build-and-test`.
2. Запустити `ci.sh` (Windows: `ci.ps1`).

**Файли:** `src/lib.rs`, `tests/basic.rs`, `ci.sh`, `ci.ps1`.

**Як перевірити:** скрипт збірки – код 0, BasicAddition passed.

**Якщо помилка:** показати вивід компілятора/тестів і зупинитися.

Команда ідемпотентна.
