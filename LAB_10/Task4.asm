INCLUDE Irvine32.inc

.data
n           DWORD 6

msgResult   BYTE "RecursiveFactorial(6) = ", 0
msgEnter    BYTE "  enter  n = ", 0
msgReturn   BYTE "  return n = ", 0
msgValue    BYTE "   value = ", 0
msgBase     BYTE "   (base case)", 0

.code
main PROC
    push    n                           ; parameter on the stack
    call    RecursiveFactorial          ; EAX = 720; RET 4 removed the argument

    mov     edx, OFFSET msgResult
    call    WriteString
    call    WriteDec
    call    Crlf

    exit
main ENDP

;------------------------------------------------------------
; RecursiveFactorial
; Calculates n! recursively.
; Stack frame of every call:
;   [ebp + 0] = saved EBP of the caller
;   [ebp + 4] = return address
;   [ebp + 8] = n for this call
; Returns: EAX = n!   (RET 4 removes this call's argument)
;------------------------------------------------------------
RecursiveFactorial PROC
    push    ebp
    mov     ebp, esp

    mov     edx, OFFSET msgEnter        ; trace: show n on entry
    call    WriteString
    mov     eax, [ebp + 8]
    call    WriteDec
    call    Crlf

    mov     eax, [ebp + 8]              ; EAX = n
    cmp     eax, 0
    ja      Recurse                     ; n > 0 -> recursive case
    mov     eax, 1                      ; base case: 0! = 1
    jmp     Finish

Recurse:
    dec     eax
    push    eax                         ; argument n - 1
    call    RecursiveFactorial          ; EAX = (n - 1)!
    mul     DWORD PTR [ebp + 8]         ; EAX = n * (n - 1)!

Finish:
    push    eax                         ; trace: show the value being returned
    mov     edx, OFFSET msgReturn
    call    WriteString
    mov     eax, [ebp + 8]
    call    WriteDec
    mov     edx, OFFSET msgValue
    call    WriteString
    pop     eax
    call    WriteDec
    cmp     DWORD PTR [ebp + 8], 0
    jne     NoBase
    mov     edx, OFFSET msgBase
    call    WriteString
NoBase:
    call    Crlf

    pop     ebp
    ret     4                           ; remove this call's n
RecursiveFactorial ENDP
END main
