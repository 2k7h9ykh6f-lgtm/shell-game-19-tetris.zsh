# Terminal Tetris

A fully functional Tetris game implemented in Zsh shell script that runs directly in your terminal.

![Terminal Tetris Gameplay](gameplay.gif)

## Features

- Classic Tetris gameplay
- Colorful block display using ANSI colors
- Score tracking with classic Tetris scoring system
- Level progression that increases game speed
- Clean terminal interface

## Requirements

- Zsh shell
- Terminal with ANSI color support
- `bc` command for floating-point calculations

## Installation

1. Clone this repository:

   ```
   git clone https://github.com/a-kuz/tetris.zsh.git
   cd tetris.zsh
   ```

2. Make the script executable:
   ```
   chmod +x tetris.sh
   ```

## How to Play

Run the game:

```
./tetris.sh
```

### Controls

- `a` - Move piece left
- `d` - Move piece right
- `s` - Move piece down
- `w` - Rotate piece
- `Space` - Hard drop (instantly drop piece)
- `q` - Quit game

## How It Works

This implementation uses:

- ANSI escape sequences for colors and terminal manipulation
- Non-blocking keyboard input for responsive controls
- Terminal manipulation to create a clean game interface
- Zsh arrays to represent the game board

## License

MIT License

## Contributing

Contributions are welcome! Feel free to submit a Pull Request.

## Acknowledgements

Inspired by classic Tetris gameplay and terminal-based games.
