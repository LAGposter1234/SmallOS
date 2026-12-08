bits 16
org 0

db "SOS"
db 1
db 0
dw 0003h
dw image_end - image

image:
start:
push cs
pop ds

mov si, msg
int 22h
int 21h

image_end:
dw data_end - data

data:
msg db "Hello, World!", 0dh, 0ah, 0

data_end:
