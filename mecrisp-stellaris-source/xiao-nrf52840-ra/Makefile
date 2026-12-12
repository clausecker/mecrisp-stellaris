
ARMGNU?=arm-none-eabi
AOPS = --warn --fatal-warnings

all : mecrisp-stellaris-xiao-nrf52840.bin

mecrisp-stellaris-xiao-nrf52840.o : mecrisp-stellaris-xiao-nrf52840.s *.s
	$(ARMGNU)-as $(AOPS) mecrisp-stellaris-xiao-nrf52840.s -o mecrisp-stellaris-xiao-nrf52840.o

mecrisp-stellaris-xiao-nrf52840.bin : memmap mecrisp-stellaris-xiao-nrf52840.o
	$(ARMGNU)-ld -o mecrisp-stellaris-xiao-nrf52840.elf -T memmap mecrisp-stellaris-xiao-nrf52840.o
	$(ARMGNU)-objdump -D mecrisp-stellaris-xiao-nrf52840.elf > mecrisp-stellaris-xiao-nrf52840.list
	$(ARMGNU)-objcopy mecrisp-stellaris-xiao-nrf52840.elf mecrisp-stellaris-xiao-nrf52840.bin -O binary

clean:
	rm -f *.bin
	rm -f *.o
	rm -f *.elf
	rm -f *.list
