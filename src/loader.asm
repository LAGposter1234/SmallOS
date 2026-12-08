;input:
;ax = error

s32_offset equ 4
vga_offset equ 5
size_offset equ 7
image_offset equ 9

load_executable: ; int load_executable(void)
mov ax, 5000h    ; i dont know why i have this here
mov es, ax
cmp byte [es:0], 'S' ; check for magic
jne .invalid
cmp byte [es:1], 'O'
jne .invalid
cmp byte [es:2], 'S'
jne .invalid
cmp byte [es:s32_offset], 0 ; check if the program is compliant with this kernels features
jne .unsupported

cmp word [es:vga_offset], 0003h
jne .unsupported

mov cx, [es:size_offset] ; calculate the jump address,
add cx, image_offset

; mov si, running_str
; int 22h

pop ax ; discard the return address,
push es ; and jump to the program.
push word image_offset
retf

.invalid:
mov ax, 1
mov si, invalid_str
int 22h
ret

.unsupported:
mov ax, 2
mov si, unsupported_str
int 22h
ret


invalid_str: db "This program cannot be run in SOS mode.", 0Dh, 0Ah, 0
unsupported_str: db "Kernel cannot provide the services this program is asking for", 0Dh, 0Ah, 0
running_str: db "Running program...", 0Dh, 0Ah, 0
