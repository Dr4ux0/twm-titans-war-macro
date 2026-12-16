#!/bin/sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
# shellcheck shell=busybox
# shellcheck disable=SC2034,SC3045

twm_dir="$(dirname "$(realpath "$0")")"
twm_conf="$(dirname "$(realpath "$0")" | sed 's#/[^/]*$#/.ueliton/twm#')"

cd "$twm_dir" || exit

# LANGUAGE.csv, `$content` for info.sh
content=$(tail -n +3 "$twm_dir/LANGUAGE.csv")
eval "$(sed '/^#/d; s/ \#.*//' info.sh 2> /dev/null)" 2> /dev/null
LANGUAGE="2"

check_dependencies()
{
    _missing=""
    for _bin in w3m ps realpath; do
        if ! command -v "$_bin" > /dev/null 2>&1; then
            _missing="${_missing} ${_bin}"
        fi
    done

    if [ -n "$_missing" ]; then
        printf "%b\n" "${BLACK_RED}$(G_T "Missing required packages"):${COLOR_RESET}${_missing}\n"
        printf "%s [Y/n]: " "$(G_T "Run easyinstall.sh to install dependencies")"
        _answer=""
        while true; do
            _char=$(dd bs=1 count=1 2> /dev/null)
            if [ "$_char" = "$(printf '\n')" ] || [ "$_char" = "$(printf '\r')" ] || [ -z "$_char" ]; then
                break
            fi
            _answer="${_answer}${_char}"
        done

        if [ -z "$_answer" ] || [ "$_answer" = "Y" ] || [ "$_answer" = "y" ]; then
            cp "$twm_dir/easyinstall.sh" "$HOME/easyinstall.sh"
            chmod 755 "$HOME/easyinstall.sh"
            cd "$HOME" || return
            ./easyinstall.sh
            cd "$twm_dir" || return
        else
            printf "%b\n" "${BLACK_RED}$(G_T "Cannot continue without required packages")${COLOR_RESET}\n"
            kill -9 $$ 2> /dev/null
        fi
    fi
}

check_dependencies

printf "\n• %s...\n- - - - -	%s	- - - - -\n" "$(G_T "Loading local .sh modules")" "$(G_T "Please wait")"
MOD="loginlogoff.sh online.sh flagfight.sh clanid.sh crono.sh arena.sh coliseum.sh campaign.sh run.sh altars.sh clanfight.sh clancoliseum.sh king.sh undying.sh clandungeon.sh trade.sh career.sh cave.sh allies.sh svproxy.sh check.sh"

for mod in $MOD; do
    eval "$(sed '/^#/d; s/ \#.*//' "$mod" 2> /dev/null)" 2> /dev/null
done

colors

RUN=$(cat "$twm_conf/runmode_file")

script_ads()
{

    if [ "$RUN" != '-boot' ] && [ -f "$twm_conf/ads_file" ] && [ -s "$twm_conf/ads_file" ] && [ "$(cat "$twm_conf/ads_file")" != "$(date +%d)" ]; then

        if [ "$(cat "$twm_conf/ads_file" 2> /dev/null)" != "$(date +%d)" ]; then
            xdg-open "https://git.disroot.org/Ue1i7on/twm/src/branch/main/README.md#:~:text=Copyright%20%28c%29%202019%2D2026-,Ueliton,-Alves%20Dos%20Santos"
            date +%d > "$twm_conf/ads_file"
        fi

    else
        date +%d > "$twm_conf/ads_file"
    fi

}

script_ads

printf "%b\n" "${BLACK_CYAN} $(G_T "Starting")...👉 $(G_T "Please wait")...☕👴${COLOR_RESET}"

script_slogan
sleep 1s

#/termux
if [ -d /data/data/com.termux/files/usr/share/doc ]; then
    termux-wake-lock
fi

eval "$(sed '/^#/d; s/ \#.*//' requeriments.sh 2> /dev/null)" 2> /dev/null

#/functions
twm_start()
{

    case "$RUN" in
        *-cv*) cave_start ;;
        *-cl*) twm_play ;;
        *-boot) twm_play ;;
    esac

}

func_unset()
{
    unset HP1 HP2 YOU USER CLAN ENTER ENTER ATK ATKRND DODGE HEAL BEXIT OUTGATE LEAVEFIGHT WDRED HLHP
}

#---

confgs="$twm_conf/lang_file $twm_conf/al_file $twm_conf/ur_file $twm_conf/fileAgent.txt"

for config in $confgs; do

    if test -e "$config"; then
        status=0
        continue

        if test -s "$config"; then
            status=0
            continue
        else
            status=1
        fi

    else
        status=1
    fi || status=$?

done

if [ "$status" -eq 0 ]; then
    printf "%b\n" "${GREEN_BLACK}$(G_T "Starting with last settings used")${COLOR_RESET}\n"

    #  printf "%b\n" "$(G_T "Hit")${GOLD_BLACK} [Enter]${COLOR_RESET} $(G_T "to")${GOLD_BLACK} $(G_T "reconfigure")${GREEN_BLACK} ${i}$(G_T "s")${COLOR_RESET}"

    printf "%b\n" "$(G_T "Hit")${GOLD_BLACK} [Enter]${COLOR_RESET} $(G_T "to reconfigure, or wait")${GREEN_BLACK} 5$(G_T "s")${COLOR_RESET}\n"
    (sleep 5s && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &
    input=$(dd bs=512 count=1 2> /dev/null) || input=3
fi

if [ -z "$input" ] || [ "$status" -eq 1 ]; then
    : > "$twm_conf/lang_file"
    : > "$twm_conf/al_file"
    : > "$twm_conf/ur_file"
    : > "$twm_conf/fileAgent.txt"
    unset LANGUAGE UR UA AL

fi

pkill -SIGTERM -s 0 sleep > /dev/null 2>&1
unset config confgs status

#---

requer_func
func_proxy
login_logoff

if [ "$RUN" != "-cv" ]; then
    conf_allies
    clear
fi

func_cat
messages_info

while true; do
    sleep 1s
    twm_start
done
