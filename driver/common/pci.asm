; PCI driver loader
pci_fdt:
	dd pci_initFunc, 0, pci_readFunc, 0, 0, 0, 0, 0
times 0x20 - ($ - pci_fdt) db 0
	mov edi, pci_initMessage
	mov ecx, pci_initMessage_end - pci_initMessage
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 14
	mov bl, 6
	int 0x40

	mov al, 0x00
	mov ebx, "PCI "
	mov dh, 16
	int 0x40
	ret

pci_readFunc:
	cmp byte[edi], 1
	je pci_readFunc_reg
	mov eax, dword[edi+1]
	mov al, cl
	call pci_readPort
	stosd
	ret

pci_readFunc_reg:
	movzx eax, word[edi+1]
	mov eax, dword[0x100004+eax*8]
	mov al, cl
	call pci_readPort
	stosd
	ret

pci_initFunc:
	push edi

	movzx esi, word[edi+1]
	lea esi, [0x100004+esi*8]
	mov edi, pci_devInitMessage_str
	mov ecx, 4
	rep movsb

	mov edi, pci_devInitMessage
	mov ecx, pci_devInitMessage_end - pci_devInitMessage
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 14
	mov bl, 6
	int 0x40
	
	pop edi

	mov ebx, 0x80000000
	mov ecx, 0x10000

	test byte[edi], 0x08
	jz pci_initFunc_typeloop

pci_initFunc_loop:
	mov eax, ebx
	call pci_readPort

	cmp ax, 0xffff
	je pci_initFunc_skipAll

	test byte[edi], 0x04
	jz pci_initFunc_skipdevice

	cmp ax, word[edi+3]
	je pci_initFunc_found

pci_initFunc_skipdevice:

	cmp ax, word[edi+5]
	je pci_initFunc_found

pci_initFunc_skipAll:

	add ebx, 0x800
	loop pci_initFunc_loop
	call pci_initFunc_finish
	ret

pci_initFunc_typeloop:
	mov eax, ebx
	call pci_readPort

	cmp ax, 0xffff
	je pci_initFunc_typeloopiterate

	mov bl, 0x08
	mov eax, ebx
	call pci_readPort

	rol eax, 8
	test byte[edi], 0x04
	jz pci_initFunc_skipclass

	cmp al, byte[edi+3]
	jne pci_initFunc_typeloopiterate

pci_initFunc_skipclass:
	rol eax, 8
	test byte[edi], 0x02
	jz pci_initFunc_skipsubclass

	cmp al, byte[edi+4]
	jne pci_initFunc_typeloopiterate

pci_initFunc_skipsubclass:
	rol eax, 8
	test byte[edi], 0x01
	jz pci_initFunc_skipprogif

	cmp al, byte[edi+5]
	jne pci_initFunc_typeloopiterate
pci_initFunc_skipprogif:
	jmp pci_initFunc_found

pci_initFunc_typeloopiterate:
	add ebx, 0x100
	loop pci_initFunc_typeloop
	call pci_initFunc_finish
	ret

pci_initFunc_finish:
	push edi

	movzx esi, word[edi+1]
	lea esi, [0x100004+esi*8]
	mov edi, pci_devEndMessage_str
	mov ecx, 4
	rep movsb

	mov edi, pci_devEndMessage
	mov ecx, pci_devEndMessage_end - pci_devEndMessage
	mov ax, 0 ; linux' /dev/ttyS0
	mov dh, 14
	mov bl, 6
	int 0x40

	pop edi

	mov ecx, ebx
	mov ax, word[edi+1] ; PCI device waiting
	mov dh, 14
	mov bl, 4
	int 0x40
	ret

pci_initFunc_found:
	push edi
	push ecx

	mov ecx, ebx
	mov ax, word[edi+1] ; PCI device waiting
	mov dh, 14
	mov bl, 0
	int 0x40

	pop ecx
	pop edi
	jmp pci_initFunc_typeloopiterate

pci_readPort:
	mov dx, 0xcf8
	out dx, eax

	mov dx, 0xcfc
	in eax, dx
	ret

pci_initMessage:
	db "Initializing PCI devices...", 10
pci_initMessage_end:

pci_devInitMessage:
	db "Probing for all devices type '"
pci_devInitMessage_str:
	db "XXXX'", 10
pci_devInitMessage_end:

pci_devEndMessage:
	db "Found all devices type '"
pci_devEndMessage_str:
	db "XXXX'", 10
pci_devEndMessage_end: