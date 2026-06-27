; Windows NASM template
cpu x64
bits 64
default rel

segment .data
	msg db "Hello world!", 0xd, 0xa, 0

segment .text
	global main
	extern _CRT_INIT
	extern ExitProcess

main:
	push    rbp
	mov     rbp, rsp
	sub     rsp, 32
	call    _CRT_INIT

	mov     rax, 0
	call    ExitProcess
