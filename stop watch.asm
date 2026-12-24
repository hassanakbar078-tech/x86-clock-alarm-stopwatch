
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h



.model small
.stack 100h

.data

heading db '===== DIGITAL STOPWATCH =====',13,10
        db 'S = START',13,10
        db 'P = PAUSE',13,10
        db 'R = RESET',13,10
        db 'Q = QUIT',13,10,13,10
        db 'TIME: $'

elapsed dw 0
last_sec db 0
running db 0
started db 0

.code

main proc

    mov ax, @data
    mov ds, ax

    mov ax, 0003h
    int 10h

    mov ah, 09h
    lea dx, heading
    int 21h

    mov ax, 0
    call display_time

main_loop:

    ; Check keyboard

    mov ah, 06h
    mov dl, 0FFh
    int 21h

    jz check_timer

    cmp al, 'S'
    je start_watch

    cmp al, 's'
    je start_watch

    cmp al, 'P'
    je pause_watch

    cmp al, 'p'
    je pause_watch

    cmp al, 'R'
    je reset_watch

    cmp al, 'r'
    je reset_watch

    cmp al, 'Q'
    je exit_program

    cmp al, 'q'
    je exit_program

    jmp check_timer

start_watch:

    cmp running, 1
    je main_loop

    cmp started, 1
    je resume_watch

    mov elapsed, 0
    mov started, 1

resume_watch:

    mov ah, 2Ch
    int 21h

    mov last_sec, dh
    mov running, 1

    mov ax, elapsed
    call display_time

    jmp main_loop

pause_watch:

    mov running, 0
    jmp main_loop

reset_watch:

    mov elapsed, 0
    mov running, 0
    mov started, 0

    mov ax, 0
    call display_time

    jmp main_loop

check_timer:

    cmp running, 1
    jne main_loop

    mov ah, 2Ch
    int 21h

    cmp dh, last_sec
    je main_loop

    mov last_sec, dh

    inc elapsed

    cmp elapsed, 6000
    jb update_display

    mov elapsed, 0

update_display:

    mov ax, elapsed
    call display_time

    jmp main_loop

exit_program:

    mov ah, 4Ch
    int 21h

main endp


; DISPLAY TIME MM:SS

display_time proc

    push ax
    push bx
    push cx
    push dx
    push si

    mov si, ax

    ; Set cursor position

    mov ah, 02h
    mov bh, 0
    mov dh, 7
    mov dl, 6
    int 10h

    ; Restore original time

    mov ax, si

    ; Convert seconds into minutes and seconds

    xor dx, dx
    mov bx, 60
    div bx

    mov cx, dx

    ; Display minutes

    call print_two

    ; Display colon

    mov dl, ':'
    mov ah, 02h
    int 21h

    ; Display seconds

    mov ax, cx
    call print_two

    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret

display_time endp


; PRINT TWO DIGITS

print_two proc

    push ax
    push bx
    push cx
    push dx

    xor dx, dx
    mov bx, 10
    div bx

    mov cx, dx

    ; Tens digit

    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    ; Units digit

    mov ax, cx
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    pop dx
    pop cx
    pop bx
    pop ax

    ret

print_two endp

end main





ret




