#!/bin/sh
### $twm_dir/online.sh
### shellcheck shell=busybox
### shellcheck disable=SC2154
### (c) 2019-2026 Ueliton Alves Dos Santos
### Licensed under CC BY-NC-SA 4.0

online()
{
    reset > /dev/null 2>&1
    clear > /dev/null 2>&1

    # Phase 1: Extract NPG
    _src=$(w3m -dump_source -o accept_encoding=UTF-8 "${URL}/online" -o user_agent="$vUserAgent")
    _npg=$(echo "$_src" | sed 's/href=/\n/g' | grep 'online/all/' | head -n6 | tail -n1 | cut -d\' -f2 | cut -d/ -f4)

    [ -z "$_npg" ] && _npg=1
    printf "\n%s %s\n" "$_npg" "$(G_T "Pages")"

    printf "%s ...\n" "$(G_T "Searching")"
    _date1=$(date +%H:%M:%S)

    # Fase 2: Coleta de Dados
    _tmp="/dev/shm"
    [ -d "$_tmp" ] || _tmp="$PREFIX/tmp"
    _k="$_tmp/k"

    : > "$_k"

    _num=$_npg
    while [ "$_num" -ge 6 ]; do
        w3m -dump "${URL}/online/all/${_num}" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
        grep -q '<< < 1 ' "$_k" && : > "$_k"
        _num=$((_num - 1))
    done

    w3m -dump "${URL}/online/all/5" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
    grep -q ' 4 5 ' "$_k" || : > "$_k"
    w3m -dump "${URL}/online/all/4" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
    grep -q ' 3 4 ' "$_k" || : > "$_k"
    w3m -dump "${URL}/online/all/3" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
    grep -q ' 2 3 ' "$_k" || : > "$_k"
    w3m -dump "${URL}/online/all/2" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
    grep -q ' 1 2 ' "$_k" || : > "$_k"
    w3m -dump "${URL}/online/all/1" -o user_agent="$vUserAgent" | head -n 18 | tail -n 16 >> "$_k"
    grep -q ' 1 ' "$_k" || : > "$_k"

    # Fase 3: Processamento e Limpeza
    _all="$_tmp/all.txt"
    grep '-' "$_k" > "$_all"

    reset > /dev/null 2>&1

    sed -i "/Overmobile/d" "$_all"
    sed -i "/Onlinehp/d" "$_all"
    sed -i "/^[0-9]* *$/d" "$_all"
    sed -i "/\ |/d" "$_all"
    sed -i "/\[arrow/d" "$_all"
    sed -i "/\ feed/d" "$_all"
    sed -i "/\:/d" "$_all"
    sed -i "/\!/d" "$_all"
    sed -i "/\+/d" "$_all"

    sort -u "$_all" -o "$_all"

    # Transformação: Espaço -> ~ e Aspas -> _
    _w="$_tmp/w"
    _y="$_tmp/y"

    cat "$_all" | sed 's/ /~/g' | sed "s/'/_/g" > "$_w"
    cp "$_w" "$_y"
    sed -i "/_/d" "$_y"

    # Fase 4: Estatísticas
    echo ""
    printf "%s %s\n" "$(G_T "Started")" "${_date1}"
    echo ""
    printf "%s: %s\n" "$(G_T "Total pages online")" "${_npg}"
    printf "%s: %s\n" "$(G_T "Total players")" "$(grep -c "~-~" "$_w" 2> /dev/null || echo 0)"

    _stoped=$(grep -c "_~" "$_w" 2> /dev/null || echo 0)
    _active=$(wc -l < "$_y")
    printf "%s: %s - %s: %s\n" "$(G_T "Active players")" "${_active}" "$(G_T "Inactive players")" "${_stoped}"
    echo ""

    _stoped0=$(grep "\[0]" "$_w" | grep -c "_~")
    _active0=$(grep -c "\[0]" "$_y")
    printf "%s: %s - %s: %s\n" "$(G_T "Active Asura")" "${_active0}" "$(G_T "Inactive Asuras")" "${_stoped0}"

    _stoped1=$(grep "\[1]" "$_w" | grep -c "_~")
    _active1=$(grep -c "\[1]" "$_y")
    printf "%s: %s - %s: %s\n" "$(G_T "Boreas active")" "${_active1}" "$(G_T "Boreas inactive")" "${_stoped1}"
    echo ""

    _warriors=$(grep -cE "( Guerreiro| Krieger| Warrior| Guerrero| Combattant| Prajurit| Guerriero| Wojownik| Războinic| Боец| Ratnik| Samurai)" "$_k" 2> /dev/null || echo 0)
    printf "%s: %s\n" "$(G_T "Warriors")" "$_warriors"

    _settings=$(grep -cE "( Configura| Einstellungen| Settings| Pengaturan| Impostazioni| Ustawienia| Setări| Настройки| Podesavanja| 设置)" "$_k" 2> /dev/null || echo 0)
    printf "%s: %s\n" "$(G_T "In settings")" "$_settings"

    _forum=$(grep -cE "(Fórum|Forum|Foro|Форум|论坛)" "$_k" 2> /dev/null || echo 0)
    printf "%s: %s\n" "$(G_T "In the Forums")" "$_forum"

    _chat=$(grep -cE "(~Conversar|~Chat|~Charlar|~Czat|~Чат|~Cet|~聊天室)" "$_y" 2> /dev/null || echo 0)
    printf "%s: %s\n" "$(G_T "In chats")" "$_chat"

    _mail=$(grep -cE "(correio|Postfach|Mailbox|Mensajes|Messagerie|Kotak Pesan|Messaggi|Poczta|Cutie poștală|Почта|Posta|邮件)" "$_w" 2> /dev/null || echo 0)
    printf "%s: %s\n" "$(G_T "In the mail")" "$_mail"

    # Limpeza
    rm -f "$_k" "$_all" "$_w" "$_y"

    # Timeout interativo
    printf "[%s (30s) - ENTER %s]\n" "$(G_T "Wait")" "$(G_T "to exit")"

    # Timeout with countdown
    (sleep 30s > /dev/null 2>&1 && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &
    dd bs=512 count=1 > /dev/null 2>&1
    _result=$?
    if [ "$_result" -ne 0 ]; then
        :
    else
        pkill -SIGTERM -s 0 sleep > /dev/null 2>&1
    fi
    pkill -SIGTERM -s 0 dd > /dev/null 2>&1

    unset _tmp _k _all _w _y _src _npg _num _date1 _total_p _stoped _active _stoped0 _active0 _stoped1 _active1 _warriors _settings _forum _chat _mail _result
}
