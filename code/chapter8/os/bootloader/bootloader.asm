;******************************************
; Bootloader.asm
; A Simple Bootloader
;******************************************
bits 16
start: jmp boot

;; constant and variable definitions
msg	db	"Welcome to My Operating System!", 0ah, 0dh, 0h

boot:
  cli	; no interrupts
  xor ax, ax
  mov ds, ax              ; absolute offsets use segment zero
  mov ss, ax
  mov esp, 0x7c00         ; the 16-bit GCC ABI uses 32-bit registers
  cld

  mov		ax, 50h

  ; ;; set the buffer
	mov	es, ax
	xor	bx, bx

  mov	al, 17                          ; read sectors 2 through 18
	mov	ch, 0					      ; we are reading the second sector past us, so its still on track 0
	mov	cl, 2					      ; sector to read (The second sector)
	mov	dh, 0					      ; head number
	mov	dl, 0					      ; drive number. Remember Drive 0 is floppy drive.

  mov	ah, 0x02			      ; read floppy sector function
	int	0x13					      ; call BIOS - Read the sector
  jc .halt                ; do not jump if the disk read failed
  push word 0             ; ELF entry is a physical address below 64 KiB
  push word [500h + 0x18]
  retf                    ; transfer to segment zero, offset e_entry

.halt:
  cli
  hlt
  jmp .halt

  ; We have to be 512 bytes. Clear the rest of the bytes with 0
  times 510 - ($-$$) db 0
  dw 0xAA55				  ; Boot Signiture
