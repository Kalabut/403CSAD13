---
name: build-and-test
description: Створює CMake-збірку C++17, Google Test/CTest тест BasicAddition і перевіряє локальну збірку та тести.
---

# Build and test

## Коли застосовувати

Застосовуй цей skill на етапі `/create-build` після створення scaffold. Він додає систему складання, просту функцію додавання та її модульний тест, а потім виконує локальні перевірки.

## Вхідні дані

- Корінь проєкту з `src/main.cpp` і каталогами `src/`, `tests/`.
- Наявні `CMakeLists.txt`, `src/math_utils.hpp`, `src/math_utils.cpp` і `tests/test_math.cpp`, якщо вони вже є.
- Доступні CMake, сумісний компілятор C++17, Git та мережевий доступ для першого завантаження Google Test через `FetchContent`.
- Цільова конфігурація: `Release`.

## Очікувані файли та результати

- `CMakeLists.txt` з `cmake_minimum_required(VERSION 3.16)`, C++17 (`CMAKE_CXX_STANDARD 17`), `CMAKE_CXX_STANDARD_REQUIRED ON` та за потреби `CMAKE_CXX_EXTENSIONS OFF`.
- Google Test, отриманий через `FetchContent` з upstream-репозиторію `https://github.com/google/googletest.git` і тегом `v1.16.0`. Використовуй `FetchContent_Declare` та `FetchContent_MakeAvailable`; не копіюй сторонній код у репозиторій.
- Конфігурація має залишатися сумісною з CMake 4.x: використовуй підтримуваний `FetchContent_MakeAvailable` workflow і не покладайся на вилучені або застарілі CMake API.
- Перед отриманням Google Test обов'язково встановлений cache option `set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)` для сумісності з Windows/MSVC.
- Виконуваний target з точною назвою `hello`, який включає `src/main.cpp` і `src/math_utils.cpp`.
- `src/math_utils.hpp` і `src/math_utils.cpp` з функцією додавання, наприклад `int add(int a, int b)`.
- `tests/test_math.cpp` з Google Test case з точною назвою `BasicAddition`.
- Увімкнене тестування через `enable_testing()` і реєстрація тестів через `gtest_discover_tests(...)`; тестовий executable має лінкуватися з `GTest::gtest_main`.

## Покрокові дії (з правилами ідемпотентності)

1. Перевір, що знаходишся в корені проєкту, оглянь scaffold і прочитай вміст усіх наявних цільових файлів. Не змінюй інші компоненти проєкту без потреби.
2. Якщо `CMakeLists.txt` або цільові C++ файли відсутні, створи їх. Якщо файл уже є, порівняй його вміст із потрібною конфігурацією: збережи сумісний вміст, доповни лише відсутню функціональність і не додавай дубльовані targets, залежності чи тести. Для несумісного користувацького вмісту зупинись і поясни конфлікт замість мовчазного перезапису.
3. Налаштуй проєкт як C++17 із мінімальною версією CMake 3.16. Використай рекомендований порядок:
   ```cmake
   cmake_minimum_required(VERSION 3.16)
   project(hello LANGUAGES CXX)
   set(CMAKE_CXX_STANDARD 17)
   set(CMAKE_CXX_STANDARD_REQUIRED ON)
   set(CMAKE_CXX_EXTENSIONS OFF)
   set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
   include(FetchContent)
   FetchContent_Declare(
     googletest
     GIT_REPOSITORY https://github.com/google/googletest.git
     GIT_TAG v1.16.0
   )
   FetchContent_MakeAvailable(googletest)
   ```
   Залишай встановлення `gtest_force_shared_crt` перед `FetchContent_MakeAvailable(googletest)`, щоб опція діяла під час налаштування залежності.
4. Додай executable target `hello` з `src/main.cpp` і `src/math_utils.cpp`. Не перейменовуй target і не додавай тестову логіку до програми.
5. Створи декларацію `add(int a, int b)` у `src/math_utils.hpp` і її визначення в `src/math_utils.cpp`, якщо їх немає. Реалізація має повертати суму аргументів; не використовуй undefined behavior чи неініціалізовані дані.
6. Увімкни тестування через `enable_testing()` і перед реєстрацією тестів виклич `include(GoogleTest)`. Створи тестовий target, що включає `tests/test_math.cpp` і `src/math_utils.cpp`, та надай йому доступ до заголовків у `src/` (наприклад, через `target_include_directories`). Залінкуй його з `GTest::gtest_main` і виклич `gtest_discover_tests(<назва_тестового_target>)` рівно один раз для цього target.
7. Додай Google Test тест із назвою `BasicAddition`, який перевіряє коректну суму двох цілих чисел через `add`. Зберігай наявні додаткові перевірки, якщо вони не конфліктують.
8. Переконайся, що `.gitignore` присутній і `build/` ігнорується; не видаляй і не дублюй його наявні правила.
9. Виконай наведені нижче команди конфігурації, збірки й тестування послідовно. Якщо команда завершується з помилкою, зупинись і повідом реальну причину; не переходь до звіту про успіх.
10. Не змінюй файл `CMakeLists.txt` у спосіб, що підвищує заявлений мінімум CMake понад 3.16, і не змінюй тег Google Test з `v1.16.0`.

## Перевірки результату

Запусти з кореня проєкту:

```sh
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```

Успішний результат має підтвердити всі пункти:

- конфігурація й збірка завершились успішно;
- CTest знаходить і проходить тест `BasicAddition` (перевір звіт CTest, а не лише код завершення збірки);
- виконуваний файл із назвою `hello` існує у відповідному для generator/configuration місці: зазвичай `build/hello` на Unix-подібній одноконфігураційній збірці або `build/Release/hello.exe` у Windows Visual Studio generator;
- `build/` ігнорується Git, наприклад за допомогою `git check-ignore -q build`;
- використовуються C++17, мінімальний CMake 3.16, FetchContent з тегом `v1.16.0`, `gtest_force_shared_crt`, `enable_testing()` і `gtest_discover_tests(...)`.

Якщо поточне середовище не має потрібного компілятора, CMake або мережевого доступу, вкажи, яку саме перевірку не вдалося виконати, разом із її помилкою. Не вважай недоступну перевірку успішною.

## Приклад входу та очікуваного результату

**Вхід:** завершений scaffold із `src/main.cpp`, без `CMakeLists.txt` і тестів; доступні CMake та C++ compiler.

**Очікуваний результат:** створені CMake-проєкт C++17, `src/math_utils.hpp`, `src/math_utils.cpp` та `tests/test_math.cpp`; залежність Google Test отримана через FetchContent на `v1.16.0`; target `hello` та CTest target збираються, а `BasicAddition` проходить. `build/` лишається поза Git.

## Типовий сценарій помилки та дії при помилці

**Сценарій:** FetchContent не може отримати Google Test через відсутність мережі, або наявний `CMakeLists.txt` визначає конфліктний target `hello`.

**Дії:** не приховуй помилку й не підміняй залежність локальною копією чи іншим тегом. Збережи існуючі файли, зупинись на невдалому кроці та наведи команду й діагностику. Для конфліктного target поясни, який фрагмент заважає, і запроси рішення користувача; не перезаписуй його мовчки.
