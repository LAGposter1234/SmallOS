KERNEL_MALLOC_SEG equ 2000
PROGRAM_MALLOC_SEG equ 3000

malloc_kernel_index: dw 0
malloc_program_index: dw 0

; ax = how many bytes am i asking for?
; ax = return (int)
; si = return (*)
malloc_kernel:
add ax, [malloc_kernel_index]
jc .out_of_memory

;TODO make memory allocator

.out_of_memory:
mov ax, 0
call kernel_panic
