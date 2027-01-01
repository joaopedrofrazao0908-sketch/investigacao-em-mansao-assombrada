# Cinco personagens de anime em 3D

Personagens originais, modelados por código no Blender: **Orven** (o astrônomo), **Dravan** (o espadachim do corvo), **Kaena** (a caçadora do cânion), **Lázaro** (o conde de açafrão) e **Sivela** (a soberana da geleira).

## Arquivos de cada personagem

| Arquivo | Para quê |
| --- | --- |
| `nome.blend` | Blender, com texturas dentro |
| `nome.fbx` | Blender, Unity, Unreal |
| `obj/nome.obj` | qualquer programa 3D (as texturas ficam na mesma pasta) |
| `nome_roblox.fbx` | Roblox Studio: até 19 mil triângulos e uma textura por peça |
| `nome_corpo.png`, `_rosto.png`, `_costas.png` | renders em 1600 x 2400 |

No repositório ficam os renders, as versões para Roblox e a galeria. Os demais são refeitos com o comando abaixo.

## Roblox Studio

1. Abra a aba Avatar ou Início e clique em **Importar 3D** (3D Importer).
2. Escolha `nome_roblox.fbx` e confira a altura na prévia. O modelo está em metros (cerca de 1,9 m); ajuste a escala se ele sair pequeno ou grande.
3. Importe. Cada personagem vira um Model com 30 a 40 MeshParts.

São estatuetas em pose fixa: não têm esqueleto nem animação.

## Refazer ou mudar

```bash
pip install bpy pillow numpy
python gerar.py orven
```

`personagens.py` tem as cores, roupas e cabelos de cada um; `base.py`, as ferramentas de modelagem. `galeria/index.html` precisa de um servidor local para abrir (`python -m http.server`).
