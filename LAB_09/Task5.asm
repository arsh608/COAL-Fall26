INCLUDE Irvine32.inc

; Packed word layout:  bits 15-9 = YEAR_OFFSET, bits 8-5 = MONTH, bits 4-0 = DAY
; 266Ah = 0010 011|0 011|0 1010
;          YEAR=19  MONTH=3  DAY=10

.data
packed      WORD 266Ah
day         BYTE ?
month       BYTE ?
year        WORD ?
shrdAX      WORD ?
shrdDX      WORD ?

msgPacked   BYTE "Packed word        = 266Ah", 0
msgDay      BYTE "DAY   (bits 0-4)   = ", 0
msgMonth    BYTE "MONTH (bits 5-8)   = ", 0
msgYear     BYTE "YEAR  (1980 + bits 9-15) = ", 0
msgShrd     BYTE "SHRD AX, DX, 4  with AX = 234Bh, DX = 7654h", 0
msgAX       BYTE "  AX after = ", 0
msgDX       BYTE "  DX after = ", 0
msgGroup    BYTE "  4-bit group entering AX from DX = ", 0
msgH        BYTE "h", 0

.code
main PROC
    ; ---------- DAY : bits 0-4 ----------
    mov     ax, packed                  ; copy of the packed word
    and     ax, 001Fh                   ; keep 5 bits -> 01010b = 10
    mov     day, al

    ; ---------- MONTH : bits 5-8 ----------
    mov     ax, packed
    shr     ax, 5                       ; move bit 5 down to bit 0
    and     ax, 000Fh                   ; keep 4 bits -> 0011b = 3
    mov     month, al

    ; ---------- YEAR : bits 9-15 ----------
    mov     ax, packed
    shr     ax, 9                       ; move bit 9 down to bit 0
    and     ax, 007Fh                   ; keep 7 bits -> 19
    add     ax, 1980                    ; calendar year = 1999
    mov     year, ax

    mov     edx, OFFSET msgPacked
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgDay
    call    WriteString
    movzx   eax, day
    call    WriteDec
    call    Crlf
    mov     edx, OFFSET msgMonth
    call    WriteString
    movzx   eax, month
    call    WriteDec
    call    Crlf
    mov     edx, OFFSET msgYear
    call    WriteString
    movzx   eax, year
    call    WriteDec
    call    Crlf
    call    Crlf

    ; ---------- SHRD ----------
    ; SHRD shifts AX right by 4; the 4 vacated high bits of AX are filled
    ; with the LOW 4 bits of DX (4h). DX is only read, never written, so it
    ; keeps 7654h. Result: 234Bh -> x234h with x = 4 -> 4234h.
    mov     ax, 234Bh
    mov     dx, 7654h
    shrd    ax, dx, 4
    mov     shrdAX, ax
    mov     shrdDX, dx

    mov     edx, OFFSET msgShrd
    call    WriteString
    call    Crlf
    mov     ebx, 2                      ; WriteHexB: 2 bytes
    mov     edx, OFFSET msgAX
    call    WriteString
    movzx   eax, shrdAX
    call    WriteHexB
    mov     edx, OFFSET msgH
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgDX
    call    WriteString
    movzx   eax, shrdDX
    call    WriteHexB
    mov     edx, OFFSET msgH
    call    WriteString
    call    Crlf

    mov     edx, OFFSET msgGroup
    call    WriteString
    movzx   eax, shrdDX
    and     eax, 0Fh                    ; low nibble of DX = 4h (0100b)
    mov     ebx, 1
    call    WriteHexB
    mov     edx, OFFSET msgH
    call    WriteString
    call    Crlf

    exit
main ENDP
END main
