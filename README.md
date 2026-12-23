# Connect 4 Bash
A terminal-based Connect Four game written in Bash. You can play against an AI that ~3-5 plies deep to find a good move. 

## Features
* Runs fully in Bash (Bash 4.0+) and uses ANSI escape codes for rendering properly
* Uses a bitboard engine to calculate the best position quickly
* customiable difficulty: You can customize the difficulty level (2-5+) before you play
* Negamax and Alpha-Beta pruning engine to evaluate positions with heuristic evaluation
* Togglable display moves (small and large sizes)

## Requirements
Your terminal must:
* Run bash 4.0 or higher
* support ANSI escape and color codes

## Installation
1. Download the file from the github releases tab
2. Unzip the file if required, and make the sh file executable using:
```
chmod +x connect4.sh
```
3. After making it an executable, you can run it using `./connect4.sh`
4. To start the game, you can press enter or toggle the size of the board using the l/L key.

## Customizing the bot
To customize the bot, you can change the code, or there are options in the settings you can adjust. You can:
* Difficulty of the bot/how deep the bot searches
* Color of the pieces
* The shape/design of the board and the pieces
* And the weights and rewards for the moves