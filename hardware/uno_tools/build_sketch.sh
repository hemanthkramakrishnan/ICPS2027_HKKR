#!/usr/bin/env bash
# Compile an Arduino sketch folder the way Arduino IDE 2 / AVR core 1.8.6 does for "Arduino Uno".
# Usage: build_sketch.sh <sketch_dir> <out_dir>      -> <out_dir>/sketch.elf, sketch.hex
set -e
SRC=$(cd "$1" && pwd); OUT=$2; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
# like the IDE, build from a copy holding only the file types it copies (.inc etc. are left behind)
SK="$OUT/sketch_copy/$(basename "$SRC")"; rm -rf "$OUT/sketch_copy"; mkdir -p "$SK"
(cd "$SRC" && find . -type f \( -name '*.ino' -o -name '*.c' -o -name '*.cpp' -o -name '*.h' -o -name '*.hpp' -o -name '*.S' \) -exec cp --parents {} "$SK" \;)
CORE=/usr/share/arduino/hardware/arduino/avr/cores/arduino
VAR=/usr/share/arduino/hardware/arduino/avr/variants/standard
DEFS="-mmcu=atmega328p -DF_CPU=16000000L -DARDUINO=10819 -DARDUINO_AVR_UNO -DARDUINO_ARCH_AVR"
CF="-c -g -Os -w -std=gnu11 -ffunction-sections -fdata-sections -flto -fno-fat-lto-objects $DEFS"
CXF="-c -g -Os -w -std=gnu++11 -fpermissive -fno-exceptions -ffunction-sections -fdata-sections -fno-threadsafe-statics -Wno-error=narrowing -flto $DEFS"
SF="-c -g -x assembler-with-cpp -flto $DEFS"
INC="-I$CORE -I$VAR"
objs=()
for f in "$CORE"/*.c;   do o="$OUT/core_$(basename "$f").o"; avr-gcc $CF $INC "$f" -o "$o"; objs+=("$o"); done
for f in "$CORE"/*.cpp; do o="$OUT/core_$(basename "$f").o"; avr-g++ $CXF $INC "$f" -o "$o"; objs+=("$o"); done
for f in "$CORE"/*.S;   do o="$OUT/core_$(basename "$f").o"; avr-gcc $SF $INC "$f" -o "$o"; objs+=("$o"); done
ino=$(ls "$SK"/*.ino); { echo '#include <Arduino.h>'; echo "#line 1 \"$(basename "$ino")\""; cat "$ino"; } > "$OUT/sketch.cpp"
avr-g++ $CXF $INC -I"$SK" "$OUT/sketch.cpp" -o "$OUT/sketch.cpp.o"; objs+=("$OUT/sketch.cpp.o")
while IFS= read -r f; do o="$OUT/src_$(basename "$f").o"; avr-gcc $CF $INC -I"$(dirname "$f")" "$f" -o "$o"; objs+=("$o"); done < <(find "$SK/src" -name '*.c')
avr-gcc -w -Os -g -flto -fuse-linker-plugin -Wl,--gc-sections -mmcu=atmega328p -o "$OUT/sketch.elf" "${objs[@]}" -lm
avr-objcopy -O ihex -R .eeprom "$OUT/sketch.elf" "$OUT/sketch.hex"
avr-size -A "$OUT/sketch.elf" | awk '/^.text|^.data|^.bss/ {s[$1]=$2} END {printf "flash %d of 32256, RAM %d of 2048\n", s[".text"]+s[".data"], s[".data"]+s[".bss"]}'
