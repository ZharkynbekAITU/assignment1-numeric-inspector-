%include "io64.inc"

section .data
byte_value db 0x2A ;1byte
word_value dw 0x1234 ;2byte
dword_value dd 0x12345678 ;4byte
qword_value dq 0x1122334455667788 ;8 byte
first_number dq 125 ;8byte
second_number dq 8 ;8byte
signed_number dq -37 ;8byte


MULTIPLIER equ 3 ;constant

section .bss
; copies of loaded values
stored_byte resb 1 
stored_word resw 1
stored_dword resd 1
stored_qword resq 1
stored_first resq 1
stored_second resq 1

; arithmetic results
addition_result resq 1
subtraction_result resq 1
multiplication_result resq 1
remainder resq 1
quotient resq 1
signed_result resq 1
; 1 = all stored values match the originals
verify_status resq 1
section .text
section .text
global main
main:
mov rbp, rsp ; needed for correct debugging 
push rbx ;must be preserved, restored at the end
; ======== Part B ==========
    movzx rax, byte[byte_value] ;copy 1 byte, and others are extend to zero
    movzx rbx, word[word_value] ;copy 2 byte, and others are extend to zero
    mov ecx, [dword_value] ;write a 32bit register and clears the upper 32bits
    mov rdx, [qword_value] ;full 64 bit load, no extension to zero
    mov r8, [first_number] ;r8=125
    mov r9, [second_number] ;r9=8
    
    
    mov byte [stored_byte], al;store lowest of 8bits of al
    mov word [stored_word], bx ;store lowest of 16bits of bx
    mov dword [stored_dword], ecx;store lowest of 32bits of ecx
    mov qword [stored_qword], rdx;store all 64bits of rdx
    mov qword [stored_first],r8 ;copy of first number
    mov qword [stored_second], r9 ;copyt of second number
     ;Part C
    ; addition
    mov rax, r8;rax=125
    add rax, r9;125+8
    mov [addition_result],rax ;store 133
    
    
    ;subtraction
    mov rax, r8;rax=125
    sub rax, r9;125-8
    mov [subtraction_result],rax;store 117
    
    ;multiplication
    mov rax, r8;rax=125
    imul rax, r9;125*8
    mov [multiplication_result],rax ;store 1000
    
    ;unsigned division
    mov rax, r8; low half of dividend = 125
    mov rdx, 0;high half of dividend = 0
    div r9
    mov [quotient], rax;store 15
    mov [remainder], rdx; store 5
    
    ;signed addition
    mov rax, [signed_number] ;rax=-37
    add rax, r9;-37+8
    mov [signed_result], rax ;store -25
    
    xor eax, eax ;return code 0
   pop rbx
ret
