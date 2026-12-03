section .filesystem						; _LSECTOR+0 /
__root:

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db "."
times 15 db 0

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db ".."
times 14 db 0

	dw __config_end - __config
	db 01010000b
	db 0
	dd _LSECTOR+1
__config_name:
	db "config"
times 16 - ($ - __config_name) db 0

	dw __lib_end - __lib
	db 01010000b
	db 0
	dd _LSECTOR+2
__lib_name:
	db "lib"
times 16 - ($ - __lib_name) db 0

	dw __bin_end - __bin
	db 01010000b
	db 0
	dd _LSECTOR+3
__bin_name:
	db "bin"
times 16 - ($ - __bin_name) db 0

	dw __mod_end - __mod
	db 01010000b
	db 0
	dd _LSECTOR+4
__mod_name:
	db "mod"
times 16 - ($ - __mod_name) db 0

__root_end:
times 512 - ($ - $$) db 0				; _LSECTOR+1 /config/
__config:

	dw __config_end - __config
	db 01010000b
	db 0
	dd _LSECTOR+1
	db "."
times 15 db 0

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db ".."
times 14 db 0

	dw __modcfg_end - __modcfg
	db 01010011b
	db 0
	dd _LSECTOR+5
__modcfg_name:
	db "mod.cfg"
times 16 - ($ - __modcfg_name) db 0

__config_end:
times 512*2 - ($ - $$) db 0				; _LSECTOR+2 /lib/
__lib:

	dw __lib_end - __lib
	db 01010000b
	db 0
	dd _LSECTOR+2
	db "."
times 15 db 0

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db ".."
times 14 db 0
	
	dw __kprtlib_end - __kprtlib
	db 01010000b
	db 0
	dd _LSECTOR+6
__kprtlib_name:
	db "kprt.lib"
times 16 - ($ - __kprtlib_name) db 0

__lib_end:
times 512*3 - ($ - $$) db 0				; _LSECTOR+3 /bin/
__bin:

	dw __bin_end - __bin
	db 01010000b
	db 0
	dd _LSECTOR+3
	db "."
times 15 db 0

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db ".."
times 14 db 0

	dw __shellcode_end - __shellcode
	db 01010011b
	db 0
	dd _LSECTOR+7
__shellcode_name:
	db "shell-code"
times 16 - ($ - __shellcode_name) db 0

	dw __shellapp_end - __shellapp
	db 01010011b
	db 0
	dd _LSECTOR+8
__shellapp_name:
	db "shell.app"
times 16 - ($ - __shellapp_name) db 0

__bin_end:
times 512*4 - ($ - $$) db 0				; _LSECTOR+4 /mod/
__mod:

	dw __mod_end - __mod
	db 01010000b
	db 0
	dd _LSECTOR+4
	db "."
times 15 db 0

	dw __root_end - __root
	db 01010000b
	db 0
	dd _LSECTOR+0
	db ".."
times 14 db 0

	dw __uart_end - __uart
	db 01010011b
	db 0
	dd _LSECTOR+9
__uart_name:
	db "uart.sys"
times 16 - ($ - __uart_name) db 0

	dw __pit_end - __pit
	db 01010011b
	db 0
	dd _LSECTOR+10
__pit_name:
	db "pit.sys"
times 16 - ($ - __pit_name) db 0

	dw __ps2_end - __ps2
	db 01010011b
	db 0
	dd _LSECTOR+11
__ps2_name:
	db "ps2.sys"
times 16 - ($ - __ps2_name) db 0

	dw __wrap_end - __wrap
	db 01010011b
	db 0
	dd _LSECTOR+12
__wrap_name:
	db "wrap.sys"
times 16 - ($ - __wrap_name) db 0

__mod_end:
times 512*5 - ($ - $$) db 0				; _LSECTOR+5 /config/mod.cfg

__modcfg:
incbin "config/mod.cfg"
__modcfg_end:

times 512*6 - ($ - $$) db 0				; _LSECTOR+6 /lib/kprt

section .lib.kprt vstart=0
__kprtlib:
%include "lib/kprt.asm"
__kprtlib_end:

times 512 - ($ - $$) db 0				; _LSECTOR+7 /bin/shell

section .bin.code vstart=0x40002000
__shellcode:
%include "staging/shell.asm"
__shellcode_end:

times 512 - ($ - $$) db 0				; _LSECTOR+8 /bin/shell

__shellapp:
incbin "staging/shell.app"
__shellapp_end:

times 512*2 - ($ - $$) db 0				; _LSECTOR+9 /mod/uart.sys

section .driver.uart vstart=0x80000000
__uart:
%include "module/common/uart.asm"
__uart_end:

times 512 - ($ - $$) db 0				; _LSECTOR+10 /mod/pit.sys

section .driver.pit vstart=0x80000000
__pit:
%include "module/common/pit.asm"
__pit_end:

times 512 - ($ - $$) db 0				; _LSECTOR+11 /mod/ps2.sys

section .driver.ps2 vstart=0x80000000
__ps2:
%include "module/common/ps2.asm"
__ps2_end:

times 512 - ($ - $$) db 0				; _LSECTOR+12 /mod/wrap.sys

section .driver.wrap vstart=0x80000000
__wrap:
%include "module/common/wrap.asm"
__wrap_end:

times 512 - ($ - $$) db 0