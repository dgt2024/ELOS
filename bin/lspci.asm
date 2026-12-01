__lspci_main:
	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	mov edi, __lspci_initstr
	mov ecx, __lspci_initstr_end - __lspci_initstr
	mov dh, 1
	mov bl, 6
	int 0x42

	mov eax, "WRAP"
	mov dh, 2
	int 0x42

	mov ax, dx
	mov edi, __lspci_wrapStructFind
	mov dh, 1
	mov bl, 2
	int 0x42

	mov edi, __lspci_devices

__lspci_printLoop:
	push edi

	mov byte[__lspci_structRead], 0

	mov eax, dword[edi]
	mov dword[__lspci_structRead+1], eax

	mov edi, __lspci_str_value

	mov al, byte[__lspci_structRead+3]
	and al, 0x7f
	shl eax, 24

	mov ecx, 2
	mov edi,  __lspci_str_value
	call  __lspci_intToStr

	mov al, byte[__lspci_structRead+2]
	and al, 0xf8
	shr al, 3
	shl eax, 24

	inc edi
	mov ecx, 2
	call  __lspci_intToStr

	mov al, byte[__lspci_structRead+2]
	and al, 0x07
	shl eax, 28

	inc edi
	mov ecx, 1
	call __lspci_intToStr

	mov eax, "WRAP"
	mov dh, 2
	int 0x42

	mov ax, dx
	mov edi, __lspci_wrapStructRead
	mov dh, 1
	mov bl, 2
	int 0x42

	mov edi, __lspci_structRead

	mov eax, dword[__lspci_structRead]
	rol eax, 16

	mov edi, __lspci_str_data
	mov ecx, 4
	call __lspci_intToStr

	inc edi
	mov ecx, 4
	call __lspci_intToStr

	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	mov edi, __lspci_str
	mov ecx, __lspci_str_end - __lspci_str
	mov dh, 1
	mov bl, 6
	int 0x42

	pop edi

	add edi, 4
	cmp dword[edi], 0
	jne __lspci_printLoop

	mov dh, 3
	int 0x43

__lspci_intToStr:
	rol eax, 4

	push eax
	and al, 0x0f

	cmp al, 0x0a
	jae __lspci_intToStr_letter

	add al, '0'
	
	stosb
	pop eax
	loop __lspci_intToStr
	ret

__lspci_intToStr_letter:
	add al, 'A'-0x0a

	stosb
	pop eax
	loop __lspci_intToStr
	ret

__lspci_initstr:
	db " | BDF     | Vendor:Device | ", 10
	db " |---------|---------------| "
__lspci_initstr_end:

__lspci_str:
	db 10, " | "
__lspci_str_value:
	db "xx:xx.x | "
__lspci_str_data:
	db "XXXX:XXXX     | "
__lspci_str_end:

__lspci_wrapStructRead:
	dd __lspci_structRead ; edi
	dd 0 ; ecx
	dd 0 ; ptr
	db 2 ; func #
	db 0 ; object offset


__lspci_structRead:
	dd 0

__lspci_wrapStructFind:
	dd __lspci_structFind ; edi
	dd 0 ; ecx
	dd __lspci_devices ; ptr
	db 0 ; func #
	db 1 ; object offset

__lspci_structFind:
	db 0x00
	dw 0
	dd 0x000000

__lspci_devices:

