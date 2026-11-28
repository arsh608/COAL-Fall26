INCLUDE Irvine32.inc

.data
numbers     DWORD 4, 7, 10, 13, 16

msgBefore   BYTE "Array before UpdateArray : ", 0
msgAfter    BYTE "Array after  UpdateArray : ", 0
msgSpace    BYTE "  ", 0

.code
main PROC
    mov     edx, OFFSET msgBefore
    call    WriteString
    call    ShowArray

    push    LENGTHOF numbers            ; count, passed by value      -> [ebp + 12]
    push    OFFSET numbers              ; address, passed by reference -> [ebp + 8]
    call    UpdateArray                 ; RET 8 removes both arguments

    mov     edx, OFFSET msgAfter
    call    WriteString
    call    ShowArray

    exit
main ENDP

;------------------------------------------------------------
; UpdateArray
; Adds 5 to every element of the caller's DWORD array (STDCALL).
; Stack:  [ebp + 8]  = address of the array
;         [ebp + 12] = number of elements
; Returns: nothing; all changed registers are restored.
;------------------------------------------------------------
UpdateArray PROC
    push    ebp
    mov     ebp, esp
    push    esi                         ; save every register this procedure changes
    push    ecx

    mov     esi, [ebp + 8]              ; ESI -> caller's original array
    mov     ecx, [ebp + 12]             ; loop count
L1:
    add     DWORD PTR [esi], 5          ; modify the element in place
    add     esi, TYPE DWORD
    loop    L1

    pop     ecx
    pop     esi
    pop     ebp
    ret     8                           ; STDCALL: procedure removes 2 * 4 bytes
UpdateArray ENDP

;------------------------------------------------------------
; ShowArray
; Displays the numbers array on one line.
;------------------------------------------------------------
ShowArray PROC
    mov     esi, OFFSET numbers
    mov     ecx, LENGTHOF numbers
L2:
    mov     eax, [esi]
    call    WriteDec
    mov     edx, OFFSET msgSpace
    call    WriteString
    add     esi, TYPE numbers
    loop    L2
    call    Crlf
    ret
ShowArray ENDP
END main
