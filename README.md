# Projetor LSA

Scripts para usar o projetor do laboratório a partir do PC Linux (Pop!_OS / COSMIC).

## O projetor

- Android 13, placa Amlogic `t950s_be311`, tela de 1280x720.
- Rede `LSA_2.4GHz`, IP `192.168.0.104`.
- Receptor AirPlay **ATV_104** (app AirPin, porta 7000, sem senha).
- ADB com root na porta 5555: `adb connect 192.168.0.104:5555`.

## Espelhar a tela

```bash
./projetor-espelhar            # usa 192.168.0.104
./projetor-espelhar 192.168.0.X
```

Tira capturas da tela (`cosmic-screenshot`) sem parar e manda cada uma ao projetor como foto pelo AirPlay. Atualiza só algumas vezes por segundo e não tem som: serve para slides, PDF e código, não para vídeo. Ctrl+C para parar.

Precisa de `cosmic-screenshot`, `ffmpeg` e `curl`.

## Brilho e contraste

- A lâmpada já fica em 100% (`/sys/class/aml_bl/bl0`, nível 255). O brilho do Android não muda nada.
- O contraste fica em `/sys/class/amvecm/contrast` (0 = padrão). Usamos **400**.
- `projetor/lsa-contraste.rc` fica em `/system/etc/init/` no projetor e põe o contraste em 400 sempre que ele liga. Testado com reinicialização.

Para instalar de novo (por exemplo, depois de um reset de fábrica):

```bash
./instalar-contraste.sh
```

Para desfazer: `adb shell rm /system/etc/init/lsa-contraste.rc` e reiniciar.

## Limitação

É um mini projetor LED barato, com poucas centenas de lumens ANSI. Com a luz da sala acesa ele continua fraco. Para o laboratório, uma TV grande ou um projetor com 3000+ lumens ANSI resolve melhor.
