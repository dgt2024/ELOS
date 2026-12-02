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
	dd _LSECTOR+4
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

	dw __hwrld_end - __hwrld
	db 01010011b
	db 0
	dd _LSECTOR+7
__hwrld_name:
	db "hwrld"
times 16 - ($ - __hwrld_name) db 0

	dw __echo_end - __echo
	db 01010011b
	db 0
	dd _LSECTOR+8
__echo_name:
	db "echo"
times 16 - ($ - __echo_name) db 0

	dw __ls_end - __ls
	db 01010011b
	db 0
	dd _LSECTOR+9
__ls_name:
	db "ls"
times 16 - ($ - __ls_name) db 0

	dw __cat_end - __cat
	db 01010011b
	db 0
	dd _LSECTOR+10
__cat_name:
	db "cat"
times 16 - ($ - __cat_name) db 0

	dw __lspci_end - __lspci
	db 01010011b
	db 0
	dd _LSECTOR+11
__lspci_name:
	db "lspci"
times 16 - ($ - __lspci_name) db 0

	dw __stat_end - __stat
	db 01010011b
	db 0
	dd _LSECTOR+12
__stat_name:
	db "stat"
times 16 - ($ - __stat_name) db 0

	dw __lsdev_end - __lsdev
	db 01010011b
	db 0
	dd _LSECTOR+13
__lsdev_name:
	db "lsdev"
times 16 - ($ - __lsdev_name) db 0

	dw __dmesg_end - __dmesg
	db 01010011b
	db 0
	dd _LSECTOR+14
__dmesg_name:
	db "dmesg"
times 16 - ($ - __dmesg_name) db 0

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
	dd _LSECTOR+15
__uart_name:
	db "uart.sys"
times 16 - ($ - __uart_name) db 0

	dw __pit_end - __pit
	db 01010011b
	db 0
	dd _LSECTOR+16
__pit_name:
	db "pit.sys"
times 16 - ($ - __pit_name) db 0

	dw __ps2_end - __ps2
	db 01010011b
	db 0
	dd _LSECTOR+17
__ps2_name:
	db "ps2.sys"
times 16 - ($ - __ps2_name) db 0

	dw __wrap_end - __wrap
	db 01010011b
	db 0
	dd _LSECTOR+18
__wrap_name:
	db "wrap.sys"
times 16 - ($ - __wrap_name) db 0

__mod_end:
times 512*5 - ($ - $$) db 0				; _LSECTOR+5 /config/mod.cfg

__modcfg:
incbin "config/mod.cfg"
__modcfg_end:

times 512*6 - ($ - $$) db 0				; _LSECTOR+8 /lib/kprt

__kprtlib:
%include "lib/kprt.asm"
__kprtlib_end:

times 512*7 - ($ - $$) db 0				; _LSECTOR+7 /bin/hwrld

section .binary.hwrld vstart=0x40002000
__hwrld:
%include "bin/hwrld.asm"
__hwrld_end:

times 512 - ($ - $$) db 0				; _LSECTOR+8 /bin/echo

section .binary.echo vstart=0x40002000
__echo:
%include "bin/echo.asm"
__echo_end:

times 512 - ($ - $$) db 0				; _LSECTOR+9 /bin/ls

section .binary.ls vstart=0x40002000
__ls:
%include "bin/ls.asm"
__ls_end:

times 512 - ($ - $$) db 0				; _LSECTOR+10 /bin/cat

section .binary.cat vstart=0x40002000
__cat:
%include "bin/cat.asm"
__cat_end:

times 512 - ($ - $$) db 0				; _LSECTOR+11 /bin/lspci

section .binary.lspci vstart=0x40002000
__lspci:
%include "bin/lspci.asm"
__lspci_end:


times 512 - ($ - $$) db 0				; _LSECTOR+12 /bin/stat

section .binary.stat vstart=0x40002000
__stat:
%include "bin/stat.asm"
__stat_end:

times 512 - ($ - $$) db 0				; _LSECTOR+13 /bin/lsdev

section .binary.lsdev vstart=0x40002000
__lsdev:
%include "bin/lsdev.asm"
__lsdev_end:

times 512 - ($ - $$) db 0				; _LSECTOR+14 /bin/lsdev

section .binary.dmesg vstart=0x40002000
__dmesg:
%include "bin/dmesg.asm"
__dmesg_end:

times 512 - ($ - $$) db 0				; _LSECTOR+15 /mod/uart.sys

section .driver.uart vstart=0x80000000
__uart:
%include "module/common/uart.asm"
__uart_end:

times 512 - ($ - $$) db 0				; _LSECTOR+16 /mod/pit.sys

section .driver.pit vstart=0x80000000
__pit:
%include "module/common/pit.asm"
__pit_end:

times 512 - ($ - $$) db 0				; _LSECTOR+17 /mod/ps2.sys

section .driver.ps2 vstart=0x80000000
__ps2:
%include "module/common/ps2.asm"
__ps2_end:

times 512 - ($ - $$) db 0				; _LSECTOR+18 /mod/wrap.sys

section .driver.wrap vstart=0x80000000
__wrap:
%include "module/common/wrap.asm"
__wrap_end:

times 512 - ($ - $$) db 0