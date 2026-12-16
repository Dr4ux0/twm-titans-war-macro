#!/bin/sh
# easyinstall.sh
# shellcheck shell=sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

TwmDir="$(dirname "$(realpath "$0")")/twm"
ParDir="$(dirname "$(realpath "$0")" | sed 's#/twm##' 2> /dev/null)"
#DirConf "$(realpath "$0")" | sed 's#/[^/]*$#/.ueliton/twm#'

mkdir -p "$TwmDir"

cd "$TwmDir" || exit 1

Server="http://twm.surge.sh/"

Uagt='Mozilla/5.0 (SymbianOS/9.4; Series60/5.0 NokiaN97-1/20.0.019; Profile/MIDP-2.1 Configuration/CLDC-1.1) AppleWebKit/525 (KHTML, like Gecko) BrowserNG/7.1.18124'

# Remote LANGUAGE.csv
content=$(curl -H "$Uagt" -s -L "$Server/LANGUAGE.csv")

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

# shellcheck disable=SC2034
colors()
{
    BlackBlack='\033[00;30m'
    BlackCyan='\033[01;36m\033[01;07m'
    BlackGreen='\033[00;32m\033[01;07m'
    BlackGray='\033[01;30m\033[01;07m'
    BlackPink='\033[01;35m\033[01;07m'
    BlackRed='\033[01;31m\033[01;07m'
    BlackYellow='\033[00;33m\033[01;07m'
    CyanBlack='\033[36m'
    CyanCyan='\033[01;36m\033[08;07m'
    ColorReset='\033[00m'
    GoldBlack='\033[33m'
    GreenBlack='\033[32m'
    PurpleIBlack='\033[03;34m\033[02;03m'
    PurpleIsBlack='\033[03;34m\033[02;04m'
    WhiteBlack='\033[37m'
    WhiteBBlack='\033[01;38m\033[05;01m'
}
colors

script_slogan()
{
    Colors="10 9 8 7 6 5 4 3 2 1"
    t="339"
    w="59"
    m="89"
    Author="$(G_T "author"): ueliton@disroot.org 2019 — 2024"
    Collaborator="$(G_T "collaborator"):         @_hviegas"
    for i in $Colors; do
        clear
        t=$((t - 27))
        w=$((w + 1))
        m=$((m - 2))
        printf "\033[1;38;5;%sm  ╔══╗╔╗╔══╗╔══╗╔══╗╔══╗\n  ╚╗╔╝╠╣╚╗╔╝║╔╗║║╔╗║║══╣\n  ${BlackBlack}═\033[1;38;5;%sm║║${BlackBlack}═\033[1;38;5;%sm║║${BlackBlack}═\033[1;38;5;%sm║║${BlackBlack}═\033[1;38;5;%sm║╔╗║║║║║╠══║\n  ${BlackBlack}═\033[1;38;5;%sm╚╝${BlackBlack}═\033[1;38;5;%sm╚╝${BlackBlack}═\033[1;38;5;%sm╚╝${BlackBlack}═\033[1;38;5;%sm╚╝╚╝╚╝╚╝╚══╝\033[1;38;5;%sm\n       ╔╦═╦╗╔══╗╔══╗\n       ║║║║║║╔╗║║╚╝╣\n       ║║║║║║╔╗║║║╗║\n       ╚═╩═╝╚╝╚╝╚╝╚╝\033[1;38;5;%sm\n  ╔═╦═╗╔══╗╔══╗╔══╗╔══╗\n  ║║║║║║╔╗║║╔═╝║╚╝╣║╔╗║\n  ║║║║║║╔╗║║╚═╗║║╗║║╚╝║\n  ╚╩═╩╝╚╝╚╝╚══╝╚╝╚╝╚══╝\n  ${ColorReset}\n\n\033[1;38;5;%sm%s\n\033[02m%s\n${ColorReset}\n" "$t" "$t" "$t" "$t" "$t" "$t" "$t" "$t" "$t" "$w" "$m" "$i" "$Author" "$Collaborator"
        sleep "0.2"
    done
}
script_slogan

cd ~/ || exit 1
printf "\033[01;36m\033[01;07m%s...\n⌛ %s...⌛\033[00m\n" "$(G_T "Installing TWM(Developed by Ueliton)")" "$(G_T "Please wait")"

# Termux real (Acode tambem define PREFIX com termux, mas tem /etc/alpine-release)
if (case $PREFIX in *termux*) exit 0 ;; esac) && [ ! -f /etc/alpine-release ]; then
    termux-wake-lock 2> /dev/null

    # DNS
    (printf "nameserver 1.1.1.1\nnameserver 1.0.0.1" > "$PREFIX"/etc/resolv.conf 2> /dev/null) 2> /dev/null

    rm -rf ~/.termux/boot/play.sh 2> /dev/null
    mkdir -p ~/.termux/boot
    echo '#!/data/data/com.termux/files/usr/bin/sh' > ~/.termux/boot/play.sh 2> /dev/null
    echo "bash $TwmDir/twm.sh -boot" >> ~/.termux/boot/play.sh 2> /dev/null
    chmod 0755 ~/.termux/boot/play.sh 2> /dev/null

    pkg update -y
    pkg upgrade -y
    pkg i w3m termux-api procps coreutils ncurses-utils -y

# BSD (FreeBSD, OpenBSD)
elif uname 2> /dev/null | grep -qi "bsd"; then
    sudo pkg install -y w3m termux-api procps coreutils ncurses-utils

# Alpine no Android (Acode, iSH, UserLAnd)
elif [ -f /etc/alpine-release ] && {
    [ -f /system/build.prop ] || (case $PREFIX in *termux*) exit 0 ;; esac)
} then
    apk update
    apk add curl
    apk add w3m
    apk add procps
    apk add coreutils
    apk add --no-cache tzdata

# Alpine Linux desktop
elif [ -f /etc/alpine-release ]; then
    if sudo apk add curl w3m procps coreutils tzdata 2> /dev/null; then
        :
    elif doas apk add curl w3m procps coreutils tzdata 2> /dev/null; then
        :
    else
        printf "\033[01;36m\033[01;07m%s:\033[00m\n apk update\n apk add curl w3m procps coreutils tzdata\n\n" "$(G_T "Install the necessary packages for Alpine Linux")"
    fi

# Cygwin
elif uname | grep -q -i "cygwin"; then
    # shellcheck disable=SC2034
    LS="/usr/share/doc"

    if [ -e /bin/apt-cyg ]; then
        :
    else
        curl -H "$Uagt" -s -L -O "$Server/apt-cyg" > /dev/null 2>&1
        install apt-cyg /bin
    fi

    if [ -e "${LS}/w3m" ]; then :; else apt-cyg install w3m -y > /dev/null 2>&1; fi
    if [ -e "${LS}/ncurses-term" ]; then :; else apt-cyg install ncurses-term -y > /dev/null 2>&1; fi
    if [ -e "${LS}/coreutils" ]; then :; else apt-cyg install coreutils -y > /dev/null 2>&1; fi
    if [ -e "${LS}/procps" ]; then :; else apt-cyg install procps -y > /dev/null 2>&1; fi

# Outro Linux (Debian, Ubuntu, WSL, etc)
else
    if sudo apt-get update -y 2> /dev/null && sudo apt-get install curl w3m procps -y 2> /dev/null && sudo apt-get install coreutils dnsutils -y 2> /dev/null; then
        :
    elif doas apt-get update -y 2> /dev/null && doas apt-get install curl w3m procps -y 2> /dev/null && doas apt-get install coreutils dnsutils -y 2> /dev/null; then
        :
    else
        printf "\033[01;36m\033[01;07m%s:\033[00m\n apt-get update\n apt-get install curl w3m procps coreutils dnsutils -y\n\n" "$(G_T "Install required packages for")"
    fi
fi

printf "\033[01;36m\033[01;07m\n ⌛ %s...\033[00m\n" "$(G_T "Wait downloading scripts")"

rcconf()
{

    if [ ! -e "$HOME/$Config" ]; then
        : > "$HOME/$Config"
    elif [ ! -e "$HOME/loadrcfile.sh" ]; then
        : > "$HOME/loadrcfile.sh"
    fi

    sed -i '/alias twmu/d' "$HOME/$Config"

    echo "alias twmu=_$TwmDir/play.sh_" | sed 's#_#"#g' >> "$HOME/$Config" #"

    echo "$Shebang" > "$HOME/loadrcfile.sh"
    echo "$ShellCommand _source $HOME/${Config}_" | sed 's#_#`#g' >> "$HOME/loadrcfile.sh" #`

    chmod 0755 "$HOME/loadrcfile.sh"

    (
        sleep 1 && kill -15 $$ > /dev/null 2>&1
    ) < /dev/null > /dev/null 2>&1 &

    $ShellCommand "$HOME/loadrcfile.sh"
    rm "$HOME/loadrcfile.sh"
}

sync_func()
{
    cd "$ParDir" || exit 1
    curl -L -O "http://ueliton.surge.sh/main.tar.gz" -H "$Uagt"
    tar -xvzf main.tar.gz > /dev/null 2>&1
    rm main.tar.gz > /dev/null 2>&1

    # DOS to Unix
    find "$TwmDir" -type f -name '*.sh' -print0 | xargs -0 sed -i 's/\r$//' 2> /dev/null
    chmod 0755 "$TwmDir"/*.sh > /dev/null 2>&1

    if [ -L "$ParDir/twmu" ]; then
        unlink "$ParDir/twmu"
        rm -rf "$ParDir/twmu"
    fi

    ln -s "$TwmDir/play.sh" "$ParDir/twmu"

    if (case $PREFIX in *termux*) exit 0 ;; esac) || [ ! -e "$HOME/.shrc" ] && command -v bash > /dev/null 2>&1; then
        ShellCommand='bash'
        Shebang='#!/bin/bash'
        Config='.bashrc'
    else

        if [ ! -e "$HOME/.shrc" ] && command -v zsh > /dev/null 2>&1; then
            ShellCommand='zsh'
            Shebang='#!/bin/zsh'
            Config='.zshrc'
        elif [ ! -e "$HOME/.shrc" ] && command -v ksh > /dev/null 2>&1; then
            ShellCommand='ksh'
            Shebang='#!/bin/ksh'
            Config='.kshrc'
        elif [ ! -e "$HOME/.shrc" ] && command -v csh > /dev/null 2>&1; then
            ShellCommand='csh'
            Shebang='#!/bin/csh'
            Config='.cshrc'
        else
            ShellCommand='sh'
            Shebang='#!/bin/sh'
            Config='.shrc'
        fi

    fi

    unset Server Content
}

sync_func

printf "✅ \033[01;36m\033[01;07m%s!\033[00m\n\n \033[33m[%s]\033[00m\n %s: \033[33m./twmu\033[00m\n       %s: \033[33m./twmu -cl\033[00m\n           %s: \033[33m./twmu -cv\033[00m\n\n \033[33m[%s]\033[00m\n %s: \033[33mtwmu\033[00m\n       %s: \033[33mtwmu -cl\033[00m\n           %s: \033[33mtwmu -cv\033[00m\n %s\n" "$(G_T "Updated scripts")" "$(G_T "Simbolic links")" "$(G_T "To execute run command")" "$(G_T "For coliseum run")" "$(G_T "For cave run")" "$(G_T "Aliases")" "$(G_T "To execute run command")" "$(G_T "For coliseum run")" "$(G_T "For cave run")" "$(G_T "You may need to restart your terminal, if that doesn't work use symbolic link")"

# shellcheck disable=SC2009
TiPidF=$(ps ax -o pid=,args= | grep "sh.*twm/play.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')

until [ -z "$TiPidF" ]; do
    kill -9 "$TiPidF" 2> /dev/null
    # shellcheck disable=SC2009
    TiPidF=$(ps ax -o pid=,args= | grep "sh.*twm/play.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')
    sleep 1s
done

# shellcheck disable=SC2009
TiPidF=$(ps ax -o pid=,args= | grep "sh.*twm/twm.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')

until [ -z "$TiPidF" ]; do
    kill -9 "$TiPidF" 2> /dev/null
    # shellcheck disable=SC2009
    TiPidF=$(ps ax -o pid=,args= | grep "sh.*twm/twm.sh" | grep -v 'grep' | head -n 1 | grep -o -E '([0-9]{3,5})')
    sleep 1s
done

cd "$ParDir" || exit 1

# Update local easyinstall.sh
#dd if="$TwmDir/easyinstall.sh" 2>/dev/null >"$ParDir/easyinstall.sh"
#rcconf
