---
name: check
description: "Контроль готовності (read-only)."
disable-model-invocation: true
---
# /check

**Умови запуску:** проєкт створено попередніми командами.

**Що робить:**
1. Перевірити наявність manifest, 3 skills, 6 commands.
2. Виконати `bash scripts/check.sh (Windows: pwsh scripts/check.ps1)`.
3. Виконати `ci.sh` / `ci.ps1`: тест BasicAddition passed, файл hello створено.
4. `git status --ignored --short`: `target/` ігнорується.

**Файли:** нічого не змінює.

**Як перевірити:** усі пункти PASS.

**Якщо помилка:** перелік пунктів FAIL і ненульовий результат.

Команда ідемпотентна.
