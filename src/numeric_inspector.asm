%include "io64.inc"

section .data
byte_value db 0x2A
word_value dw 0x1234
dword_value dd 0x12345678
qword_value dq 0x1122334455667788
first_number dq 125
second_number dq 8
signed_number dq -37


MULTIPLIER equ 3

section .bss
stored_byte resb 1
stored_word resw 1
stored_dword resd 1
stored_qword resq 1
stored_first resq 1
stored_second resq 1


addition_result resq 1
subtraction_result resq 1
multiplication_result resq 1
remainder resq 1
quotient resq 1
signed_result resq 1


section .text
global main
main:
    movzx rax, byte[byte_value]
    movzx rbx, word[word_value]
    mov ecx, [dword_value]
    mov rdx, [qword_value]
    mov r8, [first_number]
    mov r9, [second_number]
    
    
    mov byte [stored_byte], al
    mov word [stored_word], bx
    mov dword [stored_dword], ecx
    mov qword [stored_qword], rdx
    mov qword [stored_first],r8
    mov qword [stored_second], r9
     
    ; addition
    mov rax, r8
    add rax, r9
    mov [addition_result],rax
    
    
    ;subtraction
    mov rax, r8
    sub rax, r9
    mov [subtraction_result],rax
    
    ;multiplication
    mov rax, r8
    imul rax, r9
    mov [multiplication_result],rax
    
    ;unsigned division
    mov rax, r8
    mov rdx, 0
    div r9
    mov [quotient],rax
    mov [remainder], rdx
    
    ;signed addision
    mov rax, [signed_number]
    add rax, r9
    mov [signed_result], rax
    
    xor eax, eax
    ret