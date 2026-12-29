"""Confere se o EvoluaSeuGolfe.rbxlx abre: XML perfeito e todos os scripts iguais aos da pasta src."""
import glob, os, sys, xml.etree.ElementTree as E

pasta = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
raiz = E.parse(sys.argv[1] if len(sys.argv) > 1 else os.path.join(pasta, "EvoluaSeuGolfe.rbxlx")).getroot()
dentro = sorted(p.text or "" for p in raiz.iter() if p.get("name") == "Source")
fora = sorted(open(f, encoding="utf8").read() for f in glob.glob(os.path.join(pasta, "src/**/*.luau"), recursive=True))
assert raiz.tag == "roblox", "não é um arquivo do Roblox"
assert all("]]>" not in t for t in fora), "um script tem a sequência que quebra o arquivo"
assert dentro == fora, f"scripts diferentes: {len(dentro)} no arquivo, {len(fora)} na pasta"
print(f"arquivo: {len(dentro)} scripts, tudo certo")
