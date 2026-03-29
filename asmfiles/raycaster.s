#Word addressed.
#First 480 * 640 addresses are pixels on the screen

#init constants
addi $k0, $0, 640  #screen width
#fixed point shift is 11

# s0 is player_x
addi $s0, $0, 2
sll $s0, $s0, 11
# s1 is player_y
addi $s1, $0, 2
sll $s1, $s1, 11
# s2 is player_angle
addi $s2, $0, 0
# s3 is ray_hit_side
# s4 is ray_to_wall_dist

#ray_hit_side_0 is 3
#ray_hit_side_1 is 4
#ray_hit_side_2 is 5
#ray_hit_side_3 is 6


#store map
addi $k1, $0, 1         # $k1 = 1
sll $k1, $k1, 18         # @k1 <<= 18, now $k1 = 1 << 18 = 262144
addi $k1, $k1, 45056     # $k1 = 262144 + 45056 = 307200
addi $30, $0, 1

sw $0, 0($k1)
sw $0, 1($k1)
sw $0, 2($k1)
sw $0, 3($k1)
sw $30, 4($k1)
sw $30, 5($k1)
sw $30, 6($k1)
sw $30, 7($k1)

sw $0, 8($k1)
sw $0, 9($k1)
sw $0, 10($k1)
sw $0, 11($k1)
sw $0, 12($k1)
sw $0, 13($k1)
sw $0, 14($k1)
sw $30, 15($k1)

sw $0, 16($k1)
sw $0, 17($k1)
sw $0, 18($k1)
sw $0, 19($k1)
sw $0, 20($k1)
sw $0, 21($k1)
sw $0, 22($k1)
sw $30, 23($k1)

sw $30, 24($k1)
sw $0, 25($k1)
sw $0, 26($k1)
sw $0, 27($k1)
sw $0, 28($k1)
sw $0, 29($k1)
sw $0, 30($k1)
sw $30, 31($k1)

sw $30, 32($k1)
sw $30, 33($k1)
sw $30, 34($k1)
sw $30, 35($k1)
sw $30, 36($k1)
sw $30, 37($k1)
sw $30, 38($k1)
sw $30, 39($k1)

sw $s0, 40($k1)
sw $s1, 41($k1)

addi $fp, $k1, 42

addi  $t0, $zero, 0       # sin(0°)
sw    $t0, 0($fp)
addi  $t0, $zero, 25      # sin(5.625°)
sw    $t0, 1($fp)
addi  $t0, $zero, 50
sw    $t0, 2($fp)
addi  $t0, $zero, 74
sw    $t0, 3($fp)
addi  $t0, $zero, 98
sw    $t0, 4($fp)
addi  $t0, $zero, 121
sw    $t0, 5($fp)
addi  $t0, $zero, 142
sw    $t0, 6($fp)
addi  $t0, $zero, 162
sw    $t0, 7($fp)
addi  $t0, $zero, 181
sw    $t0, 8($fp)
addi  $t0, $zero, 197
sw    $t0, 9($fp)
addi  $t0, $zero, 213
sw    $t0, 10($fp)
addi  $t0, $zero, 226
sw    $t0, 11($fp)
addi  $t0, $zero, 237
sw    $t0, 12($fp)
addi  $t0, $zero, 246
sw    $t0, 13($fp)
addi  $t0, $zero, 252
sw    $t0, 14($fp)
addi  $t0, $zero, 255
sw    $t0, 15($fp)
addi  $t0, $zero, 256
sw    $t0, 16($fp)
addi  $t0, $zero, 255
sw    $t0, 17($fp)
addi  $t0, $zero, 252
sw    $t0, 18($fp)
addi  $t0, $zero, 246
sw    $t0, 19($fp)
addi  $t0, $zero, 237
sw    $t0, 20($fp)
addi  $t0, $zero, 226
sw    $t0, 21($fp)
addi  $t0, $zero, 213
sw    $t0, 22($fp)
addi  $t0, $zero, 197
sw    $t0, 23($fp)
addi  $t0, $zero, 181
sw    $t0, 24($fp)
addi  $t0, $zero, 162
sw    $t0, 25($fp)
addi  $t0, $zero, 142
sw    $t0, 26($fp)
addi  $t0, $zero, 121
sw    $t0, 27($fp)
addi  $t0, $zero, 98
sw    $t0, 28($fp)
addi  $t0, $zero, 74
sw    $t0, 29($fp)
addi  $t0, $zero, 50
sw    $t0, 30($fp)
addi  $t0, $zero, 25
sw    $t0, 31($fp)
addi  $t0, $zero, 0
sw    $t0, 32($fp)
addi  $t0, $zero, -25
sw    $t0, 33($fp)
addi  $t0, $zero, -50
sw    $t0, 34($fp)
addi  $t0, $zero, -74
sw    $t0, 35($fp)
addi  $t0, $zero, -98
sw    $t0, 36($fp)
addi  $t0, $zero, -121
sw    $t0, 37($fp)
addi  $t0, $zero, -142
sw    $t0, 38($fp)
addi  $t0, $zero, -162
sw    $t0, 39($fp)
addi  $t0, $zero, -181
sw    $t0, 40($fp)
addi  $t0, $zero, -197
sw    $t0, 41($fp)
addi  $t0, $zero, -213
sw    $t0, 42($fp)
addi  $t0, $zero, -226
sw    $t0, 43($fp)
addi  $t0, $zero, -237
sw    $t0, 44($fp)
addi  $t0, $zero, -246
sw    $t0, 45($fp)
addi  $t0, $zero, -252
sw    $t0, 46($fp)
addi  $t0, $zero, -255
sw    $t0, 47($fp)
addi  $t0, $zero, -256
sw    $t0, 48($fp)
addi  $t0, $zero, -255
sw    $t0, 49($fp)
addi  $t0, $zero, -252
sw    $t0, 50($fp)
addi  $t0, $zero, -246
sw    $t0, 51($fp)
addi  $t0, $zero, -237
sw    $t0, 52($fp)
addi  $t0, $zero, -226
sw    $t0, 53($fp)
addi  $t0, $zero, -213
sw    $t0, 54($fp)
addi  $t0, $zero, -197
sw    $t0, 55($fp)
addi  $t0, $zero, -181
sw    $t0, 56($fp)
addi  $t0, $zero, -162
sw    $t0, 57($fp)
addi  $t0, $zero, -142
sw    $t0, 58($fp)
addi  $t0, $zero, -121
sw    $t0, 59($fp)
addi  $t0, $zero, -98
sw    $t0, 60($fp)
addi  $t0, $zero, -74
sw    $t0, 61($fp)
addi  $t0, $zero, -50
sw    $t0, 62($fp)
addi  $t0, $zero, -25
sw    $t0, 63($fp)

addi $fp, $fp, 64

# Store cosine values
addi  $t0, $zero, 256     # cos(0°)
sw    $t0, 0($fp)
addi  $t0, $zero, 255
sw    $t0, 1($fp)
addi  $t0, $zero, 252
sw    $t0, 2($fp)
addi  $t0, $zero, 246
sw    $t0, 3($fp)
addi  $t0, $zero, 237
sw    $t0, 4($fp)
addi  $t0, $zero, 226
sw    $t0, 5($fp)
addi  $t0, $zero, 213
sw    $t0, 6($fp)
addi  $t0, $zero, 197
sw    $t0, 7($fp)
addi  $t0, $zero, 181
sw    $t0, 8($fp)
addi  $t0, $zero, 162
sw    $t0, 9($fp)
addi  $t0, $zero, 142
sw    $t0, 10($fp)
addi  $t0, $zero, 121
sw    $t0, 11($fp)
addi  $t0, $zero, 98
sw    $t0, 12($fp)
addi  $t0, $zero, 74
sw    $t0, 13($fp)
addi  $t0, $zero, 50
sw    $t0, 14($fp)
addi  $t0, $zero, 25
sw    $t0, 15($fp)
addi  $t0, $zero, 0
sw    $t0, 16($fp)
addi  $t0, $zero, -25
sw    $t0, 17($fp)
addi  $t0, $zero, -50
sw    $t0, 18($fp)
addi  $t0, $zero, -74
sw    $t0, 19($fp)
addi  $t0, $zero, -98
sw    $t0, 20($fp)
addi  $t0, $zero, -121
sw    $t0, 21($fp)
addi  $t0, $zero, -142
sw    $t0, 22($fp)
addi  $t0, $zero, -162
sw    $t0, 23($fp)
addi  $t0, $zero, -181
sw    $t0, 24($fp)
addi  $t0, $zero, -197
sw    $t0, 25($fp)
addi  $t0, $zero, -213
sw    $t0, 26($fp)
addi  $t0, $zero, -226
sw    $t0, 27($fp)
addi  $t0, $zero, -237
sw    $t0, 28($fp)
addi  $t0, $zero, -246
sw    $t0, 29($fp)
addi  $t0, $zero, -252
sw    $t0, 30($fp)
addi  $t0, $zero, -255
sw    $t0, 31($fp)
addi  $t0, $zero, -256
sw    $t0, 32($fp)
addi  $t0, $zero, -255
sw    $t0, 33($fp)
addi  $t0, $zero, -252
sw    $t0, 34($fp)
addi  $t0, $zero, -246
sw    $t0, 35($fp)
addi  $t0, $zero, -237
sw    $t0, 36($fp)
addi  $t0, $zero, -226
sw    $t0, 37($fp)
addi  $t0, $zero, -213
sw    $t0, 38($fp)
addi  $t0, $zero, -197
sw    $t0, 39($fp)
addi  $t0, $zero, -181
sw    $t0, 40($fp)
addi  $t0, $zero, -162
sw    $t0, 41($fp)
addi  $t0, $zero, -142
sw    $t0, 42($fp)
addi  $t0, $zero, -121
sw    $t0, 43($fp)
addi  $t0, $zero, -98
sw    $t0, 44($fp)
addi  $t0, $zero, -74
sw    $t0, 45($fp)
addi  $t0, $zero, -50
sw    $t0, 46($fp)
addi  $t0, $zero, -25
sw    $t0, 47($fp)
addi  $t0, $zero, 0
sw    $t0, 48($fp)
addi  $t0, $zero, 25
sw    $t0, 49($fp)
addi  $t0, $zero, 50
sw    $t0, 50($fp)
addi  $t0, $zero, 74
sw    $t0, 51($fp)
addi  $t0, $zero, 98
sw    $t0, 52($fp)
addi  $t0, $zero, 121
sw    $t0, 53($fp)
addi  $t0, $zero, 142
sw    $t0, 54($fp)
addi  $t0, $zero, 162
sw    $t0, 55($fp)
addi  $t0, $zero, 181
sw    $t0, 56($fp)
addi  $t0, $zero, 197
sw    $t0, 57($fp)
addi  $t0, $zero, 213
sw    $t0, 58($fp)
addi  $t0, $zero, 226
sw    $t0, 59($fp)
addi  $t0, $zero, 237
sw    $t0, 60($fp)
addi  $t0, $zero, 246
sw    $t0, 61($fp)
addi  $t0, $zero, 252
sw    $t0, 62($fp)
addi  $t0, $zero, 255
sw    $t0, 63($fp)

add $fp, $k1, $0

addi $sp, $k1, 5000


j main




#should not be used write inplace
fixed_mul:
    #
    # $v0 = ($a0 * $a1) >>> 11
    #
    mul $t0, $a0, $a1
    sra $v0, $t0, 11
    jr $ra

#should not be used write inplace
fixed_div:
    #
    # $v0 = ($a0 << 11) / $a1
    #
    sll $t0, $a0, 11
    div $v0, $t0, $a1
    jr $ra

#inlined
set_pixel:
    # a0 -> x
    # a1 -> color
    # a2 -> y
    #        y * 640   +  x
    # screen[$a2 * 640 + $a0] = $a1
    #
    mul $t0, $a2, $k0
    add $t0, $t0, $a0
    sw $a1, 0($t0)
    jr $ra

fill_half_line:
    # a0 -> screen x
    # a1 -> color
    # a2 -> start y
    # a3 -> end y

    #t1 not used by set set_pixel, will store y

    _half_line_loop:

        mul $t0, $a2, $k0
        add $t0, $t0, $a0
        sw $a1, 0($t0)

    addi $a2, $a2, 1
    blt $a2, $a3, _half_line_loop

    jr $ra



player_ray_distance_to_wall:
    #a0 -> ray_dir_x
    #a1 -> ray_dir_y

    #t8 -> temp
    #t0 -> delta_dist_x
    #myabs(fixed_div(FIXED_POINT_ONE, ray_dir_x))
    addi $t0, $0, 1
    sll $t0, $t0, 11 #FIXED_POINT_ONE
    sll $t0, $t0, 11 #for divison
    div $t0, $t0, $a0
    # mask = x >> 31;
    #(x + mask) ^ mask;
    sra $t8, $t0, 31
    add $t0, $t0, $t8
    xor $t0, $t0, $t8

    #t1 -> delta_dist_y
    #myabs(fixed_div(FIXED_POINT_ONE, ray_dir_y))
    addi $t1, $0, 1
    sll $t1, $t1, 11 #FIXED_POINT_ONE
    sll $t1, $t1, 11 #for divison
    div $t1, $t1, $a1
    sra $t8, $t1, 31
    add $t1, $t1, $t8
    xor $t1, $t1, $t8

    #t2 -> map_x
    #player_x >> FIXED_POINT_SHIFT
    sra $t2, $s0, 11
    #t3 -> map_y
    #player_y >> FIXED_POINT_SHIFT
    sra $t3, $s1, 11

    #t4 -> side_dist_x
    #t6 -> step_x
    blt $a0, $0, _ray_dir_x_less
        #else

        addi $t6, $0, 1
        #fixed_mul(((map_x + 1) << FIXED_POINT_SHIFT) - player_x, delta_dist_x)
        addi $t4, $t2, 1 #(map_x + 1)
        sll $t4, $t4, 11 #<< FIXED_POINT_SHIFT
        sub $t4, $t4, $s0    #- player_x
        mul $t4, $t4, $t0    #mul delta_dist_x
        sra $t4, $t4, 11     #fixed mul

        j _ray_dir_x_done

    _ray_dir_x_less:
        #if ray_dir_x < 0

        addi $t6, $0, -1
        #fixed_mul(player_x - (map_x << FIXED_POINT_SHIFT) , delta_dist_x);
        sll $t4, $t2, 11 #<< FIXED_POINT_SHIFT
        sub $t4, $s0, $t4
        mul $t4, $t4, $t0    #mul delta_dist_x
        sra $t4, $t4, 11     #fixed mul

    _ray_dir_x_done:

    #t5 -> side_dist_y
    #t7 -> step_y
    blt $a1, $0, _ray_dir_y_less
        #else

        addi $t7, $0, 1
        #fixed_mul(((map_y + 1) << FIXED_POINT_SHIFT) - player_y, delta_dist_y)
        addi $t5, $t3, 1 #(map_y + 1)
        sll $t5, $t5, 11 #<< FIXED_POINT_SHIFT
        sub $t5, $t5, $s1    #- player_y
        mul $t5, $t5, $t1    #mul delta_dist_y
        sra $t5, $t5, 11     #fixed mul

        j _ray_dir_y_done

    _ray_dir_y_less:
        #if ray_dir_y < 0

        addi $t7, $0, -1
        #fixed_mul(player_y - (map_y << FIXED_POINT_SHIFT) , delta_dist_y);
        sll $t5, $t3, 11 #<< FIXED_POINT_SHIFT
        sub $t5, $s1, $t5
        mul $t5, $t5, $t1    #mul delta_dist_y
        sra $t5, $t5, 11     #fixed mul

    _ray_dir_y_done:




    add $s5, $0, $0
    addi $s6, $0, 16

    _for_iters:

        blt $t4, $t5, _dist_x_l_y
            #else
            add $t5, $t5, $t1 #side_dist_y += delta_dist_y
            add $t3, $t3, $t7 #map_y += step_y
            #ray_hit_side = (0 < step_y) ? ray_hit_side_2 : ray_hit_side_3
            addi $s3, $0, 5
            blt $0, $t7, _next_check
            addi $s3, $0, 6

        j _next_check
        _dist_x_l_y:
            #if side_dist_x < side_dist_y
            add $t4, $t4, $t0 #side_dist_x += delta_dist_x
            add $t2, $t2, $t6 #map_x += step_x
            #ray_hit_side = (0 < step_x) ? ray_hit_side_0 : ray_hit_side_1
            addi $s3, $0, 3
            blt $0, $t6, _next_check
            addi $s3, $0, 4

        _next_check:

        blt $t2, $0, _ray_max_dist
        blt $t3, $0, _ray_max_dist
        addi $t8, $0, 8   #world_width
        blt $t8, $t2, _ray_max_dist
        addi $t8, $0, 5   #world_height
        blt $t8, $t3, _ray_max_dist

        #world_map[map_y * world_width + map_x] > 0
        addi $t8, $0, 8   #world_width
        mul $t8, $t8, $t3 #*map_y
        add $t8, $t8, $t2 #+ map_x
        add $t8, $t8, $k1 #+307200
        lw $t8, 0($t8)
        bne $0, $t8, _for_done


        addi $s5, $s5, 1
        blt $s5, $s6, _for_iters

    _for_done:

    #a0 -> ray_dir_x
    #a1 -> ray_dir_y

     # s0 is player_x
    # s1 is player_y
    # s3 is ray_hit_side
    # s4 is ray_to_wall_dist
    #t0 -> delta_dist_x
    #t1 -> delta_dist_y
    #t2 -> map_x
    #t3 -> map_y
    #t4 -> side_dist_x
    #t5 -> side_dist_y
    #t6 -> step_x
    #t7 -> step_y
#ray_hit_side_0 is 3
#ray_hit_side_1 is 4
#ray_hit_side_2 is 5
#ray_hit_side_3 is 6

    #s5 -> iters
    #s6 -> total_iters (16)

    addi $t8, $0, 5
    blt $s3, $t8, _ray_less
        #else
        #ray_to_wall_dist
        #fixed_div(((map_y << FIXED_POINT_SHIFT) - player_y
        #+ ((1 - step_y) << (FIXED_POINT_SHIFT - 1))),
        #ray_dir_y)
        add $s4, $0, $t3 #map_y
        sll $s4, $s4, 11 #<< FIXED_POINT_SHIFT
        sub $s4, $s4, $s1   #- player_y
        addi $t8, $0, 1     # 1
        sub $t8, $t8, $t7   # -step_y
        sll $t8, $t8, 10    #<< (FIXED_POINT_SHIFT - 1)
        add $s4, $s4, $t8  # +

        sll $s4, $s4, 11  #fixed_div
        div $s4, $s4, $a1

        j _ray_wall_done

    _ray_less:
        #if ray_hit_side < ray_hit_side_2 so ray_hit_side -> 0 or 1
        #fixed_div(((map_x << FIXED_POINT_SHIFT) - player_x
        # + ((1 - step_x) << (FIXED_POINT_SHIFT - 1))),
        #ray_dir_x)
        add $s4, $0, $t2 #map_x
        sll $s4, $s4, 11 #<< FIXED_POINT_SHIFT
        sub $s4, $s4, $s0 #- player_x
        addi $t8, $0, 1     # 1
        sub $t8, $t8, $t6   # -step_x
        sll $t8, $t8, 10    #<< (FIXED_POINT_SHIFT - 1)
        add $s4, $s4, $t8  # +

        sll $s4, $s4, 11  #fixed_div
        div $s4, $s4, $a0

    _ray_wall_done:


    jr $ra

    _ray_max_dist:

    addi $s4, $0, 1
    sll $s4, $s4, 31

    jr $ra



fill_vertical_line:
    #a0 -> screen x

    #t0 -> line_height
    #fixed_div(SCREEN_HEIGHT << FIXED_POINT_SHIFT, ray_to_wall_dist) >>> 1;
    #t3 -> screen height
    addi $t3, $0, 480

    sll $t4, $t3, 15 #HERE
    #sll $t4, $t4, 11
    div $t0, $t4, $s4
    sra $t0, $t0, 1

    #t1 -> draw_start
    #((SCREEN_HEIGHT << (FIXED_POINT_SHIFT - 1)) - line_height ) >> FIXED_POINT_SHIFT
    sll $t4, $t3, 10 #(SCREEN_HEIGHT << (FIXED_POINT_SHIFT - 1))
    sub $t1, $t4, $t0
    sra $t1, $t1, 11

    #t2 -> draw_end
    #((SCREEN_HEIGHT << (FIXED_POINT_SHIFT - 1)) + line_height  ) >> FIXED_POINT_SHIFT
    add $t2, $t4, $t0
    sra $t2, $t2, 11

        blt $0, $t1, _draw_start_OK
        add $t1, $0, $0
    _draw_start_OK:

        blt $t2, $t3, _draw_end_OK
        addi $t2, $t3, -1
    _draw_end_OK:

    # a0 -> screen x
    # a1 -> color
    # a2 -> start y
    # a3 -> end y


    # fill_half_line(screen_x, 50, 0, draw_start)
    addi $a1, $0, 2
    addi $a2, $0, 0
    add $a3, $0, $t1

    addi $sp, $sp, -3
    sw $ra, 0($sp)
    sw $t1, 1($sp)
    sw $t2, 2($sp)
    jal fill_half_line
    lw $t2, 2($sp)
    lw $t1, 1($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 3

    # fill_half_line(screen_x, ray_hit_side, draw_start, draw_end)
    add $a1, $0, $s3
    add $a2, $0, $t1
    add $a3, $0, $t2

    addi $sp, $sp, -2
    sw $ra, 0($sp)
    sw $t2, 1($sp)
    jal fill_half_line
    lw $t2, 1($sp)
    lw $ra, 0($sp)
    addi $sp, $sp, 2

    # fill_half_line(screen_x, 30, draw_end, SCREEN_HEIGHT)
    addi $a1, $0, 1
    add $a2, $0, $t2
    addi $a3, $0, 480

    addi $sp, $sp, -1
    sw $ra, 0($sp)
    jal fill_half_line
    lw $ra, 0($sp)
    addi $sp, $sp, 1

    jr $ra

main:

lw $s0, 40($fp)
lw $s1, 41($fp)

cast_rays:

    #t2 -> x = 0 to 640
    addi $t2, $0, 0

    _cast_loop:

        #$s2 angle
        #t6 -> temp



        #cos x  = 2(1-(1/8)x^2 )^2 - 1
        #t0 -> player_dir_x
        addi $t6, $fp, 106
        add $t6, $t6, $s2
        lw $t0, 0($t6)
        sll $t0, $t0, 10


        #sin x =  x(2(1-(1/32)x^2 )^2 - 1)
        #t1 -> player_dir_y
        addi $t6, $fp, 42
        add $t6, $t6, $s2
        lw $t1, 0($t6)
        sll $t1, $t1, 10




        #t3 -> camera_x
        #((x << (FIXED_POINT_SHIFT + 1)) / SCREEN_WIDTH) - FIXED_POINT_ONE
        sll $t3, $t2, 12 #fixed point shift + 1
        div $t3, $t3, $k0

        addi $t6, $0, 1
        sll $t6, $t6, 11 #1 in fixed point

        sub $t3, $t3, $t6


        #t4 -> ray_dir_x
        #player_dir_x + fixed_mul(-player_dir_y, camera_x)
        sub $t6, $0, $t1
        mul $t6, $t6, $t3
        sra $t6, $t6, 11
        add $t4, $t0, $t6


        #t5 -> ray_dir_y
        #player_dir_y + fixed_mul(player_dir_x, camera_x)
        mul $t6, $t0, $t3
        sra $t6, $t6, 11
        add $t5, $t1, $t6




        add $a0, $t4, $0
        add $a1, $t5, $0

        addi $sp, $sp, -2
        sw $ra, 0($sp)
        sw $t2, 1($sp)
        jal player_ray_distance_to_wall
        lw $t2, 1($sp)
        lw $ra, 0($sp)
        addi $sp, $sp, 2

        add $a0, $t2, $0
        addi $sp, $sp, -2
        sw $ra, 0($sp)
        sw $t2, 1($sp)
        jal fill_vertical_line
        lw $t2, 1($sp)
        lw $ra, 0($sp)
        addi $sp, $sp, 2

    addi $t2, $t2, 1
    blt $t2, $k0, _cast_loop

    j main
