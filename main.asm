$NOMOD51
$INCLUDE (quy_uoc.inc)

        CSEG AT 0000H
        LJMP    START
        ORG     0030H

START:
        MOV     SP,#60H
        MOV     IRQ_ENABLE,#00H
        MOV     LED_PORT,#00H
        MOV     ROLL_VALUE,#00H
        SETB    BTN                     ; P3.2 = 1 de dung lam ngo vao
        MOV     TIMER_MODE,#11H        ; Timer0 va Timer1: 16 bit, xung noi
        LCALL   RND_INIT_TIMER0

MAIN:
        LCALL   WAIT_IDLE              ; chong rung, lay mau, cho nha
        MOV     ROLL_VALUE,A

        MOV     R2,#1                  ; mat dang hien
        MOV     R3,#SPIN_FIRST         ; do tre buoc dau
        MOV     R4,#SPIN_STEPS
MAIN_SPIN:
        MOV     A,R2
        LCALL   DISPLAY
        MOV     A,R3
        MOV     R7,A
        LCALL   DELAY_MS
        INC     R2
        CJNE    R2,#7,MAIN_NEXT
        MOV     R2,#1
MAIN_NEXT:
        MOV     A,R3
        ADD     A,#SPIN_INC
        MOV     R3,A
        DJNZ    R4,MAIN_SPIN

        MOV     A,ROLL_VALUE
        LCALL   DISPLAY
        MOV     R4,#12                 ; 12 x 250 ms, cong overhead lenh
MAIN_HOLD:
        MOV     R7,#250
        LCALL   DELAY_MS
        DJNZ    R4,MAIN_HOLD
        MOV     A,#DASH
        LCALL   DISPLAY

MAIN_WAIT_RELEASE:
        JNB     BTN,MAIN_WAIT_RELEASE  ; bo qua nut giu tu luc quay/hien ket qua
        MOV     R4,#DEBOUNCE
MAIN_CONFIRM_RELEASE:
        MOV     R7,#1
        LCALL   DELAY_MS
        JNB     BTN,MAIN_WAIT_RELEASE
        DJNZ    R4,MAIN_CONFIRM_RELEASE
        SJMP    MAIN

$INCLUDE (display.asm)
$INCLUDE (input.asm)
        END
