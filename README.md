[readme_report.md](https://github.com/user-attachments/files/36237404/readme_report.1.md)
#Assignment 1: Assembly Basics, Data Representation, and NASM Syntax

## A. Project Overview

This project implements **Numeric Data Inspector** (`numeric_inspector.asm`), an x86-64 assembly language program developed using NASM syntax in the SASM IDE. The primary purpose of this assignment is to explore low-level computer architecture concepts, including how different integer data types are stored in memory, how CPU registers interact with memory locations, and how arithmetic operations are executed at the hardware level.

### Summary of Implemented Functionality

* **Data Declaration:** Defined variables of varying byte widths (`byte`, `word`, `doubleword`, `quadword`), signed integers, and preprocessor constants.
* **Data Transfer & Zero Extension:** Transferred values between memory (`.data` and `.bss`) and 64-bit general-purpose registers using `MOV` and `MOVZX`.
* **Arithmetic Operations:** Executed unsigned addition (`ADD`), subtraction (`SUB`), multiplication (`IMUL`), division (`DIV` with both quotient and remainder extraction), and signed integer addition.
* **Memory Inspection:** Stored all intermediate and final computational results in uninitialized memory (`.bss`) for verification via the SASM debugger.

---

## B. Environment and Program Structure

### Development Environment

* **IDE:** SASM (SimpleASM)
* **Assembler:** NASM (Netwide Assembler)
* **Architecture:** x86-64 (64-bit mode)
* **Syntax:** Intel / NASM syntax

### Main NASM Program Sections

1. `section .data`: Stores initialized global variables and constants that occupy fixed space in the executable binary (e.g., `byte_value`, `first_number`).
2. `section .bss`: Block Started by Symbol; reserves memory space for uninitialized variables (`resq`) used to store copied data and arithmetic results at runtime without increasing the size of the compiled binary on disk.
3. `section .text`: Contains the executable machine instructions of the program.

### Program Entry Point

The program entry point is defined using the `global main` directive and the `main:` label. `global main` exposes the symbol to the linker (such as `gcc` used under the hood by SASM), allowing the C runtime startup code to locate and transfer execution control to `main:` when the program launches.

### Role of Registers and Memory

* **CPU Registers:** High-speed, small storage locations located directly inside the processor core (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`). Almost all arithmetic and logic operations must occur inside registers.
* **Memory (RAM):** Larger, slower storage addressed sequentially by byte. In x86-64 assembly, direct memory-to-memory data transfers are not permitted in a single `MOV` instruction; data must first be loaded from memory into a register and then written back to another memory address.

---

## C. Data Representation

### 1. Declared Data Types, Directives, and Sizes

In NASM, data directives allocate specific amounts of memory per element:

| Variable / Constant | Directive | Size (Bytes) | Size (Bits) | Initial Value | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `byte_value` | `db` | 1 | 8 | `0x2A` | Define Byte |
| `word_value` | `dw` | 2 | 16 | `0x1234` | Define Word |
| `dword_value` | `dd` | 4 | 32 | `0x12345678` | Define Doubleword |
| `qword_value` | `dq` | 8 | 64 | `0x1122334455667788` | Define Quadword |
| `first_number` | `dq` | 8 | 64 | `125` | 64-bit integer operand |
| `second_number` | `dq` | 8 | 64 | `8` | 64-bit integer operand |
| `signed_number` | `dq` | 8 | 64 | `-37` | 64-bit signed integer |
| `MULTIPLIER` | `equ` | 0 (N/A) | 0 (N/A) | `3` | Symbolic constant |

**Difference between a Variable and a Constant in NASM:**
* A **variable** (declared with `db`, `dw`, `dd`, `dq`) allocates physical bytes in memory, has a runtime memory address, and its contents can be modified during execution.
* A **constant** (declared with `equ`) is an assembly-time symbolic macro. The assembler replaces every occurrence of `MULTIPLIER` with the immediate literal `3` during compilation; it occupies no memory and cannot be changed at runtime.

### 2. Data Representation Analysis (Questions 1–10)

1. **What is the difference between binary, decimal, and hexadecimal number systems?**
   * **Decimal (Base-10):** Uses ten digits (`0–9`); it is the standard counting system used by humans.
   * **Binary (Base-2):** Uses two digits/bits (`0` and `1`); it directly represents the physical ON/OFF voltage states in digital logic and CPU transistors.
   * **Hexadecimal (Base-16):** Uses sixteen symbols (`0–9` and `A–F`); it acts as a compact, human-readable shorthand for binary because exactly one hexadecimal digit maps to 4 bits (a nibble), and two hexadecimal digits map to 1 byte.

2. **Convert `42` from decimal to binary and hexadecimal.**
   * **Decimal:** $42_{10}$
   * **Binary:** $00101010_2$ ($32 + 8 + 2 = 42$)
   * **Hexadecimal:** $\text{0x2A}$ ($2 \times 16 + 10 = 42$)

3. **How many bits are contained in a byte, word, doubleword, and quadword?**
   * **Byte (`db`):** 8 bits (1 byte)
   * **Word (`dw`):** 16 bits (2 bytes)
   * **Doubleword (`dd`):** 32 bits (4 bytes)
   * **Quadword (`dq`):** 64 bits (8 bytes)

4. **What is the difference between signed and unsigned integers?**
   * **Unsigned integers** represent only non-negative numbers ($0$ to $2^n - 1$), using all $n$ bits for magnitude.
   * **Signed integers** represent both positive and negative numbers ($-2^{n-1}$ to $2^{n-1} - 1$), dedicating the Most Significant Bit (MSB) as the sign indicator (`0` for non-negative, `1` for negative).

5. **How is a negative integer represented using two's complement?**
   * A negative integer is encoded by taking the binary representation of its positive magnitude, inverting every bit (one's complement), and adding `1` to the least significant bit. For example, representing `-37` in 64 bits:
     1. $+37$ in hex: `0x0000000000000025`
     2. Invert all bits: `0xFFFFFFFFFFFFFFDA`
     3. Add $1$: `0xFFFFFFFFFFFFFFDB` ($-37$ in 64-bit two's complement)
   * This allows the CPU to use identical binary addition hardware for both signed and unsigned values.

6. **Why does x86-64 use little-endian byte ordering? (Demonstrated with `qword_value`)**
   * x86-64 uses **little-endian** ordering—storing the Least Significant Byte (LSB) at the lowest memory address and the Most Significant Byte (MSB) at the highest memory address—because it simplifies multi-precision arithmetic (processing carries from lowest to highest address) and allows effortless type casting (reading a 1-byte, 2-byte, or 4-byte subset from the exact same base memory address without offsetting the pointer).
   * For `qword_value = 0x1122334455667788` stored starting at base address $M$, the byte order in memory from lowest to highest address is **`88 77 66 55 44 33 22 11`**:

   | Memory Offset | Address | Byte Stored (Hex) | Significance |
   | :--- | :--- | :---: | :--- |
   | `+0` | $M + 0$ | `0x88` | Least Significant Byte (LSB) |
   | `+1` | $M + 1$ | `0x77` | |
   | `+2` | $M + 2$ | `0x66` | |
   | `+3` | $M + 3$ | `0x55` | |
   | `+4` | $M + 4$ | `0x44` | |
   | `+5` | $M + 5$ | `0x33` | |
   | `+6` | $M + 6$ | `0x22` | |
   | `+7` | $M + 7$ | `0x11` | Most Significant Byte (MSB) |

7. **Explain the difference between a CPU register and a memory location.**
   * **CPU Registers** are small, ultra-fast storage units built directly inside the processor core, accessed by symbolic names (`RAX`, `RBX`, etc.) at processor clock speed with virtually zero latency.
   * **Memory Locations** reside in external system RAM, provide vastly larger storage capacity, are accessed using numeric memory addresses, and require significantly more clock cycles to read or write.

8. **What happens when a value is loaded into a 64-bit register using `MOVZX`?**
   * `MOVZX` (Move with Zero-Extend) copies a smaller unsigned source operand (8-bit `byte` or 16-bit `word`) into the lower bits of a larger 64-bit destination register and fills all remaining upper bits (bits 8–63 or 16–63) with zeros (`0`). This guarantees that stale data left in the upper portion of the register does not corrupt the loaded value.

9. **What is the difference between `MOV` and `MOVZX`?**
   * `MOV` performs a direct bit-for-bit transfer between two operands that **must be the exact same size** (e.g., 64-bit register to 64-bit memory).
   * `MOVZX` transfers data from a **smaller source operand to a larger destination register**, automatically padding the upper bits with zeros to preserve unsigned numerical value. *(Note: For 32-bit `dword` loads into a 64-bit register in x86-64, `MOV ecx, dword [...]` is used because writing to any 32-bit sub-register implicitly zero-extends the upper 32 bits of `RCX`.)*

10. **What is the role of the instruction pointer and general-purpose registers in program execution?**
    * **Instruction Pointer (`RIP`):** Holds the memory address of the next machine instruction to be fetched, decoded, and executed by the CPU, controlling sequential execution and branching.
    * **General-Purpose Registers (GPRs — `RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, `R8–R15`):** Act as the CPU's active workspace for holding arithmetic operands, intermediate calculation results, loop counters, and memory addresses/pointers.

---

## D. Implementation and Results

### Data Transfer Instructions

* `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` were used to safely promote 1-byte and 2-byte unsigned values into 64-bit registers without residual upper-bit garbage.
* `mov ecx, dword [dword_value]` loaded the 32-bit value into `ECX`, automatically zeroing the upper 32 bits of `RCX`.
* `mov` was used to load 64-bit values (`qword_value`, `first_number`, `second_number`) into registers and subsequently store all register contents into their corresponding `.bss` variables (`stored_byte`, `stored_word`, etc.).

### Arithmetic Instructions

* **`ADD` (`125 + 8`):** Loaded `first_number` into `RAX` and added `second_number`, storing `133` in `res_add`.
* **`SUB` (`125 - 8`):** Loaded `first_number` into `RAX` and subtracted `second_number`, storing `117` in `res_sub`.
* **`IMUL` (`125 * 8`):** Used two-operand `imul rax, [second_number]` to multiply `RAX` by `8`, storing `1000` in `res_mul`.
* **`DIV` (`125 / 8`):** Unsigned 64-bit `DIV` divides the 128-bit concatenated register pair `RDX:RAX` by the divisor (`RCX`). `RDX` was cleared first using `xor rdx, rdx` to avoid a `#DE` (Divide Error) overflow exception. After `div rcx`, `RAX` held the quotient (`15`) and `RDX` held the remainder (`5`).
* **Signed `ADD` (`-37 + 8`):** Loaded `signed_number` (`-37`) into `RAX` and added `second_number` (`8`), yielding `-29` (`0xFFFFFFFFFFFFFFE3`), stored in `res_signed_add`.

### Verification Table (Expected vs. Actual Results)

| Operation / Variable | Instruction(s) | Expected Result (Dec) | Expected Result (Hex) | Actual Result (SASM) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `stored_byte` | `MOVZX`, `MOV` | `42` | `0x000000000000002A` | `42` (`0x2A`) | Pass |
| `stored_word` | `MOVZX`, `MOV` | `4660` | `0x0000000000001234` | `4660` (`0x1234`) | Pass |
| `stored_dword` | `MOV` | `305419896` | `0x0000000012345678` | `305419896` (`0x12345678`) | Pass |
| `stored_qword` | `MOV` | `1234605616436508552` | `0x1122334455667788` | `0x1122334455667788` | Pass |
| `res_add` ($125 + 8$) | `ADD` | `133` | `0x0000000000000085` | `133` (`0x85`) | Pass |
| `res_sub` ($125 - 8$) | `SUB` | `117` | `0x0000000000000075` | `117` (`0x75`) | Pass |
| `res_mul` ($125 \times 8$) | `IMUL` | `1000` | `0x00000000000003E8` | `1000` (`0x3E8`) | Pass |
| `res_div_quot` ($125 \div 8$) | `DIV` (`RAX`) | `15` | `0x000000000000000F` | `15` (`0xF`) | Pass |
| `res_div_rem` ($125 \bmod 8$) | `DIV` (`RDX`) | `5` | `0x0000000000000005` | `5` (`0x5`) | Pass |
| `res_signed_add` ($-37 + 8$) | `ADD` | `-29` | `0xFFFFFFFFFFFFFFE3` | `-29` (`0xFFFFFFFFFFFFFFE3`) | Pass |

### SASM Debugger Screenshots

*(Replace the placeholder filenames below with your actual screenshots saved in `docs/screenshots/`)*

1. **CPU Registers Inspection:**
   ![CPU Registers in SASM](docs/screenshots/registers.jpg)

2. **Memory (`.bss` Variables) Inspection:**
   ![Memory Variables in SASM](docs/screenshots/memory.jpg)

---

## E. Instructions to Assemble and Run

1. **Launch SASM:** Open the SASM IDE on your workstation.
2. **Configure Build Settings:**
   * Navigate to **Settings** $\rightarrow$ **Build**.
   * Set **Assembler** to `NASM`.
   * Set **Mode** to `x64`.
   * Click **OK** to save settings.
3. **Open Source File:** Open `src/numeric_inspector.asm` via **File** $\rightarrow$ **Open**.
4. **Build and Run:**
   * Press **Ctrl + F9** (or click **Build** $\rightarrow$ **Build**) to assemble and link the program without errors.
   * To inspect registers and memory, place a breakpoint on the `xor eax, eax` line before `ret` (click the left margin next to the line number) and press **F5** to start the debugger.
   * View register states in the **Registers** panel and add `.bss` variable names (`res_add`, `res_sub`, etc.) to the **Memory / Watches** panel formatted as `qword`.

---

## F. Reflection

Completing this assignment provided hands-on insight into how high-level abstractions map directly to hardware registers and memory addresses. Working in x86-64 NASM reinforced the strict discipline required by assembly programming: explicitly managing operand bit-widths, zero-extending smaller data types with `MOVZX`, and preparing the `RDX:RAX` register pair before executing `DIV`. Observing how negative numbers like `-29` appear in two's complement hexadecimal (`0xFFFFFFFFFFFFFFE3`) and seeing `qword_value` laid out in reverse byte order (little-endian) in memory bridged the gap between theoretical computer architecture concepts and real execution.

Unlike high-level languages such as Python or C++—where variable types, register allocation, and complex arithmetic expressions are handled automatically by the compiler—assembly requires breaking every single step down into explicit data movements between RAM and CPU registers. A key challenge was remembering that x86-64 does not allow direct memory-to-memory transfers or 32-to-64-bit `MOVZX` instructions, requiring careful attention to register sizing. Overall, debugging the program step-by-step in SASM built a much clearer mental model of the CPU's fetch-decode-execute cycle.
