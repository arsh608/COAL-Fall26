INCLUDE Irvine32.inc

.data
val1        DWORD 12
val2        DWORD 25
val3        DWORD 38
espBefore   DWORD ?
espAfter    DWORD ?

msgSum      BYTE "AddThree(12, 25, 38) = ", 0
msgBefore   BYTE "ESP before PUSHes = ", 0
msgAfter    BYTE "ESP after cleanup = ", 0
msgBal      BYTE "Stack is balanced.", 0
msgH        BYTE "h", 0

.code
main PROC
    mov     espBefore, esp

    push    val3                        ; arguments pushed in reverse order
    push    val2
    push    val1
    call    AddThree                    ; EAX = 75
    add     esp, 12                     ; C convention: caller removes 3 * 4 bytes

    mov     espAfter, esp

    mov     edx, OFFSET msgSum
    call    WriteString
    call    WriteDec
    call    Crlf
    call    Crlf

    mov     edx, OFFSET msgBefore
    call    WriteString
    mov     eax, espBefore
    call    WriteHex
    mov     edx, OFFSET msgH
    call    WriteString
    call    Crlf
    mov     edx, OFFSET msgAfter
    call    WriteString
    mov     eax, espAfter
    call    WriteHex
    mov     edx, OFFSET msgH
    call    WriteString
    call    Crlf

    mov     eax, espAfter
    cmp     eax, espBefore
    jne     Done
    mov     edx, OFFSET msgBal
    call    WriteString
    call    Crlf
Done:
    exit
main ENDP

;------------------------------------------------------------
; AddThree
; Adds three DWORD stack parameters (C calling convention).
; Stack frame after PUSH EBP / MOV EBP, ESP:
;   [ebp + 0]  = saved EBP
;   [ebp + 4]  = return address
;   [ebp + 8]  = first argument  (12)
;   [ebp + 12] = second argument (25)
;   [ebp + 16] = third argument  (38)
; Returns: EAX = sum
;------------------------------------------------------------
AddThree PROC
    push    ebp                         ; save caller's EBP
    mov     ebp, esp                    ; EBP = base of this stack frame

    mov     eax, [ebp + 8]              ; first argument
    add     eax, [ebp + 12]             ; + second argument
    add     eax, [ebp + 16]             ; + third argument

    pop     ebp                         ; restore caller's EBP
    ret                                 ; caller cleans the arguments
AddThree ENDP
END main
