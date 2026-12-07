bits 16
org 0

_start:
push cs
pop ds
jmp main

; set_pixel
; Input: DI = linear screen index, AL = color
; Clobbers: ES
set_pixel:
push es
mov bx, 0xA000
mov es, bx
mov byte [es:di], al
pop es
ret


main:
mov ax, 0x0013
int 10h

mov ax, 0xA000
mov es, ax
xor di, di

mov al, 0
mov di, 0
.clear:
call set_pixel
inc di
inc al
cmp di, 64000
jb .clear
inc di

loop:
int 2Ch
jmp loop
