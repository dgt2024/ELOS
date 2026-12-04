kprt:
	call kprt_
kprt_:
	pop ebp
	sub ebp, kprt_

	cmp dh, 1
	jae kprt_err

	movzx edx, dh
	movzx edx, word[kprt_lookup+ebp+edx*4]
	add edx, ebp
	call edx
	ret

kprt_err:
	stc
	ret

kprt_lookup:
	dw kprt_exec

kprt_exec:
	push ecx
	push edi

	push edi
	mov al, ';'
	mov ecx, 0xffffffff
	repne scasb
	pop edi

	not ecx

	push ecx

	mov eax, "LDFS"
	mov dh, 14
	int 0x40

	mov word[ebp+kprt_fs], dx

	mov ax, word[ebp+kprt_fs]

	mov al, 0
	mov dh, 22
	int 0x40

	mov dword[ebp+kprt_ptr], edx

	pop ecx
	mov esi, dword[esp]

	push ecx

	lea edi, [ebp+kprt_data]
	rep movsb

	pop ecx

	lea edi, [ebp+kprt_data]
	mov ax, word[ebp+kprt_fs]
	mov bl, 2
	mov dh, 13
	int 0x40
	;AX=DVHNDL,BL=SUBFUNC,EDI=STR,ECX=SIZE/ARG -> NO OUTPUT

	lea edi, [ebp+kprt_data]

	mov al, 0
	mov ecx, 0xffffffff
	repne scasb

kprt_exec_loop:
	push edi

	push edi
	mov al, 0
	mov ecx, 0xffffffff
	repne scasb
	mov esi, edi

	mov edi, dword[esp]

	mov al, ';'
	mov ecx, 0xffffffff
	repne scasb
	
	xchg edi, dword[esp]

	not ecx

	mov ax, word[ebp+kprt_fs]
	mov bl, 2
	mov dh, 13
	int 0x40
	
	mov al, 0
	mov dh, 22
	int 0x40

	mov edi, edx
	mov ecx, 0x200
	rep movsb

	pop edi

	mov eax, edx
	call kprt_findContainer

	cmp word[ebp+kprt_execHndl], 0
	jne kprt_exec_notCode

	pop edi
	pop esi
	pop ecx
	push edi

	mov ax, dx

	mov bl, 0xc0
	mov dh, 5
	int 0x40

	mov word[ebp+kprt_execHndl], dx
	jmp kprt_exec_iterate

kprt_exec_notCode:
	mov ax, dx
	mov bx, word[ebp+kprt_execHndl]

	mov dh, 7
	int 0x40

	mov dh, 8
	int 0x40
	jmp kprt_exec_iterate

kprt_exec_iterate:
	pop edi

	mov al, ';'
	mov ecx, 0xffffffff
	repne scasb

	cmp byte[edi], 0
	jne kprt_exec_loop

	clc
	ret

kprt_findContainer:
	mov dh, 18
	int 0x40

	and ax, 0xf000
	mov eax, edx
	mov edi, 0x20004
	mov ecx, 0x10000

kprt_findContainer_loop:
	mov ebx, dword[edi]
	and bx, 0xf000

	cmp eax, ebx
	je kprt_findContainer_found

	add edi, 8
	loop kprt_findContainer_loop

	mov dx, word[ebp+kprt_execHndl]
	stc
	ret

kprt_findContainer_found:
	not cx
	mov dx, cx
	add dx, 2

	clc
	ret

kprt_fs:
	dw 0
	;ESI=FILENAME w/ ARGS,ECX=SIZE
	;ESI=NAME,AX=CODE CMHNDL,BL=FLAGS,ECX=NAMESIZE,DX=DESC -> DX=PDHNDL

kprt_execHndl:
	dw 0

kprt_ptr:
	dd 0

kprt_initptr:
	dd 0

kprt_data:
