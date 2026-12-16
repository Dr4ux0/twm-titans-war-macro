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

### Deu erro no `easyinstall.sh`?

Se a instalação pelo `easyinstall.sh` do projeto original falhar, instale as dependências acima e clone este fork.

Caso a pasta `twm` já exista, renomeie-a antes, para o `git clone` não falhar:

```sh
cd "$HOME"
mv twm twm-antigo
git clone https://github.com/Dr4ux0/twm-titans-war-macro.git twm
sh twm/play.sh
```

Se a pasta não existir, pule a linha do `mv`.

## Como usar

### 1. Iniciar

```sh
sh "$HOME/twm/play.sh"       # modo padrão
sh "$HOME/twm/play.sh" -cl   # prioridade Coliseu
sh "$HOME/twm/play.sh" -cv   # modo caverna
```

Outra opção é entrar na pasta `twm` e executar com `bash`:

```sh
cd "$HOME/twm"
bash play.sh
```

Ou com `./`, dando permissão de execução na primeira vez:

```sh
cd "$HOME/twm"
chmod +x play.sh
./play.sh
```

As opções `-cl` e `-cv` funcionam do mesmo jeito, por exemplo `./play.sh -cl`.

#### Qual modo usar?

| Modo | Comando | O que faz |
|---|---|---|
| Padrão | `./play.sh` | Segue a agenda de batalhas e eventos e faz as rotinas entre eles (arena, caverna, missões etc.). Só entra em caverna contínua ou luta no Coliseu em sequência quando há missão para isso. |
| Coliseu (`-cl`) | `./play.sh -cl` | Segue a mesma agenda e, nos intervalos, também luta na Arena e no Coliseu. |
| Caverna (`-cv`) | `./play.sh -cv` | Fica somente na caverna, em repetição: coleta, acelera, desce e foge de ataques. Se você tiver clã, pede ajuda a ele. **Não participa dos eventos agendados.** |

Use só uma opção por vez. Para trocar de modo, interrompa com `Ctrl+C` e inicie novamente.

### 2. Primeira execução

Digite a opção e pressione `Enter` em cada etapa:

1. **Idioma:** `9` para Português.
2. **Servidor:** `1` para Brasil (ou o número do seu servidor na lista).
3. **User-Agent:** `2` para automático, ou `1` para informar o seu.
4. **Login:** usuário e senha do jogo. A senha não aparece enquanto você digita.
5. **Alianças** (não aparece no modo caverna):
   - `1`: aliados em todas as batalhas
   - `2`: apenas no Coliseu e no Rei dos Imortais
   - `3`: apenas nos Altares, Coliseu de Clãs e Torneio de Clãs
   - `4`: não fazer nada

### 3. Próximas execuções

As configurações ficam salvas. Para refazê-las, pressione `Enter` nos primeiros 5 segundos, quando o script avisar. Para entrar com outra conta, pressione `Enter` quando ele mostrar o nome da conta atual.

### 4. Durante a execução

O bot age sozinho nos horários dos eventos. Deixe o terminal aberto. Para interromper, use `Ctrl+C` ou feche o terminal.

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

Colaborador deste fork: [@Dr4ux0](https://github.com/Dr4ux0) (documentação).

Distribuído sob a licença [Creative Commons Atribuição-NãoComercial-CompartilhaIgual 4.0 Internacional (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.pt-br). Este fork mantém a mesma licença: é preciso dar crédito, indicar as alterações e não usar para fins comerciais.
