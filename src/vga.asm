SMALL32__SETMODE:
mov ax, 0012h
int 10h

mov ax, cs
mov fs, ax
ret

SMALL32__EXIT:
mov ah, 0Fh
int 10h
cmp al, 12h
jne .done

mov ax, 0003h
int 10h

.done:
ret
; AL = colour (0-15)
; BX = X (0-639)
; DX = Y (0-479)
SMALL32__SETPIXEL:
push ax
push bx
push cx
push dx
push si
push di
push bp
push ds
push es

mov cx, bx
xor bx, bx
mov ah, 0Ch
int 10h

pop es
pop ds
pop bp
pop di
pop si
pop dx
pop cx
pop bx
pop ax
ret

; AL = character
; BX = X
; DX = Y
SMALL32__DRAWCHAR:
push eax
push ebx
push ecx
push edx
push esi
push edi
push ebp

sub al, 20h
cmp al, 5Eh
ja .done

movzx esi, al
imul esi, 5
add esi, FONT

xor ecx, ecx
.row:
cmp cl, 5
je .done

mov al, [esi + ecx]
mov ah, 10h
xor edi, edi

.pixel:
test al, ah
jz .skip

push eax
push ebx
push edx

add bx, di
add dx, cx
mov al, 0Fh
call SMALL32__SETPIXEL

pop edx
pop ebx
pop eax

.skip:
shr ah, 1
inc edi
cmp edi, 5
jne .pixel

inc cl
jmp .row

.done:
pop ebp
pop edi
pop esi
pop edx
pop ecx
pop ebx
pop eax
ret

; DS:SI = string
; BX = X
; DX = Y
; uses AL BX and DX but they are all safe thanks to the stacky wacky poo
SMALL32__DRAWTEXT:
push ax
push bx
push dx
push si

.next:
lodsb
test al, al
jz .done

call SMALL32__DRAWCHAR
add bx, 6
jmp .next

.done:
pop si
pop dx
pop bx
pop ax
ret


SMALL32__FRAMEBUFFER: dd 0
mode_info: times 256 db 0
controller_error: db "Small32 cannot work properly on this VGA card. (Controller error)", 0Dh, 0Ah, 0
mode_error: db "Small32 cannot work properly on this VGA card. (Mode error)", 0Dh, 0Ah, 0
