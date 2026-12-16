Copyright (c) 2019-2026 Ueliton Alves Dos Santos
Licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License
# TWM (Titans War Manager)
Ferramentas de gerenciamento e assistência para titanswar.net em todos os servidores


**Nível 16+ e 50 pontos de treinamento necessários para participar de algumas batalhas**

***Instruções para iPhone e Android 7 ou superior***

[![asciicast](https://asciinema.org/a/5tjdRTdLSgCu1ciDKeBBVgUu0.svg)](https://tube.tchncs.de/w/5i2ELTdjbnhgAV2zMVACgM?start=13s&stop=17m10s&autoplay=1)

1️⃣　No iPhone, abra o aplicativo iSH (https://ish.app/).
> Em seguida, digite ou copie e cole para atualizar as listas de pacotes

```sh
apk update
```
• No Android, abra o aplicativo Termux ([https://termux.dev/en/](https://termux.dev))
>Em seguida, digite ou cole os comandos abaixo para atualizar os pacotes.
>* Podem surgir dúvidas.
>* Para duas opções (Y/n) responda Y
* Para múltiplas opções (Y/I/N/O/D/Z) basta pressionar ENTER para prosseguir.

```sh
pkg update -y ; pkg upgrade
```
2️⃣　Digite ou copie e cole este comando para baixar os pacotes necessários

```sh
apk add curl ; apk add w3m ; apk add procps ; apk add coreutils ; apk add --no-cache tzdata
```
```sh
pkg install w3m termux-api procps coreutils ncurses-utils 
```
3️⃣　Copie e cole este comando para baixar o instalador do twm (O link faz parte do comando)

```sh
curl https://git.disroot.org/Ue1i7on/twm/raw/branch/main/easyinstall.sh -L -O
```
4️⃣　Conceda permissão de execução ao instalador

```sh
chmod 0755 easyinstall.sh
```

5️⃣　Copie e cole este comando para instalar o twm

```sh
./easyinstall.sh
```

6️⃣　Para executar o twm

```sh
./twm/play.sh
```

• Executar no modo caverna

```sh
./twm/play.sh -cv
```

• Modo de prioridade Coliseu


```sh
./twm/play.sh -cl
```

* Para interromper use `Ctrl c` ou force a parada dos Aplicativos.

* Para desinstalar os scripts em ambos os sistemas:

```sh
rm -rf $HOME/twm
```

* Remover atalho de inicialização do Termux no Android:

```sh
rm -rf $HOME/.termux/boot/play.sh
```
***
***Distribuição Linux alternativa ou baseada em Debian e Ubuntu - [Windows WSL](https://balta-io.translate.goog/blog/wsl?_x_tr_sl=pt&_x_tr_tl=en&_x_tr_hl=en&_x_tr_pto=wapp)***

>1 - No emulador de terminal, digite ou copie e cole para atualizar as listas de pacotes:

```sh
sudo apt-get update -y
```

>2 - Digite ou copie e cole este comando para baixar os pacotes necessários:

```sh
sudo apt-get install curl w3m procps -y
```

Opcional:
```sh
sudo apt-get install coreutils dnsutils-y
```

>3 - Copie e cole este comando para baixar o instalador do twm (O link faz parte do comando):

```sh
curl https://git.disroot.org/Ue1i7on/twm/raw/branch/main/easyinstall.sh -L -O
```

>4 - Conceda permissão de execução ao instalador:

```sh
chmod 0755 easyinstall.sh
```
>5 - Copie e cole este comando para instalar o twm:

```sh
./easyinstall.sh
```

>6 - Comando para executar o twm:

```sh
./twm/play.sh
```

• Executar no modo caverna:

```sh
./twm/play.sh -cv
```

• Modo de Prioridade Coliseu:

```sh
./twm/play.sh -cl
```

`Para interromper (CTRL c)`
***
***Windows com Cygwin***

>1 - Abra o programa Cygwin(https://www.cygwin.com/setup-x86_64.exe) or (https://www.cygwin.com/setup-x86.exe) como administrador no Windows. Durante a instalação, selecione qualquer link e depois clique em Avançar até concluir. Em seguida, como administrador, abra o Terminal Cygwin que foi instalado. Digite ou copie e cole o comando abaixo para baixar o instalador do twm (O link faz parte do comando):

```sh
curl https://git.disroot.org/Ue1i7on/twm/raw/branch/main/easyinstall.sh -L -O
```

>2 - Conceda permissão de execução ao instalador:

```sh
chmod 0755 easyinstall.sh
```
>3 - Copie e cole este comando para instalar o twm:

```sh
./easyinstall.sh
```

>4 - Para executar o twm:

```sh
./twm/play.sh
```

• Executar no modo caverna:

```sh
./twm/play.sh -cv
```

• Modo de Prioridade Coliseu:

```sh
./twm/play.sh -cl
```

`Para interromper (CTRL c) ou feche o programa Cygwin`

***
