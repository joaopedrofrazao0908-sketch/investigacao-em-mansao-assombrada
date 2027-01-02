#!/bin/bash
# Gera o áudio, a imagem e os dois MP4 finais (com e sem música) em out/
set -e; cd "$(dirname "$0")"; mkdir -p out
node song.js & SEM_MUSICA=1 node song.js & wait
node engine/render.js video > out/render.log 2>&1; tail -1 out/render.log
O=out/botao-13-capitulo-3${1:+-$1}
ffmpeg -v error -y -i out/video.mp4 -i out/music.wav -map 0:v -map 1:a -vf "scale=in_color_matrix=bt601:out_color_matrix=bt709:in_range=tv:out_range=tv,format=yuv420p" -c:v libx264 -preset veryfast -crf 20 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:a aac -b:a 256k -movflags +faststart $O-com-musica.mp4
ffmpeg -v error -y -i $O-com-musica.mp4 -i out/sem-musica.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -movflags +faststart $O-sem-musica.mp4
for f in $O-*.mp4; do ls -la $f; ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of csv $f; done
