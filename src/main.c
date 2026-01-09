#include <util/delay.h>
#include "hal.h"
#include "serial.pb.h"

serial_SerialCmd msg;

int main()
{
  hal_gpio_set_dir(&PORTA, PIN0_bm, true);

  while (1) {
    hal_gpio_write(&PORTA, PIN0_bm, true);
    _delay_ms(1000);
    hal_gpio_write(&PORTA, PIN0_bm, false);
    _delay_ms(1000);
  }
}
