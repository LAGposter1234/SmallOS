check_ctrl_c:
mov ah, 01h
int 16h
jz .no_key

cmp ax, 2E03h
je .ctrl_c

.no_key:
xor ax, ax
ret

.ctrl_c:
mov ax, 1
ret

programhealthcheck:
    call check_ctrl_c
    cmp ax, 1
    je .kil
    ret
.kil:
    int 21h
