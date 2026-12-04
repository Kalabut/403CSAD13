---
name: github-actions
description: Створює кросплатформні CI-скрипти та GitHub Actions workflow для CMake-збірки й тестів на Linux, Windows і macOS.
---

# GitHub Actions

## Коли застосовувати

Застосовуй цей skill на етапі `/create-actions`, після того як `/create-build` створив CMake executable `hello` і тест `BasicAddition`. Створи платформні скрипти збірки та workflow, що запускає їх для pull request і push.

## Вхідні дані

- Корінь Git-репозиторію з працездатним `CMakeLists.txt`, target `hello` і CTest-тестом.
- Наявні `ci.sh`, `ci.bat` і `.github/workflows/ci.yml`, якщо вони вже є.
- Наявні `.gitignore` та налаштування репозиторію; не змінюй захист гілок або секрети.
- Цільові GitHub-hosted runners: `ubuntu-latest`, `windows-latest`, `macos-latest`.

## Очікувані файли та результати

- `ci.sh` — shell-скрипт для Linux і macOS із shebang, `set -euo pipefail`, конфігурацією CMake у Release, збіркою всіх targets (виконуваний файл і тестовий executable), CTest із `--output-on-failure` та ненульовим кодом завершення при помилці.
- `ci.bat` — Windows batch-скрипт, який самостійно конфігурує CMake, збирає всі targets (виконуваний файл і тестовий executable) у Release і запускає CTest із виведенням помилок; після кожної невдалої команди завершується з ненульовим кодом.
- `ci.sh` має бути виконуваним файлом (`chmod +x ci.sh`; executable bit збережений у Git).
- `.github/workflows/ci.yml`:
  - реагує на `push` і `pull_request` для гілок `develop` і `master`;
  - має одну job зі `strategy.matrix.os`: `ubuntu-latest`, `windows-latest`, `macos-latest`;
  - виконує checkout, запускає для збірки й тестів тільки `./ci.sh` на Linux/macOS або `ci.bat` на Windows;
  - зберігає виконуваний файл `hello` або `hello.exe` через `actions/upload-artifact`;
  - не містить секретів або токенів.

## Покрокові дії (з правилами ідемпотентності)

1. Переконайся, що відкритий корінь потрібного репозиторію, а `CMakeLists.txt` існує. Перевір targets та test registration, а також уважно прочитай наявні CI-скрипти й workflow.
2. Створи `.github/workflows/`, якщо його ще немає. Не створюй інші workflow-файли й не змінюй сторонні GitHub налаштування.
3. Створи або онови `ci.sh` так, щоб він виконувався як скрипт із кореня репозиторію:
   ```sh
   #!/usr/bin/env bash
   set -euo pipefail
   cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
   cmake --build build --config Release
   ctest --test-dir build -C Release --output-on-failure
   ```
   Не використовуй `|| true`, не приховуй stderr і не перетворюй невдалу команду на успішне завершення. Після створення застосуй `chmod +x ci.sh`.
4. Створи або онови `ci.bat` з перевіркою коду завершення кожної команди. Наприклад:
   ```bat
   @echo off
   setlocal
   cmake -S . -B build
   if errorlevel 1 exit /b %errorlevel%
   cmake --build build --config Release
   if errorlevel 1 exit /b %errorlevel%
   ctest --test-dir build -C Release --output-on-failure
   if errorlevel 1 exit /b %errorlevel%
   exit /b 0
   ```
   Не приглушуй вивід помилок і не використовуй успішний код завершення після невдалої команди.
5. Створи або онови `.github/workflows/ci.yml` із push і pull_request тригерами для `develop` та `master`, однією job і матрицею всіх трьох ОС. Додай checkout action, один умовний запуск платформного скрипта та upload-artifact action. Build і test команди мають бути тільки у скриптах, а не повторюватися у YAML.
6. Викликай `./ci.sh` на Linux/macOS і `ci.bat` на Windows. Для Windows-кроку в `.github/workflows/ci.yml` обов'язково вкажи `shell: cmd`, оскільки на `windows-latest` типовою оболонкою є PowerShell. У workflow можна мати окремі умовні кроки для цих двох запусків; не додавай до YAML прямих команд `cmake` або `ctest`.
7. Налаштуй upload-artifact із унікальним ім'ям для кожної ОС у матриці, наприклад `hello-${{ matrix.os }}`, щоб job-и не конфліктували за ім'я артефакту. Вкажи шлях до Release-бінарника відповідної платформи: `build/hello` для звичайних Unix Makefiles/Ninja runners, `build/Release/hello.exe` для Windows Visual Studio generator. Використай платформну умову/вираз для вибору шляху та `if-no-files-found: error`, щоб відсутній executable не давав успішний CI.
8. Не вставляй credentials, PAT, паролі або значення з `secrets` у workflow. Для checkout/upload використовуй офіційні actions з явно зафіксованими major-version tags, не додаючи власних токенів.
9. Перед зміною наявного файлу порівняй його поведінку з вимогами. Не додавай дубльовані workflow jobs, triggers, запуск скриптів чи upload кроки. Якщо існуючий файл має користувацькі зміни, збережи сумісні зміни; при конфлікті зупинись і опиши його, а не перезаписуй файл.

## Перевірки результату

- Переконайся, що YAML `ci.yml` синтаксично валідний. Використай доступний YAML validator/parser; якщо він відсутній, виконай обмежену перевірку структури й повідом, що повну валідацію parser-ом не виконано.
- Переконайся, що тригери охоплюють `push` і `pull_request` на `develop` та `master`.
- Переконайся, що є рівно одна job і матриця містить `ubuntu-latest`, `windows-latest`, `macos-latest`.
- Переконайся, що кожна ОС запускає відповідно лише `./ci.sh` або `ci.bat`; у workflow немає команд `cmake` чи `ctest`.
- Переконайся, що крок Windows запускає `ci.bat` з явно заданим `shell: cmd`.
- Переконайся, що обидва скрипти незалежно виконують конфігурацію, Release-збірку всіх потрібних targets (включно з `hello` і тестовим executable) і CTest з виведенням помилок та з ненульовим кодом при невдачі.
- Переконайся, що `ci.sh` має executable bit (`test -x ci.sh` на Unix).
- Переконайся, що artifact upload має правильний шлях до `hello`/`hello.exe` та завершує job помилкою, якщо файл відсутній.
- Переконайся, що `actions/upload-artifact` використовує унікальне ім'я для кожної ОС у матриці, наприклад `hello-${{ matrix.os }}`.
- Переконайся, що у workflow немає секретів чи токенів. Не виводь потенційні секрети у звіт; якщо виявлено підозріле значення, повідом про файл/місце без розкриття самого значення.
- Повідом про кожну перевірку, яку не вдалося виконати; не заявляй про повний успіх, якщо файл або умову не перевірено.

## Приклад входу та очікуваного результату

**Вхід:** CMake-проєкт зі зібраним target `hello` та тестом `BasicAddition`; CI-скриптів і workflow ще немає.

**Очікуваний результат:** додані виконуваний `ci.sh`, `ci.bat` і `.github/workflows/ci.yml`. Workflow запускається на push і pull request до `develop`/`master`, виконує одну job із матрицею Ubuntu/Windows/macOS, запускає тільки платформний CI-скрипт для build/test і завантажує платформний executable як artifact. Секрети та токени не додані.

## Типовий сценарій помилки та дії при помилці

**Сценарій:** workflow YAML не проходить парсер або CI-скрипт повертає ненульовий код через помилку CMake чи тесту.

**Дії:** не приховуй помилку, не додавай fallback на успішний exit code і не запускай напряму команди CMake/CTest із workflow. Наведи назву невдалого кроку та його діагностику, зупинись на виправленні причини й не повідомляй про успіх artifact upload чи CI, якщо executable не створений або перевірки не пройшли.
