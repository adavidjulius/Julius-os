[org 0x7c00]
[bits 16]

start:
    cli

    ; setup segments
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7c00

    ; print message
    mov si, msg
.print:
    lodsb
    or al, al
    jz load_kernel
    mov ah, 0x0e
    int 0x10
    jmp .print

; ------------------------
; LOAD KERNEL
; ------------------------
load_kernel:
    mov bx, 0x1000
    mov dh, 5

.read:
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dl, 0x00
    int 0x13
    jc disk_error
    add bx, 512
    inc cl
    dec dh
    jnz .read

; ------------------------
; SETUP GDT
; ------------------------

gdt_start:
gdt_null: dq 0x0

gdt_code: dq 0x00CF9A000000FFFF
gdt_data: dq 0x00CF92000000FFFF

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ------------------------
; ENTER PROTECTED MODE
; ------------------------

    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp 0x08:protected_mode

; ------------------------
; 32-bit CODE
; ------------------------
[bits 32]

protected_mode:
    mov ax, 0x10
    mov ds, ax
    mov ss, ax
    mov esp, 0x90000

    call 0x1000

halt:
    hlt
    jmp halt

disk_error:
    hlt

msg db "Booting Julius (PM)...", 0

times 510-($-$$) db 0
dw 0xAA55
