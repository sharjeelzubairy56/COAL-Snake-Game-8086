org 100h

start:
    mov ax, cs
    mov ds, ax
    mov ax, 0B800h
    mov es, ax

    mov byte [direction], 1
    call generate_food

    call clscreen
    call draw_border
    call PrintText
    call PrintScore
    call draw_obstacles
    call draw_snake
    call draw_food

    jmp main_loop_start

main_loop_start:
    call delay

    call get_input
    call clear_snake
    call move_snake

    call check_wall_collision
    call check_obstacle_collision
    call check_self_collision
    call check_food_collision

    call update_play_area
    call check_snake_inside_area

    call draw_snake
    call draw_food

    jmp main_loop_start

get_input:
    mov ah, 1
    int 16h
    jz no_key

    mov ah, 0
    int 16h

    cmp ah, 48h
    je up
    cmp ah, 50h
    je down
    cmp ah, 4Bh
    je left
    cmp ah, 4Dh
    je right
    jmp no_key

up:
    cmp byte [direction], 2
    je no_key
    mov byte [direction], 0
    jmp no_key

down:
    cmp byte [direction], 0
    je no_key
    mov byte [direction], 2
    jmp no_key

left:
    cmp byte [direction], 1
    je no_key
    mov byte [direction], 3
    jmp no_key

right:
    cmp byte [direction], 3
    je no_key
    mov byte [direction], 1

no_key:
    ret

move_snake:
    xor ah, ah
    mov al, [snake_length]
    dec al
    mov si, ax

shift_loop:
    dec si
    mov al, [snake_x + si]
    mov [snake_x + si + 1], al
    mov al, [snake_y + si]
    mov [snake_y + si + 1], al
    cmp si, 0
    jne shift_loop

    mov al, [direction]
    cmp al, 0
    jne check_right
    dec byte [snake_y]
    jmp done

check_right:
    cmp al, 1
    jne check_down
    inc byte [snake_x]
    jmp done

check_down:
    cmp al, 2
    jne check_left
    inc byte [snake_y]
    jmp done

check_left:
    cmp al, 3
    jne done
    dec byte [snake_x]

done:
    ret

grow_snake:
    xor ah, ah
    mov al, [snake_length]
    cmp al, 64
    jae .done

    dec al
    mov si, ax

    mov al, [snake_y + si]
    mov [snake_y + si + 1], al

    mov al, [snake_x + si]
    mov [snake_x + si + 1], al

    inc byte [snake_length]

.done:
    ret

generate_food:
    push ax
    push bx
    push cx
    push dx
    push si

again:
    mov ah, 00h
    int 1Ah

    inc byte [rand_seed]

    mov al, dl
    add al, [rand_seed]
    xor ah, ah

    mov bl, [right_bound]
    sub bl, [left_bound]
    dec bl
    div bl

    mov al, ah
    add al, [left_bound]
    inc al
    mov [food_x], al

    mov al, dh
    add al, [rand_seed]
    xor ah, ah

    mov bl, [bottom_bound]
    sub bl, [top_bound]
    dec bl
    div bl

    mov al, ah
    add al, [top_bound]
    inc al
    mov [food_y], al

    xor cx, cx
    mov cl, [snake_length]
    mov si, 0

check_snake_food_loop:
    mov al, [snake_x + si]
    cmp al, [food_x]
    jne next_snake_seg

    mov al, [snake_y + si]
    cmp al, [food_y]
    je again

next_snake_seg:
    inc si
    loop check_snake_food_loop

    xor cx, cx
    mov cl, [num_obstacles]
    mov si, 0

check_obs_food_loop:
    mov al, [obstacle_x + si]
    cmp al, [food_x]
    jne next_obs_food

    mov al, [obstacle_y + si]
    cmp al, [food_y]
    je again

next_obs_food:
    inc si
    loop check_obs_food_loop

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

check_food_collision:
    mov al, [snake_x]
    cmp al, [food_x]
    jne no_eat

    mov al, [snake_y]
    cmp al, [food_y]
    jne no_eat

    call grow_snake
    call generate_food

    mov ax, [score]
    add ax, 10
    mov [score], ax

    call PrintScore

no_eat:
    ret

draw_obstacles:
    push ax
    push bx
    push cx
    push di
    push si

    xor cx, cx
    mov cl, [num_obstacles]
    mov si, 0

draw_obs_loop:
    mov al, [obstacle_y + si]
    xor ah, ah
    mov bx, 160
    mul bl
    mov bx, ax

    mov al, [obstacle_x + si]
    xor ah, ah
    shl ax, 1
    add bx, ax
    mov di, bx

    mov al, '#'
    mov ah, 0Eh
    mov word [es:di], ax

    inc si
    loop draw_obs_loop

    pop si
    pop di
    pop cx
    pop bx
    pop ax
    ret

check_obstacle_collision:
    xor cx, cx
    mov cl, [num_obstacles]
    mov si, 0

    mov dl, [snake_x]
    mov dh, [snake_y]

obs_check_loop:
    mov al, [obstacle_x + si]
    cmp dl, al
    jne next_obs_check

    mov al, [obstacle_y + si]
    cmp dh, al
    je call_game_over

next_obs_check:
    inc si
    loop obs_check_loop

    ret

update_play_area:
    push ax
    push bx
    push dx

    mov ax, [score]
    cmp ax, 0
    je .no_shrink

    cmp ax, [last_shrink_score]
    je .no_shrink

    xor dx, dx
    mov bx, 30
    div bx
    cmp dx, 0
    jne .no_shrink

    cmp byte [top_bound], 8
    jae .no_shrink
    cmp byte [bottom_bound], 17
    jbe .no_shrink
    cmp byte [left_bound], 8
    jae .no_shrink
    cmp byte [right_bound], 70
    jbe .no_shrink

    inc byte [top_bound]
    dec byte [bottom_bound]
    inc byte [left_bound]
    dec byte [right_bound]

    mov ax, [score]
    mov [last_shrink_score], ax

    call clscreen
    call draw_border
    call PrintText
    call PrintScore
    call draw_obstacles

    mov al, [food_x]
    cmp al, [left_bound]
    jbe .relocate_food
    cmp al, [right_bound]
    jae .relocate_food

    mov al, [food_y]
    cmp al, [top_bound]
    jbe .relocate_food
    cmp al, [bottom_bound]
    jae .relocate_food
    jmp .no_shrink

.relocate_food:
    call generate_food

.no_shrink:
    pop dx
    pop bx
    pop ax
    ret

check_wall_collision:
    mov al, [snake_x]
    cmp al, [left_bound]
    jbe call_game_over

    cmp al, [right_bound]
    jae call_game_over

    mov al, [snake_y]
    cmp al, [top_bound]
    jbe call_game_over

    cmp al, [bottom_bound]
    jae call_game_over

    ret

check_snake_inside_area:
    xor cx, cx
    mov cl, [snake_length]
    mov si, 0

inside_area_loop:
    mov al, [snake_x + si]
    cmp al, [left_bound]
    jbe call_game_over
    cmp al, [right_bound]
    jae call_game_over

    mov al, [snake_y + si]
    cmp al, [top_bound]
    jbe call_game_over
    cmp al, [bottom_bound]
    jae call_game_over

    inc si
    loop inside_area_loop

    ret

check_self_collision:
    xor cx, cx
    mov cl, [snake_length]
    cmp cx, 1
    jbe no_collision

    mov dl, [snake_x]
    mov dh, [snake_y]
    mov si, 1

next_segment:
    mov al, [snake_x + si]
    cmp al, dl
    jne next_check

    mov bl, [snake_y + si]
    cmp bl, dh
    jne next_check

    jmp call_game_over

next_check:
    inc si
    cmp si, cx
    jb next_segment

no_collision:
    ret

call_game_over:
    jmp game_over

draw_snake:
    mov si, 0
    xor ah, ah
    mov al, [snake_length]
    mov cx, ax

draw_loop:
    mov al, [snake_y + si]
    xor ah, ah
    mov bx, 160
    mul bl
    mov bx, ax

    mov al, [snake_x + si]
    xor ah, ah
    shl ax, 1
    add bx, ax
    mov di, bx

    mov al, 'O'
    mov ah, 0Ah
    mov word [es:di], ax

    inc si
    loop draw_loop
    ret

clear_snake:
    mov si, 0
    xor ah, ah
    mov al, [snake_length]
    mov cx, ax

clear_loop:
    mov al, [snake_y + si]
    xor ah, ah
    mov bx, 160
    mul bl
    mov bx, ax

    mov al, [snake_x + si]
    xor ah, ah
    shl ax, 1
    add bx, ax
    mov di, bx

    mov word [es:di], 0720h
    inc si
    loop clear_loop
    ret

draw_food:
    mov al, [food_y]
    xor ah, ah
    mov si, 160
    mul si
    mov di, ax

    mov al, [food_x]
    xor ah, ah
    shl ax, 1
    add di, ax

    mov al, '*'
    mov ah, 0Ch
    mov word [es:di], ax
    ret

PrintText:
    push ax
    push si
    push di
    push cx
    push dx
    push bx

    mov ax, 0xB800
    mov es, ax

    mov si, msg
    mov di, (0 * 80 + 35) * 2
    mov cx, 10

print_loop:
    mov al, [si]
    mov ah, 0x1E
    mov [es:di], ax
    inc si
    add di, 2
    loop print_loop

    pop bx
    pop dx
    pop cx
    pop di
    pop si
    pop ax
    ret

PrintScore:
    push ax
    push si
    push di
    push cx
    push dx
    push bx

    mov ax, [score]
    mov bx, 10
    mov cx, 0

convert_score:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz convert_score

    mov si, score_label
    mov di, (1 * 80 + 35) * 2
    mov bx, cx
    mov cx, 7

print_score_label:
    mov al, [si]
    mov ah, 0x1F
    mov [es:di], ax
    inc si
    add di, 2
    loop print_score_label

print_digits:
    pop dx
    add dl, '0'
    mov al, dl
    mov ah, 0x1F
    mov [es:di], ax
    add di, 2
    dec bx
    jnz print_digits

    pop bx
    pop dx
    pop cx
    pop di
    pop si
    pop ax
    ret

draw_border:
    push ax

    mov ax, 0x04
    push ax
    xor ax, ax
    mov al, [right_bound]
    push ax
    mov al, [bottom_bound]
    push ax
    mov al, [left_bound]
    push ax
    mov al, [top_bound]
    push ax
    call PrintRectangle

    pop ax
    ret

PrintRectangle:
    push bp
    mov bp, sp
    push ax
    push es
    push si
    push di
    push cx
    push dx
    push bx

    mov ax, 0xB800
    mov es, ax

    mov al, 80
    mov bl, [bp+4]
    mul bl
    add ax, [bp+6]
    shl ax, 1
    mov di, ax

    mov cx, [bp+10]
    sub cx, [bp+6]
    inc cx
    mov al, 196
    mov ah, [bp+12]

h_draw_line:
    mov [es:di], ax
    add di, 2
    loop h_draw_line

    mov ax, 0xB800
    mov es, ax

    mov al, 80
    mov bl, [bp+8]
    mul bl
    add ax, [bp+6]
    shl ax, 1
    mov di, ax

    mov cx, [bp+10]
    sub cx, [bp+6]
    inc cx
    mov al, 196
    mov ah, [bp+12]

h2_draw_line:
    mov [es:di], ax
    add di, 2
    loop h2_draw_line

    mov ax, 0xB800
    mov es, ax

    mov al, 80
    mov bl, [bp+4]
    mul bl
    add ax, [bp+6]
    shl ax, 1
    mov di, ax

    mov cx, [bp+8]
    sub cx, [bp+4]
    inc cx
    mov al, 179
    mov ah, [bp+12]

v_draw_line1:
    mov [es:di], ax
    add di, 160
    loop v_draw_line1

    mov ax, 0xB800
    mov es, ax

    mov al, 80
    mov bl, [bp+4]
    mul bl
    add ax, [bp+10]
    shl ax, 1
    mov di, ax

    mov cx, [bp+8]
    sub cx, [bp+4]
    inc cx
    mov al, 179
    mov ah, [bp+12]

v_draw_line2:
    mov [es:di], ax
    add di, 160
    loop v_draw_line2

    pop bx
    pop dx
    pop cx
    pop di
    pop si
    pop es
    pop ax
    pop bp
    ret 10

clscreen:
    push bp
    mov bp, sp
    push ax
    push es
    push di

    mov ax, 0xB800
    mov es, ax
    mov di, 0

nextpos:
    mov word [es:di], 0x0720
    add di, 2
    cmp di, 4000
    jne nextpos

    pop di
    pop es
    pop ax
    pop bp
    ret

delay:
    mov cx, 0FFFFh
    mov dx, 5

outer_loop:
    push cx

inner_loop:
    nop
    loop inner_loop

    pop cx
    dec dx
    jnz outer_loop
    ret

game_over:
    mov ax, 0B800h
    mov es, ax

    mov si, gameover_msg
    mov di, (12 * 80 + 35) * 2
    mov cx, 9

print_over:
    mov al, [si]
    mov ah, 0x4F
    mov [es:di], ax
    inc si
    add di, 2
    loop print_over

    mov si, restart_msg
    mov di, (14 * 80 + 24) * 2
    mov cx, 31

print_prompt:
    mov al, [si]
    mov ah, 0x1F
    mov [es:di], ax
    inc si
    add di, 2
    loop print_prompt

wait_key:
    mov ah, 0
    int 16h

    cmp al, 'R'
    je restart_game
    cmp al, 'r'
    je restart_game
    cmp al, 'E'
    je exit
    cmp al, 'e'
    je exit
    jmp wait_key

restart_game:
    add sp, 2

    mov byte [snake_x], 40
    mov byte [snake_x+1], 39
    mov byte [snake_x+2], 38
    mov byte [snake_x+3], 37

    mov byte [snake_y], 12
    mov byte [snake_y+1], 12
    mov byte [snake_y+2], 12
    mov byte [snake_y+3], 12

    mov cx, 60
    mov si, 4

zero_tail:
    mov byte [snake_x + si], 0
    mov byte [snake_y + si], 0
    inc si
    loop zero_tail

    mov byte [snake_length], 4
    mov byte [direction], 1
    mov word [score], 0
    mov byte [left_bound], 2
    mov byte [right_bound], 76
    mov byte [top_bound], 2
    mov byte [bottom_bound], 23
    mov word [last_shrink_score], 0

    call generate_food
    call clscreen
    call draw_border
    call PrintText
    call PrintScore
    call draw_obstacles
    call draw_snake
    call draw_food

    jmp main_loop_start
exit:
    mov ax, 4C00h
    int 21h
msg               db 'SNAKE GAME', 0
score_label       db 'Score: ', 0
gameover_msg      db 'GAME OVER', 0
restart_msg       db 'Press R to Restart or E to Exit', 0

snake_x           db 40, 39, 38, 37
                  times 60 db 0
snake_y           db 12, 12, 12, 12
                  times 60 db 0

snake_length      db 4
direction         db 1

food_x            db 10
food_y            db 10
rand_seed         db 7

score             dw 0
num_obstacles     db 6
obstacle_x        db 20, 58, 20, 58, 30, 50
obstacle_y        db 9,  9,  16, 16, 12, 12
left_bound        db 2
right_bound       db 76
top_bound         db 2
bottom_bound      db 23
last_shrink_score dw 0