__shellcode_main:
	mov eax, "OUT "
	mov dh, 14
	int 0x40

	mov ax, dx
	mov edi, __shellcode_init
	mov ecx, __shellcode_init_end - __shellcode_init
	mov dh, 13
	mov bl, 6
	int 0x40
	
	cli
	jmp $
__shellcode_init:
	db "$>"
__shellcode_init_end: