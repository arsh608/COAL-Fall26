INCLUDE Irvine32.inc

ArrayStats PROTO,
    pArray:PTR DWORD,                   ; address of the array
    count:DWORD,                        ; number of elements
    pMin:PTR DWORD,                     ; output: minimum
    pMax:PTR DWORD                      ; output: maximum

.data
values      DWORD 42, 17, 88, 5, 63, 29, 74, 51
emptyArr    DWORD 1 DUP(?)              ; used with a length of 0
minVal      DWORD ?
maxVal      DWORD ?
sumVal      DWORD ?

msgT1       BYTE "--- values = 42, 17, 88, 5, 63, 29, 74, 51 ---", 0
msgT2       BYTE "--- empty array (length 0) ---", 0
msgSum      BYTE "Sum     = ", 0
msgMin      BYTE "Minimum = ", 0
msgMax      BYTE "Maximum = ", 0

.code
main PROC
    ; ---------- test 1 : eight values ----------
    mov     edx, OFFSET msgT1
    call    WriteString
    call    Crlf
    INVOKE  ArrayStats, ADDR values, LENGTHOF values, ADDR minVal, ADDR maxVal
    call    ShowStats

    ; ---------- test 2 : zero length ----------
    mov     edx, OFFSET msgT2
    call    WriteString
    call    Crlf
    INVOKE  ArrayStats, ADDR emptyArr, 0, ADDR minVal, ADDR maxVal
    call    ShowStats

    exit
main ENDP

;------------------------------------------------------------
; ArrayStats
; Calculates the sum, minimum and maximum of a DWORD array.
; Receives: pArray, count, pMin, pMax (named stack parameters)
; Returns:  EAX = sum, [pMin] = minimum, [pMax] = maximum.
; A zero-length array returns sum = 0, min = 0, max = 0.
;------------------------------------------------------------
ArrayStats PROC USES ebx ecx esi edi,
    pArray:PTR DWORD, count:DWORD, pMin:PTR DWORD, pMax:PTR DWORD
    LOCAL   curMin:DWORD, curMax:DWORD

    mov     eax, 0                      ; sum
    mov     curMin, 0
    mov     curMax, 0
    mov     ecx, count
    jecxz   Store                       ; empty array: nothing to process

    mov     esi, pArray                 ; pointer-based traversal
    mov     ebx, [esi]
    mov     curMin, ebx                 ; first element starts as min and max
    mov     curMax, ebx
L1:
    mov     ebx, [esi]
    add     eax, ebx                    ; sum += element
    cmp     ebx, curMin
    jae     CheckMax
    mov     curMin, ebx                 ; new minimum
CheckMax:
    cmp     ebx, curMax
    jbe     Next
    mov     curMax, ebx                 ; new maximum
Next:
    add     esi, TYPE DWORD
    loop    L1

Store:
    mov     edi, pMin                   ; write results through the reference parameters
    mov     ebx, curMin
    mov     [edi], ebx
    mov     edi, pMax
    mov     ebx, curMax
    mov     [edi], ebx
    ret
ArrayStats ENDP

;------------------------------------------------------------
; ShowStats
; Displays the sum (EAX) and the minVal / maxVal variables.
;------------------------------------------------------------
ShowStats PROC
    mov     sumVal, eax
    mov     edx, OFFSET msgSum
    call    WriteString
    mov     eax, sumVal
    call    WriteDec
    call    Crlf
    mov     edx, OFFSET msgMin
    call    WriteString
    mov     eax, minVal
    call    WriteDec
    call    Crlf
    mov     edx, OFFSET msgMax
    call    WriteString
    mov     eax, maxVal
    call    WriteDec
    call    Crlf
    call    Crlf
    ret
ShowStats ENDP
END main
