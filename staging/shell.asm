__shellcode_main:
	mov eax, "OUT "
	mov dh, 15
	int 0x40

	mov ax, dx
	mov edi, __shellcode_init
	mov ecx, __shellcode_init_end - __shellcode_init
	mov dh, 14
	mov bl, 6
	int 0x40

__shellcode_next:
	mov edi, __shellcode_notif
	mov dh, 3
	int 0x41

	mov dh, 22
	int 0x40
	jc __shellcode_next
	
	mov ebp, __shellcode_notif
	cmp byte[ebp+3], 0x10
	je __shellcode_key
	jmp __shellcode_next

__shellcode_key:
	mov al, byte[ebp+1]
	mov byte[__shellcode_text], al

	mov eax, "OUT "
	mov dh, 15
	int 0x40

	mov ax, dx
	mov edi, __shellcode_text
	mov ecx, 1
	mov dh, 14
	mov bl, 6
	int 0x40
	jmp __shellcode_next

__shellcode_notif:
	dd 0

__shellcode_init:
	db "$>"
__shellcode_init_end:

__shellcode_text:
	db 0