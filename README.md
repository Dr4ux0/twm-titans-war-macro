# TWM (Titans War Manager) — Fork

> [!IMPORTANT]
> **Este é um fork não oficial** do [TWM original](https://git.disroot.org/Ue1i7on/twm), criado por **Ueliton Alves Dos Santos**.
> Este fork não é mantido nem endossado pelo autor original. Problemas daqui devem ser reportados neste repositório, não no projeto original.

## Sobre

Conjunto de scripts shell que automatiza tarefas no jogo de navegador titanswar.net. Usa o `w3m` para fazer login, acompanhar os horários dos eventos, participar de batalhas e coletar missões e recompensas.

Alguns eventos exigem **nível 16+ e 50 pontos de treinamento**.

## Alterações em relação ao original

- README reescrito para identificar o fork e documentar riscos conhecidos.
- Nenhuma alteração no código até o momento.

## Instalação

Instale as dependências:

```sh
# Android (Termux)
pkg install git w3m termux-api procps coreutils ncurses-utils

# iPhone (iSH)
apk add git curl w3m procps coreutils tzdata

# Debian, Ubuntu e WSL
sudo apt-get install git curl w3m procps coreutils
```

Clone este fork em `$HOME/twm`:

```sh
git clone https://github.com/Dr4ux0/twm-titans-war-macro.git "$HOME/twm"
```

> [!WARNING]
> **Não use o `easyinstall.sh` para instalar este fork.** Ele baixa o código de `ueliton.surge.sh`, e não deste repositório, por HTTP e sem verificação de integridade.

## Uso

```sh
sh "$HOME/twm/play.sh"       # modo padrão
sh "$HOME/twm/play.sh" -cl   # prioridade Coliseu
sh "$HOME/twm/play.sh" -cv   # modo caverna
```

Para interromper, use `Ctrl+C` ou feche o terminal.

## Riscos conhecidos

- A senha é salva apenas codificada (octal + base64), **não criptografada**.
- O tráfego do jogo, incluindo o login, pode seguir por HTTP e por proxies com IPs fixos (`svproxy.sh`).
- O uso de bots pode violar as regras do jogo e levar à punição da conta.

Use uma senha exclusiva para o jogo.

## Desinstalação

```sh
rm -rf "$HOME/twm"
rm -rf "$HOME/.ueliton/twm"   # configurações e dados de sessão
```

## Créditos e licença

Projeto original: Copyright (c) 2019-2026 **Ueliton Alves Dos Santos**. Colaborador: @_hviegas.

Distribuído sob a licença [Creative Commons Atribuição-NãoComercial-CompartilhaIgual 4.0 Internacional (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.pt-br). Este fork mantém a mesma licença: é preciso dar crédito, indicar as alterações e não usar para fins comerciais.
