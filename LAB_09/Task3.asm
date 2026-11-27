INCLUDE Irvine32.inc

.data
mulProduct  WORD ?                      ; AX after MUL BL
mulCF       BYTE ?
imulProduct SWORD ?                     ; AX after IMUL BL
imulOF      BYTE ?
dividend    SDWORD -103
divisor     SDWORD 7
quotient    SDWORD ?
remainder   SDWORD ?

msgT1       BYTE "--- Unsigned: MUL 200 * 20 (8-bit operands, AX = AL * BL) ---", 0
msgProd     BYTE "Product AX = ", 0
msgHi       BYTE "Upper half AH = ", 0
msgNZ       BYTE "h  -> nonzero, product does not fit in AL (CF = OF = ", 0
msgZ        BYTE "h  -> zero, product fits in AL (CF = OF = ", 0
msgT2       BYTE "--- Signed: IMUL -48 * 5 (one operand, AX = AL * BL) ---", 0
msgSProd    BYTE "Product AX = ", 0
msgOF       BYTE "OF = ", 0
msgT3       BYTE "--- Signed: CDQ + IDIV  -103 / 7 ---", 0
msgQ        BYTE "Quotient  (EAX) = ", 0
msgR        BYTE "Remainder (EDX) = ", 0
msgCheck    BYTE "Check: divisor * quotient + remainder = ", 0
msgClose    BYTE ")", 0
msgOpen     BYTE " (", 0
msgHEnd     BYTE "h", 0

.code
main PROC
    ; ================= unsigned MUL =================
    mov     al, 200
    mov     bl, 20
    mul     bl                          ; AX = 4000 = 0FA0h, AH = 0Fh
    mov     mulProduct, ax
    mov     cl, 0
    adc     cl, 0                       ; CL = CF (1 when AH is nonzero)
    mov     mulCF, cl

    mov     edx, OFFSET msgT1
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgProd
    call    WriteString
    movzx   eax, mulProduct
    call    WriteDec
    mov     edx, OFFSET msgOpen
    call    WriteString
    mov     ebx, 2
    call    WriteHexB
    mov     edx, OFFSET msgHEnd
    call    WriteString
    mov     edx, OFFSET msgClose
    call    WriteString
    call    Crlf

    mov     edx, OFFSET msgHi
    call    WriteString
    movzx   eax, mulProduct
    shr     eax, 8                      ; EAX = AH
    mov     ebx, 1
    call    WriteHexB
    mov     edx, OFFSET msgNZ
    cmp     eax, 0
    jne     ShowMulCF
    mov     edx, OFFSET msgZ
ShowMulCF:
    call    WriteString
    movzx   eax, mulCF
    call    WriteDec
    mov     edx, OFFSET msgClose
    call    WriteString
    call    Crlf
    call    Crlf

    ; ================= signed IMUL =================
    mov     al, -48
    mov     bl, 5
    imul    bl                          ; AX = -240 = FF10h
    mov     imulProduct, ax
    mov     cl, 0
    jno     NoOverflow                  ; OF = 1 because -240 does not fit in AL
    mov     cl, 1
NoOverflow:
    mov     imulOF, cl

    mov     edx, OFFSET msgT2
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgSProd
    call    WriteString
    movsx   eax, imulProduct
    call    WriteInt
    mov     edx, OFFSET msgOpen
    call    WriteString
    mov     ebx, 2
    call    WriteHexB
    mov     edx, OFFSET msgHEnd
    call    WriteString
    mov     edx, OFFSET msgClose
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgOF
    call    WriteString
    movzx   eax, imulOF
    call    WriteDec
    call    Crlf
    call    Crlf

    ; ================= signed IDIV =================
    mov     eax, dividend               ; EAX = -103
    cdq                                 ; sign-extend EAX into EDX (EDX = FFFFFFFFh)
    mov     ebx, divisor
    idiv    ebx                         ; EAX = quotient, EDX = remainder
    mov     quotient, eax               ; save both before printing
    mov     remainder, edx

    mov     edx, OFFSET msgT3
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgQ
    call    WriteString
    mov     eax, quotient
    call    WriteInt
    call    Crlf
    mov     edx, OFFSET msgR
    call    WriteString
    mov     eax, remainder
    call    WriteInt
    call    Crlf

    ; verify: dividend = divisor * quotient + remainder
    mov     eax, divisor
    imul    eax, quotient               ; 7 * -14 = -98
    add     eax, remainder              ; -98 + -5 = -103
    mov     edx, OFFSET msgCheck
    call    WriteString
    call    WriteInt
    call    Crlf

    exit
main ENDP
END main
