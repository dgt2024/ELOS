deleteContainer:
	movzx eax, ax
	mov word[eax*8+0x1fff8], 0

	mov ebx, dword[eax*8+0x1fffc]
	movzx ax, bh ; ADDR | SIZE | FLAGS | FLAGS
	and bx, 0xf000
	and al, 0x0f
	call pageFree
	ret

registerContainer:
	; Find unused container
	mov esi, 0x20000 ; offset container.flags
	mov dx, 0 ; handles 1-indexed
	mov cx, ax
	
	; DX=handle,CX=flags,ESI=object_pointer
registerContainer_iterate:
	lodsw
	inc dx
	add esi, 6
	
	cmp esi, 0xa0000
	jae registerContainer_error
	
	test ax, ax
	jne registerContainer_iterate
	; Write to container
	mov word[esi-0x08], cx
	mov word[esi-0x06], bx
	mov dword[esi-0x04], edi
	clc ; Success
	ret

registerContainer_error:
	stc
	ret
	
getRawContainer:
	movzx eax, ax
	
	; Null flags mean non-existent
	mov dx, word[eax*8+0x1fff8] ; Container.flags
	test dx, dx
	jz getRawContainer_error
	
	mov edx, dword[eax*8+0x1fffc] ; Container.pointer
	clc ; Success
	ret

getRawContainer_error:
	stc
	ret

getRawHandle:
	call getRawAddress

	and ax, 0xf000
	mov eax, edx
	mov edi, 0x20004
	mov ecx, 0x10000

getRawHandle_loop:
	mov ebx, dword[edi]
	and bx, 0xf000

	cmp eax, ebx
	je getRawHandle_found

	add edi, 8
	loop getRawHandle_loop

	cli
	jmp $
	stc
	ret

getRawHandle_found:
	not cx
	mov dx, cx
	add dx, 2

	clc
	ret