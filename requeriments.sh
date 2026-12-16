# $twm_dir/requeriments.sh
# shellcheck shell=busybox
# shellcheck disable=SC2034,SC2154,SC2009,SC2059,SC2181
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
BLACK_CYAN='\033[01;36m\033[01;07m'
BLACK_YELLOW='\033[00;33m\033[01;07m'
BLACK_RED='\033[01;31m'
BLACK_PINK='\033[01;35m'
COLOR_RESET='\033[00m'

cancel_action()
{
    pidf=$(ps ax -o pid=,args= | grep "sh.*$twm_dir/play.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')
    until [ -z "$pidf" ]; do
        kill -9 "$pidf" 2> /dev/null
        pidf=$(ps ax -o pid=,args= | grep "sh.*$twm_dir/play.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')
        sleep 0.5s
    done
    kill -9 $$ 2> /dev/null
}

options()
{

    case $1 in s1)
        clear
        printf " 1)${BLACK_CYAN} Brazil, Português: Furia de Titãs online \033[00m
 2)${BLACK_CYAN} Deutsch: Krieg der Titanen online \033[00m
 3)${BLACK_CYAN} Español: Guerra de Titanes online \033[00m
 4)${BLACK_CYAN} Français: Combat des Titans online \033[00m
 5)${BLACK_CYAN} Indian, English: Titan's War India \033[00m
 6)${BLACK_CYAN} Indonesian: Titan's War Indonesia \033[00m
 7)${BLACK_CYAN} Italiano: Guerra di Titani online \033[00m
 8)${BLACK_CYAN} Polski: Wojna Tytanów online \033[00m
 9)${BLACK_CYAN} Română: Războiul Titanilor online \033[00m
10)${BLACK_CYAN} Русский: Битва Титанов онлайн \033[00m
11)${BLACK_CYAN} Srpski: Rat Titana online \033[00m
12)${BLACK_CYAN} 中文, Chinese: 泰坦之战 \033[00m
13)${BLACK_CYAN} English, Global: Titan's War online \033[00m
 C)${BLACK_YELLOW} ❌ Cancel \033[00m
" | sed 's/\t//g'
        ;;

    l1)
        clear
        printf " 1)${BLACK_CYAN} Deutsch \033[00m
 2)${BLACK_CYAN} English \033[00m
 3)${BLACK_CYAN} Español \033[00m
 4)${BLACK_CYAN} Français \033[00m
 5)${BLACK_CYAN} Hindi \033[00m
 6)${BLACK_CYAN} Indonesian \033[00m
 7)${BLACK_CYAN} Italiano \033[00m
 8)${BLACK_CYAN} Polski \033[00m
 9)${BLACK_CYAN} Português \033[00m
10)${BLACK_CYAN} Română \033[00m
11)${BLACK_CYAN} Русский \033[00m
12)${BLACK_CYAN} Srpski \033[00m
13)${BLACK_CYAN} 中文 \033[00m
 C)${BLACK_YELLOW} ❌ Cancel \033[00m
" | sed 's/\t//g'
        ;;
    esac

}

invalid()
{

    case $1 in s1)
        options s1
        printf "$(G_T "Select number Server [1 to 13]"): \033[01;31m\033[01;07m$UR◄ $(G_T "invalid option")\033[00m\n"
        #  sleep 0.2s
        menu s1
        ;;

    l1)
        options l1
        printf "$(G_T "Select language number [1 to 13]"): \033[01;31m\033[01;07m$UR◄ $(G_T "invalid option")\033[00m\n"
        #  sleep 0.2s
        menu l1
        ;;
    esac

}

menu()
{

    case $1 in l1)
        options l1
        printf "Select language number [1 to 13]: "
        LANG=""
        while true; do
            char=$(dd bs=1 count=1 2> /dev/null)
            if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
                break
            fi
            LANG="${LANG}${char}"
        done

        echo "$LANG" | sed -n '/^\([1-9]\|1[0-3]\)$/{p;q};/^[cCaAरद्दMmоюО取]$/{q1}' > /dev/null
        [ $? -eq 0 ] && {
            echo "$LANG" > "$twm_conf/lang_file"
            LANGUAGE="$LANG"
            return
        }

        echo "$LANG" | grep -qi "^[cCaAरद्दMmоюО取]$" && {
            cancel_action
        }

        invalid l1
        ;;

    s1)
        options s1
        printf "Select number Server [1 to 13]: "
        UR=""
        while true; do
            char=$(dd bs=1 count=1 2> /dev/null)
            if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
                break
            fi
            UR="${UR}${char}"
        done

        echo "$UR" | sed -n '/^\([1-9]\|1[0-3]\)$/{p;q};/^[cCaAरद्दMmоюО取]$/{q1}' > /dev/null
        [ $? -eq 0 ] && {
            echo "$UR" > "$twm_conf/ur_file"
            return
        }

        echo "$UR" | grep -qi "^[cCaAरद्दMmоюО取]$" && {
            cancel_action
        }

        invalid s1
        ;;
    esac
}

random_ua()
{
    total_agents=$(wc -l < "$twm_dir/userAgent.txt" 2> /dev/null || echo 0)
    [ "$total_agents" -lt 1 ] && total_agents=1
    random_agent=$(shuf -i 1-"$total_agents" -n 1 2> /dev/null || echo $(($(date +%s) % total_agents + 1)))
    [ -z "$random_agent" ] && random_agent=1
    random_agent=$((random_agent % total_agents + 1))
    vUserAgent=$(sed -n "${random_agent}p" "$twm_dir/userAgent.txt")
}

user_agent()
{
    cd "$TMP" || exit 1
    clear

    printf "${BLACK_CYAN} $(G_T "Simulate your real or random device"). \033[00m
	1)${BLACK_CYAN} $(G_T "Manual") \033[00m
	2)${BLACK_CYAN} $(G_T "Automatic") \033[00m
	" | sed 's/\t//g'

    if [ -f "$twm_conf/fileAgent.txt" ] && [ -s "$twm_conf/fileAgent.txt" ]; then
        UA=$(dd if="$twm_conf"/fileAgent.txt 2> /dev/null)
    else
        printf "$(G_T "Set up User-Agent [1 to 2]"): \n"
        UA=""
        while true; do
            char=$(dd bs=1 count=1 2> /dev/null)
            if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
                break
            fi
            UA="${UA}${char}"
        done
    fi

    case $UA in 0)
        clear
        echo "0" > "$twm_conf/fileAgent.txt"

        if [ ! -e "$TMP/userAgent.txt" ] || [ -z "$UA" ]; then
            dd if="$HOME"/"$twm_dir"/userAgent.txt 2> /dev/null > "$TMP/userAgent.txt"
        else
            random_ua
        fi
        ;;

    1)
        clear
        echo "0" > "$twm_conf/fileAgent.txt"
        xdg-open "$(echo "aHR0cHM6Ly93d3cud2hhdHNteXVhLmluZm8=" | base64 -d)" > /dev/null 2>&1
        printf "$(G_T "Copy and paste your User Agent here and press ENTER"): \n"

        UA=$(dd bs=1024 count=1 2> /dev/null)

        echo "$UA" > "$TMP/userAgent.txt"

        if [ ! -e "$TMP/userAgent.txt" ] || [ -z "$UA" ]; then
            printf " ...\n"
            dd if="$HOME"/"$twm_dir"/userAgent.txt 2> /dev/null > "$TMP/userAgent.txt"
        else
            random_ua
        fi
        ;;

    2)
        printf " ...\n${BLACK_PINK}"
        dd if="$HOME"/"$twm_dir"/userAgent.txt 2> /dev/null > "$TMP/userAgent.txt"
        echo "0" > "$twm_conf/fileAgent.txt"

        if [ -e "$TMP/userAgent.txt" ]; then
            random_ua
        fi

        printf "$(G_T "Automatic User Agent selected")\n${COLOR_RESET}"
        sleep 1s
        ;;

    *)
        clear

        if [ -n "$UA" ]; then
            printf "\n $(G_T "Invalid option"): $UA\n"
            kill -9 $$ 2> /dev/null
        else
            printf "\n $(G_T "Time exceeded")!\n"
        fi
        ;;
    esac

    unset UA
}

requer_func()
{
    clear

    if [ -f "$twm_conf/lang_file" ] && [ -s "$twm_conf/lang_file" ]; then
        LANGUAGE=$(dd if="$twm_conf"/lang_file 2> /dev/null)
    else
        menu l1
    fi

    LANGUAGE=$(dd if="$twm_conf"/lang_file 2> /dev/null)

    if [ -f "$twm_conf/ur_file" ] && [ -s "$twm_conf/ur_file" ]; then
        UR=$(dd if="$twm_conf"/ur_file 2> /dev/null)
    else
        menu s1
    fi

    UR=$(dd if="$twm_conf"/ur_file 2> /dev/null)

    case $UR in 1 | pt | 2 | de | 3 | es | 4 | fr | 5 | hi | 6 | id | 7 | it | 8 | pl | 9 | ro | 10 | ru | 11 | sr | 12 | zh | 13 | en)
        # 1•America/Bahia -03 GMT/BRT, 2•Europe/Berlin +01, 3•America/Cancun -05, 4•Europe/Paris +01, 5•Asia/Kolkata +05:30, 6•Asia/Jakarta +07, 7•Europe/Rome +01, 8•Europe/Warsaw +01, 9•Europe/Bucharest +02, 10•Europe/Moscow +03, 11•Europe/Belgrade +01, 12•Asia/Shanghai +08, 13•Europe/London +00
        #// here-document
        evaluated=$(
            sed -n "${UR}p" << ServerDomainTimeZone
       URL=$(echo "ZnVyaWFkZXRpdGFzLm5ldA==" | base64 -d); export TZ="BRT+3"       # Brasil
       URL=$(echo "dGl0YW5lbi5tb2Jp" | base64 -d); export TZ="CET-1"             # Alemanha
       URL=$(echo "Z3VlcnJhZGV0aXRhbmVzLm5ldA==" | base64 -d); export TZ="EST+5" # Mexico
       URL=$(echo "dGl3YXIuZnI=" | base64 -d); export TZ="CET-1"                 # Franca
       URL=$(echo "aW4udGl3YXIubmV0" | base64 -d); export TZ="IST-5:30"          # India
       URL=$(echo "dGl3YXItaWQubmV0" | base64 -d); export TZ="WIB-7"             # Indonesia
       URL=$(echo "Z3VlcnJhZGl0aXRhbmkubmV0" | base64 -d); export TZ="CET-1"     # Italia
       URL=$(echo "dGl3YXIucGw=" | base64 -d); export TZ="CET-1"                 # Polonia
       URL=$(echo "dGl3YXIucm8=" | base64 -d); export TZ="EET-2"                  # Romenia
       URL=$(echo "dGl3YXIucnU=" | base64 -d); export TZ="MSK-3"                 # Russia
       URL=$(echo "cnMudGl3YXIubmV0" | base64 -d); export TZ="CET-1"             # Serbia
       URL=$(echo "Y24udGl3YXIubmV0" | base64 -d); export TZ="CST-8"             # China
       URL=$(echo "dGl3YXIubmV0" | base64 -d); export TZ="GMT"                   # Reino Unido
ServerDomainTimeZone
        )
        #\\ here-document

        eval "$evaluated" && unset evaluated
        echo "$UR" > "$twm_conf/ur_file"
        TMP="$twm_conf/.${UR}"
        mkdir -p "$TMP"
        ;;

    *)
        clear

        if [ -n "$UR" ]; then
            printf "\n $(G_T "Invalid option"): $UR)\n"
            sleep 2s
            sync && kill -9 $$ 2> /dev/null
        else
            printf "\n $(G_T "Time exceeded")!\n"
        fi

        ;;
    esac

    clear

    if [ -z "$URL" ]; then
        exit 1
    fi

    cd "$TMP" || exit 1

    reset
    clear

    if [ ! -e "$TMP/userAgent.txt" ] || [ "$(wc -c < "$TMP"/userAgent.txt)" -lt 10 ] || [ "$(wc -c < "$TMP"/userAgent.txt)" -gt 65 ]; then
        user_agent
    else
        printf "${BLACK_PINK}\n$(G_T "User-Agent"): ${user_agent}\n${COLOR_RESET}\n"
    fi

    sed -i 's/^M$//g' "$TMP/userAgent.txt" > /dev/null 2>&1
    sed -i 's/\x0D$//g' "$TMP/userAgent.txt" > /dev/null 2>&1

}
