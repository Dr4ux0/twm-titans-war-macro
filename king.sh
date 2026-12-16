# $twm_dir/king.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
# shellcheck shell=sh
# shellcheck disable=SC2086,SC2046,SC2154,SC2164,SC2059,SC2188,SC2016,SC2003

#/king/kingatk/?r=0
#/king/attack/?r=0
#/king/attackrandom/?r=0
#/king/?out_gate

king_fight()
{

    #/enterFight
    cd $TMP
    local LA=4      # interval attack
    local HPER="38" # % to heal
    local RPER=5    # % to random
    cl_access()
    {
        [ -s "BREAK_LOOP" ] && return
        #  sed -n 's/.*\(\/[a-z]\{3,12\}\/[A-Za-z]\{3,12\}\/[^[:alnum:]][a-z]\{1,3\}[^[:alnum:]][0-9]\+\).*/\1/p'
        #  sed -n 's/.*\(\/king\/attack\/[^A-Za-z0-9_]r[^A-Za-z0-9_][0-9]\+\).*/\1/p' $TMP/SRC|sed -n 1p >ATK 2> /dev/null
        grep -o -E '(/king/attack/[?]r[=][0-9]+)' $TMP/SRC | sed -n 1p > ATK 2> /dev/null
        grep -o -E '(/king/kingatk/[?]r[=][0-9]+)' $TMP/SRC | sed -n 1p > KINGATK 2> /dev/null
        grep -o -E '(/king/at[a-z]{0,3}k[a-z]{3,6}/[?]r[=][0-9]+)' $TMP/SRC > ATKRND 2> /dev/null
        grep -o -E '(/king/dodge/[?]r[=][0-9]+)' $TMP/SRC > DODGE 2> /dev/null
        grep -o -E '(/king/stone/[?]r[=][0-9]+)' $TMP/SRC > STONE 2> /dev/null
        grep -o -E '(/king/heal/[?]r[=][0-9]+)' $TMP/SRC > HEAL 2> /dev/null
        grep -o -E '([[:upper:]][[:lower:]]{0,15}( [[:upper:]][[:lower:]]{0,13})?)[[:space:]][^[:alnum:][:space:]]' $TMP/SRC | sed -n 's,\ [<]s,,;s,\ ,_,;2p' > USER 2> /dev/null
        #  grep -o -P "\p{Lu}{1}\p{Ll}{0,15}[\ ]{0,1}\p{L}{0,14}\s\Ws" $TMP/SRC|sed -n 's,\ [<]s,,;s,\ ,_,;2p' >USER 2> /dev/null
        grep -o -E "(hp)[^A-Za-z0-9_]{1,4}[0-9]{1,6}" $TMP/SRC | sed "s,hp[']\/[>],,;s,\ ,," > HP 2> /dev/null
        grep -o -E "(nbsp)[^A-Za-z0-9_]{1,2}[0-9]{1,6}" $TMP/SRC | sed -n 's,nbsp[;],,;s,\ ,,;1p' > HP2 2> /dev/null
        _hp=$(cat HP 2> /dev/null || echo 0)
        _full=$(cat FULL 2> /dev/null || echo 0)
        if [ -n "$_hp" ]; then
            RHP=$(expr "$_hp" '*' "$RPER" / 100 + "$_hp" | cut -d. -f1)
        else
            RHP=0
        fi
        if [ -n "$_full" ]; then
            HLHP=$(expr "$_full" '*' "$HPER" / 100 | cut -d. -f1)
        else
            HLHP=0
        fi
        if grep -q -o '/dodge/' $TMP/SRC; then
            printf "\n     🙇‍ "
            w3m -dump -T text/html "$TMP/SRC" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{1,6\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\],\🔴,g;s,\[1\]\ ,\🔵,g;s,\[king\],👑,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\]\ ,\ 💀,g'
        else
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/king" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            #/king/unrip/?r=1682796653
            grep -o -E '(/king/unrip/[^A-Za-z0-9_]r[^A-Za-z0-9_][0-9]+)' $TMP/SRC > UNRIP 2> /dev/null
            if grep -q -o -E '(/king/unrip/[^A-Za-z0-9_]r[^A-Za-z0-9_][0-9]+)' $TMP/SRC; then
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat UNRIP)" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17
            else
                echo 1 > BREAK_LOOP
                printf "${BLACK_YELLOW}$(G_T "Battle is over").${COLOR_RESET}\n"
                sleep 3s
            fi
        fi
    }
    cl_access
    cat HP > old_HP
    echo $(($(date +%s) - 20)) > last_dodge
    echo $(($(date +%s) - 90)) > last_heal
    echo $(($(date +%s) - LA)) > last_atk
    > BREAK_LOOP
    until [ -s "BREAK_LOOP" ]; do
        > BREAK_LOOP
        #/dodge
        [ ! -s HP ] && echo 0 > HP
        [ ! -s old_HP ] && echo 0 > old_HP
        if ! grep -q -o 'txt smpl grey' $TMP/SRC && [ $(date +%s) -gt $(expr $(cat last_dodge) + 20) ] && [ $(date +%s) -lt $(expr $(cat last_dodge) + 300) ] && [ $(cat HP) -lt $(cat old_HP) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat DODGE)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cl_access
            cat HP > old_HP
            date +%s > last_dodge
        #/heal
        elif [ $(cat HP) -lt "$HLHP" ] && [ $(date +%s) -gt $(expr $(cat last_heal) + 90) ] && [ $(date +%s) -lt $(expr $(cat last_heal) + 300) ]; then
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat HEAL)" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            cl_access
            cat HP > FULL
            date +%s > last_heal
            sleep 0.3s
        #/attack_all
        elif [ $(date +%s) -gt $(expr $(cat last_atk) + $LA) ]; then
            if grep -q -o -E '(king/kingatk/[^A-Za-z0-9_]r[^A-Za-z0-9_][0-9]+)' $TMP/SRC; then #kingatk...
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat KINGATK)" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17
                cl_access
                #/stone...
                #     if [ \`cat HP2\` -lt 25 ] ; then
                #     (
                #      w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat STONE)" -o user_agent="$vUserAgent" >$TMP/SRC
                #     ) >/dev/null 2>&1 &
                #     time_exit 17
                #     cl_access
                #    fi #...stone
            else #...kingatk
                #/random
                [ -z "$HLHP" ] && HLHP=0
                [ ! -s HP2 ] && echo 0 > HP2
                if [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/SRC && [ "$RHP" -ge $(cat HP2) ] || [ $(date +%s) -eq $(expr $(cat last_atk) + $LA) ] && ! grep -q -o 'txt smpl grey' $TMP/SRC && grep -q -o "$(cat USER)" allies.txt; then
                    (
                        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATKRND)" -o user_agent="$vUserAgent" > $TMP/SRC
                    ) > /dev/null 2>&1 &
                    time_exit 17
                    cl_access
                    date +%s > last_atk
                fi
                #/atk...
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ATK)" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17
                cl_access
            fi #...atk
            date +%s > last_atk
        else #...attack_all
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/king" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17
            cl_access
            sleep 1s
        fi
    done
    unset cl_access
    func_unset
    apply_event
    printf "$(G_T "King") (✔)\n"
    sleep 10s
    clear
}
king_start()
{
    case $(date +%H:%M) in
        12:2[5-9] | 16:2[5-9] | 22:2[5-9])
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" | grep -o -E '\(([0-9]+)\)' | sed 's/[()]//g' > $TMP/FULL
            ) > /dev/null 2>&1 &
            time_exit 17
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/king/enterGame" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "$(G_T "King of the Immortals will be started")...\n"
            until case $(date +%M) in 2[5-9]) false ;; *) true ;; esac do
                sleep 3
            done
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/king/enterGame" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            printf "\n$(G_T "King")\n$URL\n"
            cat $TMP/SRC | sed 's/href=/\n/g' | grep '/king/' | head -n 1 | sed "s/.*'\([^']*\)'.*/\1/" > ACCESS 2> /dev/null
            printf " 👣 $(G_T "Entering")...\n$(cat ACCESS)\n"
            #/wait
            printf " 😴 $(G_T "Waiting")...\n"
            cat $TMP/SRC | grep -o 'king/kingatk/' > EXIT 2> /dev/null
            local BREAK=$(($(date +%s) + 30))
            until [ -s "EXIT" ] || [ $(date +%s) -gt "$BREAK" ]; do
                printf " 💤	...\n$(cat ACCESS)\n"
                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$(cat ACCESS)" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17
                cat $TMP/SRC | sed 's/href=/\n/g' | grep '/king/' | head -n 1 | sed "s/.*'\([^']*\)'.*/\1/" > ACCESS 2> /dev/null
                cat $TMP/SRC | grep -o 'king/kingatk/' > EXIT 2> /dev/null
                sleep 2
            done
            king_fight
            ;;
    esac
}
