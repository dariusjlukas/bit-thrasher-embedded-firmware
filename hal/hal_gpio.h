#ifndef HAL_GPIO_H
#define HAL_GPIO_H

#include <avr/io.h>
#include <stdbool.h>
#include <stddef.h>

void hal_gpio_init(void) __attribute__((weak));
[[maybe_unused]]
void hal_gpio_set_dir(PORT_t* port, uint8_t pin, bool out);
[[maybe_unused]]
void hal_gpio_write(PORT_t* port, uint8_t pin, bool high);
[[maybe_unused]]
bool hal_gpio_read(const PORT_t* port, uint8_t pin);

#endif  // HAL_GPIO_H
