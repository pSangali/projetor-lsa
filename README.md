# Projetor LSA

Espelha a tela de um PC Linux num mini projetor Android pela rede (AirPlay) e deixa o projetor ligar com o contraste mais alto. Serve para o projetor da LSA e para qualquer outro do mesmo tipo.

## Começo rápido

Num PC novo:

```bash
git clone git@github.com:pSangali/projetor-lsa.git ~/projetor-lsa
cd ~/projetor-lsa
./instalar-pc.sh          # cria o comando projetor-espelhar em ~/bin
```

Num projetor novo (com o PC na mesma rede Wi-Fi):

```bash
./achar-projetor.sh       # mostra os projetores na rede: nome e IP
./configurar-projetor.sh  # acha o projetor e fixa o contraste em 400
```

Para espelhar:

```bash
projetor-espelhar         # acha o projetor sozinho
projetor-espelhar 192.168.0.104
```

## Os scripts

| Arquivo | Onde roda | O que faz |
|---|---|---|
| `achar-projetor.sh` | PC | Procura na rede receptores AirPlay que se anunciam como Apple TV (é assim que os projetores aparecem; Macs são ignorados). `--ip` devolve só o IP do primeiro. |
| `projetor-espelhar` | PC | Tira capturas da tela sem parar e manda cada uma ao projetor como foto pelo AirPlay. IP pelo argumento, por `PROJETOR_IP` ou procurado na rede. `PROJETOR_LARGURA` muda a resolução enviada (padrão 1280). Ctrl+C para parar. |
| `configurar-projetor.sh [ip] [contraste]` | PC → projetor | Conecta por ADB, libera escrita no `/system` se preciso, instala `projetor/lsa-contraste.rc` com o contraste escolhido (padrão 400), aplica na hora e confere se o receptor AirPlay (AirPin) está instalado. Pode rodar de novo sem problema. |
| `instalar-pc.sh` | PC | Põe um link `~/bin/projetor-espelhar` apontando para este repositório e avisa o que falta instalar. |
| `projetor/lsa-contraste.rc` | projetor | Vai para `/system/etc/init/`. Quando o Android termina de ligar, escreve o contraste em `/sys/class/amvecm/contrast`. |

### Dependências no PC

Pop!_OS / COSMIC (usa `cosmic-screenshot`), mais:

```bash
sudo apt install ffmpeg curl avahi-utils adb
```

## O que o projetor precisa ter

- Android com chip **Amlogic** (tem `/sys/class/amvecm/contrast`).
- **ADB por rede** (porta 5555) com root, coisa comum nesses mini projetores (build `userdebug`).
- Um receptor **AirPlay**. Na LSA é o AirPin (`com.waxrain.airplaydmr2`), que já vem instalado.

Se o `/system` estiver travado, o `configurar-projetor.sh` roda `adb disable-verity` e `adb remount`. Se for preciso reiniciar, ele reinicia o projetor e pede para rodar o script de novo depois.

## O projetor da LSA

- Android 13, placa `t950s_be311`, tela de 1280x720.
- Rede `LSA_2.4GHz`, IP `192.168.0.104`, AirPlay como **ATV_104**.
- `adb connect 192.168.0.104:5555`

## Brilho e contraste

- A lâmpada já fica em 100% (`/sys/class/aml_bl/bl0`, nível 255). O brilho do Android não muda nada.
- Contraste: 0 é o padrão. Usamos **400**. Acima disso, as partes claras começam a ficar todas brancas.
- Testado com reinicialização: o projetor volta em 400 sozinho.
- Para desfazer: `adb shell rm /system/etc/init/lsa-contraste.rc` e reiniciar.

## Limitações

- O espelhamento atualiza só algumas vezes por segundo e não tem som: serve para slides, PDF e código, não para vídeo.
- É um mini projetor LED barato, com poucas centenas de lumens ANSI. Com a luz da sala acesa ele continua fraco. Para o laboratório, uma TV grande ou um projetor com 3000+ lumens ANSI resolve melhor.
