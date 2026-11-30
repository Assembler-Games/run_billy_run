# Instructions Page

.data
instructionsTitle: .asciiz "HOW TO PLAY"
instruction1: .asciiz "SPACE TO JUMP"
instruction2: .asciiz "DODGE OBSTACLES"
instruction3: .asciiz "EARN POINTS"
instructionsBack: .asciiz "B BACK"

# Instructions Page Colors
.eqv INSTRUCTIONS_TITLE_BC 0x00FFB81C
.eqv INSTRUCTIONS_TEXT_BC 0x00FFE082
.eqv INSTRUCTIONS_BACK_BC 0x00FFB81C

.text

showInstructions:
    addiu $sp, $sp, -20
    sw $ra, 16($sp)
    sw $s0, 12($sp)
    sw $s1, 8($sp)
    sw $s2, 4($sp)
    sw $s3, 0($sp)

    # Clear previous screen
    jal menuClearScreen

    # Draw same outer border
    li $a0, 4
    li $a1, 4
    li $a2, 120
    li $a3, 56
    jal menuDrawBox

    # Gold title
    la $s1, instructionsTitle
    li $s2, 31
    li $s3, 9
    li $a2, INSTRUCTIONS_TITLE_BC
    jal drawWord

        # Instruction 1
    la $s1, instruction1
    li $s2, 15
    li $s3, 20
    li $a2, INSTRUCTIONS_TEXT_BC
    jal drawWord

    # Instruction 2
    la $s1, instruction2
    li $s2, 15
    li $s3, 30
    li $a2, INSTRUCTIONS_TEXT_BC
    jal drawWord

    # Instruction 3
    la $s1, instruction3
    li $s2, 15
    li $s3, 40
    li $a2, INSTRUCTIONS_TEXT_BC
    jal drawWord
    

    # BACK text
    la $s1, instructionsBack
    li $s2, 43
    li $s3, 49
    li $a2, INSTRUCTIONS_BACK_BC
    jal drawWord

instructionsWait:
    jal menuWaitForKey

    # B = BACK
    li $t3, 66
    beq $t2, $t3, instructionsDone

    li $t3, 98
    beq $t2, $t3, instructionsDone

    j instructionsWait

instructionsDone:
    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $s0, 12($sp)
    lw $ra, 16($sp)

    addiu $sp, $sp, 20
    jr $ra