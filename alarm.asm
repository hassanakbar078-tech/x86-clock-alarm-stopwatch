
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h



.model small
.stack 100h

.data

heading db '======= DIGITAL ALARM SYSTEM =======',13,10
        db 'Enter Alarm Time (HHMM): $'

set_msg db 13,10,'Alarm Successfully Set!',13,10
        db 'Waiting for Alarm...',13,10
        db 'Press Q to Quit',13,10,'$'

ring_msg db 13,10,13,10
         db '!!!!!!!! ALARM RINGING !!!!!!!!',13,10
         db 'Press any key to exit...$'

invalid_msg db 13,10,'Invalid Time! Try Again.',13,10,'$'

alarm_hour db 0
alarm_min db 0

.code

main proc

    mov ax, @data
    mov ds, ax

start:

    mov ax, 0003h
    int 10h

    mov ah, 09h
    lea dx, heading
    int 21h

    ; Read first hour digit

    mov ah, 01h
    int 21h

    sub al, '0'
    cmp al, 2
    ja invalid_time

    mov bl, al

    ; Read second hour digit

    mov ah, 01h
    int 21h

    sub al, '0'
    cmp al, 9
    ja invalid_time

    mov bh, al

    ; Calculate hours

    mov al, bl
    mov dl, 10
    mul dl
    add al, bh

    cmp al, 23
    ja invalid_time

    mov alarm_hour, al

    ; Read first minute digit

    mov ah, 01h
    int 21h

    sub al, '0'
    cmp al, 5
    ja invalid_time

    mov bl, al

    ; Read second minute digit

    mov ah, 01h
    int 21h

    sub al, '0'
    cmp al, 9
    ja invalid_time

    mov bh, al

    ; Calculate minutes

    mov al, bl
    mov dl, 10
    mul dl
    add al, bh

    mov alarm_min, al

    ; Confirmation

    mov ah, 09h
    lea dx, set_msg
    int 21h

alarm_loop:

    ; Check Q key

    mov ah, 06h
    mov dl, 0FFh
    int 21h

    jnz check_quit

    jmp check_time

check_quit:

    cmp al, 'Q'
    je exit_program

    cmp al, 'q'
    je exit_program

check_time:

    ; Get current system time

    mov ah, 2Ch
    int 21h

    ; Compare hours

    cmp ch, alarm_hour
    jne alarm_loop

    ; Compare minutes

    cmp cl, alarm_min
    jne alarm_loop

    ; Display alarm message

    mov ah, 09h
    lea dx, ring_msg
    int 21h

    ; Repeat beep 5 times

    mov si, 5

beep_again:

    mov dl, 07h
    mov ah, 02h
    int 21h

    ; Delay

    mov cx, 0FFFFh

delay_loop:

    loop delay_loop

    dec si
    jnz beep_again

    ; Wait for key

    mov ah, 00h
    int 16h

    jmp exit_program

invalid_time:

    mov ah, 09h
    lea dx, invalid_msg
    int 21h

    jmp start

exit_program:

    mov ah, 4Ch
    int 21h

main endp

end main



ret




