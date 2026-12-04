---
name: git-init
description: "Ініціалізація/перевірка Git."
disable-model-invocation: true
---
# /git-init

**Умови запуску:** немає.

**Що робить:**
1. Якщо `.git` немає – `git init -b develop`, інакше нічого не змінювати.
2. Доповнити `.gitignore` рядками: `target/`, `**/*.rs.bk`, `*.pdb`.
3. Показати `git status --short --branch`.

**Файли:** `.gitignore`.

**Як перевірити:** git status без помилок, .gitignore повний.

**Якщо помилка:** репозиторій недоступний – зупинка.

Команда ідемпотентна.
