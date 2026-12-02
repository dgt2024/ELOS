kernelProcMain:
	; note drivers were loaded from file descriptor table
	cli
	mov esi, fileDescriptorTable+6 ; 3rd index on
kernelProcMain_initLoop:
	movzx eax, word[esi]
	shl eax, 4
	mov bl, byte[esi+2]

	push esi
	mov dh, 17
	int 0x40
	pop esi

	add esi, 3
	cmp esi, fileDescriptorTable_end
	jb kernelProcMain_initLoop

	mov ax, word[0x10000]
	mov word[0x704], ax

	; print string2 on COM1
	mov edi, str
	mov ecx, str_end-str
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 13
	mov bl, 6
	int 0x40

	mov eax, "KMSG"
	mov dh, 14
	int 0x40

	mov ax, dx ; destination: PCI

	; print string2 on OUT
	mov cx, 2
	mov dh, 13
	mov bl, 7
	int 0x40

	mov eax, "OUT "
	mov dh, 14
	int 0x40

	mov ax, dx ; destination: PCI

	; print string2 on OUT
	mov edi, bootStr
	mov ecx, bootStr_end - bootStr
	mov dh, 13
	mov bl, 6
	int 0x40

	; read mod/ldfs
	mov eax, "LDFS"
	mov dh, 14
	int 0x40

	mov ax, dx

	push eax
	mov edi, listCSVFilename
	mov ecx, listCSVFilename_end - listCSVFilename
	mov dh, 13
	mov bl, 2
	int 0x40
	pop eax

	mov edi, listCSVFilename_end
listCSVLoop:
	push eax
	push edi

	mov ecx, 0xffffffff
	mov al, 0
	repne scasb ; find last reg

	dec edi
	mov eax, edi ; here should be the address of the driver

	mov dh, 18
	int 0x40

	mov ebp, edx

	pop edi
	pop eax

	push eax
	push eax
	push edi

	mov ecx, 0xffffffff
	mov al, ';'
	repne scasb ; find next disk address

	mov edi, dword[esp]
	mov eax, dword[esp+4]

	push ebp ; save address

	not ecx ; get size of filename

	mov dh, 13
	mov bl, 2
	int 0x40

	pop ebp

	pop edi
	pop eax

	mov eax, ebp
	mov bl, 1

	push eax
	push edi
	mov dh, 17
	int 0x40
	pop edi
	pop eax

	mov ecx, 0xffffffff
	mov al, ';'
	repne scasb ; find next disk address

	pop eax

	cmp byte[edi+1], 0
	jne listCSVLoop
	sti

	mov al, 0
	mov dh, 23
	int 0x40

	mov dword[kprtlibAddr], edx

	mov eax, "LDFS"
	mov dh, 14
	int 0x40

	mov edi, kprtlibFilename
	mov ecx, kprtlibFilename_end - kprtlibFilename
	mov ax, dx
	mov dh, 13
	mov bl, 2
	int 0x40

	mov edi, dword[kprtlibAddr]
	mov esi, kprtlibFilename_end
	mov ecx, 0x200
	rep movsb

	mov dh, 0
	mov esi, shellFilename
	mov ecx, shellFilename_end - shellFilename
	call dword[kprtlibAddr]
	cli
	jmp $

intToStr:
	rol eax, 4

	push eax
	and al, 0x0f

	cmp al, 0x0a
	jae intToStr_letter

	add al, '0'
	
	stosb
	pop eax
	loop intToStr
	ret

intToStr_letter:
	add al, 'A'-0x0a

	stosb
	pop eax
	loop intToStr
	ret

str:
	db "FDT Initialized", 10
str_end:

bootStr:
	db "Booting up ELOS7...", 10
bootStr_end:

kprtlibAddr:
	dd 0

shellFilename:
	db "bin/shell", 0
shellFilename_end:

kprtlibFilename:
	db "lib/kprt.lib", 0
kprtlibFilename_end:
	db 0

listCSVFilename:
	db "config/mod.cfg", 0
listCSVFilename_end:
