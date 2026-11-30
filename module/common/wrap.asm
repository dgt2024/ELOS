wrap_fdt:
	dd 0, 0, 0, 0, 0, 0, 0, 0
times 0x20 - ($ - wrap_fdt) db 0
	mov al, 0x00
	mov ebx, "WRAP"
	mov dh, 15
	int 0x40

	mov word[wrap_device], dx
	ret

wrap_device:
	dw 0