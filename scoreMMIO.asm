#score in MMIO

.eqv SCORE_MAX 99999
.eqv FRAMES_PER_POINT 10   #0.5s per point at 50 ms/frame
.eqv JUMP_BONUS 5

.eqv RECV_CTRL  0xFFFF0000
.eqv TRANS_CTRL 0xFFFF0008

.data
score:     .word 0
highScore: .word 0
frameCount: .word 0
wasJumping: .word 0

finalScoreMsg: .asciiz "\nGame Over!\nFinal score: "
highScoreMsg:  .asciiz "\nHigh score: "
restartMsg:   .asciiz "\nPress R to restart or Q to quit: "
invalidMsg:   .asciiz "\nInvalid key. Press R to restart or Q to quit: "
newline:      .asciiz "\n"

.text

.globl initScore
.globl addScore
.globl obstaclePassed
.globl updateScore
.globl printFinalScore
.globl askRestart

#Resets the current score for a new game.
#The high score is preserved.
initScore:
    sw $zero, score
    sw $zero, frameCount
    sw $zero, wasJumping
    jr $ra

#Adds points to the current score.
#Input: $a0 = points to add
addScore:
    lw $t0, score
    add $t0, $t0, $a0

    #Do not allow score below 0
    bgez $t0, checkScoreMaximum
    li $t0, 0

checkScoreMaximum:
    #Do not allow score above SCORE_MAX
    li $t1, SCORE_MAX
    ble $t0, $t1, storeScore
    move $t0, $t1

storeScore:
    sw $t0, score

    #Update high score if current score is greater
    lw $t2, highScore
    ble $t0, $t2, addScoreDone

    sw $t0, highScore

addScoreDone:
    jr $ra

#Add 1 point when Billy passes an obstacle.
#Call this function only once for each obstacle.
obstaclePassed:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    li $a0, 1
    jal addScore

    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

#Call once per game frame (after the frame is updated, before the delay).
updateScore:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    # 1 point every FRAMES_PER_POINT frames survived
    lw $t0, frameCount
    addiu $t0, $t0, 1
    li $t1, FRAMES_PER_POINT
    blt $t0, $t1, storeFrames
    sw $zero, frameCount
    li $a0, 1
    jal addScore
    j checkLanding
storeFrames:
    sw $t0, frameCount

checkLanding:
    # Bonus when a jump finishes (was jumping, now on the ground)
    lw $t0, isBillyJumping
    lw $t1, wasJumping
    sw $t0, wasJumping
    beqz $t1, updateScoreDone    # wasn't jumping last frame
    bnez $t0, updateScoreDone    # still in the air
    li $a0, JUMP_BONUS
    jal addScore

updateScoreDone:
    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

#Prints the final score and high score on the MMIO display.
printFinalScore:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    # "Game Over! Final score: "
    la $a0, finalScoreMsg
    jal printStringMMIO

    # current score
    lw $a0, score
    jal printIntMMIO

    # "High score: "
    la $a0, highScoreMsg
    jal printStringMMIO

    # high score
    lw $a0, highScore
    jal printIntMMIO

    la $a0, newline
    jal printStringMMIO

    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra

#Asks the player (through MMIO) if they want to restart or quit.
#Output: $v0 = 1 if player chooses restart (R / r / 1)
#        $v0 = 0 if player chooses quit    (Q / q / 0)
askRestart:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)

    # throw away any key pressed during gameplay (e.g. extra SPACEs)
    jal flushInputMMIO

    la $a0, restartMsg
    jal printStringMMIO

askAgain:
    jal getCharMMIO            # blocks until a key is typed, key in $v0
    move $t0, $v0

    # echo the typed key so the player can see it
    move $a0, $t0
    jal putCharMMIO

    # restart keys
    li $t1, 'r'
    beq $t0, $t1, chooseRestart
    li $t1, 'R'
    beq $t0, $t1, chooseRestart
    li $t1, '1'
    beq $t0, $t1, chooseRestart

    # quit keys
    li $t1, 'q'
    beq $t0, $t1, chooseQuit
    li $t1, 'Q'
    beq $t0, $t1, chooseQuit
    li $t1, '0'
    beq $t0, $t1, chooseQuit

    # anything else is invalid
    la $a0, invalidMsg
    jal printStringMMIO
    j askAgain

chooseRestart:
    li $v0, 1
    j askRestartDone

chooseQuit:
    li $v0, 0

askRestartDone:
    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra


# ------------------------------------------------------------------
# MMIO helper functions
# ------------------------------------------------------------------

#Function: putCharMMIO
#Purpose:  show one character on the MMIO display
#Input:    $a0 = ASCII character
#Clobbers: $t8, $t9 only
putCharMMIO:
    li $t8, TRANS_CTRL

waitTransmitter:
    lw $t9, 0($t8)
    andi $t9, $t9, 1
    bnez $t9, transmitterReady

    li $v0, 32
    li $a0, 10
    syscall

    j waitTransmitter

transmitterReady:
    sw $a0, 4($t8)
    jr $ra

#Function: printStringMMIO
#Purpose:  show a null-terminated string on the MMIO display
#Input:    $a0 = address of string
printStringMMIO:
    addiu $sp, $sp, -8
    sw $ra, 4($sp)
    sw $s0, 0($sp)

    move $s0, $a0
printStringLoop:
    lbu $a0, 0($s0)
    beqz $a0, printStringDone  # reached null terminator
    jal putCharMMIO
    addiu $s0, $s0, 1
    j printStringLoop

printStringDone:
    lw $s0, 0($sp)
    lw $ra, 4($sp)
    addiu $sp, $sp, 8
    jr $ra

#Function: printIntMMIO
#Purpose:  show a non-negative integer in decimal on the MMIO display
#Input:    $a0 = number (0..99999)
printIntMMIO:
    addiu $sp, $sp, -20        # 16 bytes digit buffer + saved $ra
    sw $ra, 16($sp)

    move $t0, $a0              # value left to convert
    li $t1, 10
    li $t2, 0                  # number of digits stored

    bnez $t0, intDigitLoop
    # special case: the number is 0
    li $t3, '0'
    sb $t3, 0($sp)
    li $t2, 1
    j intPrintDigits

intDigitLoop:
    divu $t0, $t1
    mfhi $t3                   # remainder = last digit
    mflo $t0                   # quotient  = remaining digits
    addiu $t3, $t3, 48         # to ASCII
    addu $t4, $sp, $t2
    sb $t3, 0($t4)             # digits are stored in reverse order
    addiu $t2, $t2, 1
    bnez $t0, intDigitLoop

intPrintDigits:
    addiu $t2, $t2, -1         # print from the last stored digit to the first
    bltz $t2, intDone
    addu $t4, $sp, $t2
    lbu $a0, 0($t4)
    jal putCharMMIO            # only clobbers $t8/$t9, so $t2/$t4 are safe
    j intPrintDigits

intDone:
    lw $ra, 16($sp)
    addiu $sp, $sp, 20
    jr $ra

#Function: getCharMMIO
#Purpose:  wait for a key on the MMIO keyboard
#Output:   $v0 = ASCII of the key
getCharMMIO:
    li $t8, RECV_CTRL
waitReceiver:
    lw $t9, 0($t8)             # receiver control
    andi $t9, $t9, 1           # bit 0 = key ready
    bnez $t9, receiverReady
    li $v0, 32                 # sleep 10 ms so we don't spin at full speed
    li $a0, 10
    syscall
    j waitReceiver
receiverReady:
    lw $v0, 4($t8)             # receiver data (0xFFFF0004), clears ready bit
    jr $ra

#Function: flushInputMMIO
#Purpose:  discard any key already waiting in the receiver
flushInputMMIO:
    li $t8, RECV_CTRL
flushLoop:
    lw $t9, 0($t8)
    andi $t9, $t9, 1
    beqz $t9, flushDone
    lw $t9, 4($t8)             # read and throw away
    j flushLoop
flushDone:
    jr $ra