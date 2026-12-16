~*~*~*~*~*~*~*~*~*~*~*~*~*~
    TWM (Titans War Macro)
~*~*~*~*~*~*~*~*~*~*~*~*~*~
Scripts de macro para o
titanswar.net em servidores.

Requisitos:
- Nivel 16+
- 50 pontos de treino

~*~*~*~*~*~*~*~*~*~*~*~*~*~
   IPhone (iSH) &
   Android (Termux)
~*~*~*~*~*~*~*~*~*~*~*~*~*~

1. Atualizar pacotes:
--- Android (Termux) ---
pkg update -y ; pkg upgrade

--- IPhone (iSH) ---
apk update

2. Baixar dependencias:
--- Android ---
pkg install w3m termux-api \
procps coreutils \
ncurses-utils

--- IPhone ---
apk add curl w3m procps \
coreutils tzdata

3. Baixar instalador:
curl https://git.disroot.org/ \
BourneShell/twm/raw/ \
branch/main/easyinstall.sh \
-L -O

4. Permissao:
chmod 755 easyinstall.sh

5. Instalar:
./easyinstall.sh

6. Executar:
./twm/play.sh

Modos:
- Cave: ./twm/play.sh -cv
- Coliseum: ./twm/play.sh -cl

~*~*~*~*~*~*~*~*~*~*~*~*~*~
    Linux (Debian/Ubuntu)
    & Windows (WSL)
~*~*~*~*~*~*~*~*~*~*~*~*~*~

1. Atualizar:
sudo apt-get update -y

2. Instalar dependencias:
sudo apt-get install \
curl w3m procps -y

3. Baixar instalador:
curl https://git.disroot.org/ \
BourneShell/twm/raw/ \
branch/main/easyinstall.sh \
-L -O

4. Executar:
chmod 755 easyinstall.sh
bash easyinstall.sh

5. Rodar:
./twm/play.sh
(Modos: -cv, -cl)

~*~*~*~*~*~*~*~*~*~*~*~*~*~
    Windows (Cygwin)
~*~*~*~*~*~*~*~*~*~*~*~*~*~

1. Instalar via Cygwin.
2. Baixar:
curl https://git.disroot.org/ \
BourneShell/twm/raw/ \
branch/main/easyinstall.sh \
-L -O

3. Executar:
chmod 755 easyinstall.sh
bash easyinstall.sh

4. Rodar:
./twm/play.sh
(Modos: -cv, -cl)

~*~*~*~*~*~*~*~*~*~*~*~*~*~
   Use CTRL+C para sair :)
       Have fun! ⚔️
~*~*~*~*~*~*~*~*~*~*~*~*~*~
