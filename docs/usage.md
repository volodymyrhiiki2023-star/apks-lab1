# Використання

## Агент
- Copilot Chat → агент `build-engineer` → `/init-project` – повний сценарій;
- `/check` – лише перевірка (нічого не змінює).

## Локальна перевірка
```
./ci.sh   (Windows: pwsh ./ci.ps1)
bash scripts/check.sh (Windows: pwsh scripts/check.ps1)
git status --ignored --short
```

## Запуск програми
target/release/hello (Windows: target\release\hello.exe)

[Після виконання /init-project замінити цей розділ точними командами й виводом, які були використані.]
