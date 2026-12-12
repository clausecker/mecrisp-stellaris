//-------------------------------------------------------------------
//
//   Thumbulator by dwelch67
//   https://github.com/dwelch67/thumbulator
//
//   Changelog:
//
//   30.09.2013, Matthias Koch:
//   Adapted for use with Freescale Freedom KL25Z128 images
//   to have an emulator for Mecrisp-Stellaris M0
//
//   05.02.2014, Matthias Koch:
//   Simple flash write emulation
//
//   27.10.2017, Matthias Koch:
//   Pruned code for grafting with Pinkysim and changed target to STM32F051
//
//   07.12.2026, Sascha Teske:
//   Target nRF52840 (Seeed XIAO nRF52840 port): image at 0x27000,
//   legacy UART0 console, NVMC page erase, AIRCR reset
//
//-------------------------------------------------------------------

#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <termios.h>
#include <stdint.h>

    /* Use this variable to remember original terminal attributes. */

    struct termios saved_attributes;

    void
    reset_input_mode (void)
    {
      tcsetattr (STDIN_FILENO, TCSANOW, &saved_attributes);
    }

    void
    set_input_mode (void)
    {
      struct termios tattr;
      char *name;

      /* Make sure stdin is a terminal. */
      if (!isatty (STDIN_FILENO))
        {
          fprintf (stderr, "Not a terminal.\n");
          exit (EXIT_FAILURE);
        }

      /* Save the terminal attributes so we can restore them later. */
      tcgetattr (STDIN_FILENO, &saved_attributes);
      atexit (reset_input_mode);

      /* Set the funny terminal modes. */
      tcgetattr (STDIN_FILENO, &tattr);
      tattr.c_lflag &= ~(ICANON|ECHO); /* Clear ICANON and ECHO. */
      tattr.c_cc[VMIN] = 1;
      tattr.c_cc[VTIME] = 0;
      tcsetattr (STDIN_FILENO, TCSAFLUSH, &tattr);
    }

#define ROMADDMASK 0xFFFFF
#define RAMADDMASK 0x3FFFF

#define ROMSIZE (ROMADDMASK+1)
#define RAMSIZE (RAMADDMASK+1)

#define FLASHANFANG 0x00027000 // Image start behind MBR and SoftDevice
#define PAGESIZE    0x1000

#define UART_RXD      0x40002518
#define UART_TXD      0x4000251C
#define NVM_ERASEPAGE 0x4001E508
#define SCB_AIRCR     0xE000ED0C

unsigned short rom[ROMSIZE>>1];
unsigned short ram[RAMSIZE>>1];

int reset ( void );

//-------------------------------------------------------------------

void write16 ( unsigned int addr, unsigned int data )
{
   switch(addr&0xF0000000)
   {
       case 0x00000000: // Flash, programming can only clear bits
           addr&=ROMADDMASK;
           addr>>=1;
           rom[addr]&=data&0xFFFF;
           return;

       case 0x20000000: //RAM
           addr&=RAMADDMASK;
           addr>>=1;
           ram[addr]=data&0xFFFF;
           return;
   }
}

//-----------------------------------------------------------------

unsigned int read16 ( unsigned int addr )
{
   unsigned int data;

   switch(addr&0xF0000000)
   {
       case 0x00000000: // Flash
           addr&=ROMADDMASK;
           addr>>=1;
           data=rom[addr];
           return(data);

       case 0x20000000: // RAM
           addr&=RAMADDMASK;
           addr>>=1;
           data=ram[addr];
           return(data);

       default: // Peripherals read as all ones: events fired, NVMC ready.
           data=0xFFFF;
           return(data);
   }
}

unsigned int fetch16 ( unsigned int addr ) { return(read16(addr)); }

//-------------------------------------------------------------------

void coredump ( unsigned int end )
{
  FILE *fp;

  if (end <= FLASHANFANG || end > ROMSIZE) {
    fprintf(stderr, "coredump: end 0x%08X outside flash\n", end);
    exit(1);
  }

  fp = fopen("coredump.bin", "wb");
  if (fp == NULL) {
    perror("coredump.bin");
    exit(1);
  }
  fwrite((unsigned char *) rom + FLASHANFANG, 1, end - FLASHANFANG, fp);
  fclose(fp);
  exit(0);
}

//-------------------------------------------------------------------

void write32 ( unsigned int addr, unsigned int data )
{
  switch(addr)
  {
    case 0xDABBAD00: // Dump flash from image start up to the given address
      coredump(data);
      return;

    case NVM_ERASEPAGE:
      if (data < ROMSIZE) {
        memset((unsigned char *) rom + (data & ~(PAGESIZE-1)), 0xFF, PAGESIZE);
      }
      return;

    case SCB_AIRCR:
      if ((data & 0xFFFF0004) == 0x05FA0004) { reset(); }
      return;

    default:
      write16(addr+0,(data>> 0)&0xFFFF);
      write16(addr+2,(data>>16)&0xFFFF);
  }
}

//-------------------------------------------------------------------

unsigned int read32 ( unsigned int addr )
{
   unsigned int data;

   data =read16(addr+0);
   data|=((unsigned int)read16(addr+2))<<16;
   return(data);
}

unsigned int fetch32 ( unsigned int addr ) { return(read32(addr)); }

//-------------------------------------------------------------------

void write8 ( unsigned int addr, unsigned int data )
{
 unsigned int content;

   if (addr == UART_TXD)
   {
     putchar(data&0xFF);
     fflush(stdout);
     return;
   }

 content=read16(addr&(~1));

 if(addr&1)
 {
   content&=0x00FF;
   content|=data<<8;
 }
 else
 {
   content&=0xFF00;
   content|=data&0x00FF;
 }
 write16(addr&(~1),content&0xFFFF);
}

//-------------------------------------------------------------------

unsigned int read8 ( unsigned int addr )
{
 int c;
 unsigned int data;

   if (addr == UART_RXD)
   {
     c=getchar();
     if (c==EOF) { fprintf(stderr, "\nthumbulator: end of input\n"); exit(1); }
     if (c==127) { c=8; } // Replace DEL with Backspace
     return(c);
   }

 data=read16(addr&(~1));
 if (addr&1) { data>>=8; }
 return(data&0xFF);
}

//-------------------------------------------------------------------

unsigned int cpsr;
unsigned int reg_norm[16]; // Normal execution mode, do not have a thread mode

unsigned int read_register ( unsigned int reg )
{
   unsigned int data;

   reg&=0xF;
   data=reg_norm[reg];
   if(reg==15)
   {
       if(data&1)
       {
           fprintf(stderr,"pc has lsbit set 0x%08X\n",data);
       }
       data&=~1;
   }

   return(data);
}

void write_register ( unsigned int reg, unsigned int data )
{
   reg&=0xF;
   if(reg==15) data&=~1;
   reg_norm[reg]=data;

}

//-------------------------------------------------------------------

#include "m3partial.h"

//-------------------------------------------------------------------
int reset ( void )
{
   cpsr=0;
   reg_norm[13]=fetch32(FLASHANFANG+0); // Return stack pointer
   reg_norm[14]=0xFFFFFFFF;          // Link register
   reg_norm[15]=(fetch32(FLASHANFANG+4) + 2) & ~1; // Reset vector

   return(0);
}
//-------------------------------------------------------------------
int main ( int argc, char *argv[] )
{
   // set_input_mode ();

   memset(ram,0xFF,sizeof(ram));
   memset(rom,0xFF,sizeof(rom));

   FILE *fp;

   unsigned int ra;

   if (argc != 2) {
     fprintf(stderr, "usage: %s image.bin\n", argv[0]);
     return(1);
   }

   fp=fopen(argv[1],"rb");
   if (fp == NULL) {
     perror(argv[1]);
     return(1);
   }

   ra=fread((unsigned char *) rom + FLASHANFANG,1,sizeof(rom)-FLASHANFANG,fp);
   fclose(fp);

   reset();
   run();

   return(0);
}
//-------------------------------------------------------------------
