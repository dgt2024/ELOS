__cat_main:
	mov eax, "LDFS"
	mov dh, 2
	int 0x42

	mov edi, 0x40000088
	mov al, 0
	mov ecx, 0xffffffff
	repne scasb

	not ecx

	push edi ; save end

	mov edi, 0x40000088

	mov ax, dx
	mov dh, 1
	mov bl, 2
	int 0x42
	jc __cat_notreal

	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	pop edi

	push edi
	push eax

	mov edi, __cat_div
	mov ecx, 1
	mov dh, 1
	mov bl, 6
	int 0x42

	pop eax
	pop edi

	mov ecx, 0xffffffff
	mov dh, 1
	mov bl, 6
	int 0x42

	mov dh, 3
	int 0x43

__cat_notreal:
	mov eax, "OUT "
	mov dh, 2
	int 0x42
	mov ax, dx

	mov edi, __cat_err
	mov ecx, __cat_err_end - __cat_err
	mov dh, 1
	mov bl, 6
	int 0x42

	mov dh, 3
	int 0x43

__cat_err:
	db 10, "cat: error: file not found", 10
__cat_err_end:

__cat_div:
	db 10
__cat_div_end:

__cat_path:
	db "bin", 0
__cat_path_end:
