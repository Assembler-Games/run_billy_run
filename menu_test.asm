.data
testPlayMessage: .asciiz "PLAY selected! Game would start here.\n"
fontTest: .asciiz "0123456789:"

.text
.globl main

main:

testMenu:
    jal showStartMenu

    li $t0, 1
    beq $v0, $t0, testPlay

    li $t0, 2
    beq $v0, $t0, testInstructions

    j testQuit

testInstructions:
    jal showInstructions
    j testMenu

testPlay:
    li $v0, 4
    la $a0, testPlayMessage
    syscall
    j testQuit

testQuit:
    li $v0, 10
    syscall

.include "menu.asm"
.include "instructions.asm"
.include "fonts/fonts.asm"