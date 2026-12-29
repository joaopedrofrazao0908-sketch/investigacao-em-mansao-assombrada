#!/usr/bin/env python3
"""Roda o jogo no simulador.
Uso: rodar.py <luau> <globalTypes.d.luau> [cenario.luau]
  luau: https://github.com/luau-lang/luau/releases
  globalTypes.d.luau: https://github.com/JohnnyMorganz/luau-lsp (scripts/)"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
aqui = Path(__file__).parent
fonte = aqui.parent / "src"
luau, tipos = sys.argv[1:3]
cenario = Path(sys.argv[3]) if len(sys.argv) > 3 else aqui / "cenario.luau"

api, atual = {}, None
for linha in open(tipos, encoding="utf8"):
    m = re.match(r"declare extern type (\w+)(?: extends (\w+))? with", linha)
    if m:
        atual = m[1]; api[atual] = (m[2], [])
    elif atual:
        m = re.match(r"\s+(?:read )?(\w+): ", linha)
        if m: api[atual][1].append(m[1])
manter = set()
for c in api:
    p, cadeia = c, []
    while p in api: cadeia.append(p); p = api[p][0]
    if "Instance" in cadeia: manter |= set(cadeia)
tabela = "{" + ",".join(f'["{c}"]={{pai={chr(34)+api[c][0]+chr(34) if api[c][0] else "nil"},p={{' + ",".join(f'["{x}"]=true' for x in api[c][1]) + "}}" for c in sorted(manter)) + "}"

nomes = ["game","workspace","Vector3","Vector2","CFrame","Color3","UDim2","UDim","Enum","Font","ColorSequenceKeypoint","Random","task","os","Instance","ColorSequence","NumberSequence","NumberSequenceKeypoint","NumberRange","TweenInfo","Region3","warn"]
s = "local Sim = (function()\n" + (aqui/"simulador.luau").read_text("utf8").replace("__API__", tabela) + "\nreturn Sim end)()\n"
s += "local FONTES = {}\n"
for f in sorted(fonte.rglob("*.luau")):
    chave = str(f.relative_to(fonte))[:-5]
    s += f'FONTES["{chave}"] = function(script, require, {", ".join(nomes)})\n{f.read_text("utf8")}\nend\n'
s += """
local prontos = {}
local requerer
local function no(caminho) -- imita script.Parent.X
	return setmetatable({ caminho = caminho }, { __index = function(t, k)
		if k == "Parent" then return no((caminho:match("^(.*)/[^/]+$"))) end
		if k == "WaitForChild" then return function(_, n) return no(caminho .. "/" .. n) end end
		return no(caminho .. "/" .. k)
	end })
end
local function executar(c)
	local a = Sim.ambiente
	return FONTES[c](no(c), function(x) return requerer(x.caminho) end, """ + ", ".join("a." + n for n in nomes) + """)
end
requerer = function(c) if prontos[c] == nil then prontos[c] = executar(c) end return prontos[c] end
rawset(Sim.servico("ReplicatedStorage"), "Compartilhado", no("compartilhado"))
"""
partes = ["mira", "jogar", "progresso", "defesas", "salvar", "tutorial", "animacao", "loja", "dono", "qualidade", "eventos"] if len(sys.argv) <= 3 else ["x"]
if os.environ.get("PARTES"): partes = os.environ["PARTES"].split() # roda só algumas partes
codigo = cenario.read_text("utf8")
def rodar(parte):
    with tempfile.TemporaryDirectory() as d:
        p = Path(d) / "tudo.luau"
        p.write_text(f'{s}local PARTE = "{parte}"\n;(function()\n{codigo}\nend)()\n', "utf8")
        return subprocess.run([luau, "-O2", str(p)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
with ThreadPoolExecutor(os.cpu_count()) as grupo:
    fim = list(grupo.map(rodar, partes))
for parte, r in zip(partes, fim):
    print(f"\n=== {parte}: {'OK' if r.returncode == 0 else 'FALHOU'}\n{r.stdout}")
sys.exit(any(r.returncode for r in fim))
