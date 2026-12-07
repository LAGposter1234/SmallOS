kernel_panic:
push ax
mov ax, 3
int 10h
pop ax
mov si, panic_str
int 22h
cmp ax, 0
je .outofmem
jmp .general
.outofmem:
mov si, outofmem
int 22h
jmp $

.general:
mov si, general
int 22h
jmp $

panic_str:
db "Holy SHITBALLS! I just ", 0

outofmem:
db " ran out of memory!", 0

general:
db " kernel paniked!", 0
