#include <gtest/gtest.h>

#include "math_utils.hpp"

TEST(MathUtilsTest, BasicAddition) {
    EXPECT_EQ(add(1, 2), 3);
}
