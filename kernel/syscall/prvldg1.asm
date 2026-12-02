userAllocate: ; BX=flags
	push eax
	mov edi, dword[0x200058]
	movzx eax, al
	and al, 0x0f
	inc al
	shl eax, 12
	add dword[0x200058], eax
	add dword[0x20005c], eax
	pop eax

	push edi
	push ebx
	call pageAllocate

	mov edi, edx
	pop eax
	mov bx, word[0x612]
	call registerContainer

	mov ax, dx
	push eax
	mov bx, word[0x612]
	call giveContainer
	
	mov eax, dword[esp]

	mov bx, word[0x612]
	call mapContainer
	pop edx
	pop edx
	ret

userCreateSingle:
	mov bx, 0x0007
	call userAllocate
	ret

userCreateShare:
	mov bx, 0x0187
	call userAllocate
	ret