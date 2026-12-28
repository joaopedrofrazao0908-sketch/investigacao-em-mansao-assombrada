# Evolução do Monstro (jogo para Roblox)

Comece como uma Gosminha e evolua até virar um Titã Primordial.

![Criaturas do jogo](previa.png)

## Como abrir

1. Instale o [Roblox Studio](https://create.roblox.com/) no computador (é grátis).
2. Baixe o arquivo **`EvolucaoDoMonstro.rbxlx`** e abra com dois cliques.
3. Aperte **Play** (F5). O mapa aparece quando o jogo começa, porque é construído por código.

**Testar a arena sozinho:** na aba de teste do Studio, inicie um servidor local com 2 jogadores e clique em "Arena" nas duas janelas.

**Publicar:** Arquivo > Publicar no Roblox. **Para o progresso ser salvo ao testar no Studio**, publique e depois ligue
Configurações do jogo > Segurança > "Permitir que o Studio acesse serviços de API". No jogo publicado, o salvamento já funciona.

## Controles

| Ação | Computador | Forma necessária |
|---|---|---|
| Mordida | Clique (pode segurar) | 1 |
| Investida | Q | 2 |
| Pisão | E | 3 |
| Disparo do elemento | R | 4 |
| Rugido (atordoa e cura) | F | 5 |
| Cataclismo | X | 7 |

No celular, toque nos botões da parte de baixo da tela. Também funciona com controle.

## O que tem no jogo

- **18 formas**: 3 iniciais e 3 linhagens (Fogo queima, Gelo deixa lento, Sombra rouba vida) com 5 formas cada.
- **6 mundos**, 18 tipos de criatura e **6 chefões** com ataques avisados por círculos vermelhos no chão: saia de cima!
- **Arena** de 2 a 8 jogadores, com forças equilibradas, troféus e placar.
- **Renascimento** no nível 80, depois do último chefão: recomeça com +25% para sempre.

## Como personalizar

Quase tudo fica em `Config` (no Studio: ReplicatedStorage > Compartilhado > Config): nomes, cores, tamanhos, níveis,
habilidades, mundos e regras da arena. A dificuldade fica em `Formulas`, ao lado.

## Para programadores

- Gerar o arquivo de novo: `rojo build -o EvolucaoDoMonstro.rbxlx`
- Testes: `python3 testes/rodar.py <luau> <globalTypes.d.luau>`. Eles executam o código num simulador simplificado, sem física nem gráficos reais.
