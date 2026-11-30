__ls_main:
	mov eax, "LDFS"
	mov dh, 2
	int 0x42

	mov edi, 0x40000087
	mov al, 0
	mov ecx, 0xffffffff
	repne scasb

	not ecx

	push edi ; save end

	mov edi, 0x40000087

	mov ax, dx
	mov dh, 1
	mov bl, 2
	int 0x42
	jc __ls_notreal

	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	pop edi

	add edi, 8

__ls_loop:
	push edi
	push eax

	mov edi, __ls_div
	mov ecx, 1
	mov dh, 1
	mov bl, 6
	int 0x42

	mov eax, dword[esp]
	mov edi, dword[esp+4]

	mov ecx, 16
	mov dh, 1
	mov bl, 6
	int 0x42

	pop eax
	pop edi

	add edi, 24

	cmp byte[edi], 0
	jne __ls_loop

	mov dh, 3
	int 0x43

__ls_notreal:
	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	mov edi, __ls_err
	mov ecx, __ls_err_end - __ls_err
	mov dh, 1
	mov bl, 6
	int 0x42

	mov dh, 3
	int 0x43

__ls_err:
	db 10, "ls: error: file not found", 10
__ls_err_end:

__ls_div:
	db 10
__ls_div_end:

__ls_path:
	db "bin", 0
__ls_path_end:
