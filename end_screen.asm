# END SCREEN

.data
endGameText: .asciiz "GAME"
endOverText: .asciiz "OVER!"
endRetryText: .asciiz "R RETRY"
endQuitText: .asciiz "Q QUIT"

endGoodbyeText: .asciiz "WELL PLAYED!"

creditsHeading: .asciiz "DEVELOPED BY"
creditsGroup: .asciiz "GROUP FOUR"

creditsName1: .asciiz "LIM"
creditsName2: .asciiz "MUY"
creditsName3: .asciiz "JOSE"
creditsName4: .asciiz "LAHARI"
creditsName5: .asciiz "MARGARET"

# End Screen Colors
.eqv END_GAME_BC 0x00FFB81C
.eqv END_OVER_BC 0x00FF0000
.eqv END_BUTTON_TEXT_BC 0x00FFB81C
.eqv END_GOODBYE_BC 0x00FFB81C
.eqv END_TITLE_BC 0x007BAE7F
.eqv END_CREDITS_TITLE_BC 0x00FFB81C
.eqv END_CREDITS_NAMES_BC 0x00FFE082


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

    # GAME in Gold
    la $s1, endGameText
    li $s2, 49
    li $s3, 17
    li $a2, END_GAME_BC
    jal drawWord

    # OVER! in red
    la $s1, endOverText
    li $s2, 49
    li $s3, 28
    li $a2, END_OVER_BC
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
    li $a2, END_BUTTON_TEXT_BC
    jal drawWord

    # QUIT text
    la $s1, endQuitText
    li $s2, 72
    li $s3, 46
    li $a2, END_BUTTON_TEXT_BC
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

    # WELL PLAYED!
    la $s1, endGoodbyeText
    li $s2, 28
    li $s3, 25
    li $a2, END_GOODBYE_BC
    jal drawWord

    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $ra, 12($sp)

    addiu $sp, $sp, 16
    jr $ra


# BITMAP END CREDITS

showBitmapCredits:
    addiu $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s1, 8($sp)
    sw $s2, 4($sp)
    sw $s3, 0($sp)

    # Pause after farewell
    li $v0, 32
    li $a0, 1500
    syscall

    # Clear previous screen
    jal menuClearScreen

    # Draw outer border
    li $a0, 4
    li $a1, 4
    li $a2, 120
    li $a3, 56
    jal menuDrawBox

    # DEVELOPED BY
    la $s1, creditsHeading
    li $s2, 28
    li $s3, 9
    li $a2, END_CREDITS_TITLE_BC
    jal drawWord

    # GROUP FOUR
    la $s1, creditsGroup
    li $s2, 34
    li $s3, 18
    li $a2, END_CREDITS_TITLE_BC
    jal drawWord

        # LIM
    la $s1, creditsName1
    li $s2, 23
    li $s3, 30
    li $a2, END_CREDITS_NAMES_BC
    jal drawWord

    # MUY
    la $s1, creditsName2
    li $s2, 85
    li $s3, 30
    li $a2, END_CREDITS_NAMES_BC
    jal drawWord

    # JOSE
    la $s1, creditsName3
    li $s2, 23
    li $s3, 39
    li $a2, END_CREDITS_NAMES_BC
    jal drawWord

    # LAHARI
    la $s1, creditsName4
    li $s2, 73
    li $s3, 39
    li $a2, END_CREDITS_NAMES_BC
    jal drawWord

    # MARGARET
    la $s1, creditsName5
    li $s2, 40
    li $s3, 48
    li $a2, END_CREDITS_NAMES_BC
    jal drawWord

    # Keep credits visible
    li $v0, 32
    li $a0, 4000
    syscall

    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $ra, 12($sp)

    addiu $sp, $sp, 16
    jr $ra

