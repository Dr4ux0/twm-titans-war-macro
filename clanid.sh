# $twm_dir/clanid.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

clan_id()
{
    cd $TMP
    # Executa o comando especificado no SOURCE com a URL do clã e um userAgent.txt aleatório
    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/clan" -o user_agent="$vUserAgent" > CLD
    ) > /dev/null 2>&1 &
    time_exit 20
    # Lê o conteúdo do arquivo CLD, substitui cada ocorrência de "/clan/" por uma nova linha,
    # seleciona somente as linhas que contêm a string "built/", e extrai a primeira parte da string
    CLD=$(cat CLD | sed "s/\/clan\//\\n/g" | grep 'built/' | cut -d/ -f1)
}
