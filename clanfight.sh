# $twm_dir/clanfight.sh
# Copyright (c) 2019-2024 Ueliton Alves Dos Santos
# Licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License
# shellcheck shell=sh
# shellcheck disable=SC2086,SC2046,SC2164,SC2188,SC2059,SC2016,SC2003,SC2154

#/clanfight/dodge/?r=0
#/clanfight/attack/?r=0
#/clanfight/attackrandom/?r=0
#/clanfight/heal/?r=0
#/clanfight/stone/?r=0
#/clanfight/grass/?r=0
#/clanfight/?out_gate
clanfight_fight()
{
    cd $TMP
    #/enterFight
    local LA=4    # interval attack
    local HPER=48 # % to heal
    local RPER=15 # % to random
    # expr '`cat FULL`' '*' "$HPER" / 100 | cut -d. -f1 >HLHP  # removed: dead code, already calculated in cf_access()
    cf_access()
    {
        [ -s "BREAK_LOOP" ] && return
        grep -o -E '(/[a-z]+/[a-z]{0,4}at[a-z]{0,3}k/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $TMP/SRC | sed -n '1p' > ATK 2> /dev/null
        grep -o -E '(/[a-z]+/at[a-z]{0,3}k[a-z]{3,6}/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $TMP/SRC > ATKRND 2> /dev/null
        grep -o -E '(/clanfight/dodge/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $TMP/SRC > DODGE 2> /dev/null
        grep -o -E '(/clanfight/heal/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $TMP/SRC > HEAL 2> /dev/null
        grep -o -E '([[:upper:]][[:lower:]]{0,20}( [[:upper:]][[:lower:]]{0,17})?)[[:space:]]\(' $TMP/SRC | sed -n 's,\ [(],,;s,\ ,_,;2p' > CLAN 2> /dev/null
        #  grep -o -E '([[:upper:]][[:lower:]]{0,15}( [[:upper:]][[:lower:]]{0,13})?)[[:space:]][^[:alnum:]]s' $TMP/SRC|sed -n 's,\ [<]s,,;s,\ ,_,;2p' >USER 2> /dev/null
        grep -o -E "(hp)[^A-Za-z0-9]{1,4}[0-9]{1,6}" $TMP/SRC | sed "s,hp[']\/[>],,;s,\ ,," > HP 2> /dev/null
        grep -o -E "(nbsp)[^A-Za-z0-9]{1,2}[0-9]{1,6}" $TMP/SRC | sed -n 's,nbsp[;],,;s,\ ,,;1p' > HP2 2> /dev/null
        _hp=$(cat HP 2> /dev/null || echo 0)
        _full=$(cat FULL 2> /dev/null || echo 0)
        if [ -n "$_hp" ]; then
            expr "$_hp" '*' $RPER / 100 + "$_hp" | cut -d. -f1 > RHP
        else
            echo 0 > RHP
        fi
        if [ -n "$_full" ]; then
            expr "$_full" '*' $HPER / 100 | cut -d. -f1 > HLHP
        else
            echo 0 > HLHP
        fi
        if grep -q -o '/dodge/' $TMP/SRC; then
            printf "\n     🙇‍ "
            w3m -dump -T text/html "$TMP/SRC" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{1,6\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\]\ ,\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\]\ ,\ 💀,g'
        else
            echo 1 > BREAK_LOOP
            printf "${BLACK_YELLOW}$(G_T "Battle is over").${COLOR_RESET}\n"
            sleep 2s
        fi
    }
    cf_access
    > BREAK_LOOP
    cat HP > old_HP
    echo $(($(date +%s) - 20)) > last_dodge
    echo $(($(date +%s) - 90)) > last_heal
    echo $(($(date +%s) - LA)) > last_atk
    until [ -s "BREAK_LOOP" ]; do
        cf_access
        #/dodge/
        [ ! -s HP ] && echo 0 > HP
        [ ! -s old_HP ] && echo 0 > old_HP
        if ! grep -q -o 'txt smpl grey' $TMP/SRC && [ $(date +%s) -gt $(expr $(cat last_dodge) + 20) ] && [ $(date +%s) -lt $(expr $(cat last_dodge) + 300) ] && [ $(cat HP) -lt $(cat old_HP) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat DODGE)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat HP > old_HP
            date +%s > last_dodge
            #/heal/
            [ ! -s HLHP ] && echo 0 > HLHP
        elif [ $(cat HP) -lt $(cat HLHP) ] && [ $(date +%s) -gt $(expr $(cat last_heal) + 90) ] && [ $(date +%s) -lt $(expr $(cat last_heal) + 300) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat HEAL)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat HP > FULL
            cat HP > old_HP
            date +%s > last_heal
            #/random
            [ ! -s RHP ] && echo 0 > RHP
            [ ! -s HP2 ] && echo 0 > HP2
        elif [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/SRC && [ $(cat RHP) -ge $(cat HP2) ] || [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/SRC && grep -q -o "$(cat CLAN)" $TMP/callies.txt; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATKRND)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
            #/attack
            sleep 0.3s
        elif [ $(date +%s) -gt $(expr $(cat last_atk) + $LA) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATK)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
        else
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/clanfight" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            sleep 1s
        fi
    done
    unset cf_access _random
    #/end
    func_unset
    printf "$(G_T "ClanFight")(✔)\n"
    sleep 10s
    clear
}
clanfight_start()
{
    cd $TMP
    case $(date +%H:%M) in
        10:5[5-9] | 18:5[5-9])
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" | grep -o -E '\(([0-9]+)\)' | sed 's/[()]//g' > $TMP/FULL
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/clanfight/?close=reward" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/clanfight/enterFight" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "$(G_T "Clan tournament will be started")...\n"
            while case "$(date +%M:%S)" in 59:[3-5][0-9]) false ;; *) true ;; esac do
                sleep 3
            done
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/clanfight/enterFight" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "\n$(G_T "Clan fight")\n$URL\n"
            grep -o -E '(/[a-z]+(/[a-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+|/))' $TMP/SRC | sed -n '1p' > ACCESS 2> /dev/null
            printf " 👣 $(G_T "Entering")...\n$(cat ACCESS)\n"
            #/wait
            printf " 😴 $(G_T "Waiting")...\n"
            local BREAK=$(($(date +%s) + 60))
            until grep -q -o 'clanfight/dodge/' ACCESS || [ "$(date +%s)" -gt "$BREAK" ]; do
                printf " 💤	...\n$(cat ACCESS)\n"
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/clanfight/" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17
                grep -o -E '(/clanfight(/[a-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+|/))' $TMP/SRC | sed -n '1p' > ACCESS 2> /dev/null
                sleep 3
            done
            clanfight_fight
            ;;
    esac
}
