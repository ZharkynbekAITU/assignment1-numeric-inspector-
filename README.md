# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview

**Assignment:** an introduction to x86-64 assembly with NASM in SASM, covering program structure,
number representation and how the CPU uses registers and memory.

**Purpose:** the Numeric Data Inspector (`src/numeric_inspector.asm`) shows how data of different
sizes is stored in memory and processed in registers. It prints nothing; results are checked in the
SASM debugger.

**Functionality:**

- declares byte, word, doubleword and quadword variables and the constant `MULTIPLIER`;
- loads and stores them with `MOV` / `MOVZX` and verifies the copies;
- calculates addition (133), subtraction (117), multiplication (1000), division (15, remainder 5)
  and a signed addition (-29), storing each result in memory.

## B. Environment and Program Structure

**Environment:** SASM IDE, NASM assembler (Intel syntax), x86-64 mode, Windows.

| Section | Purpose |
|---|---|
| `.data` | variables with a starting value (`byte_value` … `signed_number`) |
| `.bss` | reserved memory, zero at start (copies, results, `verify_status`) |
| `.text` | the code (`main`) |

**Entry point:** `global main` makes the `main:` label visible to the linker, so the startup code
can call it. The program ends with `xor eax, eax` (return code 0) and `ret`. `rbx` must be preserved,
so it is saved with `push rbx` and restored with `pop rbx`.

**Registers vs memory:** registers are a few fast storage places inside the CPU (`rax`, `r8` …);
memory is large, slower RAM where each variable has an address (`[first_number]`). An instruction
cannot use two memory operands, so copying memory → memory goes through a register.

## C. Data Representation

| Variable | Directive | Value | Size |
|---|---|---|---|
| `byte_value` | `db` | 0x2A | 1 byte |
| `word_value` | `dw` | 0x1234 | 2 bytes |
| `dword_value` | `dd` | 0x12345678 | 4 bytes |
| `qword_value` | `dq` | 0x1122334455667788 | 8 bytes |
| `first_number`, `second_number`, `signed_number` | `dq` | 125, 8, -37 | 8 bytes each |
| `MULTIPLIER` | `equ` | 3 | no memory |

`db`, `dw`, `dd`, `dq` reserve 1, 2, 4, 8 bytes per value. A **variable** has an address and can change at
run time; a **constant** (`equ`) is only a name that NASM replaces with its value, so it has no address.

**Binary / hex:** 42 = `0010 1010` = 0x2A, 125 = `0111 1101` = 0x7D, 8 = `0000 1000` = 0x08.

**Signed numbers (two's complement):** flip the bits of the positive number and add 1.
37 = `0010 0101` → `1101 1010` → +1 → `1101 1011` = 0xDB. In 64 bits, -37 = `0xFFFFFFFFFFFFFFDB`
and the result -29 = `0xFFFFFFFFFFFFFFE3`. The highest bit is 1 for negative numbers.

**Little-endian `qword_value`:** the lowest byte is stored first.

| Address | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

## D. Implementation and Results

**Data transfer:** `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` load a small value
and fill the upper bits with zeros. `mov ecx, [dword_value]` needs no `movzx`, because writing a 32-bit
register clears the upper half. `mov rdx, [qword_value]`, `mov r8, [first_number]` and
`mov r9, [second_number]` are full 64-bit loads. The values are stored back with `al`, `bx`, `ecx`,
`rdx`, `r8`, `r9`, then each copy is compared with its original (`cmp` / `jne`); if all match,
`verify_status = 1`.

**Arithmetic:** `add`, `sub` and `imul` work on `rax` with `r9`. For `div r9`, the dividend is the
128-bit RDX:RAX, so `rax = 125` and `rdx = 0`; afterwards `rax` = quotient and `rdx` = remainder.
The signed addition uses the same `add`, because two's complement makes signed and unsigned addition identical.

| Variable | Expected | Actual |
|---|---|---|
| `addition_result` | 133 | 133 |
| `subtraction_result` | 117 | 117 |
| `multiplication_result` | 1000 | 1000 |
| `quotient` / `remainder` | 15 / 5 | 15 / 5 |
| `signed_result` | -29 | -29 (0xFFFFFFFFFFFFFFE3) |
| `verify_status` | 1 | 1 |

**Screenshots** (breakpoint on `xor eax, eax`):

<img width="1600" height="873" alt="registers" src="https://github.com/user-attachments/assets/af1c1551-8885-4624-8c55-33df0b17b6ea" />
<img width="1224" height="990" alt="result" src="https://github.com/user-attachments/assets/521bff11-ca5c-4ece-8e8d-f9a5173db35e" />
<img width="1078" height="811" alt="result 2" src="https://github.com/user-attachments/assets/80570af7-2458-409c-9df4-920a5b6382d6" />


`MULTIPLIER` shows "invalid name or address" in the memory window because a constant has no address.

## E. Instructions to Assemble and Run

1. In SASM, set **Settings → Build**: Mode **x64**, Assembler **NASM**.
2. Open `src/numeric_inspector.asm` and press **Build and Run**. There is no console output; this is expected.
3. Set a breakpoint on `xor eax, eax` and press **F5** (press F5 again if it stops at the start of `main`).
4. Check the results with **Ctrl+R** (registers) and **Ctrl+M** (memory).

## F. Reflection

This was my first real program in assembly, and it showed me what happens underneath the code I
usually write. Every calculation follows the same pattern: take a value from memory, put it in a
register, change it there, and write the result back to memory. Learning the NASM syntax was the
most difficult part. I kept mixing up when to use `MOV` and when `MOVZX` is needed, and it took me
time to understand that `al`, `ax`, `eax` and `rax` are parts of the same register with different
sizes. Size keywords like `byte` and `qword` also seemed strange until I saw that the assembler
cannot always guess how many bytes to use. In a high-level language I never think about these
details, but in assembly nothing happens unless I write every step myself.

## Data Representation Analysis

1. **Binary, decimal, hex:** bases 2, 10 and 16. Computers store binary; hex is a short way to write it (1 hex digit = 4 bits).
2. **42** = `0010 1010` (binary) = `0x2A` (hex).
3. **Sizes:** byte 8 bits, word 16, doubleword 32, quadword 64.
4. **Signed vs unsigned:** unsigned is only ≥ 0 (8 bits: 0–255); signed can be negative, the top bit is the sign (8 bits: -128–127). `0xFF` = 255 unsigned, -1 signed.
5. **Two's complement:** flip all bits of the positive number and add 1 (see section C). The CPU can then use the same `add`/`sub` for signed and unsigned numbers.
6. **Little-endian:** the lowest byte goes to the lowest address: `qword_value` is stored as `88 77 66 55 44 33 22 11`. x86 keeps it mainly for compatibility with older Intel CPUs; also, the low part of a number is at the same address for every size.
7. **Register vs memory:** registers are few, named and very fast, inside the CPU; memory locations are many, addressed and slower, in RAM.
8. **MOVZX into a 64-bit register:** the small value goes into the low bits and all upper bits become 0 (`movzx rax, byte [byte_value]` → `rax = 0x2A`).
9. **MOV vs MOVZX:** `MOV` copies same-size data; `MOVZX` copies a smaller value into a bigger register and zeros the rest.
10. **RIP and general-purpose registers:** `rip` holds the address of the next instruction (jumps and `ret` change it); general-purpose registers hold the data the instructions work on.
