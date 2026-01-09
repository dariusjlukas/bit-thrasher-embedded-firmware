#include "unity.h"
#include "test_hal.h"

void setUp(void){}
void tearDown(void){}

int main(void)
{
  UNITY_BEGIN();
  run_hal_tests();
  return UNITY_END();
}
