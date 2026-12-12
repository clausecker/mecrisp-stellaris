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

@ Terminal and board bring-up for the Seeed XIAO nRF52840 (Plus).
@ Console: legacy UART0, 115200 8N1, TX on D6 = P1.11, RX on D7 = P1.12.

@ -----------------------------------------------------------------------------
@ Cortex-M core
@ -----------------------------------------------------------------------------
  .equ SCB_VTOR                    , 0xE000ED08
  .equ NVIC_ICER0                  , 0xE000E180
  .equ NVIC_ICPR0                  , 0xE000E280
  .equ SYST_CSR                    , 0xE000E010
  .equ SCB_ICSR                    , 0xE000ED04
  .equ ICSR_PENDSTCLR_PENDSVCLR    , (1 << 25) | (1 << 27)

@ -----------------------------------------------------------------------------
@ CLOCK
@ -----------------------------------------------------------------------------
  .equ CLOCK                       , 0x40000000
  .equ CLOCK_TASKS_HFCLKSTART      , CLOCK + 0x000
  .equ CLOCK_EVENTS_HFCLKSTARTED   , CLOCK + 0x100

@ -----------------------------------------------------------------------------
@ GPIO
@ -----------------------------------------------------------------------------
  .equ GPIO_P0                     , 0x50000000
  .equ P1_OFFSET                   , 0x300
  .equ OUTSET                      , 0x508
  .equ PIN_CNF                     , 0x700
  .equ PIN_CNF_DIR_Output          , 0x1
  .equ PIN_CNF_DIR_Input           , 0x0
  .equ PIN_CNF_Pullup              , 0b11 << 2

  .equ TX_PORT_NUM                 , 1
  .equ TX_PIN_NUM                  , 11
  .equ RX_PORT_NUM                 , 1
  .equ RX_PIN_NUM                  , 12

@ -----------------------------------------------------------------------------
@ UART0 (legacy, no EasyDMA). Shares its address with UARTE0.
@ -----------------------------------------------------------------------------
  .equ UART                        , 0x40002000
  .equ UART_TASKS_STARTRX          , UART + 0x000
  .equ UART_TASKS_STARTTX          , UART + 0x008
  .equ UART_EVENT_RXDRDY           , UART + 0x108
  .equ UART_EVENT_TXDRDY           , UART + 0x11C
  .equ UART_INTENCLR               , UART + 0x308
  .equ UART_ENABLE                 , UART + 0x500
  .equ UART_PSEL_TXD               , UART + 0x50C
  .equ UART_PSEL_RXD               , UART + 0x514
  .equ UART_RXD                    , UART + 0x518
  .equ UART_TXD                    , UART + 0x51C
  .equ UART_BAUDRATE               , UART + 0x524
  .equ UART_CONFIG                 , UART + 0x56C

  .equ BAUD115200                  , 0x01D7E000
  .equ UART_ENABLE_Disabled        , 0
  .equ UART_ENABLE_Enabled         , 4

@ -----------------------------------------------------------------------------
bootloader_handover: @ Vector table at our image, SysTick off, all IRQs off and cleared
@ -----------------------------------------------------------------------------
  cpsid i
  ldr r1, =SCB_VTOR
  ldr r0, =FlashAnfang
  str r0, [r1]

  movs r0, #0
  mvns r0, r0
  ldr r1, =NVIC_ICER0
  str r0, [r1]
  str r0, [r1, #4]
  ldr r1, =NVIC_ICPR0
  str r0, [r1]
  str r0, [r1, #4]

  ldr r1, =SYST_CSR
  movs r0, #0
  str r0, [r1]
  ldr r1, =SCB_ICSR
  ldr r0, =ICSR_PENDSTCLR_PENDSVCLR
  str r0, [r1]
  dsb
  isb
  cpsie i
  bx lr

@ -----------------------------------------------------------------------------
uart_init: @ HFXO on, pins, UART0 at 115200 8N1
@ -----------------------------------------------------------------------------
  @ The UART baud rate is only as good as HFCLK: start the 32 MHz crystal.
  ldr r1, =CLOCK_EVENTS_HFCLKSTARTED
  movs r0, #0
  str r0, [r1]
  ldr r2, =CLOCK_TASKS_HFCLKSTART
  movs r0, #1
  str r0, [r2]
1:ldr r0, [r1]
  cmp r0, #0
  beq 1b

  @ The bootloader may have left UARTE0 or its interrupts enabled.
  ldr r1, =UART_ENABLE
  movs r0, #UART_ENABLE_Disabled
  str r0, [r1]
  ldr r1, =UART_INTENCLR
  movs r0, #0
  mvns r0, r0
  str r0, [r1]

  @ TX: drive high, output
  ldr r1, =GPIO_P0 + TX_PORT_NUM * P1_OFFSET + OUTSET
  ldr r0, =1 << TX_PIN_NUM
  str r0, [r1]
  ldr r1, =GPIO_P0 + TX_PORT_NUM * P1_OFFSET + PIN_CNF + 4 * TX_PIN_NUM
  movs r0, #PIN_CNF_DIR_Output
  str r0, [r1]

  @ RX: input with pullup, an open line reads idle
  ldr r1, =GPIO_P0 + RX_PORT_NUM * P1_OFFSET + PIN_CNF + 4 * RX_PIN_NUM
  movs r0, #PIN_CNF_DIR_Input | PIN_CNF_Pullup
  str r0, [r1]

  ldr r1, =UART_PSEL_TXD
  movs r0, #TX_PORT_NUM * 32 + TX_PIN_NUM
  str r0, [r1]
  ldr r1, =UART_PSEL_RXD
  movs r0, #RX_PORT_NUM * 32 + RX_PIN_NUM
  str r0, [r1]

  ldr r1, =UART_BAUDRATE
  ldr r0, =BAUD115200
  str r0, [r1]

  ldr r1, =UART_CONFIG
  movs r0, #0 @ no flow control, no parity, one stop bit
  str r0, [r1]

  ldr r1, =UART_ENABLE
  movs r0, #UART_ENABLE_Enabled
  str r0, [r1]

  ldr r1, =UART_EVENT_TXDRDY
  movs r0, #0
  str r0, [r1]
  ldr r1, =UART_EVENT_RXDRDY
  str r0, [r1]

  movs r0, #1
  ldr r1, =UART_TASKS_STARTTX
  str r0, [r1]
  ldr r1, =UART_TASKS_STARTRX
  str r0, [r1]

  @ TXDRDY is only set after a byte went out; send one so serial-emit? starts true.
  ldr r1, =UART_TXD
  movs r0, #32
  str r0, [r1]

  bx lr

.include "../common/terminalhooks.s"

@ -----------------------------------------------------------------------------
  Wortbirne Flag_visible, "serial-emit"
serial_emit: @ ( c -- ) Emit one character
@ -----------------------------------------------------------------------------
  push {lr}

1:bl serial_qemit
  cmp tos, #0
  drop
  beq 1b

  ldr r2, =UART_EVENT_TXDRDY
  movs r0, #0
  str r0, [r2]

  ldr r2, =UART_TXD
  strb tos, [r2]
  drop

  pop {pc}

@ -----------------------------------------------------------------------------
  Wortbirne Flag_visible, "serial-key"
serial_key: @ ( -- c ) Receive one character
@ -----------------------------------------------------------------------------
  push {lr}

1:bl serial_qkey
  cmp tos, #0
  drop
  beq 1b

  ldr r2, =UART_EVENT_RXDRDY
  movs r0, #0
  str r0, [r2]

  pushdatos
  ldr r2, =UART_RXD
  ldrb tos, [r2]

  pop {pc}

@ -----------------------------------------------------------------------------
  Wortbirne Flag_visible, "serial-emit?"
serial_qemit:  @ ( -- ? ) Ready to send a character ?
@ -----------------------------------------------------------------------------
  push {lr}
  bl pause

  pushdaconst 0
  ldr r2, =UART_EVENT_TXDRDY
  ldr r1, [r2]
  cmp r1, #0
  beq 1f
  mvns tos, tos
1:pop {pc}

@ -----------------------------------------------------------------------------
  Wortbirne Flag_visible, "serial-key?"
serial_qkey:  @ ( -- ? ) Is there a key press ?
@ -----------------------------------------------------------------------------
  push {lr}
  bl pause

  pushdaconst 0
  ldr r2, =UART_EVENT_RXDRDY
  ldr r1, [r2]
  cmp r1, #0
  beq 1f
  mvns tos, tos
1:pop {pc}

  .ltorg
