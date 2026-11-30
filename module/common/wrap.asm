wrap_fdt:
	dd wrap_initFunc, 0, wrap_readFunc, 0, wrap_fnshFunc, 0, 0, 0
times 0x20 - ($ - wrap_fdt) db 0
	mov al, 0x00
	mov ebx, "WRAP"
	mov dh, 15
	int 0x40

	mov word[wrap_device], dx

	mov eax, "PCI "
	mov dh, 14
	int 0x40

	mov word[wrap_device+2], dx
	ret

wrap_readFunc:
	mov esi, edi
	mov dword[wrap_device+4], edi

	mov ax, word[wrap_device]

	; *esi + *(esi+9) = word[wrap_device]
	; edi = *esi

	movzx ebx, byte[esi+13] ; offset object
	mov edi, dword[esi]

	mov word[edi+ebx], ax

	mov ecx, dword[esi+4]
	mov bl, byte[esi+12]

	mov ax, word[wrap_device+2]
	mov dh, 13
	int 0x40
	ret

wrap_initFunc:
	mov edi, dword[wrap_device+4]
	mov esi, dword[edi+8]
	mov dword[esi], ecx
	add dword[edi+8], 4
	ret

wrap_fnshFunc:
	ret

wrap_device:
	dw 0
	dw 0
	dd 0

wrap_deviceData:
	dw 0