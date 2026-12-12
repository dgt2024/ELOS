; Driver for terminal output
pic_fdt:
	dd 0, 0, pic_readFunc, 0, 0, 0, pic_writeFunc, 0
times 0x20 - ($ - pic_fdt) db 0
	mov al, 0x11
	out 0x20, al
	out 0xa0, al
	mov al, 0x20
	out 0x21, al
	mov al, 0x28
	out 0xa1, al
	mov al, 0x04
	out 0x21, al
	mov al, 0x02
	out 0xa1, al
	mov al, 0x00
	out 0x21, al
	out 0xa1, al

	; print string2 on COM1
	mov edi, pic_initStr
	mov ecx, pic_initStr_end - pic_initStr
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 14
	mov bl, 6
	int 0x40

	mov al, 0x00
	mov ebx, "PIC "
	mov dh, 16
	int 0x40

	mov ax, dx
	mov word[0x700], ax
	ret

pic_readFunc:
	mov al, 0x0b
	out 0xa0, al
	out 0x20, al
	in al, 0xa0
	mov ah, al
	in al, 0x20

	and al, 11111111b
	movzx eax, ax

	bsf ebx, eax
	btr eax, ebx

	add bl, 0x20
	mov byte[0x702], bl

	bsf ebx, eax
	jz pic_readFunc_end

	add bl, 0x20
	mov byte[0x703], bl
	ret

pic_readFunc_end:
	mov byte[0x703], 0x30
	ret

pic_writeFunc:
	cmp byte[0x702], 0x20
	jb pic_writeFunc_skip

	cmp byte[0x702], 0x30
	jae pic_writeFunc_skip

	mov al, 0x20
	out 0x20, al

	cmp byte[0x702], 0x28
	jb pic_writeFunc_skip

	mov al, 0x20
	out 0xa0, al

pic_writeFunc_skip:
	ret

pic_initStr:
	db "Initializing PIC...", 10
pic_initStr_end: