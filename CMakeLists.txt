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

enable_testing()
include(GoogleTest)

add_executable(hello src/main.cpp src/math_utils.cpp)
target_include_directories(hello PRIVATE src)

add_executable(math_tests tests/test_math.cpp src/math_utils.cpp)
target_include_directories(math_tests PRIVATE src)
target_link_libraries(math_tests PRIVATE GTest::gtest_main)
gtest_discover_tests(math_tests)
