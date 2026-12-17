avr-objcopy -O ihex -R .eeprom firmware.elf firmware.hex &&
arduino-cli upload --fqbn arduino:avr:mega -p /dev/ttyUSB0 --input-file firmware.hex