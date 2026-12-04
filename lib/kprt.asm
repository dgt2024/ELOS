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
	push edi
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
	pop esi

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
	inc edi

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

	cli
	jmp $

kprt_fs:
	dw 0
	;ESI=FILENAME w/ ARGS,ECX=SIZE
	;ESI=NAME,AX=CODE CMHNDL,BL=FLAGS,ECX=NAMESIZE,DX=DESC -> DX=PDHNDL

kprt_execHndl:
	dw 0

kprt_ptr:
	dd 0

kprt_data:

	
