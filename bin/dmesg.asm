__dmesg_main:
	mov eax, "KMSG"
	mov dh, 2
	int 0x42

	mov ecx, 3
	mov ax, dx
	mov dh, 1
	mov bl, 2
	int 0x42

	mov dh, 3
	int 0x43