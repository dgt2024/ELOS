kmsg_fdt:
	dd 0, 0, 0, 0, 0, 0, kmsg_wrteFunc, 0
times 0x20 - ($ - kmsg_fdt) db 0
	mov al, 0x00
	mov ebx, "KMSG"
	mov dh, 15
	int 0x40

	mov dword[kmsg_buffptr], kmsg_buff
	ret

kmsg_wrteFunc:
	mov esi, dword[kmsg_buffptr]
	add esi, ebx ; if ptr+size >= buff+2048, reset buff

	cmp esi, kmsg_buff+2048
	je kmsg_wrteFunc_reset
	mov dword[kmsg_buffptr], kmsg_buff
kmsg_wrteFunc_reset:
	xchg esi, edi

	mov edi, dword[kmsg_buffptr]
	mov byte[edi], 0x01 ; initializer bytecode
	inc edi

	push ecx
	rep movsb
	pop ecx

	mov byte[edi], 0x02 ; end bytecode

	; edi=end ptr str, dword=start ptr str
	; swap them
	xchg edi, dword[kmsg_buffptr]
	inc edi
	inc dword[kmsg_buffptr]

	mov ax, 1
	mov dh, 13
	mov bl, 6
	int 0x40
	ret


kmsg_buffptr:
	dd 0

kmsg_buff: