bits 16
org 0

%define VERSION "1.0-exbuild3"
%define VERSIONINTMAJ 1
%define VERSIONINTMIN 0

kernel_start:
    cli

    mov ax, 1000h
    mov ds, ax
    mov ss, ax
    mov sp, 0FFFFh

    ; get boot drive

    push ds
    xor ax, ax
    mov ds, ax
    mov dl, [8000h]
    pop ds

    ; dont modify dl after this

    ; register interrupts

    mov ax, 21h
    mov bx, 1000h
    mov cx, exit_handler
    call register_interrupt

    mov ax, 22h
    mov bx, 1000h
    mov cx, print_handler
    call register_interrupt

    mov ax, 23h
    mov bx, 1000h
    mov cx, get_line_handler
    call register_interrupt

    mov ax, 24h
    mov bx, 1000h
    mov cx, htoi_handler
    call register_interrupt

    mov ax, 25h
    mov bx, 1000h
    mov cx, itoh_handler
    call register_interrupt

    mov ax, 26h
    mov bx, 1000h
    mov cx, read_sector_handler
    call register_interrupt

    mov ax, 27h
    mov bx, 1000h
    mov cx, write_sector_handler
    call register_interrupt

    mov ax, 28h
    mov bx, 1000h
    mov cx, get_char_handler
    call register_interrupt

    mov ax, 29h
    mov bx, 1000h
    mov cx, clear_handler
    call register_interrupt

    mov ax, 2Ah
    mov bx, 1000h
    mov cx, sfs_writefile_handler
    call register_interrupt

    mov ax, 2Bh
    mov bx, 1000h
    mov cx, print_colour_handler
    call register_interrupt

    mov ax, 2Ch
    mov bx, 1000h
    mov cx, yeild_handler
    call register_interrupt

    mov ax, 2Dh
    mov bx, 1000h
    mov cx, kerndetail_handler
    call register_interrupt

    mov ax, 30h
    mov bx, 1000h
    mov cx, small32_handler
    call register_interrupt

    .os:

    mov si, shell_prefix
    call print_msg

.getline:
    mov si, line_buffer
    call get_line

    push si
    mov si, newline
    call print_msg
    pop si

    call handle_command

    jmp .os

exit_handler:
    mov ax, 1000h
    mov ds, ax
    call SMALL32__EXIT
    jmp kernel_start.os

print_handler:
    call programhealthcheck
    call print_msg
    iret

get_line_handler:
call programhealthcheck
    call get_line
    iret

read_sector_handler:
call programhealthcheck
    call read_sector
    iret

write_sector_handler:
call programhealthcheck
    call write_sector
    iret

get_char_handler:
call programhealthcheck
    call get_char
    iret

clear_handler:
call programhealthcheck
    mov ax, 0B800h
    mov es, ax
    xor di, di
    mov ax, 0720h
    mov cx, 2000
    rep stosw

    mov ah, 02h
    xor bh, bh
    xor dx, dx
    int 10h
    iret

htoi_handler:
call programhealthcheck
    call htoi
    iret
itoh_handler:
call programhealthcheck
    call itoh
    iret

sfs_writefile_handler:
call programhealthcheck
    call sfs_write_file_string
    iret

print_colour_handler:
call programhealthcheck
    call print_msg_colour
    iret

yeild_handler:
    call programhealthcheck
    iret

small32_handler:
; ah is command

cmp ah, 00h
je .setpx
cmp ah, 01h
je .drawchr
cmp ah, 02h
je .drawtxt

iret

.setpx:
mov si, small32notactivestr
int 22h
iret
.drawchr:
call SMALL32__DRAWCHAR
iret
.drawtxt:
call SMALL32__DRAWTEXT
iret
.nosmall32:
mov si, small32notactivestr
int 22h
int 21h

%include "font.asm"
%include "vga.asm"
%include "loader.asm"
%include "memory.asm"
%include "panic.asm"
%include "kerndetail.asm"
%include "programhealthcheck.asm"
%include "keyboard.asm"
%include "interrupt.asm"
%include "command.asm"
%include "disk.asm"
%include "filesys.asm"

; arg1 - si (this routine is copied from boot.asm)
print_msg:
.start:
    mov al, [si]
    cmp al, 0
    je .done
    ; it is not 0
    ; print the character in al
    mov ah, 0x0e
    int 0x10
    inc si
    jmp .start
.done:
    ret

; arg1 - si
; colour - bl
print_msg_colour:
.start:
    mov al, [si]
    cmp al, 0
    je .done
    cmp al, 0Ah
    je .newline
    ; it is not 0
    ; print the character in al
    push cx
    mov ah, 0x09
    mov bh, 0
    mov cx, 1
    int 0x10
    pop cx
    ; advance cursor
    mov ah, 0x03
    mov bh, 0
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    inc si
    jmp .start

.newline:
    push ax
    mov ah, 0x0E
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10
    pop ax
    inc si
    jmp .start

.done:
    ret

    ;; THIS IS SEPERATE FUNCTION ABABABDHHFIOWJEF SPLITTER THINGY NOTICE ME
htoi:
    xor bx, bx

.loop:
    lodsb
    test al, al
    jz .done

    cmp al, '0'
    jb .done
    cmp al, '9'
    jbe .number

    and al, 0DFh
    sub al, 'A' - 10
    jmp .add

.number:
    sub al, '0'

.add:
    xor ah, ah
    mov dx, ax

    shl bx, 1
    shl bx, 1
    shl bx, 1
    shl bx, 1

    add bx, dx
    jmp .loop

.done:
    mov ax, bx
    ret

    ; NOTICE AGIAN NEW FUNCTION NOTICE ME AAAAAAAAAAAAAAA

; ax = value
; si = output buffer
; output = 4 hex characters + 0

itoh:
    mov bx, ax
    mov cx, 4

.loop:
    rol bx, 1
    rol bx, 1
    rol bx, 1
    rol bx, 1
    mov al, bl
    and al, 0Fh

    cmp al, 9
    jbe .digit
    add al, 'A' - 10
    jmp .store

.digit:
    add al, '0'

.store:
    mov [si], al
    inc si
    loop .loop

    mov byte [si], 0
    ret


cold_reboot:
    cli

    ; Disable NMI
    in      al, 0x70
    or      al, 0x80
    out     0x70, al

    ; Wait until the keyboard controller can accept a command
.wait:
    in      al, 0x64
    test    al, 0x02
    jnz     .wait

    ; Pulse the CPU reset line
    mov     al, 0xFE
    out     0x64, al

    ; This should never be reached
.hang:
    hlt
    jmp     .hang

kernel_boot_msg:
    db "SmallOS Kernel Booted!", 0Dh, 0Ah, 0

kernel_version:
    db "SmallOS ", VERSION, 0Dh, 0Ah, 0

shell_prefix:
    db "ssh# ", 0

line_buffer:
    times 128 db 0

newline:
    db 0Dh, 0Ah, 0

cmd_clear:
    db "clear", 0
cmd_reboot:
    db "reboot", 0
cmd_help:
    db "help", 0
cmd_ver:
    db "version", 0
cmd_dir:
    db "ls", 0
screen_backup:
    times 4000 db 0
screen_cursor:
.x:
db 0
.y:
db 0

small32notactivestr:
    db "A program has tried to envoke the Small32 ABI when it is inactive. We took it to the firing squad.", 0Dh, 0Ah, 0

times (32*512)-($-$$) db 0
