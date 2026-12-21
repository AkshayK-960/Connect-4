#!/usr/bin/env bash

# bitboard values:
#   5  12  19  26  33  40  47
#   4  11  18  25  32  39  46
#   3  10  17  24  31  38  45
#   2   9  16  23  30  37  44
#   1   8  15  22  29  36  43
#   0   7  14  21  28  35  42
#  C0  C1  C2  C3 C4 C5 C6

#P1 = bot, P2 = Player (0 and x for bot and player)
P1=0
P2=0

H=(0 7 14 21 28 35 42)
ORD=(3 2 4 1 5 0 6)

drop() {
    local col=$1 player=$2
    local bit=$((1 << H[col]))
    if ((player == 1)); then
        ((P1 |= bit))
    else
        ((P2 |= bit))
    fi
    ((H[col]++))
}

undo() {
    local col=$1 player=$2
    ((H[col]--))
    local bit=$((1 << H[col]))
    if ((player == 1)); then
        ((P1 ^= bit))
    else
        ((P2 ^= bit))
    fi
}

can_play() {
    (( H[$1] < ($1 * 7 + 6) ))
}

win() {
    local b=$1 m
    #horizontal shift by 7
    ((m = b & (b >> 7)))
    ((m & (m >> 14))) && return 0

    # vertical shift by 1
    ((m = b & (b >> 1)))
    ((m & (m >> 2))) && return 0

    # Diagonal /
    ((m = b & (b >> 6)))
    ((m & (m >> 12))) && return 0

    # Diagonal \
    ((m = b & (b >> 8)))
    ((m & (m >> 16))) && return 0

    return 1
}


show() {
    echo -e "\n1|2|3|4|5|6|7"
    for ((r=5; r>=0; r--)); do
        local line=""
        for ((c=0; c<7; c++)); do
            local bit=$((1 << (c * 7 + r)))
            if ((P1 & bit)); then line+="O "
            elif ((P2 & bit)); then line+="x "
            else line+=". "
            fi
        done
        echo "$line"
    done
}

score_pos() {
    local s=0 r
    for ((r=21; r<27; r++)); do
        ((P1 & (1 << r))) && ((s += 4))
        ((P2 & (1 << r))) && ((s -= 4))
    done
    echo "$s"
}

negamax() {
    local d=$1 alpha=$2 beta=$3 player=$4
    local best=-9999 next_p c v

    if ((player == 1)) && win "$P2"; then
        VAL=$((-1000 - d))
        return
    fi
    if ((player == 2)) && win "$P1"; then
        VAL=$((-1000 - d))
        return
    fi

    (( (P1 | P2) == 279258638311359 )) && { VAL=0; return; }

    if ((d == 0)); then
        local sc
        sc=$(score_pos)
        ((player == 1)) && VAL=$sc || VAL=$((-sc))
        return
    fi

    next_p=$((3 - player))
    for c in "${ORD[@]}"; do
        can_play "$c" || continue
        drop "$c" "$player"
        negamax "$((d - 1))" "$((-beta))" "$((-alpha))" "$next_p"
        v=$((-VAL))
        undo "$c" "$player"

        ((v > best)) && best=$v
        ((v > alpha)) && alpha=$v
        ((alpha >= beta)) && break
    done
    VAL=$best
}

ai_move() {
    local plies=$1
    if ((plies <= 2)); then
        drop 3 1
        return
    fi



    local best=-9999 move=3 c v
    for c in "${ORD[@]}"; do
        can_play "$c" || continue
        drop "$c" 1
        if win "$P1"; then
            return
        fi
        negamax 6 -10000 10000 2
        v=$((-VAL))
        undo "$c" 1
        ((v > best)) && { best=$v; move=$c; }
    done
    drop "$move" 1
}

plies=0
while true; do
    ai_move "$plies"
    ((plies++))
    show
    win "$P1" && { echo "AI wins!"; break; }
    (( (P1 | P2) == 279258638311359 )) && { echo "Draw!"; break; }

    while true; do
        read -rp "Col (1-7): " col
        if [[ "$col" =~ ^[1-7]$ ]] && can_play "$((col - 1))"; then
            drop "$((col - 1))" 2
            ((plies++))
            break
        fi
    done
    win "$P2" && { show; echo "You win!"; break; }
    (( (P1 | P2) == 279258638311359 )) && { show; echo "Draw!"; break; }
done

echo "Your move: (pick )"