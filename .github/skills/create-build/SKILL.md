---
name: create-build
description: "Створює CMake-збірку C++17 та Google Test/CTest перевірку BasicAddition за skill build-and-test."
disable-model-invocation: true
---

Дотримуйся ролі, правил роботи з файлами, заборонених дій і критеріїв завершення з [agent manifest](../../agents/build-engineer.agent.md).

# `/create-build`

Виконай інструкції зі skill [build-and-test](../build-and-test/SKILL.md). Прочитай його повністю та застосуй до наявного scaffold, зокрема всі технічні вимоги, ідемпотентність і перевірки.

## Передумови

- Поточний каталог — корінь проєкту з `src/main.cpp` і каталогами `src/`, `tests/`.
- Прочитано `.github/skills/build-and-test/SKILL.md`.
- Доступні CMake, компілятор C++17 і, для першого завантаження Google Test, мережа для `FetchContent`.
- Перевірені наявні `CMakeLists.txt`, `src/math_utils.hpp`, `src/math_utils.cpp` і `tests/test_math.cpp`; конфлікти в наявних користувацьких файлах не перезаписуються мовчки.

## Дії (з правилами ідемпотентності)

1. Створи або доповни `CMakeLists.txt` згідно зі skill: CMake мінімум 3.16, C++17, Google Test через `FetchContent` з тегом `v1.16.0`, `gtest_force_shared_crt`, `enable_testing()`, `include(GoogleTest)` і `gtest_discover_tests(...)`.
2. Створи або доповни `src/math_utils.hpp` і `src/math_utils.cpp` із функцією додавання, не порушуючи наявні сумісні зміни.
3. Створи або доповни `tests/test_math.cpp` з Google Test case `BasicAddition`. Тестовий target має містити `tests/test_math.cpp` і `src/math_utils.cpp`, мати доступ до заголовків у `src/` та лінкуватися з `GTest::gtest_main`.
4. Забезпеч executable target із точною назвою `hello`, що включає `src/main.cpp` і `src/math_utils.cpp`.
5. Зберігай сумісні наявні конфігурації та не додавай дубльовані targets, залежності чи реєстрації тестів. Якщо потрібна зміна конфліктує з користувацьким вмістом, зупинись і поясни конфлікт.
6. Не змінюй README, `.gitignore`, CI-скрипти чи workflow без потреби. Переконайся, що `build/` ігнорується Git.
7. Послідовно запусти конфігурацію, збірку та тести. Зупинись на першій помилці і наведи її фактичну діагностику.

## Очікувані файли

- `CMakeLists.txt`.
- `src/math_utils.hpp` і `src/math_utils.cpp`.
- `tests/test_math.cpp` із тестом `BasicAddition`.
- Виконуваний target `hello` у каталозі `build/` відповідно до генератора та конфігурації.
- `build/` залишається ігнорованим Git.

## Команди перевірки

```sh
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
git check-ignore -q build
```

Перевір, що CTest фактично запускає і проходить `BasicAddition`, а виконуваний файл `hello` існує (наприклад, `build/hello` або `build/Release/hello.exe`). Не вважай успішну компіляцію без запуску CTest завершенням перевірки.

## Повідомлення про помилку та дії при збої

Якщо передумови відсутні, `FetchContent` не може завантажити залежність, конфігурація чи компіляція падає, `BasicAddition` не проходить або бінарник відсутній, зупинись і покажи крок та діагностику помилки. Не маскуй ненульові коди, не підміняй Google Test іншим тегом і не перезаписуй конфліктні файли без дозволу.
