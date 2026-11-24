@
@    Mecrisp-Stellaris - A native code Forth implementation for ARM-Cortex M microcontrollers
@    Copyright (C) 2013  Matthias Koch
@
@    This program is free software: you can redistribute it and/or modify
@    it under the terms of the GNU General Public License as published by
@    the Free Software Foundation, either version 3 of the License, or
@    (at your option) any later version.
@
@    This program is distributed in the hope that it will be useful,
@    but WITHOUT ANY WARRANTY; without even the implied warranty of
@    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
@    GNU General Public License for more details.
@
@    You should have received a copy of the GNU General Public License
@    along with this program.  If not, see <http://www.gnu.org/licenses/>.
@

@ -----------------------------------------------------------------------------
@ Interruptvektortabelle
@ -----------------------------------------------------------------------------

.include "../common/vectors-common.s"

@ Special interrupt handlers for this particular chip:
@ the STM32G431 vector table (RM0440, table 97), positions 0 to 101

.word nullhandler+1           @ Position   0: Window Watchdog
.word nullhandler+1           @ Position   1: PVD/PVM through EXTI lines 16, 38
.word nullhandler+1           @ Position   2: RTC, TAMP, LSE clock security
.word nullhandler+1           @ Position   3: RTC Wakeup
.word nullhandler+1           @ Position   4: Flash
.word nullhandler+1           @ Position   5: RCC
.word irq_vektor_exti0+1      @ Position   6: EXTI Line 0
.word irq_vektor_exti1+1      @ Position   7: EXTI Line 1
.word irq_vektor_exti2+1      @ Position   8: EXTI Line 2
.word irq_vektor_exti3+1      @ Position   9: EXTI Line 3
.word irq_vektor_exti4+1      @ Position  10: EXTI Line 4
.word nullhandler+1           @ Position  11: DMA1 Channel 1
.word nullhandler+1           @ Position  12: DMA1 Channel 2
.word nullhandler+1           @ Position  13: DMA1 Channel 3
.word nullhandler+1           @ Position  14: DMA1 Channel 4
.word nullhandler+1           @ Position  15: DMA1 Channel 5
.word nullhandler+1           @ Position  16: DMA1 Channel 6
.word nullhandler+1           @ Position  17: Reserved
.word irq_vektor_adc+1        @ Position  18: ADC1 and ADC2
.word nullhandler+1           @ Position  19: USB high priority
.word nullhandler+1           @ Position  20: USB low priority
.word nullhandler+1           @ Position  21: FDCAN1 interrupt 0
.word nullhandler+1           @ Position  22: FDCAN1 interrupt 1
.word irq_vektor_exti9_5+1    @ Position  23: EXTI Lines 5 - 9
.word nullhandler+1           @ Position  24: Timer 1 Break, Timer 15
.word irq_vektor_tim1_up+1    @ Position  25: Timer 1 Update, Timer 16
.word nullhandler+1           @ Position  26: Timer 1 Trigger & Commutation, Timer 17
.word irq_vektor_tim1_cc+1    @ Position  27: Timer 1 Capture & Compare
.word irq_vektor_tim2+1       @ Position  28: Timer 2
.word irq_vektor_tim3+1       @ Position  29: Timer 3
.word irq_vektor_tim4+1       @ Position  30: Timer 4
.word nullhandler+1           @ Position  31: I2C1 event
.word nullhandler+1           @ Position  32: I2C1 error
.word nullhandler+1           @ Position  33: I2C2 event
.word nullhandler+1           @ Position  34: I2C2 error
.word nullhandler+1           @ Position  35: SPI1
.word nullhandler+1           @ Position  36: SPI2
.word nullhandler+1           @ Position  37: USART1
.word nullhandler+1           @ Position  38: USART2
.word nullhandler+1           @ Position  39: USART3
.word irq_vektor_exti15_10+1  @ Position  40: EXTI Lines 10 - 15
.word nullhandler+1           @ Position  41: RTC Alarm
.word nullhandler+1           @ Position  42: USB Wakeup
.word nullhandler+1           @ Position  43: Timer 8 Break
.word nullhandler+1           @ Position  44: Timer 8 Update
.word nullhandler+1           @ Position  45: Timer 8 Trigger & Commutation
.word nullhandler+1           @ Position  46: Timer 8 Capture & Compare
.word nullhandler+1           @ Position  47: Reserved
.word nullhandler+1           @ Position  48: Reserved
.word nullhandler+1           @ Position  49: LPTIM1
.word nullhandler+1           @ Position  50: Reserved
.word nullhandler+1           @ Position  51: SPI3
.word nullhandler+1           @ Position  52: UART4
.word nullhandler+1           @ Position  53: Reserved
.word nullhandler+1           @ Position  54: Timer 6, DAC1 and DAC3 underrun
.word nullhandler+1           @ Position  55: Timer 7
.word nullhandler+1           @ Position  56: DMA2 Channel 1
.word nullhandler+1           @ Position  57: DMA2 Channel 2
.word nullhandler+1           @ Position  58: DMA2 Channel 3
.word nullhandler+1           @ Position  59: DMA2 Channel 4
.word nullhandler+1           @ Position  60: DMA2 Channel 5
.word nullhandler+1           @ Position  61: Reserved
.word nullhandler+1           @ Position  62: Reserved
.word nullhandler+1           @ Position  63: UCPD1
.word nullhandler+1           @ Position  64: COMP1 - COMP3
.word nullhandler+1           @ Position  65: COMP4
.word nullhandler+1           @ Position  66: Reserved
.word nullhandler+1           @ Position  67: Reserved
.word nullhandler+1           @ Position  68: Reserved
.word nullhandler+1           @ Position  69: Reserved
.word nullhandler+1           @ Position  70: Reserved
.word nullhandler+1           @ Position  71: Reserved
.word nullhandler+1           @ Position  72: Reserved
.word nullhandler+1           @ Position  73: Reserved
.word nullhandler+1           @ Position  74: Reserved
.word nullhandler+1           @ Position  75: CRS
.word nullhandler+1           @ Position  76: SAI1
.word nullhandler+1           @ Position  77: Reserved
.word nullhandler+1           @ Position  78: Reserved
.word nullhandler+1           @ Position  79: Reserved
.word nullhandler+1           @ Position  80: Reserved
.word nullhandler+1           @ Position  81: FPU
.word nullhandler+1           @ Position  82: Reserved
.word nullhandler+1           @ Position  83: Reserved
.word nullhandler+1           @ Position  84: Reserved
.word nullhandler+1           @ Position  85: Reserved
.word nullhandler+1           @ Position  86: Reserved
.word nullhandler+1           @ Position  87: Reserved
.word nullhandler+1           @ Position  88: Reserved
.word nullhandler+1           @ Position  89: Reserved
.word nullhandler+1           @ Position  90: RNG
.word nullhandler+1           @ Position  91: LPUART1
.word nullhandler+1           @ Position  92: I2C3 event
.word nullhandler+1           @ Position  93: I2C3 error
.word nullhandler+1           @ Position  94: DMAMUX overrun
.word nullhandler+1           @ Position  95: Reserved
.word nullhandler+1           @ Position  96: Reserved
.word nullhandler+1           @ Position  97: DMA2 Channel 6
.word nullhandler+1           @ Position  98: Reserved
.word nullhandler+1           @ Position  99: Reserved
.word nullhandler+1           @ Position 100: CORDIC
.word nullhandler+1           @ Position 101: FMAC

@ -----------------------------------------------------------------------------
