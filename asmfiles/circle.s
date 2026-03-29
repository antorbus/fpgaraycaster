begin:

nop
addi $r4, $r0, 640
addi $r8, $r0, 320
addi $r9, $r0, 240
addi $r10, $r0, 2500

addi $r2, $r0, 190

YLOOP:
    addi $r1, $r0, 270


XLOOP:
    sub $r11, $r1, $r8
    mul $r11, $r11, $r11


    sub $r12, $r2, $r9
    mul $r12, $r12, $r12


    add $r11, $r11, $r12
    blt $r10, $r11, SKIP


    mul $r5, $r2, $r4
    nop

    nop
    add $r5, $r5, $r1
    nop


    sw $r3, 0($r5)
    addi $r3, $r3, 3

    nop

SKIP:
    addi $r1, $r1, 1
    addi $r6, $r0, 370
    blt $r1, $r6, XLOOP


    addi $r2, $r2, 1
    addi $r6, $r0, 290
    blt $r2, $r6, YLOOP


j begin
