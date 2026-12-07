; ARGUMENTS
; input:
; AL = what do u wanna find out
; output:
; AX = number (ax.bx for fixed integers)
; SI = string
kerndetail_handler:
cmp al, 0
je .version

cmp al, 1
je .versionstr
jmp .done

.version:
mov ax, VERSIONINTMAJ
mov bx, VERSIONINTMIN
jmp .done

.versionstr:
mov si, kernel_version
jmp .done

.done:
iret
