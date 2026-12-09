bits 16
org 0x7c00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov [boot_drive], dl
    mov [0x8000], dl

    mov ah, 00h
    mov al, 03h
    int 10h

    mov si, boot_msg
    call print_msg

    ; load 16 bit kernel
    mov ax, 0x1000
    mov es, ax ; segment
    mov ah, 02h ; read sectors
    mov al, 20h ; 32 of them
    mov ch, 0 ; cylander 0
    mov cl, 2 ; sector 2? ig?
    mov dh, 0 ; head 0
    mov dl, [boot_drive] ; drive
    mov bx, 0 ; offset
    int 13h ; me fav interrupt (totally)

    jc error ; jump if error

    jmp enter_unreal

    jmp $

error:
    mov si, error_msg
    call print_msg
    cli
    hlt

; arg1 - si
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

enter_unreal:
    cli

    in al, 92h
    or al, 02h
    and al, 0FEh
    out 92h, al

    lgdt [gdtr]

    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 08h:pm_entry

bits 16
    pm_entry:
    mov ax, 10h
    mov fs, ax
    mov eax, cr0
    and eax, 0FFFFFFFEh
    mov cr0, eax
    jmp 0000h:rm_entry

    rm_entry:
    jmp 1000h:0000h

    align 8
    gdt:
    dq 0
    dq 0x008F9A000000FFFF
    dq 0x008F92000000FFFF
    gdt_end:

    gdtr:
    dw gdt_end - gdt - 1
    dd gdt

boot_msg:
    db "SmallOS Booting...", 0Dh, 0Ah, 0

error_msg:
    db "Disk Error!", 0Dh, 0Ah, 0

boot_drive:
    db 0

times 446-($-$$) db 0

db 0x80
db 0x01, 0x01, 0x00
db 0xDA
db 0xFE, 0xFF, 0xFF
dd 0x00000001
dd 0x0000003F

times 48 db 0

dw 0xAA55
