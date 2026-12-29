# Build and debug the chapter 8 example

You need NASM, GNU Make, GCC with x86 16-bit code generation (`-m16`),
GNU binutils with the `elf_i386` linker emulation, and QEMU's x86 system
emulator. Use a debugger with x86 support for source-level stepping.

From this directory:

```sh
make -B
readelf -l build/os/os
readelf -S build/os/os
make qemu
```

Rebuild from the sources instead of booting the historical checked-in
images. The top-level Makefile writes `build/disk.img`. QEMU starts
paused; attach GDB to `localhost:26000`, load symbols from `build/os/os`,
break at `*0x600`, then continue. There is no screen output from this
example. After reaching `main`, the guest halts in a loop.

The BIOS boot sector loads the next 17 floppy sectors at physical 0x500.
That small, fixed read covers the executable part of this example, not
necessarily the debug sections at the end of its ELF file. This is not
a general ELF loader. The linker puts the headers inside the loadable
segment. The segment begins at file offset zero and address 0x500, and
`.text` begins at file offset 0x100 and address 0x600. GDB reads the full
ELF from the host. The C sample uses a 32-bit ELF container but executes
in 16-bit real mode. It must not return to an unspecified address.
