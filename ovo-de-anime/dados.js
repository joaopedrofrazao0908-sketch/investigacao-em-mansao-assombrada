/* Dados do jogo: camadas do céu e personagens. Para criar um personagem novo, copie uma linha e mude os valores.
   hair: bob | longo | chiquinhas | espetado | rabo | curto | fofo | nenhum
   extras: nomes das peças desenhadas em personagens.js */
const CAMADAS = [
  {nome:'Jardim Sakura',     raridade:'Comum',    min:0,     cor:'#ff8fb8', ceu:['#2487ee','#c4efff'], ovo:['#fff6ee','#ff9fc2','#ffd1e0']},
  {nome:'Mar de Nuvens',     raridade:'Incomum',  min:200,   cor:'#4fb7ff', ceu:['#3b9dff','#ffe1ef'], ovo:['#f4fbff','#8fd4ff','#ffffff']},
  {nome:'Céu da Tempestade', raridade:'Raro',     min:2e3,   cor:'#ffc928', ceu:['#262a58','#8d80c4'], ovo:['#4c4a86','#ffd83d','#322f63']},
  {nome:'Aurora',            raridade:'Épico',    min:2e4,   cor:'#2fe0a5', ceu:['#0a1846','#1d7f88'], ovo:['#1f5f86','#5dffc0','#b58cff']},
  {nome:'Órbita',            raridade:'Lendário', min:2e5,   cor:'#ff7a3c', ceu:['#050920','#2453bd'], ovo:['#e9edf5','#ff6a3d','#2c5fd6']},
  {nome:'Lua',               raridade:'Mítico',   min:2e6,   cor:'#d9d3ff', ceu:['#05061a','#37346b'], ovo:['#dcdcec','#9d9dc0','#fff7c9']},
  {nome:'Planeta Anelado',   raridade:'Divino',   min:2e7,   cor:'#ff5f6d', ceu:['#170828','#99405d'], ovo:['#e58a52','#ffd79a','#a33f4f']},
  {nome:'Galáxia',           raridade:'Cósmico',  min:2e8,   cor:'#c46bff', ceu:['#0b0322','#561c94'], ovo:['#2b1160','#ff7ae0','#6fe8ff']},
  {nome:'Mundo Isekai',      raridade:'Secreto',  min:2e9,   cor:'#ff3f8e', ceu:['#ff9ccb','#fff2bd'], ovo:['#fffbe0','#ffcf33','#ff7fb6']}
];
/* rende: multiplicador de ¥ dentro da camada; os três são comum, difícil e muito difícil de sair */
const PERSONAGENS = [
  {id:'hana',  c:0, nome:'Hana',     titulo:'Representante de turma', frase:'Já anotou seu nome na lista de atrasados.', hair:'bob', cab:'#ff8ab5', olho:'#d9447f', roupa:'#f7f7ff', baixo:'#2f4fa8', saia:1, extras:['gola','laco'], ac:'#e2324a'},
  {id:'kenji', c:0, nome:'Kenji',    titulo:'Sempre atrasado',        frase:'Corre pra escola com a torrada na boca.',   hair:'curto', cab:'#6b3f28', olho:'#4a8f3c', roupa:'#26304f', baixo:'#26304f', extras:['botoes','torrada'], ac:'#ffd34d'},
  {id:'mimi',  c:0, nome:'Mimi',     titulo:'Garota-gato',            frase:'Derruba o copo da mesa olhando pra você.',  hair:'bob', cab:'#ff9d3b', olho:'#2fae6b', roupa:'#ffe36b', baixo:'#8a4a2a', saia:1, boca:'gato', extras:['orelhaGato','rabo','sino'], ac:'#ff9d3b'},

  {id:'sora',  c:1, nome:'Sora',     titulo:'Piloto de pipa',         frase:'Nunca usou escada na vida.',                hair:'espetado', cab:'#5cc4ff', olho:'#1b7fd6', roupa:'#f2f2f2', baixo:'#7a5636', extras:['oculos','cachecol'], ac:'#ff5a4d'},
  {id:'yuki',  c:1, nome:'Yuki',     titulo:'Sacerdotisa do vento',   frase:'Varre as nuvens toda manhã.',               hair:'longo', cab:'#2b2338', olho:'#b0344c', roupa:'#ffffff', baixo:'#d8323c', saia:2, extras:['mangas','papel'], ac:'#ffffff'},
  {id:'kumo',  c:1, nome:'Kumo',     titulo:'Espírito da nuvem',      frase:'Chove quando fica com sono.',               hair:'fofo', cab:'#ffffff', olho:'#6aa9ff', roupa:'#d5ecff', baixo:'#b7dcff', saia:2, boca:'aberta', extras:['nuvem'], ac:'#ffffff'},

  {id:'raiko', c:2, nome:'Raiko',    titulo:'Ninja relâmpago',        frase:'Chega antes do próprio trovão.',            hair:'rabo', cab:'#c3a4ff', olho:'#ffb400', roupa:'#33305c', baixo:'#33305c', extras:['mascara','bandana','kunai'], ac:'#ffcf33'},
  {id:'arashi',c:2, nome:'Arashi',   titulo:'Samurai da chuva',       frase:'Cortou uma gota ao meio. Duas vezes.',      hair:'rabo', cab:'#2f4b8f', olho:'#4a7bd8', roupa:'#3f66b5', baixo:'#dfe6f5', saia:2, boca:'serio', extras:['katana','faixa'], ac:'#f1f1f1'},
  {id:'goro',  c:2, nome:'Goro',     titulo:'Oni do tambor',          frase:'O barulho que você ouve é ele ensaiando.',  hair:'fofo', cab:'#2a2030', olho:'#ffb400', pele:'#e8483f', roupa:'#e8483f', baixo:'#ffc62e', boca:'presa', extras:['chifres','clava'], ac:'#fff1c9'},

  {id:'lumi',  c:3, nome:'Lumi',     titulo:'Maga do gelo',           frase:'O feitiço favorito dela é picolé.',         hair:'longo', cab:'#c9f3ff', olho:'#1fb6d6', roupa:'#2b4fa3', baixo:'#2b4fa3', saia:2, extras:['chapeu','cajado'], ac:'#7df0ff'},
  {id:'kitsu', c:3, nome:'Kitsu',    titulo:'Raposa de nove caudas',  frase:'Gasta uma hora penteando cada cauda.',      hair:'longo', cab:'#ff7a2f', olho:'#ffb400', roupa:'#fff4e3', baixo:'#d8323c', saia:2, boca:'gato', extras:['orelhaRaposa','caudas'], ac:'#ff7a2f'},
  {id:'ren',   c:3, nome:'Ren',      titulo:'Espadachim da aurora',   frase:'A espada muda de cor com o humor.',         hair:'espetado', cab:'#35d6a8', olho:'#8a4dff', roupa:'#1d2238', baixo:'#1d2238', boca:'serio', extras:['capa','espadas'], ac:'#8a4dff'},

  {id:'astra', c:4, nome:'Astra',    titulo:'Garota mágica',          frase:'A transformação dela dura três minutos.',   hair:'chiquinhas', cab:'#b06bff', olho:'#ff4fa0', roupa:'#ffe9f6', baixo:'#ff6fb5', saia:1, boca:'aberta', extras:['laco','varinha','tiara'], ac:'#ffd23d'},
  {id:'vega',  c:4, nome:'Vega-7',   titulo:'Androide em treinamento',frase:'Erro 404: sentimento encontrado.',          hair:'bob', cab:'#e6edf7', olho:'#00c8ff', roupa:'#f4f7fb', baixo:'#39445c', boca:'serio', extras:['antenas','nucleo'], ac:'#00c8ff'},
  {id:'kaito', c:4, nome:'Kaito',    titulo:'Piloto de robô gigante', frase:'Aperta todos os botões e dá certo.',        hair:'espetado', cab:'#e0342f', olho:'#2b9c5b', roupa:'#f4f4f4', baixo:'#e0542f', extras:['ombreiras','nucleo'], ac:'#ff8a2b'},

  {id:'mochi', c:5, nome:'Mochi',    titulo:'Coelha lunar',           frase:'Faz bolinho de arroz na cratera 12.',       hair:'bob', cab:'#fff1f7', olho:'#e8345a', roupa:'#ffb9d2', baixo:'#ffffff', saia:1, boca:'gato', extras:['orelhaCoelho','martelo'], ac:'#ff8ab5'},
  {id:'tsuki', c:5, nome:'Tsuki',    titulo:'Princesa da Lua',        frase:'Recusou cinco príncipes antes do café.',    hair:'longo', cab:'#1e1a3c', olho:'#8f7bff', roupa:'#6a4fc4', baixo:'#8b6fe0', saia:2, extras:['mangas','tiara','luaCostas'], ac:'#ffe78a'},
  {id:'kuro',  c:5, nome:'Kuro',     titulo:'Vampiro do eclipse',     frase:'Só bebe suco de tomate.',                   hair:'curto', cab:'#dfe3f2', olho:'#e0203f', roupa:'#2a1830', baixo:'#17101f', boca:'presa', extras:['capa','asaMorcego'], ac:'#c3163a'},

  {id:'ryuga', c:6, nome:'Ryuga',    titulo:'Guerreiro dragão',       frase:'Espirra fogo quando tem alergia.',          hair:'espetado', cab:'#1f9b5a', olho:'#ffcf24', roupa:'#c22f2f', baixo:'#2b2436', boca:'presa', extras:['chifres','asaDragao','rabo'], ac:'#1f9b5a'},
  {id:'satu',  c:6, nome:'Satúrnia', titulo:'Rainha dos anéis',       frase:'Usa um planeta inteiro como enfeite.',      hair:'longo', cab:'#ffb27a', olho:'#c0358f', roupa:'#7c2a63', baixo:'#a53b7f', saia:2, extras:['coroa','anel'], ac:'#ffd86b'},
  {id:'titan', c:6, nome:'Titã-X',   titulo:'Robô do fim do mundo',   frase:'Tem medo de borboleta.',                    hair:'nenhum', cab:'#e5e9f2', olho:'#36ffb0', pele:'#e5e9f2', roupa:'#2f57d0', baixo:'#d93838', boca:'robo', extras:['elmo','ombreiras','nucleo','asaMeca'], ac:'#ffd23d'},

  {id:'nova',  c:7, nome:'Nova',     titulo:'Idol das estrelas',      frase:'O último show dela apagou um sol.',         hair:'chiquinhas', cab:'#ff6fd8', olho:'#3fd8ff', roupa:'#2b1a66', baixo:'#55e0ff', saia:1, boca:'aberta', extras:['microfone','estrelas','laco'], ac:'#fff06b'},
  {id:'zen',   c:7, nome:'Mestre Zen',titulo:'Ki infinito',           frase:'Levantou uma galáxia pra achar o chinelo.', hair:'longo', cab:'#f4f4fb', olho:'#3b5bdb', roupa:'#ffffff', baixo:'#3a3f6b', boca:'serio', extras:['barba','orbes','faixa'], ac:'#6fe8ff'},
  {id:'yami',  c:7, nome:'Yami',     titulo:'Devoradora de galáxias', frase:'Só quer um lanchinho. Um só.',              hair:'chiquinhas', cab:'#2a1150', olho:'#ff3df0', pele:'#cdb9ef', roupa:'#1a0b30', baixo:'#4b1f85', saia:2, boca:'presa', extras:['chifres','foice'], ac:'#ff3df0'},

  {id:'truck', c:8, nome:'Caminhão do Destino', titulo:'Levou todo mundo pra cá', frase:'Jura que foi sem querer.', especial:'caminhao', olho:'#2b6fff', cab:'#ffffff', ac:'#2b6fff'},
  {id:'aiko',  c:8, nome:'Aiko',     titulo:'Deusa da reencarnação',  frase:'Errou a papelada e te mandou pra cá.',      hair:'longo', cab:'#ffe07a', olho:'#29b6f6', roupa:'#ffffff', baixo:'#ffffff', saia:2, extras:['halo','asaAnjo','tiara'], ac:'#ffcf33'},
  {id:'ovo',   c:8, nome:'Ovo-sama', titulo:'O ovo original',         frase:'Sempre foi ele quem jogou você.',           especial:'ovo', olho:'#ff3f8e', cab:'#fffbe0', ac:'#ffcf33'}
].map((p,i)=>({...p, rende:[1,2.5,7][i%3]}));
