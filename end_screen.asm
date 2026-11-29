# END SCREEN

.data
endGameText: .asciiz "GAME"
endOverText: .asciiz "OVER!"
endRetryText: .asciiz "R RETRY"
endQuitText: .asciiz "Q QUIT"

endGoodbyeText: .asciiz "WELL PLAYED!"
endTitleText: .asciiz "SEE YOU SOON!"

.text


# GAME OVER SCREEN
# Returns:
# $v0 = 1 -> Retry
# $v0 = 0 -> Quit

showGameOver:
    addiu $sp, $sp, -20
    sw $ra, 16($sp)
    sw $s0, 12($sp)
    sw $s1, 8($sp)
    sw $s2, 4($sp)
    sw $s3, 0($sp)

    # Blackout
    jal menuClearScreen

    # Short pause
    li $v0, 32
    li $a0, 400
    syscall

    # GAME in white
    la $s1, endGameText
    li $s2, 52
    li $s3, 17
    li $a2, 0x00FFFFFF
    jal drawWord

    # OVER! in red
    la $s1, endOverText
    li $s2, 49
    li $s3, 28
    li $a2, 0x00FF0000
    jal drawWord

    # Dramatic pause
    li $v0, 32
    li $a0, 1500
    syscall

    # Draw outer border
    li $a0, 4
    li $a1, 4
    li $a2, 120
    li $a3, 56
    jal menuDrawBox

    # RETRY button
    li $a0, 15
    li $a1, 43
    li $a2, 46
    li $a3, 13
    jal menuDrawBox

    # QUIT button
    li $a0, 67
    li $a1, 43
    li $a2, 46
    li $a3, 13
    jal menuDrawBox

    # RETRY text
    la $s1, endRetryText
    li $s2, 17
    li $s3, 46
    li $a2, 0x00FFCC33
    jal drawWord

    # QUIT text
    la $s1, endQuitText
    li $s2, 72
    li $s3, 46
    li $a2, 0x00FFCC33
    jal drawWord

gameOverInput:
    jal menuWaitForKey

    # R = Retry
    li $t3, 82
    beq $t2, $t3, gameRetry

    # Q = Quit
    li $t3, 81
    beq $t2, $t3, gameQuit

    j gameOverInput

gameRetry:
    li $v0, 1
    j gameOverDone

gameQuit:
    li $v0, 0

gameOverDone:
    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $s0, 12($sp)
    lw $ra, 16($sp)

    addiu $sp, $sp, 20
    jr $ra



# FAREWELL SCREEN


showFarewell:
    addiu $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s1, 8($sp)
    sw $s2, 4($sp)
    sw $s3, 0($sp)

    # Clear previous screen
    jal menuClearScreen

    # Gold and green border
    li $a0, 4
    li $a1, 4
    li $a2, 120
    li $a3, 56
    jal menuDrawBox

    # SEE YOU SOON!
    la $s1, endGoodbyeText
    li $s2, 25
    li $s3, 22
    li $a2, 0x00FFCC33
    jal drawWord

    # Pause
    li $v0, 32
    li $a0, 700
    syscall

    # RUN BILLY RUN
    la $s1, endTitleText
    li $s2, 25
    li $s3, 35
    li $a2, 0x0000FF00
    jal drawWord

    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $ra, 12($sp)

    addiu $sp, $sp, 16
    jr $ra