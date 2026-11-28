INCLUDE Irvine32.inc

.data
source      BYTE "ASSEMBLY LAB 10", 0   ; characters copied into the local array

msgString   BYTE "Local string : ", 0
msgLen      BYTE "Length       : ", 0

.code
main PROC
    call    BuildMessage                ; EAX = length of the message

    mov     edx, OFFSET msgLen
    call    WriteString
    call    WriteDec
    call    Crlf

    exit
main ENDP

;------------------------------------------------------------
; BuildMessage
; Builds "ASSEMBLY LAB 10" in a local BYTE array on the stack,
; displays it, and counts its characters.
; Returns: EAX = message length
;------------------------------------------------------------
BuildMessage PROC
    LOCAL   msgBuf[20]:BYTE,            ; local character array (on the stack)
            msgLength:DWORD             ; local length variable
    ; MASM generates PUSH EBP / MOV EBP,ESP / SUB ESP,n here automatically

    ; ---------- fill the local array (including the null terminator) ----------
    lea     edi, msgBuf                 ; runtime address of the local array
    mov     esi, OFFSET source
CopyLoop:
    mov     al, [esi]
    mov     [edi], al
    inc     esi
    inc     edi
    cmp     al, 0                       ; null terminator copied?
    jne     CopyLoop

    ; ---------- display it ----------
    mov     edx, OFFSET msgString
    call    WriteString
    lea     edx, msgBuf                 ; WriteString needs the address in EDX
    call    WriteString
    call    Crlf

    ; ---------- count the characters ----------
    mov     msgLength, 0
    lea     esi, msgBuf
CountLoop:
    cmp     BYTE PTR [esi], 0
    je      CountDone
    inc     msgLength
    inc     esi
    jmp     CountLoop
CountDone:
    mov     eax, msgLength              ; return the length in EAX
    ret                                 ; MASM adds LEAVE before RET
BuildMessage ENDP
END main
