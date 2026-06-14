#!/bin/zsh

# Tetris game in zsh
# Controls:
# a - move left
# d - move right
# s - move down
# w - rotate
# q - quit

# Terminal setup
tput civis   # Hide cursor
stty -echo   # Don't echo input characters
stty -icanon # Disable canonical mode (line buffering)

# Cleanup function to reset terminal on exit
cleanup() {
    tput cnorm   # Show cursor
    stty echo    # Echo input characters
    stty icanon  # Enable canonical mode
    tput rmcup   # Restore terminal content
    exit 0
}

trap cleanup EXIT INT TERM
tput smcup   # Save terminal content

# Game constants
BOARD_WIDTH=10
BOARD_HEIGHT=20
REFRESH_RATE=0.3
SCORE=0
LEVEL=1
LINES=0

# Colors
COLORS_0=$'\e[0m'    # Empty - default
COLORS_1=$'\e[1;36m' # Cyan
COLORS_2=$'\e[1;33m' # Yellow
COLORS_3=$'\e[1;35m' # Magenta
COLORS_4=$'\e[1;32m' # Green
COLORS_5=$'\e[1;31m' # Red
COLORS_6=$'\e[1;34m' # Blue
COLORS_7=$'\e[1;37m' # White

# Function to get color by index
get_color() {
    case $1 in
        0) echo -n "$COLORS_0" ;;
        1) echo -n "$COLORS_1" ;;
        2) echo -n "$COLORS_2" ;;
        3) echo -n "$COLORS_3" ;;
        4) echo -n "$COLORS_4" ;;
        5) echo -n "$COLORS_5" ;;
        6) echo -n "$COLORS_6" ;;
        7) echo -n "$COLORS_7" ;;
    esac
}

# Tetromino shapes - using variables instead of associative arrays
# Format: x,y coordinates relative to rotation center
SHAPE_I="0,-1:0,0:0,1:0,2"  # I shape (vertical)
SHAPE_O="-1,-1:0,-1:-1,0:0,0"  # O shape (square)
SHAPE_T="-1,0:0,0:1,0:0,1"  # T shape
SHAPE_S="0,0:1,0:-1,1:0,1"  # S shape
SHAPE_Z="-1,0:0,0:0,1:1,1"  # Z shape
SHAPE_J="-1,-1:-1,0:0,0:1,0"  # J shape
SHAPE_L="-1,0:0,0:1,0:1,-1"  # L shape

# Function to get shape by name
get_shape() {
    case $1 in
        I) echo "$SHAPE_I" ;;
        O) echo "$SHAPE_O" ;;
        T) echo "$SHAPE_T" ;;
        S) echo "$SHAPE_S" ;;
        Z) echo "$SHAPE_Z" ;;
        J) echo "$SHAPE_J" ;;
        L) echo "$SHAPE_L" ;;
    esac
}

# Initialize game board
typeset -A BOARD
init_board() {
    for ((y=0; y<BOARD_HEIGHT; y++)); do
        for ((x=0; x<BOARD_WIDTH; x++)); do
            BOARD[$x,$y]=0
        done
    done
}

# Current piece variables
CURRENT_PIECE=""
CURRENT_COLOR=0
CURRENT_X=0
CURRENT_Y=0
CURRENT_ROTATION=0

# Get a random piece
get_random_piece() {
    local pieces=("I" "O" "T" "S" "Z" "J" "L")
    local random_index=$((RANDOM % 7))
    CURRENT_PIECE=${pieces[$random_index+1]}
    CURRENT_COLOR=$((RANDOM % 7 + 1))
    CURRENT_X=$((BOARD_WIDTH / 2))
    CURRENT_Y=2
    CURRENT_ROTATION=0
}

# Get coordinates for the current piece with rotation
get_piece_coordinates() {
    local shape=$(get_shape $CURRENT_PIECE)
    local coords=()
    local rotation=$1
    
    IFS=':' read -rA blocks <<< "$shape"
    
    for block in "${blocks[@]}"; do
        IFS=',' read -r x y <<< "$block"
        
        # Apply rotation
        case $rotation in
            0) # No rotation
                coords+=("$x,$y")
                ;;
            1) # 90 degrees
                coords+=("$((-y)),$x")
                ;;
            2) # 180 degrees
                coords+=("$((-x)),$((-y))")
                ;;
            3) # 270 degrees
                coords+=("$y,$((-x))")
                ;;
        esac
    done
    
    echo "${coords[@]}"
}

# Check if the piece can be placed at the given position
can_place_piece() {
    local test_x=$1
    local test_y=$2
    local test_rotation=$3
    
    local coords=($(get_piece_coordinates $test_rotation))
    
    for coord in "${coords[@]}"; do
        IFS=',' read -r dx dy <<< "$coord"
        local nx=$((test_x + dx))
        local ny=$((test_y + dy))
        
        # Check boundaries
        if ((nx < 0 || nx >= BOARD_WIDTH || ny >= BOARD_HEIGHT)); then
            return 1
        fi
        
        # Check collision with existing blocks (only if within board)
        if ((ny >= 0)); then
            local cell_value=${BOARD[$nx,$ny]}
            if ((cell_value != 0)); then
                return 1
            fi
        fi
    done
    
    return 0
}

# Place the current piece on the board
place_piece() {
    local coords=($(get_piece_coordinates $CURRENT_ROTATION))
    
    for coord in "${coords[@]}"; do
        IFS=',' read -r dx dy <<< "$coord"
        local nx=$((CURRENT_X + dx))
        local ny=$((CURRENT_Y + dy))
        
        # Only place if within board
        if ((ny >= 0 && nx >= 0 && nx < BOARD_WIDTH && ny < BOARD_HEIGHT)); then
            BOARD[$nx,$ny]=$CURRENT_COLOR
        fi
    done
}

# Draw the game board
draw_board() {
    # Create a temporary board with the current piece
    typeset -A TEMP_BOARD
    for ((y=0; y<BOARD_HEIGHT; y++)); do
        for ((x=0; x<BOARD_WIDTH; x++)); do
            TEMP_BOARD[$x,$y]=${BOARD[$x,$y]}
        done
    done
    
    # Add current piece to temp board
    local coords=($(get_piece_coordinates $CURRENT_ROTATION))
    for coord in "${coords[@]}"; do
        IFS=',' read -r dx dy <<< "$coord"
        local nx=$((CURRENT_X + dx))
        local ny=$((CURRENT_Y + dy))
        
        if ((ny >= 0 && nx >= 0 && nx < BOARD_WIDTH && ny < BOARD_HEIGHT)); then
            TEMP_BOARD[$nx,$ny]=$CURRENT_COLOR
        fi
    done
    
    # Build the entire board as a string before printing
    local output=""
    output+=$'\e[H'  # Move cursor to top-left
    output+="Score: $SCORE  Level: $LEVEL  Lines: $LINES\n"
    output+="┌$(printf '──%.0s' $(seq 1 $BOARD_WIDTH))┐\n"
    
    for ((y=0; y<BOARD_HEIGHT; y++)); do
        output+="│"
        for ((x=0; x<BOARD_WIDTH; x++)); do
            local cell_value=${TEMP_BOARD[$x,$y]}
            if ((cell_value == 0)); then
                output+="  "
            else
                local color=$(get_color $cell_value)
                output+="${color}██${COLORS_0}"
            fi
        done
        output+="│\n"
    done
    
    output+="└$(printf '──%.0s' $(seq 1 $BOARD_WIDTH))┘\n"
    output+="Controls: a - left, d - right, s - down, w - rotate, q - quit"
    
    # Print the entire board at once to reduce flickering
    echo -n $output
}

# Check and clear completed lines
check_lines() {
    local lines_cleared=0
    
    for ((y=BOARD_HEIGHT-1; y>=0; y--)); do
        local line_filled=1
        
        for ((x=0; x<BOARD_WIDTH; x++)); do
            if ((BOARD[$x,$y] == 0)); then
                line_filled=0
                break
            fi
        done
        
        if ((line_filled == 1)); then
            lines_cleared=$((lines_cleared + 1))
            
            # Move all lines above down
            for ((ny=y; ny>0; ny--)); do
                for ((x=0; x<BOARD_WIDTH; x++)); do
                    BOARD[$x,$ny]=${BOARD[$x,$((ny-1))]}
                done
            done
            
            # Clear top line
            for ((x=0; x<BOARD_WIDTH; x++)); do
                BOARD[$x,0]=0
            done
            
            # Check the same line again (since we moved everything down)
            y=$((y + 1))
        fi
    done
    
    if ((lines_cleared > 0)); then
        LINES=$((LINES + lines_cleared))
        LEVEL=$((LINES / 10 + 1))
        
        # Calculate score based on number of lines cleared
        case $lines_cleared in
            1) SCORE=$((SCORE + 40 * LEVEL)) ;;
            2) SCORE=$((SCORE + 100 * LEVEL)) ;;
            3) SCORE=$((SCORE + 300 * LEVEL)) ;;
            4) SCORE=$((SCORE + 1200 * LEVEL)) ;;
        esac
        
        # Adjust game speed based on level
        REFRESH_RATE=$(echo "0.3 - ($LEVEL * 0.02)" | bc)
        if (( $(echo "$REFRESH_RATE < 0.05" | bc -l) )); then
            REFRESH_RATE=0.05
        fi
    fi
}

# Hard drop function
hard_drop() {
    while can_place_piece $CURRENT_X $((CURRENT_Y + 1)) $CURRENT_ROTATION; do
        CURRENT_Y=$((CURRENT_Y + 1))
    done
}

# Game loop
game_loop() {
    # Clear screen once at the beginning
    echo -e "\e[2J"
    
    init_board
    get_random_piece
    
    local last_time=$(date +%s.%N)
    local key=""
    
    while true; do
        # Non-blocking read with timeout
        if read -t 0.05 -k 1 key; then
            case $key in
                q)
                    cleanup
                    ;;
                a)
                    if can_place_piece $((CURRENT_X - 1)) $CURRENT_Y $CURRENT_ROTATION; then
                        CURRENT_X=$((CURRENT_X - 1))
                        draw_board
                    fi
                    ;;
                d)
                    if can_place_piece $((CURRENT_X + 1)) $CURRENT_Y $CURRENT_ROTATION; then
                        CURRENT_X=$((CURRENT_X + 1))
                        draw_board
                    fi
                    ;;
                s)
                    if can_place_piece $CURRENT_X $((CURRENT_Y + 1)) $CURRENT_ROTATION; then
                        CURRENT_Y=$((CURRENT_Y + 1))
                        draw_board
                    fi
                    ;;
                w)
                    local new_rotation=$(( (CURRENT_ROTATION + 1) % 4 ))
                    if can_place_piece $CURRENT_X $CURRENT_Y $new_rotation; then
                        CURRENT_ROTATION=$new_rotation
                        draw_board
                    fi
                    ;;
                " ")
                    hard_drop
                    draw_board
                    ;;
            esac
        fi
        
        # Check if it's time to move the piece down
        local current_time=$(date +%s.%N)
        local elapsed=$(echo "$current_time - $last_time" | bc)
        
        if (( $(echo "$elapsed >= $REFRESH_RATE" | bc -l) )); then
            last_time=$current_time
            
            # Try to move piece down
            if can_place_piece $CURRENT_X $((CURRENT_Y + 1)) $CURRENT_ROTATION; then
                CURRENT_Y=$((CURRENT_Y + 1))
                draw_board
            else {
                # Place the piece and get a new one
                place_piece
                check_lines
                get_random_piece
                
                # Check if the new piece can be placed (game over condition)
                if ! can_place_piece $CURRENT_X $CURRENT_Y $CURRENT_ROTATION; then
                    draw_board
                    echo "Game Over! Final Score: $SCORE"
                    sleep 2
                    cleanup
                fi
                
                draw_board
            }
            fi
        fi
    done
}

# Start the game
game_loop 