---
name: check
description: "Перевіряє структуру проєкту, reusable і командні skills, CMake, тести та CI без зміни вихідних файлів."
disable-model-invocation: true
---

Дотримуйся ролі, правил роботи з файлами, заборонених дій і критеріїв завершення з [agent manifest](../../agents/build-engineer.agent.md).

# `/check`

Працюй у режимі лише перевірки: не створюй, не редагуй і не видаляй файли проєкту, агента чи конфігурацій. Дозволено запускати локальну конфігурацію/збірку в `build/` та тести. Звіт має містити окремий статус `PASS` або `FAIL` для кожної перевірки; не приховуй і не перетворюй помилки на успіх.

## Передумови

- Поточний каталог — корінь Git-репозиторію.
- Доступні Git, CMake і C++ compiler для локальної збірки та CTest.
- Перед запуском з'ясуй наявний стан `build/`; не очищай його примусово й не видаляй наявні файли.
- Не друкуй секрети або їхні значення в термінал чи звіт.

## Дії (з правилами ідемпотентності)

1. Перевір наявність і зміст agent manifest `.github/agents/build-engineer.agent.md`: роль і межі, заборонені дії та критерії завершення.
2. Перевір наявність і обов'язкові секції трьох skills:
   - `.github/skills/project-scaffold/SKILL.md`
   - `.github/skills/build-and-test/SKILL.md`
   - `.github/skills/github-actions/SKILL.md`
3. Перевір наявність усіх шести командних skills:
   - `.github/skills/git-init/SKILL.md`
   - `.github/skills/create-project/SKILL.md`
   - `.github/skills/create-build/SKILL.md`
   - `.github/skills/create-actions/SKILL.md`
   - `.github/skills/check/SKILL.md`
   - `.github/skills/init-project/SKILL.md`
4. Перевір структуру проєкту та наявність файлів `src/main.cpp`, `src/math_utils.hpp`, `src/math_utils.cpp`, `tests/test_math.cpp`, `CMakeLists.txt`, `ci.sh`, `ci.bat`, `.github/workflows/ci.yml`, `README.md`, `.gitignore`.
5. Перевір, що `.gitignore` ігнорує `build/` через `git check-ignore -q build`, і що Git не відстежує жодного файла у `build/` через `git ls-files -- build/`.
6. Перевір наявність/вивід програми `hello` і вміст CMake/test config. Запусти локальні перевірки:
   ```sh
   cmake -S . -B build
   cmake --build build --config Release
   ctest --test-dir build -C Release --output-on-failure
   ```
   Переконайся, що CTest фактично знаходить і проходить `BasicAddition`, а бінарник `hello` існує у відповідному шляху, наприклад `build/hello` або `build/Release/hello.exe`.
7. Перевір workflow: YAML валідний; тригери — `push` і `pull_request` для `develop` та `master`; рівно одна job має matrix із `ubuntu-latest`, `windows-latest`, `macos-latest`; для build/test викликаються тільки `./ci.sh` або `ci.bat`; прямих `cmake`/`ctest` команд у YAML немає; artifact names унікальні для матричних job-ів (наприклад, `hello-${{ matrix.os }}`).
8. На Unix виконай `test -x ci.sh`.
9. Переконайся, що в `build/` немає затреканих файлів. Перевір репозиторій і workflow на наявність секретів або токенів без розкриття значень: якщо доступний сканер секретів, використовуй режим редагування/redaction; інакше використовуй перевірку, що виводить лише файл і місце збігу, ніколи рядок із можливим секретом. Будь-який підозрілий збіг познач як `FAIL` і не цитуй його значення.
10. Валідуй YAML доступним workflow/YAML validator-ом, наприклад `actionlint` або встановленим parser-ом. Якщо валідатор відсутній, познач повну синтаксичну валідацію як `FAIL` (не перевірено) і вкажи це явно; не встановлюй пакети й не змінюй файли.
11. Продовжуй незалежні перевірки після окремого збою, щоб видати повний список статусів. Але не заявляй загальний успіх, якщо хоча б один обов'язковий пункт має `FAIL`.

## Очікувані файли

Ця команда не створює й не змінює файлів. `build/` може бути створений або оновлений тільки як результат дозволеної локальної збірки; він має залишатися поза Git.

## Команди перевірки

```sh
git rev-parse --show-toplevel
git check-ignore -q build
git ls-files -- build/
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
test -x ci.sh
```

Для YAML застосуй наявний validator. Для перевірки наявності файлів і політик читай цільові файли без їх редагування. Сформуй таблицю або список `PASS`/`FAIL` для кожного пункту з коротким доказом, не розкриваючи секретів.

## Повідомлення про помилку та дії при збої

Якщо будь-яка команда завершується помилкою, повідом її команду, код завершення та безпечний фрагмент діагностики. Не приглушуй stderr, не запускай автоматичне виправлення і не змінюй файли. Якщо перевірка виявляє секрет, повідом тільки шлях і місце без значення секрету. Заверши явним загальним результатом `PASS` лише якщо всі обов'язкові перевірки пройшли; інакше загальний результат — `FAIL`.
