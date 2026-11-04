
; =========================================
; DISPLAY - Hien thi so 0 den 6 hoac dau "-"
; Dau vao: A = 0..6, A = 7 hien dau "-"
; Dau ra: LED 7 doan tai P1
; =========================================

DISPLAY:
    MOV DPTR, #DLY_SEG_TABLE
    MOVC A, @A+DPTR
    MOV P1, A
    RET

DLY_SEG_TABLE:
    DB 03FH
    DB 006H
    DB 05BH
    DB 04FH
    DB 066H
    DB 06DH
    DB 07DH
    DB 040H
