// Linha do tempo única: tudo nasce do tempo real das palavras narradas (voice/lines.js)
(function () {
  const node = typeof module !== 'undefined' && module.exports;
  const V = node ? require('./voice/lines.js') : globalThis.VOZ;
  const FPS = 30, FORMAT = '9:16', W = 1080, H = 1920;
  const by = Object.fromEntries(V.lines.map((l) => [l.id, l]));
  const w = (id, i = 0) => { const L = by[id].words; return L[i < 0 ? L.length + i : i][1]; };
  const s = (id) => by[id].t0, e = (id) => by[id].t1;
  const DURATION = Math.ceil(V.end * FPS) / FPS;
  const cuts = [
    ['venceu', 0], ['aperta', s('a2') - 0.1], ['sobe', s('a3') - 0.12], ['numero', w('a3b', 0) - 0.14], ['treze', s('a4') - 0.1],
    ['abre', s('a5') - 0.15], ['fone', s('a6') - 0.1], ['tv', w('a6', 3) - 0.08], ['relogios', w('a6', 6) - 0.08],
    ['chao', s('a7') - 0.12], ['pe', w('a7', 5) - 0.1], ['portanina', s('a9') - 0.18], ['rosna', s('a10') - 0.1], ['abrir', s('a10b') - 0.08],
    ['zelador', s('a11') - 0.28], ['compara', w('a11', 3) - 0.08], ['zfala', s('z1') - 0.08], ['cinco', s('a12') - 0.06], ['relogio', s('z2') - 0.06],
    ['lembra', s('a13') - 0.2], ['desce', w('a13', 8) - 0.1], ['janela', s('a14') - 0.15], ['vulto', w('a14', 5) - 0.08],
    ['dupla', s('m1') - 0.95], ['vez', s('m2') - 0.15], ['fecha', s('a15') - 0.15], ['escolha', s('a16') - 0.12],
  ].map(([id, t]) => ({ id, t }));
  cuts.forEach((c, i) => { c.end = i + 1 < cuts.length ? cuts[i + 1].t : DURATION; });
  const cut = Object.fromEntries(cuts.map((c) => [c.id, c]));
  const ev = {
    A0: w('a1', 3), press: w('a2', 4), n10: w('a3b', 0), n11: w('a3b', 1), n12: w('a3b', 2), n13: e('a4') + 0.04,
    abre: w('a5', 2) - 0.1, tag1985: w('a5b', 6), pegadas: [0, 1, 2, 3].map((i) => w('a7', 2) + i * 0.2),
    bota: w('a7', 7), pisa: w('a7', 11), serviu: s('a8'), saem: [0, 1, 2, 3, 4, 5].map((i) => s('a9') + i * (w('a9', 5) - s('a9')) / 5), nome: w('a9', 9),
    rosna: w('a10', 2), abrir: w('a10b', 1), zelador: cut.zelador.t, hoje: w('a11', 7), cinco: w('z1', 6), anos41: w('a12', 3), h313: w('z2', 7),
    morava: w('a13', 5), fechaFlash: w('a13', 9), esquecer: w('a13', 13), acena: w('a14', 7), dupla: s('m1') - 0.32, vez: s('m2'),
    fecha: w('a15', 5), A: s('a17'), B: s('a18'), comenta: s('a19'), cap3: e('a20') - 0.1,
  };
  const markers = { press: { t: ev.press, sync: 'v' }, treze: { t: ev.n13, sync: 'v' }, zelador: { t: ev.zelador, sync: 'v' }, cinco: { t: cut.cinco.t, sync: 'v' }, dupla: { t: ev.dupla, sync: 'av' }, A: ev.A, B: ev.B, fim: DURATION - 0.6 };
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
