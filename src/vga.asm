SMALL32_FRAMEBUFFER_SEGMENT equ 2000
MODE13HPIXELCOUNT equ 320 * 200

SMALL32__SETMODE:
mov ax, 0013h
int 10h
ret

SMALL32__EXIT:
mov ah, 0Fh
int 10h
cmp al, 13h
jne .done

mov ax, 0003h
int 10h

.done:
ret

small32internal__checkmode:
push ax
mov ah, 0Fh
int 10h
cmp al, 13h
pop ax
jne .yes

.no:
mov dx, 0
ret

.yes:
mov dx, 1
ret

