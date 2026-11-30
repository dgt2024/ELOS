__stat_main:
	test byte[0x6ff], 0x01
	jz __stat_nx

	mov byte[__stat_text_nx], '1'

__stat_nx:
	mov eax, dword[0x60c]
	add eax, 0x200000
	mov edi, __stat_text_alloc
	mov ecx, 8
	call __stat_intToStr

	mov eax, dword[0x680]
	mov edi, __stat_text_syscall
	mov ecx, 8
	call __stat_intToStr

	mov eax, dword[0x685]
	mov edi, __stat_text_tsc
	mov ecx, 8
	call __stat_intToStr

	mov eax, "OUT "
	mov dh, 2
	int 0x42

	mov ax, dx
	mov edi, __stat_text
	mov ecx, __stat_text_end - __stat_text
	mov dh, 1
	mov bl, 6
	int 0x42
	
	mov dh, 3
	int 0x43

__stat_intToStr:
	rol eax, 4

	push eax
	and al, 0x0f

	cmp al, 0x0a
	jae __stat_intToStr_letter

	add al, '0'
	
	stosb
	pop eax
	loop __stat_intToStr
	ret

__stat_intToStr_letter:
	add al, 'A'-0x0a

	stosb
	pop eax
	loop __stat_intToStr
	ret

__stat_text:
	db 10, "CPU NX="
__stat_text_nx:
	db "0", 10, "Allocated 0x"
__stat_text_alloc:
	db "xxxxxxxx bytes", 10, "Received 0x"
__stat_text_syscall:
	db "xxxxxxxx syscalls", 10, "TSC speed 0x"
__stat_text_tsc:
	db "xxxxxxxx kHz"
__stat_text_end:

__stat_dev:
	dw 0