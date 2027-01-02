# O Botão 13 | Capítulo 3

Vídeo vertical (1080x1920, 30 fps) desenhado e sonorizado em código. Continua o capítulo 2 pela opção B: a Nina fica e descobre quem é a outra Nina. Termina com a escolha do capítulo 4 (quem desce no elevador).

A estrutura é a mesma do capítulo 2 (veja o `LEIAME.md` de lá): roteiro em `voice/lines.json`, falas da ElevenLabs em `voice/eleven/`, linha do tempo em `score.js`, cenas em `film.js`, sons em `song.js`.

```bash
python voice/voz_provisoria.py PASTA_DO_KOKORO   # só se for trocar falas sem a ElevenLabs
python voice/montar_voz.py && ./finalizar.sh
```
