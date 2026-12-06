; Linked Data Filesystem
ldfs_fdt:
	dd 0, 0, ldfs_readFunc, 0, 0, 0, 0, ldfs_ctrlFunc
times 0x20 - ($ - ldfs_fdt) db 0
	mov al, 0x00
	mov ebx, "LDFS"
	mov dh, 15
	int 0x40
	ret

ldfs_readFunc:
	call ldfs_findFile
	jc ldfs_readFunc_err

	mov bx, word[ebp+2]
	and bx, 0x77f7

	mov ecx, 0xffffffff
	mov al, 0
	repne scasb

	mov ax, word[ebp]
	shr ax, 12

	mov dh, 24
	int 0x40

	mov dword[edi], edx
	mov edi, edx

	movzx ecx, word[esi]
	dec ecx
	shr ecx, 9
	inc ecx
ldfs_findFile_readLoop:
	push ecx

	mov ecx, dword[ldfs_pwd]
	mov ax, word[ldfs_disk]
	mov dh, 13
	mov bl, 2
	int 0x40

	pop ecx

	add edi, 508 ; next sector

	mov eax, dword[edi]
	mov dword[ldfs_pwd], eax
	loop ldfs_findFile_readLoop
	clc
	ret

ldfs_readFunc_err:
	stc
	ret

ldfs_findFile:
	mov eax, dword[0x7df8]
	mov dword[ldfs_pwd], eax

	mov ax, word[0x7dfc]
	mov word[ldfs_pwd+4], ax

	mov dword[ldfs_findFile_ptr], edi

	mov bl, 0x80

ldfs_findFile_loop:
	push edi
	push ecx

	mov edi, ldfs_free
	mov ecx, dword[ldfs_pwd]
	mov ax, word[ldfs_disk]
	mov dh, 13
	mov bl, 2
	int 0x40

	pop ecx
	pop edi

	mov esi, ldfs_free

	movzx ebp, word[ldfs_pwd+4]
	lea ebp, [esi+ebp]
	mov edx, ecx

	mov al, '/'
	repne scasb

	je ldfs_findFile_fileItem

	mov bl, 0

ldfs_findFile_fileItem:
	sub edx, ecx
	sub edi, edx
	dec edx
ldfs_findFile_findLoop:
	cmp byte[esi+edx+8], 0
	jne ldfs_findFile_nextItem

	cmp byte[esi+edx+7], 0
	je ldfs_findFile_nextItem

	test byte[esi+2], bl
	jnz ldfs_findFile_nextItem

	push edi
	push esi
	push ecx

	mov ecx, edx
	add esi, 8
ldfs_findFile_strcmp:
	lodsb

	scasb
	jne ldfs_findFile_nextItem_PUSH

	loop ldfs_findFile_strcmp

	pop ecx
	pop esi
	pop edi

	mov eax, dword[esi+4]
	mov dword[ldfs_pwd], eax

	mov ax, word[esi]
	mov word[ldfs_pwd+4], ax

	add edi, edx
	mov ebp, esi
	mov esi, ldfs_free

	inc edi

	cmp byte[edi-1], ';'
	je ldfs_findFile_end

	cmp byte[edi-1], 0
	jne ldfs_findFile_loop
ldfs_findFile_end:
	ret

ldfs_findFile_nextItem_PUSH:
	pop ecx
	pop esi
	pop edi
ldfs_findFile_nextItem:
	add esi, 24

	cmp esi, ebp
	jae ldfs_findFile_unexistent

	cmp dword[esi], 0xffffffff
	jne ldfs_findFile_findLoop

ldfs_findFile_nextPage:
	cli
	jmp $

ldfs_findFile_unexistent:
	stc
	ret

ldfs_ctrlFunc:
	push ecx
	mov byte[ldfs_mainDevType], 1
	mov word[ldfs_mainDevType+1], cx

	mov eax, "PCI "
	mov dh, 14
	int 0x40

	mov ax, dx ; destination: PCI

	mov edi, ldfs_mainDevType
	mov ecx, 0
	mov dh, 13
	mov bl, 2
	int 0x40

	mov eax, dword[ldfs_mainDevType]

	mov edi, ldfs_mainDevMessage_ven
	mov ecx, 4
	call intToStr

	mov edi, ldfs_mainDevMessage_dev
	mov ecx, 4
	call intToStr

	mov edi, ldfs_mainDevMessage
	mov ecx, ldfs_mainDevMessage_end - ldfs_mainDevMessage
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 13
	mov bl, 6
	int 0x40
	pop ecx

	mov word[ldfs_disk], cx
	ret

ldfs_findFile_ptr:
	dd 0

ldfs_pwd:
	dd 0
	dw 0

ldfs_mainDevType:
	dw 0, 0

ldfs_mainDevMessage:
	db "Main disk device set to "
ldfs_mainDevMessage_dev:
	db "XXXX:"
ldfs_mainDevMessage_ven:
	db "XXXX", 10
ldfs_mainDevMessage_end:

ldfs_disk:
	dw 0

ldfs_free:
