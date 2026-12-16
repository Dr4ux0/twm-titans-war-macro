# $twm_dir/flagfight.sh
# Copyright (c) 2019-2024 Ueliton Alves Dos Santos
# Licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License
# shellcheck shell=sh
# shellcheck disable=SC2086,SC2046,SC2164,SC2188,SC2059,SC2003,SC2154

flagfight_fight()
{
    cd $tmp_ram

    #/enterFight
    local LA=4    # interval attack
    local HPER=48 # % to heal
    local RPER=15 # % to random

    cf_access()
    {
        [ -s "BREAK_LOOP" ] && return
        grep -o -E '(/[a-z]+/[a-z]{0,4}at[a-z]{0,3}k/[?]r[=][0-9]+)' $src_ram | sed -n '1p' > ATK 2> /dev/null
        grep -o -E '(/[a-z]+/at[a-z]{0,3}k[a-z]{3,6}/[?]r[=][0-9]+)' $src_ram > ATKRND 2> /dev/null
        grep -o -E '(/flagfight/dodge/[?]r[=][0-9]+)' $src_ram > DODGE 2> /dev/null
        grep -o -E '(/flagfight/heal/[?]r[=][0-9]+)' $src_ram > HEAL 2> /dev/null
        grep -o -E '(/[a-z]+/shield/[?]r[=][0-9]+)' $src_ram > SHIELD 2> /dev/null
        grep -o -E '([[:upper:]][[:lower:]]{0,20}( [[:upper:]][[:lower:]]{0,17})?)[[:space:]]\(' $src_ram | sed -n 's,\ [(],,;s,\ ,_,;2p' > CLAN 2> /dev/null
        grep -o -E '([[:upper:]][[:lower:]]{0,15}( [[:upper:]][[:lower:]]{0,13})?)[[:space:]][^[:alnum:]]s' $src_ram | sed -n 's,\ [<]s,,;s,\ ,_,;2p' > USER 2> /dev/null
        grep -o -E "(hp)[^A-Za-z0-9]{1,4}[0-9]{1,6}" $src_ram | sed "s,hp[']\/[>],,;s,\ ,," > USH 2> /dev/null
        grep -o -E "(nbsp)[^A-Za-z0-9]{1,2}[0-9]{1,6}" $src_ram | sed -n 's,nbsp[;],,;s,\ ,,;1p' > ENH 2> /dev/null
        _hp=$(cat USH 2> /dev/null || echo 0)
        _full=$(cat "$full_ram" 2> /dev/null || echo 0)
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

        if grep -q -o '/dodge/' $src_ram; then
            printf "\n     🙇‍ "
            w3m -dump -T text/html "$src_ram" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{1,6\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\]\ ,\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\]\ ,\ 💀,g'
        else
            echo 1 > BREAK_LOOP
            printf "${BLACK_YELLOW}$(G_T "Battle is over").${COLOR_RESET}\n"
            sleep 2s
        fi
    }
    cf_access

    > BREAK_LOOP
    cat USH > old_HP
    echo $(($(date +%s) - 20)) > last_dodge
    echo $(($(date +%s) - 90)) > last_heal
    echo $(($(date +%s) - LA)) > last_atk

    until [ -s "BREAK_LOOP" ]; do

        #/heal/
        [ ! -s USH ] && echo 0 > USH
        [ ! -s HLHP ] && echo 0 > HLHP
        if [ $(cat USH) -lt $(cat HLHP) ] && [ $(date +%s) -gt $(expr $(cat last_heal) + 90) ] && [ $(date +%s) -lt $(expr $(cat last_heal) + 300) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat SHIELD)" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat USH > $full_ram
            cat USH > old_HP
            date +%s > last_heal
            #/dodge/
            [ ! -s USH ] && echo 0 > USH
            [ ! -s old_HP ] && echo 0 > old_HP
        elif ! grep -q -o 'txt smpl grey' $TMP/src.html && [ $(date +%s) -gt $(expr $(cat last_dodge) + 20) ] && [ $(date +%s) -lt $(expr $(cat last_dodge) + 300) ] && [ $(cat USH) -lt $(cat old_HP) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat DODGE)" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            cat USH > old_HP
            date +%s > last_dodge
            #/random
            [ ! -s RHP ] && echo 0 > RHP
            [ ! -s ENH ] && echo 0 > ENH
        elif [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $src_ram && [ $(cat RHP) -lt $(cat ENH) ] || [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $tmp_ram/src.html && grep -q -o "$(cat CLAN)" $tmp_ram/callies.txt; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATKRND)" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
        #/attack
        elif [ $(date +%s) -gt $(expr $(cat last_atk) + $LA) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATK)" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            date +%s > last_atk
        else
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/flagfight" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cf_access
            sleep 1s
        fi

    done

    rm -rf $tmp_ram
    rm $src_ram $full_ram
    unset dir_ram tmp_ram src_ram full_ram ACCESS cf_access

    #/end
    printf "$(G_T "flag fight")(✔)\n"
    sleep 10s

    #apply to fight
    cd $TMP
    cp $src_ram SRC
    apply_event flagfight
    cp SRC $src_ram
    cd $tmp_ram
    clear
}

flagfight_start()
{
    if [ -d "/dev/shm" ]; then
        dir_ram="/dev/shm/"
    else
        dir_ram="$PREFIX/tmp/"
    fi

    src_ram=$(mktemp -p $dir_ram data.XXXXXX)
    full_ram=$(mktemp -p $dir_ram data.XXXXXX)
    tmp_ram=$(mktemp -d -t twmdir.XXXXXX)
    cp -r $TMP/* $tmp_ram
    cd $tmp_ram

    case $(date +%H:%M) in
        10:1[0-4] | 16:1[0-4])
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" | grep -o -E '\(([0-9]+)\)' | sed 's/[()]//g' > $full_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/flagfight/?close=reward" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/flagfight/enterFight" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "$(G_T "Flag fight will be started")...\n"

            while ! case $(date +%M:%S) in 14:[3-5][0-9]) true ;; esac do
                sleep 3s
            done

            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/flagfight/enterFight" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "\n$(G_T "Flag fight")\n$URL\n"
            grep -o -E '(/[a-z]+/[a-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $src_ram | sed -n '1p' > ACCESS 2> /dev/null
            printf " 👣 $(G_T "Entering")...\n$(cat ACCESS)\n"
            #/wait
            printf " 😴 $(G_T "Waiting")...\n"

            local BREAK=$(($(date +%s) + 60))

            until grep -q -o 'flagfight/dodge/' ACCESS || [ "$(date +%s)" -gt "$BREAK" ]; do
                printf " 💤	...\n$(cat ACCESS)\n"
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/flagfight/" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17
                grep -o -E '(/flagfight/[a-z]+/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $src_ram | sed -n '1p' > ACCESS 2> /dev/null
                sleep 3
            done

            if [ -s "ACCESS" ]; then
                flagfight_fight
            else
                rm -rf $tmp_ram
                rm $src_ram $full_ram
                unset dir_ram tmp_ram src_ram full_ram
            fi
            ;;
    esac
}
