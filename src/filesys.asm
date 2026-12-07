SFS_START_SECTOR  equ 33
SFS_FILECOUNT     equ 32
SFS_FILE_SIZE     equ 5
SFS_METADATA_SIZE equ 34
SFS_DATA_SECTORS  equ SFS_FILE_SIZE - 1
SFS_DATA_SIZE     equ SFS_DATA_SECTORS * 512
SFS_SLOT_SIZE     equ SFS_FILE_SIZE * 512

sfs_format:
mov ax, SFS_START_SECTOR
mov si, sfs_basic_header
call write_sector
ret

; DS:SI = output buffer
; CF = error

sfs_dir:
mov di, si
mov bx, 1

.loop:
mov ax, bx
mov si, sfs_buffer

push bx
call sfs_read_file
pop bx

jc .error

cmp byte [sfs_buffer], 0
je .next

mov si, sfs_buffer

.copy:
lodsb
test al, al
jz .name_done

mov [di], al
inc di
jmp .copy

.name_done:
mov byte [di], ' '
inc di

.next:
inc bx
cmp bx, SFS_FILECOUNT + 1
jb .loop

mov byte [di], 0
clc
ret

.error:
stc
ret

sfs_buffer:
times SFS_SLOT_SIZE db 0

; AX = file ID
; DS:SI = destination for metadata sector
; CF = error

sfs_read_file:
cmp ax, 1
jb .error

cmp ax, SFS_FILECOUNT
ja .error

dec ax
mov bx, ax
shl ax, 2
add ax, bx
add ax, SFS_START_SECTOR + 1

mov bx, si
push ds
pop es

call read_sector
jc .error

mov bx, [si + 32]
mov es, bx
xor bx, bx

inc ax
mov cx, SFS_DATA_SECTORS
call read_sectors
jc .error

clc
ret

.error:
stc
ret

; AX = file ID (1-based)
; DS:SI = complete file buffer (SFS_SLOT_SIZE bytes)
; CF = error

sfs_write_file:
cmp ax, 1
jb .error

cmp ax, SFS_FILECOUNT
ja .error

dec ax
mov bx, ax
shl ax, 2
add ax, bx
add ax, SFS_START_SECTOR + 1

mov cx, SFS_FILE_SIZE

.write:
push ax
push cx
push si

call write_sector

pop si
pop cx
pop ax

jc .error

inc ax
add si, 512
loop .write

clc
ret

.error:
stc
ret

; AX = file ID
; DS:SI = filename (null terminated)
; DS:DI = file contents (null terminated)
; CF = error

sfs_write_file_string:
cmp ax, 1
jb .error

cmp ax, SFS_FILECOUNT
ja .error

; Preserve arguments
push ax
push si
push di

; Clear complete file buffer
mov di, sfs_buffer
xor al, al
mov cx, SFS_SLOT_SIZE
rep stosb

; Restore pointers
pop di
pop si
pop ax

; Save file ID
push ax

; Copy filename (maximum 31 characters + null)
mov bx, sfs_buffer
mov cx, 32

.copy_name:
lodsb
mov [bx], al
inc bx
test al, al
jz .name_done
loop .copy_name

jmp .copy_error

.name_done:
; Load segment
mov word [sfs_buffer + 32], 0x5000

; Copy contents
mov si, di
mov bx, sfs_buffer + 512
mov cx, SFS_DATA_SIZE

.copy_data:
jcxz .copy_error

lodsb
mov [bx], al
inc bx
dec cx

test al, al
jnz .copy_data

.write:
pop ax

; Calculate first sector
dec ax
mov bx, ax
shl ax, 2
add ax, bx
add ax, SFS_START_SECTOR + 1

; Write complete file slot
mov si, sfs_buffer
mov cx, SFS_FILE_SIZE

.write_loop:
push ax
push cx
push si

call write_sector

pop si
pop cx
pop ax

jc .write_error

inc ax
add si, 512
loop .write_loop

clc
ret

.copy_error:
pop ax

.error:
stc
ret

.write_error:
stc
ret

; DS:SI = filename
; AX = 1 if found, 0 if not
; CF = error

sfs_find_file:
push si
mov bx, 1

.loop:
mov ax, bx
mov si, sfs_buffer

push bx
call sfs_read_file
pop bx

jc .error

pop si
push si

mov di, sfs_buffer
mov cx, 32

.compare:
lodsb
cmp al, [di]
jne .next_file

test al, al
jz .found

inc di
loop .compare

.found:
pop si
mov ax, bx
clc
ret

.next_file:
inc bx
cmp bx, SFS_FILECOUNT + 1
jb .loop

pop si
xor ax, ax
clc
ret

.error:
pop si
xor ax, ax
stc
ret

; AX = file ID
; CF = error

sfs_exec_file:
cmp ax, 1
jb .error

cmp ax, SFS_FILECOUNT
ja .error

; Calculate metadata LBA
dec ax
mov bx, ax
shl ax, 2
add ax, bx
add ax, SFS_START_SECTOR + 1

; Read metadata
mov bx, sfs_buffer
push ds
pop es
call read_sector
jc .error

; ES = load segment
mov bx, [sfs_buffer + 32]
mov es, bx

; Load all data sectors
xor bx, bx
inc ax
mov cx, SFS_DATA_SECTORS
call read_sectors
jc .error

clc
ret

.error:
stc
ret

sfs_basic_header:
db "SFS"
dw SFS_FILECOUNT
times 512 - ($ - sfs_basic_header) db 0

null_file:
times 32 db 0
dw 5000h
times 512 - ($ - null_file) db 0
db 0xCD, 0x21
times SFS_SLOT_SIZE - ($ - null_file) db 0
