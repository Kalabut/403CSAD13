# AI-агент для C++ Hello World і CI/CD

**ПІБ:** Крупський Ілля Олегович
**Група:** КІ-303
**Варіант:** 13 (1 — C++, CMake, Google Test / CTest)

## Про проєкт

Проєкт описує AI-агента для поетапного створення кросплатформного C++ Hello World: від структури вихідного коду до CMake, тесту Google Test, скриптів збірки й GitHub Actions для Linux, Windows і macOS. Агент має автоматизувати повторювані кроки, перевіряти результати та повідомляти про помилки, не приховуючи їх.

## Запуск агента у VS Code

Відкрийте каталог проєкту у VS Code і перейдіть до Copilot Chat. Після створення файлів агента та команд у `.github/agents/` і `.github/prompts/` виберіть **Build Engineer** у списку агентів і запускайте slash-команди в Copilot Chat:

1. `/init` — послідовно перевірити передумови й оркеструвати початкове налаштування.
2. `/git-init` — перевірити Git-репозиторій, за потреби ініціалізувати його, створити або оновити `.gitignore` для `build/` і кешів та показати `git status`.
3. `/create-project` — створити структуру каталогів, мінімальний Hello World у `src/`, README проєкту й початковий `.gitignore` (без CMake та тестів).
4. `/create-build` — додати `CMakeLists.txt`, тестову функцію й тест `BasicAddition` із Google Test / CTest; перевірити локальну збірку та тести.
5. `/create-actions` — створити `ci.sh`, `ci.bat` і `.github/workflows/ci.yml` із матрицею `ubuntu-latest`, `windows-latest`, `macos-latest`, де workflow викликає лише ці скрипти.
6. `/check` — перевірити файли, конфігурацію, збірку й тест.

Цей етап проєктування створює лише README, архітектурний опис і manifest агента. Команди з’являться в Copilot Chat після додавання відповідних prompt-файлів; skills також мають бути створені перед повноцінним запуском агента. Деталі їхньої взаємодії наведено в [docs/architecture.md](docs/architecture.md).

## Збірка й запуск майбутнього проєкту

Після виконання `/create-build` з кореня проєкту виконайте:

```sh
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build --build-config Release --output-on-failure
```

Запускайте виконуваний файл `hello`, який CMake розмістить у каталозі збірки відповідно до платформи та конфігурації. На Unix-подібних системах типовий шлях — `build/hello`; у Visual Studio генераторі CMake він може бути `build/Release/hello.exe`. Скрипти `ci.sh` і `ci.bat`, створені командою `/create-actions`, інкапсулюють платформні відмінності для локальної та CI-збірки.
