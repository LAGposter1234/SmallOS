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

mov ax, 0A000h
mov es, ax
mov bx, 100*320 + 160   ; x=160, y=100
mov byte [es:bx], 15    ; color 15

loop:
int 2Ch
jmp loop

int 21h

image_end:
dw data_end - data

data:

data_end:
