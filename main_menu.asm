
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h


.model small
.stack 100h

.data
    heading db 13,10,'===== DIGITAL CLOCK PROJECT =====$'
    option1 db 13,10,'1. Digital Clock$'
    option2 db 13,10,'2. Stopwatch$'
    option3 db 13,10,'3. Set Alarm$'
    option4 db 13,10,'4. Exit$'
    prompt db 13,10,'Select an option: $'

    clock_msg db 13,10,'Digital Clock Selected Successfully!$'
    stopwatch_msg db 13,10,'Stopwatch Selected Successfully!$'
    alarm_msg db 13,10,'Alarm Selected Successfully!$'
    invalid db 13,10,'Invalid option!$'
    back_msg db 13,10,'Press any key to return to menu...$'

.code

main proc
    mov ax, @data
    mov ds, ax

menu:

    mov ah, 09h
    lea dx, heading
    int 21h

    mov ah, 09h
    lea dx, option1
    int 21h

    mov ah, 09h
    lea dx, option2
    int 21h

    mov ah, 09h
    lea dx, option3
    int 21h

    mov ah, 09h
    lea dx, option4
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

    jmp wait_key

clock_option:
    mov ah, 09h
    lea dx, clock_msg
    int 21h
    jmp wait_key

stopwatch_option:
    mov ah, 09h
    lea dx, stopwatch_msg
    int 21h
    jmp wait_key

alarm_option:
    mov ah, 09h
    lea dx, alarm_msg
    int 21h

wait_key:
    mov ah, 09h
    lea dx, back_msg
    int 21h

    mov ah, 08h
    int 21h

    jmp menu

exit_program:
    mov ah, 4Ch
    int 21h

main endp
end main


ret




