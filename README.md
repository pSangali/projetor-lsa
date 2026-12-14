# Projetor LSA

Tudo do projetor da LSA, para montar outro igual: o app **LSA OS** (tela inicial com os slides do laboratório), o receptor AirPlay, o contraste mais alto e o espelhamento da tela de um PC Linux.

> O repositório tem que continuar **privado**: `apps/airpin.apk` é um app de terceiros (AirPin), guardado só como backup.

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
./configurar-projetor.sh  # deixa o projetor igual ao da LSA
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
| `configurar-projetor.sh [ip] [contraste]` | PC → projetor | Conecta por ADB, libera escrita no `/system` se preciso, instala `projetor/lsa-contraste.rc` com o contraste escolhido (padrão 400), instala o AirPin e o LSA OS se faltarem, põe o LSA OS como tela inicial, desativa os apps de `projetor/desativar.txt` e remove os de `projetor/remover.txt`. Pode rodar de novo sem problema. |
| `projetor/desativar.txt` | projetor | Launcher de fábrica (HTC), desativado para o LSA OS ser a tela inicial. |
| `projetor/remover.txt` | projetor | Apps de fábrica removidos (câmera, galeria, relógio, atualizador etc.). Voltam com `adb shell cmd package install-existing <pacote>`. |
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
- Um receptor **AirPlay**. O `configurar-projetor.sh` instala o AirPin do repositório se faltar.

Se o `/system` estiver travado, o `configurar-projetor.sh` roda `adb disable-verity` e `adb remount`. Se for preciso reiniciar, ele reinicia o projetor e pede para rodar o script de novo depois.

## Apps

| Arquivo | App | Versão |
|---|---|---|
| `apps/lsaos.apk` | **LSA OS** (`com.sangalli.lsaos`), tela inicial do projetor | 1.0 (12/12/2026) |
| `apps/airpin.apk` | AirPin (`com.waxrain.airplaydmr2`), receptor AirPlay | 5.0.2 |

### LSA OS

É a tela inicial (`com.sangalli.lsaos/.Inicio`). Mostra os slides do laboratório e um painel com os repositórios do GitHub da `lsa-pucrs` (guarda em `shared_prefs/painel.xml`).

As imagens que ficam dentro do app estão em `lsaos/imagens/`: os slides (`slide_abertura`, `slide_lab`, `slide_mapa`, `slide_uav`, `slide_ugv`, `slide_usv`, `slide_humanoide`, `slide_humanoide2`, `slide_gemeo`, `slide_jundia`), os banners e os logos.

**O código-fonte do LSA OS não está aqui:** só o APK instalado no projetor foi encontrado. Para mudar slides ou textos, é preciso o projeto original do app.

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
