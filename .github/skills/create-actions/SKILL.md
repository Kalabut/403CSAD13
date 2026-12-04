---
name: create-actions
description: "Створює кросплатформні CI-скрипти та GitHub Actions workflow за skill github-actions."
disable-model-invocation: true
---

Дотримуйся ролі, правил роботи з файлами, заборонених дій і критеріїв завершення з [agent manifest](../../agents/build-engineer.agent.md).

# `/create-actions`

Виконай інструкції зі skill [github-actions](../github-actions/SKILL.md). Прочитай його повністю та застосуй після успішного створення і перевірки CMake-проєкту й тесту `BasicAddition`.

## Передумови

- Поточний каталог — корінь Git-репозиторію.
- `CMakeLists.txt` визначає executable target `hello` та CTest із `BasicAddition`.
- Прочитано `.github/skills/github-actions/SKILL.md`.
- Перевірені наявні `ci.sh`, `ci.bat` і `.github/workflows/ci.yml`; сумісні користувацькі зміни мають бути збережені.

## Дії (з правилами ідемпотентності)

1. Створи або ідемпотентно онови `ci.sh` та `ci.bat` за skill. Кожен скрипт самостійно конфігурує CMake, збирає всі потрібні targets у Release і запускає CTest із виведенням помилок; будь-який збій має завершувати скрипт ненульовим кодом.
2. На Unix-сумісному середовищі виконай `chmod +x ci.sh` і перевір executable bit.
3. Створи або ідемпотентно онови `.github/workflows/ci.yml` із тригерами `push` і `pull_request` для гілок `develop` і `master`, однією job та матрицею `ubuntu-latest`, `windows-latest`, `macos-latest`.
4. Workflow має робити checkout і для build/test запускати тільки `./ci.sh` на Linux/macOS або `ci.bat` на Windows. Не дублюй команди CMake чи CTest безпосередньо в YAML.
5. Додай upload-artifact із платформним шляхом до `hello`/`hello.exe`, `if-no-files-found: error` та унікальним ім'ям для кожної ОС, наприклад `hello-${{ matrix.os }}`.
6. Не додавай секретів, токенів або паролів. Не створюй дубльованих workflow, jobs, тригерів чи кроків. За конфлікту з користувацькими змінами зупинись і поясни його, не перезаписуючи файл мовчки.

## Очікувані файли

- `ci.sh` із правом виконання.
- `ci.bat`.
- `.github/workflows/ci.yml` з потрібними тригерами, однією матричною job, запуском лише CI-скриптів та upload-artifact з унікальним ім'ям для кожної ОС.

## Команди перевірки

```sh
test -x ci.sh
```

Перевір, що обидва скрипти конфігурують CMake, збирають усі потрібні Release targets і запускають CTest із `--output-on-failure`. Перевір валідність workflow YAML, обидва тригери та гілки, єдину job і три ОС, виклик відповідних скриптів без прямих команд CMake/CTest у workflow, правильні шляхи до артефактів і унікальне ім'я на основі `matrix.os`. Переконайся, що секрети чи токени не додані.

## Повідомлення про помилку та дії при збої

Якщо основний CMake target або тест відсутній, workflow чи скрипт конфліктує з користувацькими змінами, YAML невалідний, скрипт не виконується або артефакт не може бути знайдений, зупинись і повідом точний крок та помилку. Не приховуй невдалі команди, не додавай fallback на успіх і не повідомляй про завершення CI без перевірки.
