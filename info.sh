# $twm_dir/info.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
# shellcheck disable=SC2021,SC2034,SC2059,SC2086,SC2154,SC2155

colors()
{
    BLACK_BLACK='\033[00;30m'
    BLACK_CYAN='\033[01;36m\033[01;07m'
    BLACK_GREEN='\033[00;32m\033[01;07m'
    BLACK_GRAY='\033[01;30m\033[01;07m'
    BLACK_PINK='\033[01;35m\033[01;07m'
    BLACK_RED='\033[01;31m\033[01;07m'
    BLACK_YELLOW='\033[00;33m\033[01;07m'
    CYAN_BLACK='\033[36m'
    CYAN_CYAN='\033[01;36m\033[08;07m'
    COLOR_RESET='\033[00m'
    GOLD_BLACK='\033[33m'
    GREEN_BLACK='\033[32m'
    PURPLEi_BLACK='\033[03;34m\033[02;03m'
    PURPLEis_BLACK='\033[03;34m\033[02;04m'
    WHITE_BLACK='\033[37m'
    WHITEb_BLACK='\033[01;38m\033[05;01m'
}

G_T()
{

    if [ -z "$LANGUAGE" ]; then
        LANGUAGE='2'
    fi

    local TRANSLATE=$(echo "$1" | sed 's/\[/\\[/g;s/\]/\\]/g;s/:/\:/g')
    local FIELD=$((LANGUAGE + 1))
    local TEXT=$(echo "$content" | sed -n '/|'"$TRANSLATE"'|/p' | cut -d'|' -f"$FIELD")

    if [ -z "$TEXT" ]; then
        echo "$1"
    else
        echo "$TEXT"
    fi

}

script_slogan()
{
    colors="10 9 8 7 6 5 4 3 2 1"
    t="339"
    w="59"
    m="89"
    author="$(G_T "author"):\nueliton@disroot.org 2019 — 2026"
    collaborator="$(G_T "collaborator"):\n	@_hviegas"

    for i in $colors; do
        clear
        t=$((t - 27))
        w=$((w + 1))
        m=$((m - 2))

        printf "\033[1;38;5;${t}m  ╔══╗╔╗╔══╗╔══╗╔══╗╔══╗\n  ╚╗╔╝╠╣╚╗╔╝║╔╗║║╔╗║║══╣\n  ${BLACK_BLACK}═\033[1;38;5;${t}m║║${BLACK_BLACK}═\033[1;38;5;${t}m║║${BLACK_BLACK}═\033[1;38;5;${t}m║║${BLACK_BLACK}═\033[1;38;5;${t}m║╔╗║║║║║╠══║\n  ${BLACK_BLACK}═\033[1;38;5;${t}m╚╝${BLACK_BLACK}═\033[1;38;5;${t}m╚╝${BLACK_BLACK}═\033[1;38;5;${t}m╚╝${BLACK_BLACK}═\033[1;38;5;${t}m╚╝╚╝╚╝╚╝╚══╝\033[1;38;5;${w}m\n       ╔╦═╦╗╔══╗╔══╗\n       ║║║║║║╔╗║║╚╝╣\n       ║║║║║║╔╗║║║╗║\n       ╚═╩═╝╚╝╚╝╚╝╚╝\033[1;38;5;${m}m\n  ╔═╦═╗╔══╗╔══╗╔══╗╔══╗\n  ║║║║║║╔╗║║╔═╝║╚╝╣║╔╗║\n  ║║║║║║╔╗║║╚═╗║║╗║║╚╝║\n  ╚╩═╩╝╚╝╚╝╚══╝╚╝╚╝╚══╝\n  ${COLOR_RESET}\n
  \033[1;38;5;${i}m${author}\n\033[02m${collaborator}\n${COLOR_RESET}\n"
        sleep "0.2"
    done

}

# Function to manage a timeout for
time_exit()
{
    # Grouping commands in a subshell
    (
        local FPID=$! # Get the process ID of the last background command

        local TIMEOUT=$1 # Set the timeout duration from the first argument

        # Loop until the timeout reaches
        while [ $TIMEOUT -gt 0 ]; do
            if ! ps -p "$FPID" > /dev/null 2>&1; then
                break
            fi
            sleep 1
            TIMEOUT=$((TIMEOUT - 1))
        done

        # If the process is still running
        if [ $TIMEOUT -eq 0 ]; then
            kill -15 $FPID > /dev/null 2>&1
            printf "${WHITEb_BLACK}Command execution was interrupted!${COLOR_RESET}\n"
        fi

    ) # End of subshell grouping
}

hpmp()
{

    if echo "$@" | grep -q '\-fix'; then

        (
            w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" > $TMP/TRAIN
        ) > /dev/null 2>&1 &
        time_exit "20"

        FIXHP=$(grep -o -E '\(([0-9]+)\)' $TMP/TRAIN | sed 's/[()]//g')
        FIXMP=$(grep -o -E ': [0-9]+' $TMP/TRAIN | sed -n '5s/: //p')
    fi

    NOWHP=$(grep -o -E "<img src[=]'/images/icon/health.png' alt[=]'hp'/> <span class[=]'(dred|white)'>[ ]?[0-9]{1,7}[ ]?</span> \| <img src[=]'/images/icon/mana.png' alt[=]'mp'/>" $TMP/SRC | tr -c -d "[[:digit:]]")
    NOWMP=$(grep -o -E "</span> \| <img src='/images/icon/mana.png' alt='mp'/>[ ]?[0-9]{1,7}[ ]?</span><div class='clr'></div></div>" $TMP/SRC | tr -c -d "[[:digit:]]")
    if [ -n "$NOWHP" ] && [ -n "$FIXHP" ] && [ "$FIXHP" -gt 0 ] 2> /dev/null; then
        local HP_VAL=$(((NOWHP * 10000) / FIXHP))
        HPPER=$(printf "%d.%02d" $((HP_VAL / 100)) $((HP_VAL % 100)))
    else
        HPPER="0.00"
    fi

    if [ -n "$NOWMP" ] && [ -n "$FIXMP" ] && [ "$FIXMP" -gt 0 ] 2> /dev/null; then
        local MP_VAL=$(((NOWMP * 10000) / FIXMP))
        MPPER=$(printf "%d.%02d" $((MP_VAL / 100)) $((MP_VAL % 100)))
    else
        MPPER="0.00"
    fi
}

messages_info()
{
    true >> "$TMP/SRC"
    printf "%b -------- %s --------%b\n" "\033[00;00;00m\033[34;01;40m" "$(G_T "MAIL")" "\033[0m" > $TMP/msg_file

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/mail" -o user_agent="$vUserAgent" | tee $TMP/info_file | sed "s|<br/>| -> |g; s|<img src='/images/icon/race/0-off.png' alt=''/>  <span class='yellow'>|\x1b[00;00;00m\x1b[31;02mᵒᶠᶠ\x1b[00;00;00m\x1b[37;01;41mα\x1b[00;00;00m \x1b[33;03;40m|g; s|<img src='/images/icon/race/0.png' alt=''/>  <span class='yellow'>'\?|\x1b[00;00;00m\x1b[33;02mᵒᵘᵗ\x1b[00;00;00m\x1b[37;01;41mв\x1b[00;00;00m \x1b[33;03;40m|g; s|<img src='/images/icon/race/0.png' alt=''/>  <span class='yellow'>'|\x1b[00;00;00m\x1b[33;02mᵒᵘᵗ\x1b[37;01;41mα\x1b[00;00;00m \x1b[33;03;40m|g; s|<img src='/images/icon/race/1-off.png' alt=''/>  <span class='yellow'>|\x1b[00;00;00m\x1b[31;02mᵒᶠᶠ\x1b[00;00;00m\x1b[37;01;44mв\x1b[00;00;00m \x1b[33;03;40m|g; s|<img src='/images/icon/race/1.png' alt=''/>  <span class='yellow'>'\?|\x1b[00;00;00m\x1b[33;02mᵒᵘᵗ\x1b[00;00;00m\x1b[37;01;44mв\x1b[00;00;00m \x1b[33;03;40m|g; s|<img src='/images/icon/race/1.png' alt=''/>  <span class='yellow'>'|\x1b[00;00;00m\x1b[33;01mᵒᵘᵗ\x1b[00;00;00m\x1b[37;02;44в\x1b[00;00;00m \x1b[33;03;40m|g; s|<a class='white' style='display:block' href='/mail/0/2/'><img src='/images/icon/race/bot.png' alt=''/> <span class='blue'>|\x1b[00;00;00m ᵇᵒᵗ \x1b[33;03;40m|g; s/<br\s*\/?>/\n/g; s/<\/div>/\n/g; s/<\/li>/\n/g; s/<[^>]*>//g; /^[[:space:]]*$/d" | grep -E 'α|в|ᵇᵒᵗ' | grep -v '^--$' | sed '5q' >> $TMP/msg_file
    ) > /dev/null 2>&1 &
    time_exit "17"

    printf "%b -------- %s --------%b\n" "\033[00;00;00m\033[34;01;40m" "$(G_T "CHAT TITANS")" "\033[0m" >> $TMP/msg_file

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/chat/titans/changeRoom" -o user_agent="$vUserAgent" | sed "s|<div>[[:space:]]*<img src='/images/icon/race/0.png'[^>]*>\([[:space:]]*<a href[^>]*>[^<]*</a>\)[[:space:]]*<span class='not_here'>'</span>|\n\x1b[00m\x1b[33;02mᵒᵘᵗ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m\1|g; s|<div>[[:space:]]*<img src='/images/icon/race/0-off.png'[^>]*>|\n\x1b[00m\x1b[31;02mᵒᶠᶠ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/0.png'[^>]*>|\n\x1b[00m\x1b[32;01mᵒⁿ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/1.png'[^>]*>\([[:space:]]*<a href[^>]*>[^<]*</a>\)[[:space:]]*<span class='not_here'>'</span>|\n\x1b[00m\x1b[33;02mᵒᵘᵗ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m\1|g; s|<div>[[:space:]]*<img src='/images/icon/race/1-off.png'[^>]*>|\n\x1b[00m\x1b[31;02mᵒᶠᶠ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/1.png'[^>]*>|\n\x1b[00m\x1b[32;01mᵒⁿ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m|g; s/<br\s*\/?>/\n/g; s/<\/div>/\n/g; s/<\/li>/\n/g; s/<[^>]*>//g; s/ (&#187;):/ ->/g; /^[[:space:]]*$/d" | grep -E 'α|в|ᵇᵒᵗ' | grep -v '^--$' | sed '5q' >> $TMP/msg_file
    ) > /dev/null 2>&1 &
    time_exit "17"

    printf "%b -------- %s --------%b\n" "\033[00;00;00m\033[34;01;40m" "$(G_T "CHAT CLAN")" "\033[0m" >> $TMP/msg_file

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/chat/clan/changeRoom" -o user_agent="$vUserAgent" | sed "s|<div>[[:space:]]*<img src='/images/icon/race/0.png'[^>]*>\([[:space:]]*<a href[^>]*>[^<]*</a>\)[[:space:]]*<span class='not_here'>'</span>|\n\x1b[00m\x1b[33;02mᵒᵘᵗ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m\1|g; s|<div>[[:space:]]*<img src='/images/icon/race/0-off.png'[^>]*>|\n\x1b[00m\x1b[31;02mᵒᶠᶠ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/0.png'[^>]*>|\n\x1b[00m\x1b[32;01mᵒⁿ\x1b[00m\x1b[37;01;41mα\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/1.png'[^>]*>\([[:space:]]*<a href[^>]*>[^<]*</a>\)[[:space:]]*<span class='not_here'>'</span>|\n\x1b[00m\x1b[33;02mᵒᵘᵗ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m\1|g; s|<div>[[:space:]]*<img src='/images/icon/race/1-off.png'[^>]*>|\n\x1b[00m\x1b[31;02mᵒᶠᶠ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m|g; s|<div>[[:space:]]*<img src='/images/icon/race/1.png'[^>]*>|\n\x1b[00m\x1b[32;01mᵒⁿ\x1b[00m\x1b[37;01;44mв\x1b[00m\x1b[33;03;40m|g; s/<br\s*\/?>/\n/g; s/<\/div>/\n/g; s/<\/li>/\n/g; s/<[^>]*>//g; s/ (&#187;)/ ->/g; /^[[:space:]]*$/d" | grep -E 'α|в|ᵇᵒᵗ' | grep -v '^--$' | sed '5q' >> $TMP/msg_file
    ) > /dev/null 2>&1 &
    time_exit "17"

    #    sed -i 's/\[0\]/🔴/g;s/\[0-off\]/⭕/g;s/\[1\]/🔵/g;s/\[1-off\]/🔘/g' msg_file >> $TMP/msg_file
    local TRAIN="$TMP/TRAIN"

    if [ ! -e "$TMP/TRAIN" ] || find "$TRAIN" -mmin +30 > /dev/null 2>&1; then
        hpmp -fix
    fi

    if [ -e "$TMP/SRC" ]; then
        printf %b "\033[02mHP ❤️ $NOWHP - ${HPPER}% | MP Ⓜ️ $NOWMP - ${MPPER}%${COLOR_RESET}\n" >> $TMP/msg_file
    fi

    printf "${GREEN_BLACK}${ACC} $(sed 's|<br/>|\n|g; s/<br\s*\/?>/\n/g; s/<\/div>/\n/g; s/<\/li>/\n/g; s/<[^>]*>//g; /^[[:space:]]*$/d' $TMP/info_file | grep -o -E '([0-9]{1,2} \|  [0-9]{1,3}[^0-9]{0,1}[0-9]{0,3}[A-Za-z]{0,1} \|  [0-9]{1,3}[^0-9]{0,1}[0-9]{0,3}[A-Za-z]{0,1})' | sed 's/lvl/\ lvl/g;s/g/\ g/g;s/s/\ s/g')${COLOR_RESET}\n" >> $TMP/msg_file
}
