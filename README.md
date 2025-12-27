# 816NIX - Multi-User Operating System for WDC 65816

A custom multi-user operating system designed for the WDC 65816 processor with custom hardware.

## Project Status

**Current Phase:** Initial Setup - Hardware design and boot ROM development

**Development Clock:** 1 MHz
**Target Production Clock:** 10 MHz

## System Overview

816NIX is a multi-user operating system supporting:
- 7 concurrent remote users via dedicated UARTs
- 1 local console terminal
- 2MB+ system RAM
- IDE storage interface
- 4x20 LCD status display

### Key Features

- **65816 Native Mode**: Takes advantage of 16-bit operations and 16MB address space
- **Bank-Switched Memory**: Each user gets dedicated 128KB memory space
- **Hardware Multitasking**: Dedicated peripherals per user
- **WOZMON-Style Monitor**: Interactive debugging and system management
- **Modular Design**: Clean separation between boot ROM, kernel, and drivers

## Memory Map

### Bank 0 - System Bank (Boot)
- `$0000-$3FFF`: 16KB System RAM
- `$4000-$7FFF`: 16KB Peripheral Address Space
- `$8000-$FFFF`: 32KB Boot ROM

### Bank 1 - Extended System ROM
- `$0000-$FFFF`: 64KB Extended ROM

### Banks $10-$1D - User Banks
- 7 users × 2 banks each = 14 banks
- Each user: 128KB total (48KB RAM + UART in first bank, 64KB reserved in second)

### Banks $1E-$3D - System RAM
- 32 banks × 64KB = 2MB system memory

See [docs/MEMORY_MAP.md](docs/MEMORY_MAP.md) for complete details.

## Hardware Requirements

### CPU
- WDC 65C816 @ 1MHz (dev) / 10MHz (production)

### Memory
- 32KB EEPROM/Flash (Boot ROM - Bank 0)
- 64KB EEPROM/Flash (Extended ROM - Bank 1)
- 16KB SRAM (Bank 0 system RAM)
- 2MB+ SRAM (System and user RAM)

### Peripherals
- 8× WDC 6551 ACIA (UARTs)
  - 1× Local console
  - 7× Remote user terminals
- 2× WDC 6522 VIA
  - 1× LCD controller (4x20 HD44780)
  - 1× IDE interface controller
- IDE/ATA hard drive interface

### Glue Logic
- Address decoding (CPLD or discrete logic)
- Bank switching logic
- Interrupt priority encoder
- Wait state generator

See [docs/GLUE_LOGIC.md](docs/GLUE_LOGIC.md) for implementation details.

## Documentation

- [Memory Map](docs/MEMORY_MAP.md) - Complete memory layout
- [Peripheral Map](docs/PERIPHERALS.md) - I/O device addressing
- [Glue Logic](docs/GLUE_LOGIC.md) - Hardware requirements
- [Boot ROM Specification](docs/BOOT_ROM.md) - Boot ROM design

## Building the Boot ROM

### Prerequisites

Install the cc65 toolchain:
```bash
# macOS
brew install cc65

# Ubuntu/Debian
sudo apt-get install cc65

# Arch Linux
sudo pacman -S cc65
```

### Build Commands

```bash
# Build boot ROM
make

# View memory map and symbols
make info

# Disassemble ROM
make disasm

# Clean build artifacts
make clean
```

### Output Files

- `dist/boot-rom.bin` - Binary ROM image (32KB)
- `dist/boot-rom.hex` - Intel HEX format (for EEPROM programmers)
- `build/boot-rom.map` - Memory map and symbol table

## Programming the ROM

### Using minipro (TL866 programmer)

```bash
# Program EEPROM
make program

# Verify EEPROM
make verify

# Or manually:
minipro -p AT28C256 -w dist/boot-rom.bin
```

### Using other programmers

Use the Intel HEX file (`dist/boot-rom.hex`) with your EEPROM programmer software.

## Project Structure

```
816nix/
├── docs/                   # Documentation
│   ├── MEMORY_MAP.md
│   ├── PERIPHERALS.md
│   ├── GLUE_LOGIC.md
│   └── BOOT_ROM.md
├── hardware/               # Hardware designs (schematics, PCB)
├── software/
│   ├── boot-rom/          # Boot ROM source code
│   │   ├── monitor/       # WOZMON-style monitor
│   │   ├── primitives/    # Low-level routines
│   │   ├── boot.s         # Boot and reset handler
│   │   ├── post.s         # Power-on self test
│   │   ├── init.s         # System initialization
│   │   └── vectors.s      # Interrupt vectors
│   ├── kernel/            # OS kernel (future)
│   ├── drivers/           # Device drivers (future)
│   └── utils/             # Utilities (future)
├── include/               # Shared includes
│   ├── hardware.inc       # Hardware definitions
│   └── macros.inc         # Assembly macros
├── build/                 # Build artifacts (generated)
├── dist/                  # Distribution files (generated)
├── Makefile               # Build system
├── boot-rom.cfg           # Linker configuration
└── README.md              # This file
```

## Boot ROM Features

### Current Implementation

- ✅ Power-On Self Test (POST)
  - RAM testing
  - UART initialization
  - LCD initialization
  - IDE detection
- ✅ Console I/O primitives
- ✅ LCD display primitives
- ✅ Basic WOZMON-style monitor
- ✅ Native mode switching
- ✅ Interrupt handlers

### In Development

- ⏳ Complete monitor commands
  - Examine memory
  - Change memory
  - Run programs
  - Bank switching
- ⏳ IDE read/write operations
- ⏳ Memory utilities
- ⏳ User UART management

### Future Features

- 📋 Boot from IDE
- 📋 Load/save programs
- 📋 Multi-user login system
- 📋 Process scheduler
- 📋 Virtual memory management
- 📋 File system (Unix-like)
- 📋 Shell interpreter

## Development Roadmap

### Phase 1: Hardware Bring-Up (Current)
- [x] Design memory map
- [x] Design peripheral map
- [x] Design glue logic
- [ ] Build prototype hardware
- [x] Create boot ROM
- [ ] Test basic I/O

### Phase 2: Boot ROM Completion
- [ ] Complete monitor implementation
- [ ] Implement IDE driver
- [ ] Test all primitives
- [ ] Create test programs

### Phase 3: Kernel Development
- [ ] Design kernel architecture
- [ ] Implement scheduler
- [ ] Implement memory management
- [ ] Implement system calls

### Phase 4: Multi-User Support
- [ ] User authentication
- [ ] Process isolation
- [ ] User bank management
- [ ] Terminal multiplexing

### Phase 5: File System
- [ ] Design file system
- [ ] Implement IDE block device
- [ ] Create file system driver
- [ ] Add shell commands

### Phase 6: Optimization
- [ ] Upgrade to 10MHz
- [ ] Optimize critical paths
- [ ] Add caching
- [ ] Performance tuning

## Contributing

This is a personal educational project, but suggestions and discussions are welcome!

## License

TBD

## Resources

### WDC 65816 Documentation
- [WDC 65C816 Datasheet](https://www.westerndesigncenter.com/wdc/documentation/w65c816s.pdf)
- [Programming the 65816 (Western Design Center)](https://www.westerndesigncenter.com/wdc/documentation/65816pg.pdf)

### Hardware Documentation
- [WDC 6551 ACIA Datasheet](https://www.westerndesigncenter.com/wdc/documentation/w65c51n.pdf)
- [WDC 6522 VIA Datasheet](https://www.westerndesigncenter.com/wdc/documentation/w65c22.pdf)
- [HD44780 LCD Controller](https://www.sparkfun.com/datasheets/LCD/HD44780.pdf)
- [ATA/IDE Specification](http://www.t13.org/)

### Development Tools
- [cc65 - C compiler and toolchain](https://cc65.github.io/)
- [VICE - Emulator (for testing 6502 code)](https://vice-emu.sourceforge.io/)

### Inspiration
- [Apple II Monitor (WOZMON)](https://en.wikipedia.org/wiki/Woz_Monitor)
- [Commodore 64 KERNAL](https://en.wikipedia.org/wiki/KERNAL)
- [UNIX v6](https://en.wikipedia.org/wiki/Version_6_Unix)

## Contact

For questions or discussion about this project, please open an issue on GitHub.

---

**816NIX** - Because the 65816 deserves a proper multi-user OS!
