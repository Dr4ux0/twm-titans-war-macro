# $twm_dir/altars.sh
# Copyright (c) 2019-2024 Ueliton Alves Dos Santos
# Licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License
# shellcheck shell=sh
# shellcheck disable=SC2086,SC2046,SC2034,SC2164,SC2059,SC2188,SC2003,SC2154

#https://furiadetitas.net/altars/enterFight/?r=
altars_fight()
{
    cd $TMP
    event=altars
    apply_event

    #/enterFight
    local LA=4       # interval attack
    echo "48" > HPER # % to heal
    echo "15" > RPER # % to random
    cf_access()
    {
        [ -s "BREAK_LOOP" ] && return
        grep -o -E '(/[a-z]+/[a-z]{0,4}at[a-z]{0,3}k/[?]r[=][0-9]+)' $TMP/src.html | sed -n 1p > ATK 2> /dev/null
        grep -o -E '(/[a-z]+/at[a-z]{0,3}k[a-z]{3,6}/[?]r[=][0-9]+)' $TMP/src.html > ATKRND 2> /dev/null
        grep -o -E '(/altars/dodge/[?]r[=][0-9]+)' $TMP/src.html > DODGE 2> /dev/null
        grep -o -E '(/altars/heal/[?]r[=][0-9]+)' $TMP/src.html > HEAL 2> /dev/null
        grep -o -E '([[:upper:]][[:lower:]]{0,20}( [[:upper:]][[:lower:]]{0,17})?)[[:space:]]\(' $TMP/src.html | sed -n 's,\ [(],,;s,\ ,_,;2p' > CLAN 2> /dev/null
        #  grep -o -E '([[:upper:]][[:lower:]]{0,15}( [[:upper:]][[:lower:]]{0,13})?)[[:space:]][^[:alnum:]]s' $TMP/src.html | sed -n 's,\ [<]s,,;s,\ ,_,;2p' >USER 2> /dev/null
        grep -o -E "(hp)[^A-Za-z0-9]{1,4}[0-9]{1,6}" $TMP/src.html | sed "s,hp[']\/[>],,;s,\ ,," > HP 2> /dev/null
        grep -o -E "(nbsp)[^A-Za-z0-9]{1,2}[0-9]{1,6}" $TMP/src.html | sed -n 's,nbsp[;],,;s,\ ,,;1p' > HP2 2> /dev/null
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
        if grep -q -o '/dodge/' $TMP/src.html; then
            printf "\n     🙇‍ "
            w3m -dump -T text/html "$TMP/src.html" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{1,6\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\]\ ,\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\]\ ,\ 💀,g'
        else
            echo 1 > BREAK_LOOP
            printf "${BLACK_YELLOW}$(G_T "Battle's over.")${COLOR_RESET}\n"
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
        if ! grep -q -o 'txt smpl grey' $TMP/src.html && [ $(date +%s) -gt $(expr $(cat last_dodge) + 20) ] && [ $(date +%s) -lt $(expr $(cat last_dodge) + 300) ] && [ $(cat HP) -lt $(cat old_HP) ]; then
            #   sleep 3s
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat DODGE)" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat HP > old_HP
            date +%s > last_dodge
        #/heal/
        elif [ $(cat HP) -lt $(cat HLHP) ] && [ $(date +%s) -gt $(expr $(cat last_heal) + 90) ] && [ $(date +%s) -lt $(expr $(cat last_heal) + 300) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat HEAL)" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat HP > FULL
            cat HP > old_HP
            date +%s > last_heal
        #/random
        elif [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/src.html && [ $(cat RHP) -ge $(cat HP2) ] || [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/src.html && grep -q -o "$(cat CLAN)" $TMP/callies.txt; then
            [ ! -s RHP ] && echo 0 > RHP
            [ ! -s HP2 ] && echo 0 > HP2
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATKRND)" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
        #/attack
        elif [ $(date +%s) -gt $(expr $(cat last_atk) + $LA) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATK)" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
        else
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/altars" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            sleep 1s
        fi
    done
    unset cf_access _random
    #/end
    func_unset
    apply_event
    printf "$(G_T "Altars") (✔)\n"
    sleep 10s
    clear
}
altars_start()
{
    case $(date +%H:%M) in
        13:5[5-9] | 20:5[5-9])
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" | grep -o -E '\(([0-9]+)\)' | sed 's/[()]//g' > $TMP/FULL
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/altars/?close=reward" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/altars/enterFight" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "$(G_T "Ancient Altars will be started...")\n"
            until case $(date +%M) in 5[5-9]) false ;; *) true ;; esac do
                sleep 3
            done
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/altars/enterFight" -o user_agent="$vUserAgent" > $TMP/src.html
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "\n$(G_T "Altars")\n$URL\n"
            grep -o -E '(/altars(/[A-Za-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+|/))' $TMP/src.html | sed -n 1p > ACCESS 2> /dev/null
            printf " 👣 $(G_T "Entering...")\n$(cat ACCESS)\n"
            #/wait
            printf " 😴 $(G_T "Waiting...")\n"
            local BREAK=$(($(date +%s) + 30))
            until grep -q -o 'altars/dodge/' ACCESS || [ "$(date +%s)" -gt "$BREAK" ]; do
                printf "$URL\n 💤	...\n$(cat ACCESS)\n"
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/altars" -o user_agent="$vUserAgent" > $TMP/src.html
                ) > /dev/null 2>&1 &
                time_exit 17
                grep -o -E '(/altars(/[A-Za-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+|/))' $TMP/src.html | sed -n 1p > ACCESS 2> /dev/null
                sleep 3
            done
            altars_fight
            ;;
    esac

}
