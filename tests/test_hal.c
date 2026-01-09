#include <avr/io.h>
#include "hal.h"
#include "unity.h"
#include "test_hal.h"

static void test_hal_gpio_set_dir_output(void)
{
  hal_gpio_set_dir(&PORTA, PIN0, true);
  TEST_ASSERT_TRUE((PORTA.DIR & PIN0) != 0);
}

static void test_hal_gpio_write_high(void)
{
  hal_gpio_write(&PORTA, PIN0, true);
  TEST_ASSERT_TRUE((PORTA.OUT & PIN0) != 0);
}

void run_hal_tests(void)
{
  RUN_TEST(test_hal_gpio_set_dir_output);
  RUN_TEST(test_hal_gpio_write_high);
}
