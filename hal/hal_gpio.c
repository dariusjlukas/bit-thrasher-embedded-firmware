#include "hal_gpio.h"

void hal_gpio_init(void)
{
  // No global pin init
}

void hal_gpio_set_dir(PORT_t* port, uint8_t pin, bool out)
{
  if (out) {
    port->DIRSET = (1 << pin);
  }
  else {
    port->DIRCLR = (1 << pin);
  }
}

void hal_gpio_write(PORT_t* port, uint8_t pin, bool high)
{
  if (high) {
    port->OUTSET = (1 << pin);
  }
  else {
    port->OUTCLR = (1 << pin);
  }
}

bool hal_gpio_read(const PORT_t* port, uint8_t pin)
{
  return (port->IN & (1 << pin)) != 0;
}
