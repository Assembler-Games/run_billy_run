
# END CREDITS CARD 
.data
.data

mmioFinalScore: .asciiz "FINAL SCORE: "
mmioHighScore: .asciiz "\nHIGH SCORE: "
mmioCredits: .asciiz "\n\nDEVELOPED BY GROUP 4\n\nJose Salas\nMargaret Oh\nLim Lee\nMuy Kheng Ly\nLahari Gudimella\n\nTHANK YOU FOR PLAYING!\n"

.text

# Print string using MMIO

mmioPrintString:
    move $t3, $a0
    li $t0, 0xFFFF0008

mmioNextLetter:
    lb $t2, 0($t3)
    beq $t2, $zero, mmioStringDone

mmioCheckReady:
    lw $t1, 0($t0)
    andi $t1, $t1, 1
    beq $t1, $zero, mmioCheckReady

    sw $t2, 4($t0)

    addi $t3, $t3, 1
    j mmioNextLetter

mmioStringDone:
    jr $ra

# Print integer using MMIO

mmioPrintNumber:
    addiu $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s0, 8($sp)
    sw $s1, 4($sp)
    sw $s2, 0($sp)

    move $s0, $a0

    # Convert number to decimal digits
    li $s1, 10
    li $s2, 0

mmioConvert:
    div $s0, $s1
    mfhi $t4
    mflo $s0

    addi $t4, $t4, 48

    addiu $sp, $sp, -4
    sw $t4, 0($sp)

    addi $s2, $s2, 1

    bnez $s0, mmioConvert

mmioPrintDigits:
    beqz $s2, mmioNumberDone

    lw $t2, 0($sp)
    addiu $sp, $sp, 4

    li $t0, 0xFFFF0008

mmioDigitReady:
    lw $t1, 0($t0)
    andi $t1, $t1, 1
    beq $t1, $zero, mmioDigitReady

    sw $t2, 4($t0)

    addi $s2, $s2, -1
    j mmioPrintDigits

mmioNumberDone:
    lw $s2, 0($sp)
    lw $s1, 4($sp)
    lw $s0, 8($sp)
    lw $ra, 12($sp)

    addiu $sp, $sp, 16
    jr $ra

# Display Game Over information

showMMIOGameOver:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    la $a0, mmioFinalScore
    jal mmioPrintString

    lw $a0, score
    jal mmioPrintNumber

    la $a0, mmioHighScore
    jal mmioPrintString

    lw $a0, highScore
    jal mmioPrintNumber

    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

# Display End Credits


showMMIOCredits:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    la $a0, mmioCredits
    jal mmioPrintString

    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra