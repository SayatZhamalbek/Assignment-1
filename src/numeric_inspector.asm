; ==============================================================================
; File: numeric_inspector.asm
; Description: Assignment 1 - Data Representation, Transfers, and Arithmetic
; Architecture: x86-64 (NASM syntax for SASM)
; ==============================================================================

section .data
    ; Part A: Declared variables of different sizes
    byte_value      db  0x2A                    ; 1 byte (42 in decimal)
    word_value      dw  0x1234                  ; 2 bytes
    dword_value     dd  0x12345678              ; 4 bytes
    qword_value     dq  0x1122334455667788      ; 8 bytes
    
    first_number    dq  125                     ; 8-byte unsigned/signed integer
    second_number   dq  8                       ; 8-byte integer
    signed_number   dq  -37                     ; 8-byte signed integer (two's complement)
    
    ; Constant declaration (does not occupy memory in .data)
    MULTIPLIER      equ 3

section .bss
    ; Part B (Task 2): Reserved memory for inspected values
    stored_byte     resq 1                      ; Reserve 8 bytes (64-bit) for zero-extended byte
    stored_word     resq 1                      ; Reserve 8 bytes for zero-extended word
    stored_dword    resq 1                      ; Reserve 8 bytes for zero-extended dword
    stored_qword    resq 1                      ; Reserve 8 bytes for qword
    stored_first    resq 1                      ; Copy of first_number
    stored_second   resq 1                      ; Copy of second_number

    ; Part C: Reserved memory for arithmetic results
    res_add         resq 1                      ; Expected: 133
    res_sub         resq 1                      ; Expected: 117
    res_mul         resq 1                      ; Expected: 1000
    res_div_quot    resq 1                      ; Expected quotient: 15
    res_div_rem     resq 1                      ; Expected remainder: 5
    res_signed_add  resq 1                      ; Expected: -29 (0xFFFFFFFFFFFFFFE3)

section .text
    global main

main:
    mov rbp, rsp; for correct debugging
    ; ==========================================================================
    ; Part B: Data Transfer and Register Operations
    ; ==========================================================================
    
    ; Task 1: Load values from memory into 64-bit registers
    movzx rax, byte [byte_value]        ; Load 8-bit value into 64-bit RAX with zero-extension
    movzx rbx, word [word_value]        ; Load 16-bit value into 64-bit RBX with zero-extension
    mov   ecx, dword [dword_value]      ; Writing to 32-bit ECX automatically zero-extends upper 32 bits of RCX
    mov   rdx, qword [qword_value]      ; Load 64-bit value directly into RDX

    ; Task 2: Store loaded register values into .bss memory locations
    mov   [stored_byte], rax
    mov   [stored_word], rbx
    mov   [stored_dword], rcx
    mov   [stored_qword], rdx

    ; Load first_number and second_number into registers and copy to .bss
    mov   rsi, [first_number]           ; RSI = 125
    mov   rdi, [second_number]          ; RDI = 8
    mov   [stored_first], rsi
    mov   [stored_second], rdi

    ; ==========================================================================
    ; Part C: Basic Arithmetic Operations
    ; ==========================================================================

    ; 1. Addition: 125 + 8 = 133
    mov   rax, [first_number]           ; RAX = 125
    add   rax, [second_number]          ; RAX = 125 + 8 = 133
    mov   [res_add], rax                ; Store result in memory

    ; 2. Subtraction: 125 - 8 = 117
    mov   rax, [first_number]           ; RAX = 125
    sub   rax, [second_number]          ; RAX = 125 - 8 = 117
    mov   [res_sub], rax                ; Store result in memory

    ; 3. Multiplication: 125 * 8 = 1000
    mov   rax, [first_number]           ; RAX = 125
    imul  rax, [second_number]          ; RAX = 125 * 8 = 1000 (signed 64-bit multiply)
    mov   [res_mul], rax                ; Store result in memory

    ; 4. Unsigned Division: 125 / 8 -> Quotient = 15, Remainder = 5
    ; DIV divides 128-bit RDX:RAX by the operand. RDX must be cleared first!
    xor   rdx, rdx                      ; Clear RDX (upper 64 bits of dividend = 0)
    mov   rax, [first_number]           ; Load dividend (125) into RAX
    mov   rcx, [second_number]          ; Load divisor (8) into RCX
    div   rcx                           ; RAX = Quotient (15), RDX = Remainder (5)
    mov   [res_div_quot], rax           ; Store quotient
    mov   [res_div_rem], rdx            ; Store remainder

    ; 5. Signed Arithmetic Operation: -37 + 8 = -29
    mov   rax, [signed_number]          ; RAX = -37
    add   rax, [second_number]          ; RAX = -37 + 8 = -29
    mov   [res_signed_add], rax         ; Store signed result

    ; ==========================================================================
    ; Program Exit (Standard return from main for SASM x86-64)
    ; ==========================================================================
    xor   eax, eax                      ; Return 0 (success)
    ret