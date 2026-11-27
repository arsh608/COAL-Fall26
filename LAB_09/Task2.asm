INCLUDE Irvine32.inc

; ROL vs RCL:
;   ROL rotates the 8 bits of the operand only: the bit leaving bit 7 goes
;   straight back into bit 0 (and is also copied into CF).
;   RCL rotates through the Carry Flag (a 9-bit rotation): the old CF enters
;   bit 0 and the bit leaving bit 7 becomes the new CF. So the result of RCL
;   depends on the value CF had before the instruction - that is why CLC is
;   used first to make CF a known 0.

.data
original    BYTE 96h                    ; test value 1001 0110b
rolResult   BYTE ?
rclResult   BYTE ?
rclCF       BYTE ?

msgOrig     BYTE "Original byte (96h)  : ", 0
msgRol      BYTE "ROL by 3             : ", 0
msgRcl      BYTE "CLC, then RCL by 1   : ", 0
msgCF       BYTE "    CF = ", 0
msgHex1     BYTE "   (", 0
msgHex2     BYTE "h)", 0

.code
main PROC
    ; ---------- original in binary ----------
    mov     edx, OFFSET msgOrig
    call    WriteString
    mov     bl, original
    call    ShowBinary
    call    Crlf

    ; ---------- ROL by 3 ----------
    mov     al, original
    rol     al, 3                       ; 1001 0110 -> 1011 0100 (B4h)
    mov     rolResult, al

    mov     edx, OFFSET msgRol
    call    WriteString
    mov     bl, rolResult
    call    ShowBinary
    call    Crlf

    ; ---------- restore, CLC, RCL by 1 ----------
    mov     al, original                ; restore original byte
    clc                                 ; CF = 0
    rcl     al, 1                       ; 1001 0110 -> 0010 110[0], CF = old bit 7 = 1
    mov     rclResult, al
    mov     bl, 0
    adc     bl, 0                       ; BL = CF
    mov     rclCF, bl

    mov     edx, OFFSET msgRcl
    call    WriteString
    mov     bl, rclResult
    call    ShowBinary
    mov     edx, OFFSET msgCF
    call    WriteString
    movzx   eax, rclCF
    call    WriteDec
    call    Crlf

    exit
main ENDP

;------------------------------------------------------------
; ShowBinary
; Prints BL as exactly 8 binary digits, then its hex value.
; Each bit is moved into CF with SHL and tested with JC/JNC.
; Receives: BL = byte to print
;------------------------------------------------------------
ShowBinary PROC
    push    ecx
    push    ebx
    mov     ecx, 8                      ; 8 bits
NextBit:
    shl     bl, 1                       ; highest bit -> CF
    mov     al, '0'
    jnc     PrintBit                    ; CF = 0 -> print '0'
    mov     al, '1'                     ; CF = 1 -> print '1'
PrintBit:
    call    WriteChar
    loop    NextBit

    pop     ebx                         ; original BL again
    mov     edx, OFFSET msgHex1
    call    WriteString
    movzx   eax, bl
    push    ebx
    mov     ebx, 1
    call    WriteHexB
    pop     ebx
    mov     edx, OFFSET msgHex2
    call    WriteString
    pop     ecx
    ret
ShowBinary ENDP
END main
