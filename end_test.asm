.data
retryMessage: .asciiz "\nRETRY selected!\n"
quitMessage: .asciiz "\nQUIT selected!\n"
score: .word 250
highScore: .word 480

.text

main:
    jal showGameOver

    li $t0, 1
    beq $v0, $t0, testRetry

    j testQuit

testRetry:
    li $v0, 4
    la $a0, retryMessage
    syscall

    j testExit

testQuit:
    li $v0, 4
    la $a0, quitMessage
    syscall

    jal showFarewell
    jal showBitmapCredits

    li $v0, 32
    li $a0, 2000
    syscall

testExit:
    li $v0, 10
    syscall

.include "menu.asm"
.include "end_screen.asm"
.include "fonts/fonts.asm"
.include "credits.asm"

