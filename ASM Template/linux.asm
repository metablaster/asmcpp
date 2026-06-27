; Linux NASM template
cpu x64
bits 64
default rel

section .data
    msg db "Hello World!", 10
    msglen equ $ - msg

section .bss

section .text
global main

main:
	mov rax, 1
    mov rdi, 1
    mov rsi, msg
    mov rdx, msglen
    syscall

    mov rax, 60
    xor rdi, rdi
    syscall
