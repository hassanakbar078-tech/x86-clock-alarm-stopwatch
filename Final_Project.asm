
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h


.model small
.stack 100h

.data
    heading db 13,10,'===== COAL FINAL PROJECT =====$'
    menu1 db 13,10,'1. Digital Clock$'
    menu2 db 13,10,'2. Stopwatch$'
    menu3 db 13,10,'3. Set Alarm$'
    menu4 db 13,10,'4. Exit$'
    prompt db 13,10,'Select Option: $'
    invalid db 13,10,'Invalid Option! Try Again.$'

    clock_title db 13,10,'===== DIGITAL CLOCK =====$'
    clock_exit db 13,10,'Press Q to return to menu.$'
    time_msg db 13,10,'Current Time: $'

    sw_title db 13,10,'===== STOPWATCH =====$'
    sw_controls db 13,10,'S=Start  P=Pause  R=Reset  Q=Menu$'
    sw_msg db 13,10,'Time: $'

    alarm_title db 13,10,'===== DIGITAL ALARM =====$'
    alarm_prompt db 13,10,'Enter Alarm Time (HHMM): $'
    alarm_ring db 13,10,'*** ALARM RINGING! ***$'
    alarm_invalid db 13,10,'Invalid Time! Try Again.$'
    alarm_cancel db 13,10,'Press Q to cancel alarm.$'

    current_hour db 0
    current_min db 0
    current_sec db 0

    elapsed dw 0
    last_sec db 0
    running db 0
    started db 0

    alarm_hour db 0
    alarm_min db 0
    digit1 db 0
    digit2 db 0
    digit3 db 0
    digit4 db 0

.code

main proc
    mov ax, @data
    mov ds, ax

menu:

    mov ah, 09h
    lea dx, heading
    int 21h

    mov ah, 09h
    lea dx, menu1
    int 21h

    mov ah, 09h
    lea dx, menu2
    int 21h

    mov ah, 09h
    lea dx, menu3
    int 21h

    mov ah, 09h
    lea dx, menu4
    int 21h

    mov ah, 09h
    lea dx, prompt
    int 21h

    mov ah, 01h
    int 21h

    cmp al, '1'
    je clock_option

    cmp al, '2'
    je stopwatch_option

    cmp al, '3'
    je alarm_option

    cmp al, '4'
    je exit_program

    mov ah, 09h
    lea dx, invalid
    int 21h

    jmp menu

clock_option:
    call digital_clock
    jmp menu

stopwatch_option:
    call stopwatch
    jmp menu

alarm_option:
    call alarm_program
    jmp menu

exit_program:
    mov ah, 4Ch
    int 21h

main endp

; =========================
; DIGITAL CLOCK
; =========================

digital_clock proc

    mov ah, 09h
    lea dx, clock_title
    int 21h

    mov ah, 09h
    lea dx, clock_exit
    int 21h

clock_loop:

    mov ah, 06h
    mov dl, 0FFh
    int 21h

    jz show_clock

    cmp al, 'q'
    je clock_return

    cmp al, 'Q'
    je clock_return

show_clock:

    mov ah, 2Ch
    int 21h

    mov current_hour, ch
    mov current_min, cl
    mov current_sec, dh

    mov ah, 02h
    mov dl, 13
    int 21h

    mov dl, 10
    int 21h

    mov ah, 09h
    lea dx, time_msg
    int 21h

    mov al, current_hour
    call print_two

    mov ah, 02h
    mov dl, ':'
    int 21h

    mov al, current_min
    call print_two

    mov ah, 02h
    mov dl, ':'
    int 21h

    mov al, current_sec
    call print_two

    jmp clock_loop

clock_return:
    ret

digital_clock endp

; =========================
; STOPWATCH
; =========================

stopwatch proc

    mov elapsed, 0
    mov running, 0
    mov started, 0

    mov ah, 09h
    lea dx, sw_title
    int 21h

    mov ah, 09h
    lea dx, sw_controls
    int 21h

    call display_time

stopwatch_loop:

    mov ah, 06h
    mov dl, 0FFh
    int 21h

    jz check_timer

    cmp al, 's'
    je start_watch

    cmp al, 'S'
    je start_watch

    cmp al, 'p'
    je pause_watch

    cmp al, 'P'
    je pause_watch

    cmp al, 'r'
    je reset_watch

    cmp al, 'R'
    je reset_watch

    cmp al, 'q'
    je stopwatch_return

    cmp al, 'Q'
    je stopwatch_return

check_timer:

    cmp running, 1
    jne stopwatch_loop

    mov ah, 2Ch
    int 21h

    cmp dh, last_sec
    je stopwatch_loop

    mov last_sec, dh
    inc elapsed

    call display_time
    jmp stopwatch_loop

start_watch:

    cmp running, 1
    je stopwatch_loop

    mov ah, 2Ch
    int 21h

    mov last_sec, dh
    mov running, 1
    mov started, 1

    jmp stopwatch_loop

pause_watch:

    mov running, 0
    jmp stopwatch_loop

reset_watch:

    mov elapsed, 0
    mov running, 0
    mov started, 0

    call display_time
    jmp stopwatch_loop

stopwatch_return:
    ret

stopwatch endp

; =========================
; DISPLAY STOPWATCH TIME
; =========================

display_time proc

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ax, elapsed
    xor dx, dx
    mov bx, 60
    div bx

    mov si, ax
    mov di, dx

    mov ah, 02h
    mov dl, 13
    int 21h

    mov dl, 10
    int 21h

    mov ah, 09h
    lea dx, sw_msg
    int 21h

    mov ax, si
    call print_two

    mov ah, 02h
    mov dl, ':'
    int 21h

    mov ax, di
    call print_two

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret

display_time endp

; =========================
; ALARM PROGRAM
; =========================

alarm_program proc

alarm_start:

    mov ah, 09h
    lea dx, alarm_title
    int 21h

    mov ah, 09h
    lea dx, alarm_prompt
    int 21h

    ; First digit
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb alarm_bad
    cmp al, '9'
    ja alarm_bad
    sub al, '0'
    mov digit1, al

    ; Second digit
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb alarm_bad
    cmp al, '9'
    ja alarm_bad
    sub al, '0'
    mov digit2, al

    ; Third digit
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb alarm_bad
    cmp al, '9'
    ja alarm_bad
    sub al, '0'
    mov digit3, al

    ; Fourth digit
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb alarm_bad
    cmp al, '9'
    ja alarm_bad
    sub al, '0'
    mov digit4, al

    ; Calculate hours
    mov al, digit1
    mov bl, 10
    mul bl
    add al, digit2
    mov alarm_hour, al

    ; Calculate minutes
    mov al, digit3
    mov bl, 10
    mul bl
    add al, digit4
    mov alarm_min, al

    cmp alarm_hour, 23
    ja alarm_bad

    cmp alarm_min, 59
    ja alarm_bad

    mov ah, 09h
    lea dx, alarm_cancel
    int 21h

alarm_loop:

    mov ah, 06h
    mov dl, 0FFh
    int 21h

    jz check_alarm_time

    cmp al, 'q'
    je alarm_return

    cmp al, 'Q'
    je alarm_return

check_alarm_time:

    mov ah, 2Ch
    int 21h

    cmp ch, alarm_hour
    jne alarm_loop

    cmp cl, alarm_min
    jne alarm_loop

    mov ah, 09h
    lea dx, alarm_ring
    int 21h

    mov si, 5

beep_loop:

    mov dl, 07h
    mov ah, 02h
    int 21h

    mov cx, 0FFFFh

alarm_delay:
    loop alarm_delay

    dec si
    jnz beep_loop

    mov ah, 08h
    int 21h

alarm_return:
    ret

alarm_bad:

    mov ah, 09h
    lea dx, alarm_invalid
    int 21h

    jmp alarm_start

alarm_program endp

; =========================
; PRINT TWO DIGITS
; =========================

print_two proc

    push ax
    push bx
    push dx

    xor ah, ah
    mov bl, 10
    div bl

    mov bh, ah

    mov dl, al
    add dl, '0'
    mov ah, 02h
    int 21h

    mov dl, bh
    add dl, '0'
    mov ah, 02h
    int 21h

    pop dx
    pop bx
    pop ax

    ret

print_two endp

end main


ret




