# $twm_dir/crono.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

# time
func_crono()
{
    HOUR=$(date +%H)
    if [ $HOUR = 00 ]; then HOUR=0; fi
    if [ $HOUR = 01 ]; then HOUR=1; fi
    if [ $HOUR = 02 ]; then HOUR=2; fi
    if [ $HOUR = 03 ]; then HOUR=3; fi
    if [ $HOUR = 04 ]; then HOUR=4; fi
    if [ $HOUR = 05 ]; then HOUR=5; fi
    if [ $HOUR = 06 ]; then HOUR=6; fi
    if [ $HOUR = 07 ]; then HOUR=7; fi
    if [ $HOUR = 08 ]; then HOUR=8; fi
    if [ $HOUR = 09 ]; then HOUR=9; fi
    MIN=$(date +%M)
    if [ $MIN = 00 ]; then MIN=0; fi
    if [ $MIN = 01 ]; then MIN=1; fi
    if [ $MIN = 02 ]; then MIN=2; fi
    if [ $MIN = 03 ]; then MIN=3; fi
    if [ $MIN = 04 ]; then MIN=4; fi
    if [ $MIN = 05 ]; then MIN=5; fi
    if [ $MIN = 06 ]; then MIN=6; fi
    if [ $MIN = 07 ]; then MIN=7; fi
    if [ $MIN = 08 ]; then MIN=8; fi
    if [ $MIN = 09 ]; then MIN=9; fi
    printf "%b ⚔️ - %s - ⚔️ %b %s%b\n" "\033[32;01;40m" "$URL" "\033[0m\033[02m" "⏰$(date +%H):$(date +%M)" "${COLOR_RESET}"
}

func_cat()
{
    : "${twm_dir:=.}"
    func_crono

    if [ $HOUR -lt 6 ] || [ $HOUR -ge 18 ]; then
        printf "${GOLD_BLACK}"
    else
        printf "${CYAN_BLACK}"
    fi

    cat $TMP/msg_file
    printf "${WHITE_BLACK}"
    #local BREAK=$(( $(date +%s) + 10 ))

    list()
    {
        printf "\n"
        grep -hE '^[[:space:]]*([[:alnum:]_]+[[:space:]]*\(\))' ~/twm/*.sh | sed 's/[[:space:]]*//g; s/()//' | sort -u
        # pause 9s, no input capture
        (sleep 9s && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &
        dd bs=512 count=1 > /dev/null 2> /dev/null
        pkill -SIGTERM -s 0 sleep > /dev/null 2>&1 || true
    }

    while true; do
        printf " %b%s %s%s%b\n%b%s:%b \n" "\033[02m" "$(G_T "No battles now, waiting")" "${i}" "$(G_T "s")" "${COLOR_RESET}" "${WHITEb_BLACK}" "$(G_T "Enter a command or type list")" "${COLOR_RESET}"
        # -t $i cmd with POSIX dd + timeout
        (sleep "${i}s" > /dev/null 2>&1 && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &
        cmd=$(dd bs=512 count=1 2> /dev/null) > /dev/null 2>&1
        cmd=$(printf '%s' "$cmd" | tr -d '\n\r')
        pkill -SIGTERM -s 0 sleep > /dev/null 2>&1 || true
        if [ "$cmd" = " " ]; then
            break
        fi

        printf "\n"
        $cmd
        sleep 0.5s
        break
    done
}

func_sleep()
{
    case $(date +%d) in
        01)
            case $(date +%H) in
                0[012345678])
                    arena_duel
                    coliseum_start
                    reset
                    clear
                    i=60
                    #printf "\n $(G_T "No battles now, waiting") 1$(G_T "m")\n"
                    func_cat
                    #sleep 55s
                    ;;
            esac
            ;;
    esac
    case $(date +%M) in
        [25][89])
            reset
            clear
            i=10
            #printf "\n $(G_T "No battles now, waiting") 15$(G_T "s")\n"
            func_cat
            #sleep 10s
            ;;
        *)
            #check_cave
            #check_missions
            reset
            clear
            i=45
            #printf "\n $(G_T "No battles now, waiting") 30$(G_T "s")\n"
            func_cat
            #sleep 25s
            ;;
    esac
}

standard_crono()
{
    arena_duel
    career_func
    cave_routine
    func_trade
    campaign_func
    clanDungeon
    clan_money
    coliseum_start
    check_missions
    messages_info
    func_crono
    func_sleep
}
