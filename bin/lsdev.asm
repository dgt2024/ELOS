__lsdev_main:
	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov word[__lsdev_out], dx

	mov ax, dx
	mov edi, __lsdev_msg
	mov ecx, __lsdev_msg_end - __lsdev_msg
	mov dh, 1
	mov bl, 6
	int 0x42

	mov esi, 0x100000
	mov ecx, 0x10000

__lsdev_loop:
	push esi
	push ecx
	cmp byte[esi], 0
	je __lsdev_next

	cmp byte[esi+1], 0
	je __lsdev_common

	cmp byte[esi+1], 1
	je __lsdev_pci

__lsdev_next:
	pop ecx
	pop esi
	add esi, 8
	loop __lsdev_loop

	mov dh, 3
	int 0x43

__lsdev_common:
	mov eax, dword[esi+4]
	mov dword[__lsdev_commonMsg_data], eax	

	mov ax, word[__lsdev_out]
	mov edi, __lsdev_commonMsg
	mov ecx, __lsdev_commonMsg_end - __lsdev_commonMsg
	mov dh, 1
	mov bl, 6
	int 0x42
	jmp __lsdev_next

__lsdev_pci:
	mov al, byte[esi+6]
	and al, 0x7f
	shl eax, 24

	mov ecx, 2
	mov edi, __lsdev_pciMsg_data
	call __lsdev_intToStr

	mov al, byte[esi+5]
	and al, 0xf8
	shr al, 3
	shl eax, 24

	inc edi
	mov ecx, 2
	call __lsdev_intToStr

	mov al, byte[esi+5]
	and al, 0x07
	shl eax, 28

	inc edi
	mov ecx, 1
	call __lsdev_intToStr

	mov ax, word[__lsdev_out]
	mov edi, __lsdev_pciMsg
	mov ecx, __lsdev_pciMsg_end - __lsdev_pciMsg
	mov dh, 1
	mov bl, 6
	int 0x42
	jmp __lsdev_next

__lsdev_intToStr:
	rol eax, 4

	push eax
	and al, 0x0f

	cmp al, 0x0a
	jae __lsdev_intToStr_letter

	add al, '0'
	
	stosb
	pop eax
	loop __lsdev_intToStr
	ret

__lsdev_intToStr_letter:
	add al, 'A'-0x0a

	stosb
	pop eax
	loop __lsdev_intToStr
	ret

; each device:
; | Type   | Description |
__lsdev_msg:
	db " | Type   | Description | ", 10
	db " |--------|-------------| "
__lsdev_msg_end:

__lsdev_commonMsg:
	db 10, " | Common | "
__lsdev_commonMsg_data:
	db "xxxx        | "
__lsdev_commonMsg_end:

__lsdev_pciMsg:
	db 10, " | PCI    | "
__lsdev_pciMsg_data:
	db "xx:xx.x     | "
__lsdev_pciMsg_end:

__lsdev_out:
	dw 0