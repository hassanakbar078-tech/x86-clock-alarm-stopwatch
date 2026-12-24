
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h
                     
.model small
.stack 100h

.data

msg db '========= DIGITAL CLOCK =========',13,10
    db 'Press any key to return to menu',13,10,13,10,'$'

.code

main proc

    mov ax, @data
    mov ds, ax

    mov ax, 0003h
    int 10h

    mov ah, 09h
    lea dx, msg
    int 21h

clock_loop:

    ; Get current system time

    mov ah, 2Ch
    int 21h

    ; Display Hours

    mov al, ch
    call display_time

    mov dl, ':'
    mov ah, 02h
    int 21h

    ; Display Minutes

    mov al, cl
    call display_time

    mov dl, ':'
    mov ah, 02h
    int 21h

    ; Display Seconds

    mov al, dh
    call display_time

    ; Move cursor to time position

    mov ah, 02h
    mov bh, 0
    mov dh, 4
    mov dl, 0
    int 10h

    ; Check keyboard

    mov ah, 01h
    int 16h

    jz clock_loop

    ; Read pressed key

    mov ah, 00h
    int 16h

    mov ah, 4Ch
    int 21h

main endp

; Convert decimal number into two ASCII digits

display_time proc

    push ax
    push bx
    push dx

    xor ah, ah
    mov bl, 10
    div bl

    ; Display tens digit

    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    ; Display units digit

    mov dl, ah
    add dl, '0'
    mov ah, 02h
    int 21h

    pop dx
    pop bx
    pop ax

    ret

display_time endp

end main




ret




