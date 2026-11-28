---
name: build-and-test
description: Система складання і тести (Cargo, cargo test), тест BasicAddition.
---

## Умови застосування
Викликається /create-build.

## Входи
Каркас проєкту від `project-scaffold`.

## Виходи
- `Cargo.toml`: `[package] name = "hello"`, `edition = "2021"`; окремих залежностей немає.
- `src/lib.rs`: `pub fn add(a: i64, b: i64) -> i64`, документаційний коментар з прикладом.
- `src/main.rs`: `fn main() { println!("Hello, World!"); }`.
- `tests/basic.rs`: інтеграційний тест `#[test] #[allow(non_snake_case)] fn BasicAddition()` (`assert_eq!(hello::add(2, 3), 5)`)
  та тест для від'ємних чисел.
- `ci.sh` (`set -euo pipefail`) і `ci.ps1` (`$ErrorActionPreference = "Stop"`, перевірка `$LASTEXITCODE`):
  `cargo build --release` → `cargo test --release` → запуск `target/release/hello`.
- Скрипт перевірки `bash scripts/check.sh (Windows: pwsh scripts/check.ps1)`: нічого не змінює; FAIL, якщо бракує файлів проєкту/агента, рядків `target/`, `**/*.rs.bk` у `.gitignore`, однієї з трьох ОС у `ci.yml` або якщо `ci.yml` містить власні команди складання; друкує PASS/FAIL на кожен пункт.

## Як перевірити
1. `ci.sh` (Windows: `ci.ps1`) завершується з кодом 0
2. є виконуваний файл: target/release/hello (Windows: target\release\hello.exe)
3. тест `tests/basic.rs::BasicAddition` – passed
4. `target/` ігнорується Git

## Приклад використання
`/create-build` → файли складання й тест, скрипт збірки проходить.

## Можлива помилка
Тест падає через неправильне очікуване значення – виправити тест або функцію, не видаляти тест.
