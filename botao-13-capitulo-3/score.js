// Linha do tempo única: tudo nasce do tempo real das palavras narradas (voice/lines.js)
(function () {
  const node = typeof module !== 'undefined' && module.exports;
  const V = node ? require('./voice/lines.js') : globalThis.VOZ;
  const FPS = 30, FORMAT = '9:16', W = 1080, H = 1920;
  const by = Object.fromEntries(V.lines.map((l) => [l.id, l]));
  const w = (id, i = 0) => { const L = by[id].words; return L[i < 0 ? L.length + i : i][1]; };
  const s = (id) => by[id].t0, e = (id) => by[id].t1;
  const DURATION = Math.ceil(V.end * FPS) / FPS;
  const luz = e('b7') + 0.14; // as mãos se tocam no silêncio depois de "segurou"
  const cuts = [
    ['ficou', 0], ['quem', s('b2') - 0.14], ['sou', s('d1') - 0.42], ['esqueceu', s('d2') - 0.1],
    ['desceu', s('b3') - 0.16], ['lembr', s('b4') - 0.12], ['sozinha', w('b4', 9) - 0.14], ['acena', s('d3') - 0.14],
    ['assusta', s('b5') - 0.14], ['voltasse', w('b5', 5) - 0.1], ['mao', s('b6') - 0.14], ['cor', luz], ['anda', s('b8') - 0.14],
    ['zgrita', s('z1') - 0.34], ['papel', s('b9') - 0.08], ['tvoff', w('b9', 5) - 0.06], ['racha', w('b9', 8) - 0.06],
    ['corre', s('b10') - 0.1], ['olha', s('b11') - 0.12], ['placa', s('b12') - 0.12], ['tres', s('b13') - 0.14],
    ['zfica', s('z2') - 0.16], ['deq', s('d4') - 0.14], ['escolha', s('b14') - 0.14],
  ].map(([id, t]) => ({ id, t }));
  cuts.forEach((c, i) => { c.end = i + 1 < cuts.length ? cuts[i + 1].t : DURATION; });
  const cut = Object.fromEntries(cuts.map((c) => [c.id, c]));
  const ev = {
    B0: w('b1', 1), fiquei: w('b1', 3), sou: cut.sou.t, a1985: w('b3', 1), desci: w('b3', 3), fotos: [0, 1, 2, 3].map((i) => w('b4', 3) + i * 0.27),
    estende: w('b6', 2), segura: w('b7', 2), luz, tic: w('b8', 3), h314: w('b8', 5), grito: cut.zgrita.t, corre: w('z1', 1), descola: w('b9', 3), apaga: w('b9', 7), racha: w('b9', 10),
    eu: w('b10', 3), ela: w('b10', 4), zel: w('b10', 6), pastel: w('b10', 9), duas: w('b12', 2), n1: w('b13', 1), n2: w('b13', 2), n3: w('b13', 3), colo: e('b13') + 0.02,
    A: s('b15'), B: s('b16'), comenta: s('b17'), cap4: e('b17') - 0.1,
  };
  const markers = { sou: { t: ev.sou, sync: 'av' }, luz: { t: ev.luz, sync: 'av' }, grito: { t: ev.grito, sync: 'av' }, racha: { t: cut.racha.t, sync: 'v' }, A: ev.A, B: ev.B, fim: DURATION - 0.6 };
  // legendas: grupos curtos, palavra ativa em amarelo
  const caps = [];
  for (const l of V.lines) {
    let g = [];
    const push = () => { if (g.length) caps.push({ t: g[0][1] - 0.04, words: g, who: l.who }); g = []; };
    for (const x of l.words) {
      if (g.length && (g.map((q) => q[0]).join(' ') + ' ' + x[0]).length > 17) push();
      g.push(x);
      if (/[.,!?:]$/.test(x[0])) push();
    }
    push();
  }
  caps.forEach((c, i) => { const end = c.words[c.words.length - 1][2]; c.end = Math.min(end + 0.45, i + 1 < caps.length ? caps[i + 1].t : DURATION); });
  const mouth = (t, who) => { for (const l of V.lines) if (l.who === who && t >= l.t0 && t < l.t1) return Math.min(1, (l.env[Math.floor((t - l.t0) * 30)] || 0) * 4.2); return 0; };
  const SCORE = { FPS, FORMAT, W, H, DURATION, lines: V.lines, by, w, s, e, cuts, cut, ev, markers, caps, mouth, subtitles: [] };
  if (node) module.exports = SCORE; else globalThis.SCORE = SCORE;
})();
