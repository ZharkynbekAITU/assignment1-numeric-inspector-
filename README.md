# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview
The assignment shouws x86-64 assembly  programming with NASM. The program is a small "Numeric Data Inspector". It Shows how different data sizes are stored in memory and how the processor uses registers to move data and doarithmetics.

What the program does:

- Declares variables of four sizes (byte, word, doubleword, quadword) and one constant.
- Loads every variable into a 64-bit register using `MOV` and `MOVZX`.
- Stores copies of the loaded values in `.bss` and checks that the copies match the originals.
- Calculates addition, subtraction, multiplication and unsigned division (quotient and remainder).
- Performs one signed addition that gives a negative result (-29).
- Stores every result in its own memory variable.

The program prints nothing. All results are checked in the SASM debugger by looking
at registers and memory.

## B. Environment and Program Structure

### Development environment

| Item | Value |
|---|---|
| IDE | SASM |
| Assembler | NASM (Intel syntax) |
| Architecture / mode | x86-64 (64-bit) |
| Operating system | Windows |
| Source file | `src/numeric_inspector.asm` |

### Program sections

| Section | Purpose | In this program |
|---|---|---|
| `.data` | Variables that have a starting value | `byte_value`, `word_value`, `dword_value`, `qword_value`, `first_number`, `second_number`, `signed_number` |
| `.bss` | Reserved memory with no starting value (filled with zeros when the program starts) | `stored_*` copies, arithmetic results, `verify_status` |
| `.text` | The instructions (the code) | `main` |

`MULTIPLIER equ 3` is not in any section. It is a constant: NASM replaces the name
with `3` while assembling, so it takes no memory.

### Entry point

```asm
global main
main:
```

`main:` is a label marking where the program starts. `global main` makes the label
visible to the linker, so the C startup code can call `main`. The program ends with
`ret`, which returns to that startup code. Before `ret`, `xor eax, eax` sets the
return code to 0, which means "finished without errors".

`rbx` is a callee-saved register: a function that changes it must restore it. So
`main` saves it with `push rbx` at the start and restores it with `pop rbx` before `ret`.

### Registers and memory

- **Registers** are small storage places inside the CPU (16 general-purpose 64-bit
  registers such as `rax`, `rbx`, `r8`). They are very fast. Arithmetic happens in registers.
- **Memory (RAM)** is much larger but slower. Each variable has an address. In NASM,
  square brackets mean "the value at this address": `[first_number]`.
- An instruction cannot use two memory operands at once, so copying from one memory
  location to another always goes through a register:
  `mov r8, [first_number]` and then `mov [stored_first], r8`.

## C. Data Representation

### Declared data and sizes

| Variable | Directive | Value | Size |
|---|---|---|---|
| `byte_value` | `db` (define byte) | 0x2A | 1 byte (8 bits) |
| `word_value` | `dw` (define word) | 0x1234 | 2 bytes (16 bits) |
| `dword_value` | `dd` (define doubleword) | 0x12345678 | 4 bytes (32 bits) |
| `qword_value` | `dq` (define quadword) | 0x1122334455667788 | 8 bytes (64 bits) |
| `first_number` | `dq` | 125 | 8 bytes |
| `second_number` | `dq` | 8 | 8 bytes |
| `signed_number` | `dq` | -37 | 8 bytes |
| `MULTIPLIER` | `equ` | 3 | no memory (constant) |

`db`, `dw`, `dd` and `dq` differ only in how many bytes they reserve for each value:
1, 2, 4 or 8.

**Variable vs constant:** a variable (`db`, `dw`, `dd`, `dq`) has an address in memory,
and its value can be read and changed while the program runs. A constant (`equ`) has no
address. It is just a name for a number that NASM replaces before the program runs, so
it can never change.

### Binary and hexadecimal representation

| Decimal | Binary | Hexadecimal |
|---|---|---|
| 42 | 0010 1010 | 0x2A |
| 4660 | 0001 0010 0011 0100 | 0x1234 |
| 125 | 0111 1101 | 0x7D |
| 8 | 0000 1000 | 0x08 |
| 133 | 1000 0101 | 0x85 |
| 1000 | 0011 1110 1000 | 0x3E8 |

Each hex digit is exactly 4 binary digits, which is why hex is a short way to write binary.

### Signed integers (two's complement)

To write a negative number in two's complement: write the positive number in binary,
flip every bit, then add 1.

Example: -37 in 8 bits

```
 37      = 0010 0101   (0x25)
 flip    = 1101 1010
 +1      = 1101 1011   (0xDB)
```

In 64 bits the leading 1s continue, so `signed_number` is stored as `0xFFFFFFFFFFFFFFDB`.
The result -29 is stored as `0xFFFFFFFFFFFFFFE3`. The highest bit is 1 for negative
numbers, which is how the CPU tells them apart from positive ones when the number is
read as signed.

### Little-endian representation of `qword_value`

`qword_value = 0x1122334455667788`. In memory, x86-64 stores the **least significant
byte first** (at the lowest address):

| Address | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

The value is the same, but the byte order in memory is reversed compared to how we write it.

## D. Implementation and Results

### Data transfer instructions

| Instruction | What it does |
|---|---|
| `movzx rax, byte [byte_value]` | Loads 1 byte and fills the other 56 bits of `rax` with zeros (zero extension). |
| `movzx rbx, word [word_value]` | Loads 2 bytes and fills the other 48 bits of `rbx` with zeros. |
| `mov ecx, [dword_value]` | Loads 4 bytes. Writing a 32-bit register automatically clears the upper 32 bits of `rcx`, so `movzx` is not needed. |
| `mov rdx, [qword_value]` | Loads 8 bytes. The sizes match, so no extension is needed. |
| `mov r8, [first_number]`, `mov r9, [second_number]` | Load the two numbers used in the arithmetic. |
| `mov byte [stored_byte], al` (and similar) | Stores the register value into `.bss`. `al`, `bx`, `ecx` are the lower 8, 16 and 32 bits of `rax`, `rbx`, `rcx`, so each copy has the same size as its original. |

**Verification:** each stored copy is read back from memory and compared with its
original using `cmp`. If any pair differs, `jne` skips the last step. If all six match,
`verify_status` is set to 1.

### Arithmetic instructions

| Operation | Instructions | Explanation |
|---|---|---|
| Addition | `mov rax, r8` / `add rax, r9` | rax = 125 + 8 |
| Subtraction | `mov rax, r8` / `sub rax, r9` | rax = 125 - 8 |
| Multiplication | `mov rax, r8` / `imul rax, r9` | rax = 125 × 8 |
| Unsigned division | `mov rax, r8` / `mov rdx, 0` / `div r9` | `div` divides the 128-bit number **RDX:RAX** by `r9`. `rdx` (the high half) must be 0, `rax` (the low half) is 125. After `div`: `rax` = quotient, `rdx` = remainder. |
| Signed addition | `mov rax, [signed_number]` / `add rax, r9` | rax = -37 + 8. `add` works the same for signed and unsigned numbers in two's complement; only the interpretation of the result differs. |

Each result is stored in its own `.bss` variable with `mov [result_name], rax`
(or `rdx` for the remainder).

### Expected and actual results

Actual values were read in the SASM debugger at a breakpoint on `xor eax, eax`.

| Variable | Expected | Actual |
|---|---|---|
| `addition_result` | 133 | 133 |
| `subtraction_result` | 117 | 117 |
| `multiplication_result` | 1000 | 1000 |
| `quotient` | 15 | 15 |
| `remainder` | 5 | 5 |
| `signed_result` | -29 (0xFFFFFFFFFFFFFFE3) | -29 (0xFFFFFFFFFFFFFFE3) |
| `verify_status` | 1 | 1 |

Registers at the same breakpoint:

| Register | Value | Meaning |
|---|---|---|
| `rax` | 0xFFFFFFFFFFFFFFE3 (-29) | signed addition result |
| `rbx` | 0x1234 | `word_value` (zero-extended) |
| `rcx` | 0x12345678 | `dword_value` |
| `rdx` | 0x5 | remainder of the division |
| `r8` | 0x7D (125) | `first_number` |
| `r9` | 0x8 | `second_number` |

### Screenshots

Registers after the arithmetic (breakpoint on `xor eax, eax`): `rax` = -29, `rdx` = 5 (remainder),
`rbx` = 0x1234, `rcx` = 0x12345678, `r8` = 125, `r9` = 8.

<img width="1600" height="873" alt="registers" src="https://github.com/user-attachments/assets/8e10e16c-5b39-48f5-892a-f118094d14a9" />

Memory window with the stored results: 133, 117, 1000, 15, 5, -29.

<img width="1224" height="990" alt="result" src="https://github.com/user-attachments/assets/0b0563ac-44e8-4c1c-8484-469988437824" />


Memory window, continued: the original variables and `verify_status` = 1. `MULTIPLIER` shows
"invalid name or address" because a constant made with `equ` has no address in memory.

<img width="1078" height="811" alt="result 2" src="https://github.com/user-attachments/assets/df432f18-9913-4ed4-bfde-203fcd889803" />


## E. Instructions to Assemble and Run

**Source file:** `src/numeric_inspector.asm`

**SASM configuration (once):**
1. Open SASM → **Settings** (Настройки) → **Build** (Построение).
2. Set **Mode** to **x64** and **Assembler** to **NASM**.

**Assemble and run:**
1. **File → Open** and select `src/numeric_inspector.asm`.
2. Press **Build and Run** (the green play button). The log should say the program was built and
   ran successfully. There is no console output; this is expected.

**Check the results in the debugger:**
1. Click the line number of `xor eax, eax` to set a breakpoint (a red dot).
2. Press **F5** to start debugging. If SASM stops at the first line of `main`, press **F5** again to continue to the breakpoint.
3. Open **Debug → Show registers** (Ctrl+R) to see the registers.
4. Open **Debug → Show memory** (Ctrl+M), add the result variable names, and choose 8 bytes / decimal.

## F. Reflection

