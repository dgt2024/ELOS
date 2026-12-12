ps2_fdt:
	dd 0, 0, 0, ps2_miscFunc, 0, 0, 0, 0
times 0x20 - ($ - ps2_fdt) db 0
	mov al, 0xad ; reset controller 1
	out 0x64, al

	mov al, 0xa7 ; same for ctrl 2
	out 0x64, al

	in al, 0x60 ; discard input

	mov al, 0x20 ; read config cmd
	out 0x64, al
	in al, 0x60

	and al, 0xae ; clear 0, 4, 6
	mov ah, al

	mov al, 0x60 ; write config cmd
	out 0x64, al

	mov al, ah
	out 0x60, al ; write it

	mov al, 0xaa
	out 0x64, al ; self-test
	in al, 0x60

	cmp al, 0x55
	jne ps2_error

	mov al, 0xa8 ; enable 2nd ctrl
	out 0x64, al

	mov al, 0x20 ; ctrl byte
	out 0x64, al
	in al, 0x60

	test al, 0x20 ; is 2nd ctrl on?
	jz ps2_secondCtrl

	and al, 0xdd
	mov ah, al

	mov al, 0xa7 ; disable it
	out 0x64, al

	mov al, 0x60
	out 0x64, al

	mov al, ah
	out 0x60, al

	mov al, 0xa9
	out 0x64, al
	in al, 0x60

	cmp al, 0x00
	jne ps2_error

	mov al, 0xa8
	out 0x64, al
	in al, 0x60

	mov al, 0x20
	out 0x64, al
	in al, 0x60

	or al, 0x02
	mov ah, al

	mov al, 0x60
	out 0x64, al

	mov al, ah
	out 0x60, al

ps2_secondCtrl:

	mov al, 0xab
	out 0x64, al
	in al, 0x60

	cmp al, 0x00
	jne ps2_error

	mov al, 0xae
	out 0x64, al

	mov al, 0x20
	out 0x64, al
	in al, 0x60

	or al, 0x01
	mov ah, al

	mov al, 0x60
	out 0x64, al

	mov al, ah
	out 0x60, al

ps2_resend1:
	mov al, 0xf0
	out 0x60, al

	in al, 0x60
	cmp al, 0xfa
	jne ps2_resend1
	
ps2_resend2:
	mov al, 0x01
	out 0x60, al

	in al, 0x60
	cmp al, 0xfa
	jne ps2_resend2

	mov edi, ps2_initStr
	mov ecx, ps2_initStr_end - ps2_initStr
	mov ax, 0 ; log
	mov dh, 14
	mov bl, 6
	int 0x40

	mov al, 0x00
	mov ebx, "PS/2"
	mov dh, 16
	int 0x40

	mov bx, dx

	mov al, 0x21
	push ebx

	mov dh, 20
	int 0x40

	pop ebx

	mov al, 0x2c
	mov dh, 20
	int 0x40

	in al, 0x60
	ret

ps2_error:
	mov dh, 12
	int 0x40

	stc
	ret

ps2_miscFunc:
	in al, 0x60
	mov ah, al

	in al, 0x64
	test al, 0x01
	jnz ps2_miscFunc

	mov al, ah

	mov bl, 0x10

	test al, 0x80
	jz ps2_miscFunc_keyUp

	mov bl, 0x11 ; KEY_UP
	and al, 0x7f

ps2_miscFunc_keyUp:

	movzx eax, al
	mov ah, byte[ps2_layout+eax]
	movzx ecx, ax

	mov ax, word[0x704]

	cmp ax, 0
	je ps2_miscFunc_skip

	mov dh, 21
	int 0x40
ps2_miscFunc_skip:
	ret

	db 0x09, '`', 0, 0, 0, 0, 0, 0, 'q', '1', 0, 0, 0, 'z'
	db 's', 'a', 'w', '2', 0, 0, 'c', 'x', 'd', 'e', '4', '3'
	db 0, 0, ' ', 'v', 'f', 't', 'r', '5', 0, 0, 'n', 'b', 'h'
	db 'g', 'y', '6', 0, 0, 0, 'm', 'j', 'u', '7', '8', 0, 0
	db ',', 'k', 'i', 'o', '0', '9', 0, 0, '.', '/', 'l', ';'
	db 'p', '-', 0, 0, 0, 0x27, 0, '[', '=', 0, 0, 0, 0, 0xd, ']'
	db 0, '/', 0, 0, 0, 0, 0, 0, 0, 0, 0x7f

ps2_layout:
	db 0, 0, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0'
	db '-', '=', 0x08, 0x09, 'q', 'w', 'e', 'r', 't', 'y', 'u'
	db 'i', 'o', 'p', '[', ']', 0x0a, 0, 'a', 's', 'd', 'f', 'g'
	db 'h', 'j', 'k', 'l', ';', 0x29, '`', 0, 0x5c ; 0x29='
	db 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0, '*'
	db 0, ' ', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '7', '8'
	db '9', '-', '4', '5', '6', '+', '1', '2', '3', '0', '.'

ps2_initStr:
	db "Initializing PS2...", 10
ps2_initStr_end: