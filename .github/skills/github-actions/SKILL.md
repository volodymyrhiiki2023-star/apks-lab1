---
name: github-actions
description: GitHub Actions для Windows, Linux, macOS; workflow запускає лише скрипти збірки.
---

## Умови застосування
Після того як `ci.sh` і `ci.ps1` працюють локально.

## Входи
Робочі скрипти збірки.

## Виходи
`.github/workflows/ci.yml`:
- `on`: push і pull_request у `develop`, `master`;
- одна job `build-test`, `strategy.matrix.os: [ubuntu-latest, windows-latest, macos-latest]`, `fail-fast: false`;
- кроки: `actions/checkout@v4`; середовище – dtolnay/rust-toolchain@stable; запуск `bash ./ci.sh` (Linux/macOS) або `pwsh -File ./ci.ps1` (Windows) за умовою `runner.os`;
- `actions/upload-artifact@v4` з виконуваним файлом hello; `permissions: contents: read`; без секретів.

## Як перевірити
1. YAML коректний
2. є всі три ОС
3. немає власних команд складання – лише виклик скриптів
4. у GitHub Actions усі job зелені

## Приклад використання
PR у develop → CI запускається автоматично.

## Можлива помилка
Job на macOS падає через інший шлях до виконуваного файлу – брати шлях зі скрипта.
