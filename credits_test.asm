.data

score: .word 250
highScore: .word 480

.text
.globl main

main:
    jal showMMIOGameOver

    # Pause before credits
    li $v0, 32
    li $a0, 1500
    syscall

    jal showMMIOCredits

    li $v0, 10
    syscall

.include "credits.asm"

