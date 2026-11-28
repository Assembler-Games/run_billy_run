#===========================================
# Group 4 - Billy Run player code
# Author: Jose Salas
# Contributors: 
# Last Modified: 11/07/2026
# Purpose: Define game constants
#===========================================


# Billy's Constants
.eqv GROUND_Y 46        #GROUND_Y = where to draw Billy (rooted at top left corner, account for graphic height)
.eqv JUMP_VELOCITY -8
.eqv BILLY_WIDTH 12
.eqv BILLY_HEIGHT 10
.eqv BILLY_GRAVITY 1

# obstacle's Constants
.eqv OBSTACLE_WIDTH 4
.eqv OBSTACLE_HEIGHT 4
.eqv NUMBER_OF_OBSTACLES 5

# Screen Constants
.eqv SCREEN_HEIGHT 64   # Display Height / pixel unit lenth size (256/4) = 64
.eqv SCREEN_WIDTH 128   # Display width divided by size of pixel unit width (512/4 = 128) 
.eqv GROUND_Y1 59       #GROUND_Y1 = where to draw the ground
.eqv FRAME_DELAY 20

# Score Constants
.eqv SCORE_MAX 99999
.eqv FRAMES_PER_POINT 10   #0.5s per point at 50 ms/frame
.eqv JUMP_BONUS 5
