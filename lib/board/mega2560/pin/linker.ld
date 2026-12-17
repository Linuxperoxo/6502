OUTPUT_FORMAT("elf32-avr")
OUTPUT_ARCH(avr:6)
ENTRY(__vectors)

MEMORY
{
    text   (rx)  : ORIGIN = 0x000000, LENGTH = 0x03E000
    data   (rw!x): ORIGIN = 0x800200, LENGTH = 0x002000
    eeprom (rw!x): ORIGIN = 0x810000, LENGTH = 0x001000
}

__TEXT_REGION_ORIGIN__ = ORIGIN(text);
__TEXT_REGION_LENGTH__ = LENGTH(text);
__DATA_REGION_ORIGIN__ = ORIGIN(data);
__DATA_REGION_LENGTH__ = LENGTH(data);
__EEPROM_REGION_ORIGIN__ = ORIGIN(eeprom);
__EEPROM_REGION_LENGTH__ = LENGTH(eeprom);
__stack = ORIGIN(data) + LENGTH(data) - 1;

SECTIONS
{
    .vectors ORIGIN(text) :
    {
        __vectors = .;
        KEEP(*(.vectors))
    } > text

    .text :
    {
        *(.init0)
        *(.init1)
        *(.init2)
        *(.init3)
        *(.init4)
        *(.init5)
        *(.init6)
        *(.init7)
        *(.init8)
        *(.init9)
        *(.text .text.*)
        *(.rodata .rodata.*)
        *(.srodata .srodata.*)
        *(.progmem .progmem.*)
        *(.fini9)
        *(.fini8)
        *(.fini7)
        *(.fini6)
        *(.fini5)
        *(.fini4)
        *(.fini3)
        *(.fini2)
        *(.fini1)
        *(.fini0)
        . = ALIGN(2);
        _etext = .;
    } > text

    .data :
    {
        __data_start = .;
        *(.data .data.*)
        *(.sdata .sdata.*)
        __data_end = .;
    } > data AT> text
    __data_load_start = LOADADDR(.data);

    .bss (NOLOAD) :
    {
        __bss_start = .;
        *(.bss .bss.*)
        *(.sbss .sbss.*)
        *(COMMON)
        __bss_end = .;
    } > data

    .noinit (NOLOAD) :
    {
        *(.noinit .noinit.*)
    } > data

    .eeprom :
    {
        *(.eeprom .eeprom.*)
    } > eeprom

    /DISCARD/ :
    {
        *(.comment)
        *(.note .note.*)
    }
}

ASSERT(SIZEOF(.vectors) > 0, "missing AVR reset/vector table in .vectors");
ASSERT(SIZEOF(.text) + SIZEOF(.vectors) <= LENGTH(text), "firmware exceeds flash reserved for the bootloader");
