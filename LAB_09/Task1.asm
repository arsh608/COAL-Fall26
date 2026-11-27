INCLUDE Irvine32.inc

.data
value       BYTE 45                     ; unsigned 8-bit input
mulResult   WORD ?                      ; value * 8 (16-bit so 360 fits)
mulCF       BYTE ?
mul8Result  BYTE ?                      ; value * 8 kept in 8 bits (overflows)
mul8CF      BYTE ?
divResult   BYTE ?                      ; value / 4
divCF       BYTE ?

msgOrig     BYTE "Original value                 = ", 0
msgMul      BYTE "Value * 8  (SHL AX,3)          = ", 0
msgMul8     BYTE "Value * 8  (SHL AL,3, 8-bit)   = ", 0
msgDiv      BYTE "Value / 4  (SHR AL,2)          = ", 0
msgCF       BYTE "    CF = ", 0

.code
main PROC
    ; ---------- multiply by 8 : SHL by 3 (2^3 = 8) ----------
    movzx   ax, value                   ; AX = 0000 0000 0010 1101b (45)
    shl     ax, 3                       ; AX = 0000 0001 0110 1000b (360)
    mov     mulResult, ax
    mov     bl, 0
    adc     bl, 0                       ; BL = CF (last bit out = old bit 13 = 0)
    mov     mulCF, bl

    ; same shift done inside an 8-bit register, to show the lost bits
    mov     al, value                   ; AL = 0010 1101b
    shl     al, 3                       ; AL = 0110 1000b (104), bits 7,6,5 shifted out
    mov     mul8Result, al
    mov     bl, 0
    adc     bl, 0                       ; CF = last bit out = old bit 5 = 1
    mov     mul8CF, bl

    ; ---------- divide by 4 : SHR by 2 (2^2 = 4) ----------
    mov     al, value                   ; AL = 0010 1101b
    shr     al, 2                       ; AL = 0000 1011b (11), bits 0,1 shifted out
    mov     divResult, al
    mov     bl, 0
    adc     bl, 0                       ; CF = last bit out = old bit 1 = 0
    mov     divCF, bl

    ; ---------- display ----------
    mov     edx, OFFSET msgOrig
    call    WriteString
    movzx   eax, value
    call    WriteDec
    call    Crlf

    mov     edx, OFFSET msgMul
    call    WriteString
    movzx   eax, mulResult
    call    WriteDec
    mov     edx, OFFSET msgCF
    call    WriteString
    movzx   eax, mulCF
    call    WriteDec
    call    Crlf

    mov     edx, OFFSET msgMul8
    call    WriteString
    movzx   eax, mul8Result
    call    WriteDec
    mov     edx, OFFSET msgCF
    call    WriteString
    movzx   eax, mul8CF
    call    WriteDec
    call    Crlf

    mov     edx, OFFSET msgDiv
    call    WriteString
    movzx   eax, divResult
    call    WriteDec
    mov     edx, OFFSET msgCF
    call    WriteString
    movzx   eax, divCF
    call    WriteDec
    call    Crlf

    exit
main ENDP
END main
