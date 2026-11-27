; DISPLAY: A=0..6 -> chu so, A=7 -> dau gach. Thay doi A va DPTR.
DISPLAY:
        MOV     DPTR,#DISPLAY_CODES
        MOVC    A,@A+DPTR
        MOV     LED_PORT,A
        RET

DISPLAY_CODES:
        DB      03FH,006H,05BH,04FH,066H,06DH,07DH,040H

; DELAY_MS: R7=1..255, R7 ve 0. Timer1 12 MHz: 1000 tick = 1 ms.
DELAY_MS:
        CLR     TR1
        CLR     TF1
        MOV     TIMER1_HI,#0FCH
        MOV     TIMER1_LO,#018H
        SETB    TR1
DLY_WAIT:
        JNB     TF1,DLY_WAIT
        DJNZ    R7,DELAY_MS
        CLR     TR1
        CLR     TF1
        RET

; WAIT_IDLE: di chuyen cac doan a..f trong khi cho. Tra A=1..6.
; Thay doi A, B, C, DPTR, R0, R1, R5, R6, R7; bao toan R2..R4.
WAIT_IDLE:
        MOV     A,#DASH
        LCALL   DISPLAY
        MOV     R0,#01H                ; mat na a..f
        MOV     R1,#IDLE_MS
        MOV     R6,#DEBOUNCE
IDL_POLL:
        MOV     R7,#1
        LCALL   DELAY_MS
        JB      BTN,IDL_NO_PRESS
        DJNZ    R6,IDL_ANIMATE
        LCALL   GET_RANDOM
        MOV     R6,A                   ; giu ket qua trong luc cho nha
        SJMP    BTN_WAIT_RELEASE

IDL_NO_PRESS:
        MOV     R6,#DEBOUNCE
IDL_ANIMATE:
        DJNZ    R1,IDL_POLL
        MOV     R1,#IDLE_MS
        MOV     A,R0
        MOV     LED_PORT,A
        RL      A
        CJNE    A,#040H,IDL_SAVE_MASK
        MOV     A,#01H
IDL_SAVE_MASK:
        MOV     R0,A
        SJMP    IDL_POLL

BTN_WAIT_RELEASE:
        MOV     R5,#DEBOUNCE
BTN_CHECK_RELEASE:
        MOV     R7,#1
        LCALL   DELAY_MS
        JNB     BTN,BTN_WAIT_RELEASE
        DJNZ    R5,BTN_CHECK_RELEASE
        MOV     A,R6
        RET
