# O Botão 13 | Capítulo 2

Vídeo vertical (1080x1920, 30 fps) desenhado e sonorizado em código. Continua o capítulo 1 pela opção A: a Nina sobe até o 13.

| Arquivo | O que é |
|---|---|
| `voice/lines.json` | Roteiro: quem fala, o texto e a pausa depois de cada fala |
| `voice/eleven/` | Falas da ElevenLabs (`.mp3`) e o tempo de cada palavra (`.json`) |
| `voice/montar_voz.py` | Corta as falas e cria `voice/lines.js`, que comanda legendas, bocas e cortes |
| `voice/voz_provisoria.py` | Narração provisória offline (Kokoro), usada quando falta a da ElevenLabs |
| `score.js` | Linha do tempo: cenas e eventos |
| `cast.js` | Personagens e objetos (os mesmos do capítulo 1, mais os de 1985) |
| `film.js` | As 27 cenas |
| `song.js` | Trilha e efeitos sonoros |
| `finalizar.sh` | Gera os dois MP4 em `out/`, com e sem música |

Precisa de Node 22, ffmpeg, Chrome e Python com `librosa`, `soundfile` e `numpy`.

```bash
python voice/montar_voz.py && ./finalizar.sh
```
