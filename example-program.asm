bits 16
org 0

db "SOS"
db 1
db 0
dw 0000h
dw image_end - image

image:
start:
push cs
pop ds

mov si, message
int 22h

int 21h

image_end:
dw data_end - data

data:

message db "Hello, World!", 0

data_end:
