#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2039,SC2046,
# ---------------------------------
# NAME: deploy.sh
# DESCRIPTION:
# Packages the twm directory into a tar file and publishes via Surge.sh to the configured domain.
#
# USAGE:
#   sh deploy.sh
#
# DEPENDENCIES:
#   surge (npm install -g surge)
#
# TEARDOWN (remove deploy):
#   surge teardown ueliton.surge.sh
# ---------------------------------

Uagt='Mozilla/5.0 (SymbianOS/9.4; Series60/5.0 NokiaN97-1/20.0.019; Profile/MIDP-2.1 Configuration/CLDC-1.1) AppleWebKit/525 (KHTML, like Gecko) BrowserNG/7.1.18124'
# Never change this, do not remove cur
#CURL="$(which curl | head -n1)"
#node "$CURL" -L -O "https://git.disroot.org/Ue1i7on/twm/archive/main.tar.gz" -H "$Uagt"

DEPLOY_DIR="$HOME/ueliton"
ARCHIVE="$DEPLOY_DIR/main.tar.gz"
SURGE_DOMAIN="ueliton.surge.sh"

surge teardown twm.surge.sh

# Create deploy directory
if ! mkdir -p "$DEPLOY_DIR"; then
    printf 'ERRO: nao foi possivel criar %s\n' "$DEPLOY_DIR" >&2
    exit 1
fi

# Copy easyinstall.sh to root
printf '[1/3] Copiando easyinstall.sh para a raiz...\n'
if ! cp "$HOME/twm/easyinstall.sh" "$DEPLOY_DIR/easyinstall.sh"; then
    printf 'ERRO: falha ao copiar easyinstall.sh\n' >&2
    exit 1
fi

rm $HOME/twm/ads_file 2> /dev/null
rm $twm_conf/al_file 2> /dev/null
rm $HOME/twm/fileAgent.txt 2> /dev/null
rm $twm_conf/lang_file 2> /dev/null
rm $HOME/twm/runmode_file 2> /dev/null
rm $twm_conf/ur_file 2> /dev/null
rm -rf $HOME/twm/.1 2> /dev/null
rm -rf $HOME/twm/.2 2> /dev/null
rm -rf $HOME/twm/.3 2> /dev/null
rm -rf $HOME/twm/.4 2> /dev/null
rm -rf $HOME/twm/.5 2> /dev/null
rm -rf $HOME/twm/.6 2> /dev/null
rm -rf $HOME/twm/.7 2> /dev/null
rm -rf $HOME/twm/.8 2> /dev/null
rm -rf $HOME/twm/.9 2> /dev/null
rm -rf $HOME/twm/.10 2> /dev/null
rm -rf $HOME/twm/.11 2> /dev/null
rm -rf $HOME/twm/.12 2> /dev/null
rm -rf $HOME/twm/.13 2> /dev/null
dos2unix $HOME/twm/*.sh
# Package twm
printf '[2/3] Empacotando twm...\n'
if ! tar -czf "$ARCHIVE" -C "$HOME" twm; then
    printf 'ERRO: falha ao criar %s\n' "$ARCHIVE" >&2
    exit 1
fi
printf '[ok] Arquivo: %s\n' "$ARCHIVE"

# Publish via Surge
printf '[3/3] Publicando em %s...\n' "$SURGE_DOMAIN"
surge "$HOME/twm" "twm.surge.sh"
if ! surge "$DEPLOY_DIR" "$SURGE_DOMAIN"; then
    printf 'ERRO: falha no deploy surge\n' >&2
    exit 1
fi
printf '[ok] Publicado em: https://%s\n' "$SURGE_DOMAIN"
