# AI-агент для C++ Hello World і CI/CD

**ПІБ:** Крупський Ілля Олегович
**Група:** КІ-303
**Репозиторій:** 403CSAD13
**Варіант:** 13 (1 — C++, CMake, Google Test / CTest)

## Про проєкт

Проєкт описує AI-агента для поетапного створення кросплатформного C++ Hello World: від структури вихідного коду до CMake, тесту Google Test, скриптів збірки й GitHub Actions для Linux, Windows і macOS. Агент має автоматизувати повторювані кроки, перевіряти результати та повідомляти про помилки, не приховуючи їх.

## Запуск агента у VS Code

Відкрийте каталог проєкту у VS Code Insiders і перейдіть до Copilot Chat. Manifest **Build Engineer**, три перевикористовувані skills і шість командних skills у `.github/skills/` уже створені. Виберіть **Build Engineer** у списку агентів і запускайте команди:

1. `/init-project` — послідовно перевірити передумови й оркеструвати початкове налаштування. Назву змінено, бо `/init` перекривається вбудованою командою Copilot.
2. `/git-init` — перевірити Git-репозиторій, за потреби ініціалізувати його, створити або оновити `.gitignore` для `build/` і кешів та показати `git status`.
3. `/create-project` — створити структуру каталогів, мінімальний Hello World у `src/`, README проєкту й початковий `.gitignore` (без CMake та тестів).
4. `/create-build` — додати `CMakeLists.txt`, тестову функцію й тест `BasicAddition` із Google Test / CTest; перевірити локальну збірку та тести.
5. `/create-actions` — створити `ci.sh`, `ci.bat` і `.github/workflows/ci.yml` із матрицею `ubuntu-latest`, `windows-latest`, `macos-latest`, де workflow викликає лише ці скрипти.
6. `/check` — перевірити файли, конфігурацію, збірку й тест.

Команди оформлено як `.github/skills/<назва>/SKILL.md` з `disable-model-invocation: true`, а не як `.github/prompts/*.prompt.md`, відповідно до міграції prompt-файлів у VS Code Insiders. Детальні інструкції користувача наведені в [docs/usage.md](docs/usage.md), структура та взаємодія компонентів — у [docs/architecture.md](docs/architecture.md), а хронологія запитів і виправлень — у [docs/ai-prompts.md](docs/ai-prompts.md).

## Збірка й запуск проєкту

Після виконання `/create-build` з кореня проєкту виконайте:

```sh
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```

Запуск виконуваного файлу:

```sh
./build/hello                 # Linux/macOS
.\build\Release\hello.exe     # Windows із Visual Studio generator
```

Також можна виконати конфігурацію, збірку й тести через скрипт для своєї платформи:

```sh
./ci.sh   # Linux/macOS
ci.bat    # Windows
```

Скрипти `ci.sh` і `ci.bat`, створені командою `/create-actions`, інкапсулюють платформні відмінності для локальної та CI-збірки.
