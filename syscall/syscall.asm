kernelABIStart:
	; int 0x30 Return from ISR
	mov dword[0x982], 0xae000008
	mov word[0x980], IRQCall_return
	; int 0x40 Driver ABI
	mov dword[0xa02], 0xae000019
	mov word[0xa00], kernelABIDriver
	; int 0x41 Update Page
	mov dword[0xa0a], 0xae000008
	mov word[0xa08], kernelABIDriverR0
	; TSS setup
	mov word[0x504], 0x7800
	mov word[0x508], 0x10
	mov word[0x50c], 0x7400
	mov word[0x510], 0x21
	mov word[0x560], 0x1300
	mov word[0x5e0], 0x5001
	mov word[0x5f8], 0x6001
	mov word[0x3ff8], 0x0003
	mov word[0x5000], 0x83
	mov word[0x5008], 0x4003
	mov word[0x5ff8], 0x3001
	ret

kernelABIDriver:
	inc dword[0x680]

	cmp word[0x612], 0
	je kernelABIDriver_notproc
	mov byte[0x200032], 0x40 ; last syscall #
	mov byte[0x200033], dh ; last syscall function
	inc word[0x200036] ; syscall count
kernelABIDriver_notproc:
	movzx edx, dh
	pushad
	call dword[kernelABIDriver_lookup+edx*4]
	mov dword[esp+20], edx
	mov dword[esp+24], ecx
	popad
	pushfd
	pop dword[esp+8]
	iretd

kernelABIDriver_lookup:
	dd pageAllocate
	dd pageFree
	dd registerContainer
	dd getRawContainer
	dd deleteContainer
	dd createProcedure
	dd registerProcedure
	dd giveContainer
	dd mapContainer
	dd getRawHandle
	dd registerDriver
	dd mapDriver
	dd runDriver
	dd endDriver
	dd runDevice
	dd searchDevice
	dd createDevice
	dd endDevice
	dd loadDriver
	dd getRawAddress
	dd registerInterrupt
	dd sendNotification
	dd readNotification
	dd userCreateSingle
	dd userCreateShare
	dd userAllocate

kernelABIDriverR0:
	inc dword[0x680]

	cmp word[0x612], 0
	je kernelABIDriverR0_notproc
	;mov byte[0x200032], 0x41 ; last syscall #
	;mov byte[0x200033], dh ; last syscall function
	;inc word[0x200036] ; syscall count
kernelABIDriverR0_notproc:

	movzx edx, dh
	call dword[kernelABIDriverR0_lookup+edx*4]
	iretd

kernelABIDriverR0_lookup:
	dd userUpdatePage
	dd userUpdateIDT
	dd userUpdateCR3
	dd userSetStateDown
	dd userYieldScheduler
	dd userEndProcedure
