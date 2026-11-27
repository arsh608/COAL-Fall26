INCLUDE Irvine32.inc

; Test operands (each 64-bit value = high DWORD : low DWORD)
;   A = 12345678h : 00000005h
;   B = 01111111h : FFFFFFFFh
;
; Addition : low  00000005h + FFFFFFFFh = 1_00000004h -> CF = 1 (carry)
;            high 12345678h + 01111111h + CF = 1345678Ah
;   If ADD were used on the high DWORD instead of ADC, the carry from the
;   low half would be lost and the high result would be 13456789h (wrong by 1).
;
; Subtraction : low  00000005h - FFFFFFFFh = 00000006h with a borrow -> CF = 1
;               high 12345678h - 01111111h - CF = 11234566h
;   If SUB were used on the high DWORD instead of SBB, the borrow would be
;   ignored and the high result would be 11234567h (too large by 1).

.data
aHigh       DWORD 12345678h
aLow        DWORD 00000005h
bHigh       DWORD 01111111h
bLow        DWORD 0FFFFFFFFh
sumHigh     DWORD ?
sumLow      DWORD ?
difHigh     DWORD ?
difLow      DWORD ?

msgA        BYTE "A       = ", 0
msgB        BYTE "B       = ", 0
msgSum      BYTE "A + B   = ", 0
msgDif      BYTE "A - B   = ", 0
msgSep      BYTE " : ", 0
msgNote1    BYTE "  (carry from low half added by ADC)", 0
msgNote2    BYTE "  (borrow from low half subtracted by SBB)", 0

.code
main PROC
    ; ---------- 64-bit addition ----------
    mov     eax, aLow
    add     eax, bLow                   ; low DWORDs, CF = carry out
    mov     sumLow, eax
    mov     eax, aHigh
    adc     eax, bHigh                  ; high DWORDs + carry
    mov     sumHigh, eax

    ; ---------- 64-bit subtraction ----------
    mov     eax, aLow
    sub     eax, bLow                   ; low DWORDs, CF = borrow
    mov     difLow, eax
    mov     eax, aHigh
    sbb     eax, bHigh                  ; high DWORDs - borrow
    mov     difHigh, eax

    ; ---------- display ----------
    mov     edx, OFFSET msgA
    mov     eax, aHigh
    mov     ebx, aLow
    call    Show64
    call    Crlf

    mov     edx, OFFSET msgB
    mov     eax, bHigh
    mov     ebx, bLow
    call    Show64
    call    Crlf
    call    Crlf

    mov     edx, OFFSET msgSum
    mov     eax, sumHigh
    mov     ebx, sumLow
    call    Show64
    mov     edx, OFFSET msgNote1
    call    WriteString
    call    Crlf

    mov     edx, OFFSET msgDif
    mov     eax, difHigh
    mov     ebx, difLow
    call    Show64
    mov     edx, OFFSET msgNote2
    call    WriteString
    call    Crlf

    exit
main ENDP

;------------------------------------------------------------
; Show64
; Prints a label and a 64-bit value as  HIGH : LOW  in hex.
; Receives: EDX = OFFSET label, EAX = high DWORD, EBX = low DWORD
;------------------------------------------------------------
Show64 PROC
    call    WriteString
    call    WriteHex                    ; high DWORD
    mov     edx, OFFSET msgSep
    call    WriteString
    mov     eax, ebx
    call    WriteHex                    ; low DWORD
    ret
Show64 ENDP
END main
