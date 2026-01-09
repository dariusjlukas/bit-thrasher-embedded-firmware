#ifndef HAL_H
#define HAL_H

#include <avr/io.h>
#include <stdbool.h>
#include "hal_config.h"

#if HAL_USE_GPIO
#include "hal_gpio.h"
#endif
#if HAL_USE_USART
#include "hal_usart.h"
#endif
#if HAL_USE_SPI
#include "hal_spi.h"
#endif
#if HAL_USE_TIMER
#include "hal_timer.h"
#endif
#if HAL_USE_USB
#include "hal_usb.h"
#endif

static inline void hal_init(void)
{
#if HAL_USE_GPIO
  hal_gpio_init();
#endif
#if HAL_USE_USART
  hal_usart_init();
#endif
#if HAL_USE_SPI
  hal_spi_init();
#endif
#if HAL_USE_TIMER
  hal_timer_init();
#endif
#if HAL_USE_USB
  hal_usb_init();
#endif
}

#endif  // HAL_H
