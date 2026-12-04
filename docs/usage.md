# Використання проєкту й AI-агента

## Передумови

Для роботи з агентом та складання проєкту потрібні:

- VS Code Insiders із GitHub Copilot Chat;
- Git;
- CMake версії 3.16 або новішої;
- компілятор із підтримкою C++17;
- мережевий доступ під час першого завантаження Google Test `v1.16.0` через CMake `FetchContent`.

Для CI також потрібен GitHub-репозиторій із доступними GitHub Actions runners.

## Запуск агента у Copilot Chat

1. Відкрийте кореневий каталог репозиторію `403CSAD13` у VS Code Insiders.
2. Відкрийте Copilot Chat і виберіть custom agent **Build Engineer**.
3. Для повного запуску введіть:

   ```text
   /init-project
   ```

   Оркестратор послідовно виконає `/git-init`, `/create-project`, `/create-build`, `/create-actions` і `/check`, передаючи результати між етапами та зупиняючись на першій помилці. Назва `/init-project` використовується замість `/init`, оскільки `/init` — вбудована команда Copilot для ініціалізації Copilot instructions у репозиторії.

Для ручного поетапного запуску введіть команди в такому порядку:

```text
/git-init
/create-project
/create-build
/create-actions
/check
```

`/check` працює в режимі перевірки: він не виправляє файли, але може виконувати локальну збірку в `build/` і запускати тести. Команди реалізовані як command skills у `.github/skills/` із `disable-model-invocation: true`.

## Збірка, тестування та запуск

Виконуйте команди з кореня репозиторію після створення C++ проєкту. Скрипт платформи самостійно конфігурує CMake, збирає Release targets і запускає CTest. Нижче наведені також еквівалентні ручні команди.

### Linux і macOS

Запуск повного сценарію через CI-скрипт:

```sh
./ci.sh
```

Або виконайте кроки окремо:

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
./build/hello
```

### Windows

Запуск повного сценарію через batch-скрипт:

```bat
ci.bat
```

Або виконайте кроки окремо:

```bat
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
.\build\Release\hello.exe
```

Visual Studio CMake generator розміщує Release-бінарник у `build\Release\hello.exe`. Для інших generator-ів шлях до виконуваного файлу може відрізнятися.

## Перевірка Git і build-артефактів

З кореня репозиторію перевірте, що каталог збірки ігнорується, не доданий до індексу Git, а робочий стан відображається:

```sh
git check-ignore -q build
git ls-files -- build/
git status --short --branch
```

`git check-ignore -q build` має завершитися з кодом `0`. Команда `git ls-files -- build/` не повинна вивести жодного відстежуваного файла. Перегляньте `git status`, щоб побачити всі інші зміни.
