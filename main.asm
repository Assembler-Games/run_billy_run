# Group 4 - Billy Run player code
# Group Members: Gudimella Lahari, Lim Lee, Muy Kheng Ly, Jose Salas, Margaret Oh
# File: main.asm
# Contributors: 
# Last Modified: 11/07/2026
# Purpose: 

.include "macros.asm"
.include "constants.asm"

.data
continue: .word 0

.text

.globl main

main:
	# initialize game screen
	jal initScreen

menu:
	jal showStartMenu

	li $t0, 1
	beq $v0, $t0, startNewGame

	li $t0, 2
	beq $v0, $t0, printInstructions

	# if not start, exit
	j quitGame

printInstructions:
	# show instructions and return to menu
	jal showInstructions
	j menu
	
startNewGame:

	#reset score for the new game
	jal initScore
	
	lw $a2, screenGray
	jal fillScreen
	

	#initialize billy
	jal initBilly
	
	#initialize obstacle timer
	jal initObstacle
	
	# Draw Ground
	jal drawGround

	# Draw Billy
	jal drawBilly

gameLoop:
	
	# Erase billy from the bitmap display by drawing black pixel at his position	
	jal eraseBilly
	
	# Check keyboard input for SPACE key
	jal checkKeyboard
	
	#calculate and update billy's position if billy is jumping
	jal updateBillyPhysics


	#no collison, update the score
	jal updateScore

	# update obstacle -> move original obstacle leftwards
	jal updateObstacle
	
	# draw billy
	jal drawBilly

	jal addScore
    	
	#check collision
	jal checkCollision

	#when collision happened, game over
	bne $v0, $zero, gameOver
	
    	# delay between frames
    	li $v0, 32
	li $a0, FRAME_DELAY
	syscall

	j gameLoop

gameOver:
	# show game over message
	jal showGameOver

	li $t9, 1
	beq $v0, $t9, startNewGame

	j menu

quitGame:
	jal showFarewell

	li $v0, 10
    	syscall

# This are placed at the bottom because
.include "billy.asm"
.include "keyboard_input.asm"
.include "render.asm"
.include "score.asm"
.include "obstacle.asm"
.include "sound.asm"
.include "instructions.asm"
.include "menu.asm"
.include "end_screen.asm"
.include "fonts/fonts.asm"
.include "credits.asm"
