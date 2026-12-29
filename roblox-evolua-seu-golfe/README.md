# Evolua Seu Golfe (Roblox)

Treine sua força, dê tacadas, acerte os buracos e evolua o taco e a bola por 10 biomas.

- **Abrir:** `EvoluaSeuGolfe.rbxlx` no Roblox Studio e apertar Play (F5). O mapa é construído quando o jogo começa.
- **Mudar preços, tacos, bolas e biomas:** `src/compartilhado/Config.luau`
- **Gerar o arquivo:** `rojo build default.project.json -o EvoluaSeuGolfe.rbxlx`
- **Testar:** `python3 testes/rodar.py <luau> <globalTypes.d.luau>`
- **Conferir se o arquivo abre:** `python3 testes/arquivo.py` (rode sempre depois de gerar o `.rbxlx`)
- **Tela (HUD):** os ícones ficam em `src/cliente/Desenhos.luau`, as opções do jogador em `src/compartilhado/Opcoes.luau`.
- **FPS:** `src/cliente/Qualidade.luau` mede os quadros e escolhe o nível; `src/cliente/Detalhes.luau` esconde peças pequenas e sombras longe da câmera.
- **Movimentos do boneco:** `src/cliente/Passos.luau` (correr, olhar, cair, comemorar) por cima da animação do avatar; a tacada fica em `Tacada.luau`.

Halteres: cada um aumenta a força por treino (`Config.halteres`); cada pista tem a sua academia e só dá para treinar dentro dela (`Config.ACADEMIA_TAM`).

Controles: clique/toque treina; TACADA (ou E) abre a mira; o 1º toque trava a direção e o 2º, a força; Q cancela.
O progresso só é salvo depois de publicar o jogo.

Pistas: cada bioma tem 6 pistas lado a lado, uma por jogador (`Config.VAGAS`). No Roblox, deixe o servidor com no máximo 6 jogadores.

Tutorial: `src/cliente/Tutorial.luau` (aparece para quem entra pela primeira vez e no botão Ajuda). Facilidade da tacada: `Config.FREIO`, `Config.TEMPO_MIRA` e `Config.TEMPO_FORCA`.

Gráfico realista: a forma das montanhas fica em `src/compartilhado/Relevo.luau` (altura, cores e materiais do terreno), esculpida por `src/cliente/Terreno.luau`. O material de cada peça do mapa está na tabela `REAL` de `src/servidor/Mundos.luau`.

Itens: 70 tacos, 70 halteres e 70 bolas. Cada item tem um `elemento` (água, fogo, inferno, cósmico...), que decide material, detalhes e partículas:
- `src/compartilhado/Elementos.luau`: os elementos básicos e as partículas (`EFEITOS`).
- `src/compartilhado/Lendarios.luau`: os temas cósmicos e sombrios (Cosmos, Quasar, Bloodmoon, Nether...). A lista com nomes e cores fica em `LENDARIOS`, no `Config`.
- `src/compartilhado/Modelos.luau`: a forma real do halter, do taco (driver, ferro e putter) e da bola.

## Animações
- `src/cliente/Encanto.luau`: faz as partes de cada halter, taco e bola se mexerem. Em `Modelos`/`Elementos`/`Lendarios`, `anima(tipo, eixo, força)` diz como as próximas peças se movem (tipos na tabela `MOVER`). Só anima o que está perto (`Encanto.PERTO`).
- `src/cliente/Magia.luau`: explosão de cada elemento (`EXPLOSOES`), cerimônia de evolução, carga e rastro da tacada, treino, nível e viagem.
- `src/cliente/Fotos.luau`: pinta a foto de cada bioma no menu com faixas de degradê (dados em `Foto1` a `Foto10`), sem precisar enviar imagem ao Roblox.
- Chão: o piso do campo é de peças (`Gramado`, topo na altura 0). **Nunca ponha terreno debaixo dele:** no Roblox a superfície do terreno pode subir além da altura pedida e enterrar tudo. Ele só existe em volta (`Relevo.FUNDO` e `Relevo.BEIRA`). As camadas lisas (saída, caminho, greens) ficam pelo menos 0.1 uma acima da outra; menos que isso elas piscam de longe.
- `ferramentas/fotos/`: como refazer as fotos no Blender (`pip install bpy pillow`): dentro da pasta, `python cenas.py <1 a 10>` cria `b<n>.png`, e `python codificar.py . ../../src/cliente 9,10` atualiza os arquivos `Foto<n>` dos biomas pedidos.
- Modelos `Marcas` (seta, facho e placar de cada buraco): o `Vida` só mostra os da pista do próprio jogador. Bandeiras do tipo `pano` ondulam em tiras.

- `src/cliente/Treino.luau`: os seis exercícios com halteres (5 repetições de cada). Quem completa 30 levantadas (`Config.CIRCUITO`) ganha o bônus e a pose de campeão.
- `src/cliente/Cinema.luau`: as ceninhas (faixas pretas, título e câmera). Dá para desligar em Opções. Usam: evolução, buraco dourado ou perfeito, circuito de treino e começo de evento.

## Eventos
- Um a cada 5 minutos, com 75 segundos (`src/compartilhado/Eventos.luau`: tempos, lista e bônus). O servidor sorteia em `src/servidor/Festa.luau` e escreve no atributo `Evento` do workspace.
- `src/cliente/Festival.luau`: o arco, o símbolo gigante, os efeitos no céu e as estrelas ou cristais que caem na pista.
- Quem criou o jogo começa um evento na hora pelo 👑 Painel do Dono.
- Bioma novo: além de `Config.biomas` e `mares`, complete `Relevo.biomas`, `AR` e `LUZ` (Ambiente), `GRAMADO`, `monumentos` e `cantinhos` (Mundos), `QUANTO` (Mato), `BORBOLETAS` e `PASSAROS` (Vida) e a `Foto<n>`.

## Loja com Robux
- `src/compartilhado/Loja.luau`: itens à venda (Força x2, Taco Forte x2 e 4 skins de taco) e o **ID do passe** de cada um. Com ID 0 o item fica "EM BREVE"; no Studio dá para testar de graça.
- `src/servidor/Vendas.luau`: confere no Roblox quem comprou. As compras nunca vão para o jogo salvo. `Exclusivos.luau` tem o visual das skins.
- As skins usam números a partir de `Loja.PRIMEIRA`; pegue qualquer taco com `Config.taco(n)`.

## Visual dos itens
- `src/compartilhado/Padrao.luau`: o desenho que todo taco, halter e bola segue (galáxias, constelações, anéis em órbita, fita de energia, runas e pingente de estrela). `Padrao.cores` escolhe as cores de cada tema.
- `Elementos.luau`, `Lendarios.luau` e `Exclusivos.luau` só acrescentam os enfeites e as partículas do tema.
- O tamanho da bola é `Config.RAIO_BOLA`.

## Painel do Dono (👑)
- Só quem criou o jogo vê o botão; `src/servidor/Dono.luau` confere a conta (num jogo de grupo, só o dono do grupo). No Studio aparece para quem estiver testando.
- `src/compartilhado/Poderes.luau` tem a lista de poderes. Eles não são salvos; só fica o que for comprado, ganho ou treinado com eles ligados.
- `src/cliente/Voo.luau` faz o voo e o pulo infinito.
