---
name: create-project
description: "Створення Hello World."
disable-model-invocation: true
---
# /create-project

**Умови запуску:** успішно виконана попередня команда сценарію.

**Що робить:**
1. Застосувати skill `project-scaffold` (мова Rust, назва hello).

**Файли:** `Cargo.toml`, `src/main.rs`, `README.md`, `.gitignore`.

**Як перевірити:** перевірки skill project-scaffold.

**Якщо помилка:** назвати відсутній файл і зупинитися.

Команда ідемпотентна.
