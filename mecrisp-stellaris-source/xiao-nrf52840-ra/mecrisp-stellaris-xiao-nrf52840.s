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

.syntax unified
.cpu cortex-m4
.thumb

@ -----------------------------------------------------------------------------
@ Swiches for capabilities of this chip
@ -----------------------------------------------------------------------------

.equ registerallocator, 1
.equ does_above_64kb, 1 @ Core sits at 0x27000, dodoes is beyond 64 kb

@ -----------------------------------------------------------------------------
@ Start with some essential macro definitions
@ -----------------------------------------------------------------------------

.include "../common/datastackandmacros.s"

@ -----------------------------------------------------------------------------
@ Memory map for Flash and RAM
@
@ Seeed XIAO nRF52840 (Plus) with the factory Adafruit UF2 bootloader:
@   0x00000 - 0x00FFF  MBR
@   0x01000 - 0x26FFF  SoftDevice S140 (left in place, never enabled)
@   0x27000 - 0x2CFFF  Mecrisp core (this image)
@   0x2D000 - 0xF3FFF  Flash dictionary
@   0xF4000 - 0xFFFFF  Bootloader, MBR params, bootloader settings
@ -----------------------------------------------------------------------------

.equ RamAnfang, 0x20000000 @ Start of RAM
.equ RamEnde,   0x20040000 @ End   of RAM. 256 kb.

.equ FlashAnfang,           0x00027000 @ Application start behind the SoftDevice
.equ Kernschutzadresse,     0x0002D000 @ Mecrisp core never writes flash below this address.
.equ FlashDictionaryAnfang, 0x0002D000 @ 24 kb Flash reserved for core, page aligned.
.equ FlashDictionaryEnde,   0x000F4000 @ 796 kb Flash available, ends at the bootloader.
.equ Backlinkgrenze,        RamAnfang  @ Ab dem Ram-Start.

@ -----------------------------------------------------------------------------
@ Flash start - Vector table has to be placed here
@ -----------------------------------------------------------------------------
.text
.include "vectors.s"

@ -----------------------------------------------------------------------------
@ Include the Forth core of Mecrisp-Stellaris
@ -----------------------------------------------------------------------------

.include "../common/forth-core.s"

@ -----------------------------------------------------------------------------
Reset: @ Einsprung zu Beginn
@ -----------------------------------------------------------------------------
   @ Take over from the bootloader: own vector table, no stale interrupts.
   bl bootloader_handover

   @ Initialisations for Terminal hardware, without Datastack.
   bl uart_init

   @ Catch the pointers for Flash dictionary
   .include "../common/catchflashpointers.s"

   welcome " with M4 core for Seeed XIAO nRF52840 by Matthias Koch"
   writeln "Based on the nRF52833 Microbit v2 port by Paul Jewell (paulj)"

   @ Ready to fly !
   .include "../common/boot.s"

@ -----------------------------------------------------------------------------
@ Automatic erase of flash dictionary after initial boot.
@ Flash behind the core may hold leftovers of a previous application
@ (the factory demo sketch). Same as the common autoerase macro, but
@ .org is section relative and this image does not start at address 0.
@ -----------------------------------------------------------------------------
  .p2align 2
  .org FlashDictionaryAnfang - FlashAnfang, erasedword

 .word  erasedword   @ Empty Link denoting end of dictionary
 .hword Flag_visible @ Flags normal
 .byte  4            @ Length
 .ascii "init"       @ Name
 .p2align 1          @ Realign

  bl eraseflash
