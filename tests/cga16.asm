; CGA16.COM - modo CGA 160x100 a 16 colori (modo testo modificato: carattere DEh, 2 righe)
; Un tasto per uscire.  nasm -f bin -o CGA16.COM cga16.asm   (GPLv3)
org 0x100
        mov ax, 0x0003
        int 0x10
        mov dx, 0x3D8
        mov al, 0x01            ; 80 colonne, video spento, niente lampeggio
        out dx, al
        mov dx, 0x3D4
        mov si, crtc
        mov cx, 4
.c:     lodsw
        out dx, ax              ; AL = registro, AH = valore
        loop .c
        mov ax, 0xB800
        mov es, ax
        xor di, di
        xor bx, bx              ; riga 0..99
.row:   xor cx, cx              ; colonna 0..79
.col:   mov al, 0xDE            ; meta' destra piena: fg = pixel destro, bg = sinistro
        stosb
        mov ax, cx
        shl ax, 1               ; x del pixel sinistro = 2 * colonna
        call color
        mov dh, al
        shl dh, 4               ; sfondo (bit 4-7) = pixel sinistro
        mov ax, cx
        shl ax, 1
        inc ax
        call color              ; primo piano (bit 0-3) = pixel destro
        or al, dh
        stosb
        inc cx
        cmp cx, 80
        jb .col
        inc bx
        cmp bx, 100
        jb .row
        mov dx, 0x3D8
        mov al, 0x09            ; video acceso, sfondo a 16 colori
        out dx, al
        xor ah, ah
        int 0x16
        mov ax, 0x0003
        int 0x10
        ret
; colore = (x / 10 + y / 25) mod 16   (AX = x 0..159, BX = y 0..99)
color:  push bx
        mov dl, 10
        div dl
        mov dl, al
        mov ax, bx
        mov bl, 25
        div bl
        add al, dl
        and al, 15
        pop bx
        ret
crtc:   db 4, 0x7F, 6, 0x64, 7, 0x70, 9, 0x01
