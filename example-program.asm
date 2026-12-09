bits 16
org 0

db "SOS"
db 1
db 1
dw 0000h
dw image_end - image

image:
start:
push cs
pop ds

mov ah, 02h         ; DRAWTEXT
mov si, message
mov bx, 10          ; X
mov dx, 10          ; Y
int 30h

loop:
int 2Ch
jmp loop

int 21h

image_end:
dw data_end - data

data:

message db "Hello, World!", 0

data_end:
