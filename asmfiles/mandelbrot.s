addi $r1, $r0, 1

addi $r2, $r0, 640
addi $r3, $r0, 480

sll $r4, $r1, 13
sll $r5, $r1, 12

addi $r6, $r0, 30

sll $r7, $r1, 14

addi $r27, $r0, 640

addi $r28, $r0, 639
addi $r29, $r0, 479
addi $r30, $r0, 4

addi $r9, $r0, 0
Loop_Y:
    blt $r9, $r3, Continue_Y
    j End_Loop_Y

Continue_Y:
    addi $r8, $r0, 0

Loop_X:
    blt $r8, $r2, Continue_X
    j End_Loop_X

Continue_X:
    mul $r15, $r8, $r4
    addi $r16, $r0, 213
    div $r10, $r15, $r16
    sub $r10, $r10, $r5
    sub $r10, $r10, $r5

    mul $r15, $r9, $r4
    addi $r17, $r0, 160
    sub $r11, $r11, $r5
    sub $r11, $r11, $r5

    addi $r12, $r0, 0
    addi $r13, $r0, 0

    addi $r14, $r0, 0

Loop_Iter:
    mul $r15, $r12, $r12

    mul $r16, $r13, $r13

    sra $r18, $r15, 12
    sra $r19, $r16, 12
    add $r23, $r18, $r19

    blt $r23, $r7, Continue_Iter
    j End_Loop_Iter

Continue_Iter:
    sub $r21, $r18, $r19
    add $r21, $r21, $r10

    mul $r17, $r12, $r13
    sll $r17, $r17, 1
    sra $r20, $r17, 12

    add $r22, $r20, $r11

    add $r12, $r21, $r0

    add $r13, $r22, $r0

    addi $r14, $r14, 1
    blt $r14, $r6, Loop_Iter
    j End_Loop_Iter

End_Loop_Iter:
    sra $r24, $r14, 2

Store_Pixel:
    mul $r26, $r9, $r27
    add $r25, $r26, $r8

    sw $r24, 0($r25)

    addi $r8, $r8, 1

    blt $r8, $r2, Loop_X

End_Loop_X:
    addi $r9, $r9, 1

    blt $r9, $r3, Loop_Y

End_Loop_Y:
    j End_Loop_Y
