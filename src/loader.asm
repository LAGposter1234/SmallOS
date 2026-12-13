;ax = error

s32_offset equ 4
size_offset equ 7
image_offset equ 9

load_executable: ; int load_executable(void)
cmp byte [es:0], 'S' ; check for magic
jne .invalid
cmp byte [es:1], 'O'
jne .invalid
cmp byte [es:2], 'S'
jne .invalid

cmp byte [es:s32_offset], 0
jne .enables32

.run:
mov cx, [es:size_offset] ; calculate the jump address,
add cx, image_offset
pop ax ; discard the return address,
push es ; and jump to the program. in a really weird way because some website said it was faster
push word image_offset
retf

.enables32:
call SMALL32__SETMODE
jmp .run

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
