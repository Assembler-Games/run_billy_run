.data
menuTitle: .asciiz "RUN BILLY RUN"
menuPlay:         .asciiz "P PLAY"
menuQuit:         .asciiz "Q QUIT"
menuInstructions: .asciiz "I INSTRUCTIONS"

# Menu Border Colors
.eqv MENU_TOP_BOTTOM_BC 0x00FFB81C
.eqv MENU_LEFT_RIGHT_BC 0x007BAE7F

# Menu Text Colors
.eqv MENU_TITLE_BC 0x00FFB81C
.eqv MENU_BUTTON_TEXT_BC 0x00FFB81C

# Menu Button Border Colors
.eqv MENU_BUTTON_TOP_BOTTOM_BC 0x00FFB81C
.eqv MENU_BUTTON_LEFT_RIGHT_BC 0x00FFB81C

# Background
.eqv MENU_BACKGROUND_BC 0x00124734

.text

showStartMenu:
 addiu $sp, $sp, -20
 sw $ra, 16($sp)
 sw $s0, 12($sp)
 sw $s1, 8($sp)
 sw $s2, 4($sp)
 sw $s3, 0($sp)

 # Clear previous screen
 jal menuClearScreen

 addi $a0, $zero, 4
 addi $a1, $zero, 4
 li $a2, MENU_TOP_BOTTOM_BC
 li $s0, 0
 li $s1, 120

drawTopBorder:
 beq $s0, $s1, topBorderDone
 jal menuDrawPixel
 addi $a0, $a0, 1
 addi $s0, $s0, 1
 j drawTopBorder

topBorderDone:
 addi $a0, $zero, 4
 addi $a1, $zero, 59
 li $a2, MENU_TOP_BOTTOM_BC
 li $s0, 0
 li $s1, 120

drawBottomBorder:
 beq $s0, $s1, bottomBorderDone
 jal menuDrawPixel
 addi $a0, $a0, 1
 addi $s0, $s0, 1
 j drawBottomBorder

bottomBorderDone:
 addi $a0, $zero, 4
 addi $a1, $zero, 4
 li $a2, MENU_LEFT_RIGHT_BC
 li $s0, 0
 li $s1, 56

drawLeftBorder:
 beq $s0, $s1, leftBorderDone
 jal menuDrawPixel
 addi $a1, $a1, 1
 addi $s0, $s0, 1
 j drawLeftBorder

leftBorderDone:
 addi $a0, $zero, 123
 addi $a1, $zero, 4
 li $a2, MENU_LEFT_RIGHT_BC
 li $s0, 0
 li $s1, 56

drawRightBorder:
 beq $s0, $s1, rightBorderDone
 jal menuDrawPixel
 addi $a1, $a1, 1
 addi $s0, $s0, 1
 j drawRightBorder

rightBorderDone:

 # Display RUN BILLY RUN
 la $s1, menuTitle
 li $s2, 25
 li $s3, 10
 li $a2, MENU_TITLE_BC
 jal drawWord

 # PLAY button
 li $a0, 15
 li $a1, 25
 li $a2, 46
 li $a3, 13
 jal menuDrawBox

 # QUIT button
 li $a0, 67
 li $a1, 25
 li $a2, 46
 li $a3, 13
 jal menuDrawBox

 # INSTRUCTIONS button
 li $a0, 17
 li $a1, 43
 li $a2, 94
 li $a3, 13
 jal menuDrawBox

 # PLAY text
 la $s1, menuPlay
 li $s2, 20
 li $s3, 28
 li $a2, MENU_BUTTON_TEXT_BC
 jal drawWord

 # QUIT text
 la $s1, menuQuit
 li $s2, 72
 li $s3, 28
 li $a2, MENU_BUTTON_TEXT_BC
 jal drawWord

 # INSTRUCTIONS text
 la $s1, menuInstructions
 li $s2, 25
 li $s3, 46
 li $a2, MENU_BUTTON_TEXT_BC
 jal drawWord

menuInputLoop:
 jal menuWaitForKey

 # P = PLAY
 li $t3, 80
 beq $t2, $t3, menuPlaySelected

 # Q = QUIT
 li $t3, 81
 beq $t2, $t3, menuQuitSelected

 # I = INSTRUCTIONS
 li $t3, 73
 beq $t2, $t3, menuInstructionsSelected

 j menuInputLoop

menuPlaySelected:
 li $v0, 1
 j menuSelectionDone

menuQuitSelected:
 li $v0, 0
 j menuSelectionDone

menuInstructionsSelected:
 li $v0, 2
 j menuSelectionDone

menuSelectionDone:
 # Restore registers
 lw $s3, 0($sp)
 lw $s2, 4($sp)
 lw $s1, 8($sp)
 lw $s0, 12($sp)
 lw $ra, 16($sp)

 addiu $sp, $sp, 20
 jr $ra


# ========================================
# Clear Bitmap Display
# ========================================

menuClearScreen:
 li $t0, 0x10040000
 li $t1, 8192
 li $t2, 0
 li $t3, MENU_BACKGROUND_BC

menuClearLoop:
 beq $t2, $t1, menuClearDone

  sw $t3, 0($t0)

 addi $t0, $t0, 4
 addi $t2, $t2, 1

 j menuClearLoop

menuClearDone:
 jr $ra


menuDrawPixel:
 # Calculate pixel position: (Y * 128 + X) * 4
 li $t0, 128
 mul $t1, $a1, $t0
 add $t1, $t1, $a0

 # Convert pixel position to byte offset
 li $t0, 4
 mul $t1, $t1, $t0

 # Load Bitmap Display base address
 li $t2, 0x10040000

 # Calculate final memory address
 add $t2, $t2, $t1

 # Draw pixel
 sw $a2, 0($t2)

 # Return
 jr $ra


drawWord:

nextLetter:
 lb $t6, 0($s1)
 beq $t6, $zero, wordDone

 # Handle spaces
 li $t0, 32
 beq $t6, $t0, spaceChar

 # Handle exclamation mark
 li $t0, 33
 beq $t6, $t0, exclamationChar
 
 # Handle numbers 0-9
    li $t0, 48
    blt $t6, $t0, checkColon

    li $t0, 57
    ble $t6, $t0, numberChar

 checkColon:
    li $t0, 58
    beq $t6, $t0, colonChar

 # Uppercase A-Z lookup

 li $t0, 65
 blt $t6, $t0, skipChar

 li $t0, 90
 bgt $t6, $t0, skipChar

 # ! occupies offset 0.
 # A starts at offset 7.
 # Offset = (ASCII - 64) * 7

 addi $t6, $t6, -64

 li $t7, 7
 mul $t6, $t6, $t7

 la $t7, fontData
 add $t7, $t7, $t6

 j startRows

exclamationChar:
    la $t7, fontData
    j startRows

numberChar:
    addi $t6, $t6, -48

    li $t7, 7
    mul $t6, $t6, $t7

    addi $t6, $t6, 189

    la $t7, fontData
    add $t7, $t7, $t6

    j startRows

colonChar:
    la $t7, fontData
    addi $t7, $t7, 259

startRows:
 li $t8, 0

rowLoop:
 li $t9, 7
 beq $t8, $t9, letterDone

 lb $a3, 0($t7)
 li $a1, 0

columnLoop:
 li $t9, 5
 beq $a1, $t9, nextRow

 # Test the current font bit
 li $t0, 4
 sub $t0, $t0, $a1

 li $t1, 1
 sllv $t1, $t1, $t0

 and $t2, $a3, $t1
 beq $t2, $zero, skipPixel

 # Calculate Y coordinate
 add $t0, $s3, $t8

 # Multiply Y by screen width
 li $t1, 128
 mul $t0, $t0, $t1

 # Add X coordinate
 add $t1, $s2, $a1
 add $t0, $t0, $t1

 # Convert to byte offset
 li $t1, 4
 mul $t0, $t0, $t1

 # Add framebuffer base
 li $t1, 0x10040000
 add $t0, $t0, $t1

 # Draw pixel using selected color
 sw $a2, 0($t0)

skipPixel:
 addi $a1, $a1, 1
 j columnLoop

nextRow:
 addi $t7, $t7, 1
 addi $t8, $t8, 1
 j rowLoop

letterDone:
 addi $s1, $s1, 1
 addi $s2, $s2, 6
 j nextLetter

spaceChar:
 addi $s2, $s2, 6
 addi $s1, $s1, 1
 j nextLetter

skipChar:
 addi $s1, $s1, 1
 j nextLetter

wordDone:
 jr $ra


# Draw a rectangular menu button
menuDrawBox:
 # Inputs:
 # $a0 = Starting X
 # $a1 = Starting Y
 # $a2 = Width
 # $a3 = Height

 # Save registers
 addiu $sp, $sp, -24
 sw $ra, 20($sp)
 sw $s0, 16($sp)
 sw $s1, 12($sp)
 sw $s2, 8($sp)
 sw $s3, 4($sp)
 sw $s4, 0($sp)

 move $s0, $a0
 move $s1, $a1
 move $s2, $a2
 move $s3, $a3

 li $s4, 0

menuBoxTop:
 beq $s4, $s2, menuBoxBottomSetup

 add $a0, $s0, $s4
 move $a1, $s1
 li $a2, MENU_BUTTON_TOP_BOTTOM_BC

 jal menuDrawPixel

 addi $s4, $s4, 1
 j menuBoxTop

menuBoxBottomSetup:
 li $s4, 0

menuBoxBottom:
 beq $s4, $s2, menuBoxLeftSetup

 add $a0, $s0, $s4
 add $a1, $s1, $s3
 addi $a1, $a1, -1

 li $a2, MENU_BUTTON_TOP_BOTTOM_BC
 jal menuDrawPixel

 addi $s4, $s4, 1
 j menuBoxBottom

menuBoxLeftSetup:
 li $s4, 0

menuBoxLeft:
 beq $s4, $s3, menuBoxRightSetup

 move $a0, $s0
 add $a1, $s1, $s4

 li $a2, MENU_BUTTON_LEFT_RIGHT_BC
 jal menuDrawPixel

 addi $s4, $s4, 1
 j menuBoxLeft

menuBoxRightSetup:
 li $s4, 0

menuBoxRight:
 beq $s4, $s3, menuBoxDone

 add $a0, $s0, $s2
 addi $a0, $a0, -1

 add $a1, $s1, $s4

 li $a2, MENU_BUTTON_LEFT_RIGHT_BC
 jal menuDrawPixel

 addi $s4, $s4, 1
 j menuBoxRight

menuBoxDone:
 lw $s4, 0($sp)
 lw $s3, 4($sp)
 lw $s2, 8($sp)
 lw $s1, 12($sp)
 lw $s0, 16($sp)
 lw $ra, 20($sp)
 addiu $sp, $sp, 24
 jr $ra


# ========================================
# MMIO Keyboard Input
# Uses receiver instead of transmitter
# ========================================

menuWaitForKey:
 li $t0, 0xFFFF0000

menuCheckReady:
 lw $t1, 0($t0)
 andi $t1, $t1, 1
 beq $t1, $zero, menuCheckReady

 lw $t2, 4($t0)

 jr $ra

 