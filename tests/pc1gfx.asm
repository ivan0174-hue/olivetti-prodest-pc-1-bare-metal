; PC1GFX.COM - demo del modo nascosto 160x200 a 16 colori del Yamaha V6355D (Prodest PC1)
; Palette a 16 sfumature scelte tra 512 colori, fasce diagonali. Un tasto per uscire.
; nasm -f bin -o PC1GFX.COM pc1gfx.asm      (GPLv3)
org 0x100
        mov ax, 0x0004          ; prima il modo CGA 320x200 (programma il CRTC)
        int 0x10
        mov dx, 0x3D8
        mov al, 0x4A            ; bit 6: modo 160x200x16
        out dx, al
        mov dx, 0x3D9
        xor al, al              ; bordo nero
        out dx, al
        ; palette: 16 voci, R (bit 0-2) poi G<<4 | B
        mov dx, 0x3DD
        mov al, 0x40
        out dx, al
        mov dx, 0x3DE
        mov si, pal
        mov cx, 32
.p:     lodsb
        out dx, al
        loop .p
        mov dx, 0x3DD
        mov al, 0x80
        out dx, al
        ; disegno: fasce diagonali di 16 sfumature
        mov ax, 0xB800
        mov es, ax
        xor bx, bx              ; y
.row:   mov ax, bx
        shr ax, 1
        mov cx, 80
        mul cx
        mov di, ax
        test bl, 1
        jz .even
        add di, 0x2000
.even:  xor cx, cx              ; x (a coppie di pixel)
.col:   mov ax, cx
        call color
        mov dh, al
        shl dh, 4               ; pixel sinistro nel nibble alto
        mov ax, cx
        inc ax
        call color
        or al, dh
        stosb
        add cx, 2
        cmp cx, 160
        jb .col
        inc bx
        cmp bx, 200
        jb .row
        xor ah, ah
        int 0x16
        mov ax, 0x0003
        int 0x10
        ret
; colore = ((x + y) / 10) mod 16   (AX = x, BX = y)
color:  add ax, bx
        mov dl, 10
        div dl
        and al, 15
        ret
pal:    db 0,0x00, 0,0x01, 0,0x02, 0,0x03, 0,0x04, 0,0x05, 0,0x06, 0,0x07
        db 1,0x07, 2,0x06, 3,0x05, 4,0x04, 5,0x13, 6,0x22, 7,0x31, 7,0x70
