; Timer0 dem tu do o mode 1, do MAIN cau hinh.
RND_INIT_TIMER0:
        CLR     TR0
        MOV     TIMER0_HI,#00H
        MOV     TIMER0_LO,#00H
        CLR     TF0
        SETB    TR0
        RET

; Tra A=1..6. Thay doi B, C, R5, R7. Doc dong nhat TH0:TL0.
GET_RANDOM:
RND_READ:
        MOV     A,TIMER0_HI
        MOV     R5,TIMER0_LO
        CJNE    A,TIMER0_HI,RND_READ    ; doc lai neu TL0 vua tran
        CJNE    A,#0FFH,RND_REDUCE
        MOV     A,R5
        CLR     C
        SUBB    A,#0FCH
        JNC     RND_READ              ; bo FFFCh..FFFFh
        MOV     A,#0FFH

RND_REDUCE:
        ; 256 mod 6 = 4. Chi can lay TH0 mod 3 truoc khi nhan 4.
        MOV     REG_B,#3
        DIV     AB
        MOV     A,REG_B
        RL      A
        RL      A
        MOV     R7,A
        MOV     A,R5
        MOV     REG_B,#6
        DIV     AB
        MOV     A,REG_B
        ADD     A,R7
        MOV     REG_B,#6
        DIV     AB
        MOV     A,REG_B
        INC     A
        RET
