#!/bin/bash
# Builds testlib.xex beside NativeLibrary.csproj with xsdk's toolchain and elf2xex, which needs --title-dll. In WSL:
#   bash native/build.sh
# XSDK is an xsdk checkout with elf2xex --title-dll, TOOLCHAIN the toolchain's prefix.
set -euo pipefail
cd "$(dirname "$0")"
XSDK=${XSDK:-$HOME/xsdk}
TOOLCHAIN=${TOOLCHAIN:-$HOME/xsdk-gcc/bin/powerpc-xsdk-elf-}
# The load address: testlib.ld starts the image there, and elf2xex reads it from the ELF's xsdk_dll_base. Why this
# one is in testlib.ld.
BASE=8F000000

mkdir -p build
"${TOOLCHAIN}gcc" -mcpu=cell -fno-pic -std=gnu17 -O2 -ffreestanding -fno-asynchronous-unwind-tables \
	-fno-tree-loop-distribute-patterns -Wall -Wextra -Werror -c testlib.c -o build/testlib.o
"${TOOLCHAIN}gcc" -static -nostdlib -T testlib.ld -Wl,--defsym=xsdk_dll_base=0x$BASE -Wl,-Map,build/testlib.map \
	-o build/testlib.elf build/testlib.o -lgcc
python3 "$XSDK/tools/elf2xex.py" --title-dll build/testlib.elf ../testlib.xex
echo "built $(realpath ../testlib.xex)"
