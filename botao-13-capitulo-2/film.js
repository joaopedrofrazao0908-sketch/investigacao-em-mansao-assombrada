(function () {
  const S = globalThis.SCORE, C = globalThis.C, { W, H, ev, cut } = S, { cl, ease, out, pop, lerp, INK } = C;
  const talk = (t, w = 'nina') => S.mouth(t, w);
  const cam = (c, z, x, y, fn) => { z = Math.max(1, z); x = Math.max(W / 2 / z, Math.min(W - W / 2 / z, x)); y = Math.max(H / 2 / z, Math.min(H - H / 2 / z, y)); c.save(); c.translate(W / 2, H / 2); c.scale(z, z); c.translate(-x, -y); fn(); c.restore(); };
  const shake = (t, t0, a = 26, d = .35) => { const k = cl(1 - (t - t0) / d); return t < t0 ? [0, 0] : [Math.sin(t * 91) * a * k, Math.cos(t * 77) * a * k]; };
  const cache = new Map();
  // fundo caro (ou desfocado) desenhado uma vez só
  const still = (c, key, fn, blur = 0) => { const k = key + G.scale; let v = cache.get(k); if (!v) { const s = G.scale; v = G.makeCanvas(Math.round(W * s), Math.round(H * s)); const a = G.makeCanvas(v.width, v.height), x = a.getContext('2d'); x.scale(s, s); fn(x); const y = v.getContext('2d'); if (blur) { y.filter = `blur(${blur * s}px)`; y.drawImage(a, 0, 0); y.filter = 'none'; } y.drawImage(a, 0, 0); if (blur) { y.filter = `blur(${blur * s}px)`; y.drawImage(a, 0, 0); } cache.set(k, v); } c.drawImage(v, 0, 0, W, H); };
  const rays = (c, x, y, a, b, t) => { c.fillStyle = a; c.fillRect(-300, -300, W + 600, H + 600); for (let i = 0; i < 16; i++) { const q = i / 16 * Math.PI * 2 + t * .35; C.poly(c, [[x, y], [x + Math.cos(q) * 2400, y + Math.sin(q) * 2400], [x + Math.cos(q + .2) * 2400, y + Math.sin(q + .2) * 2400]], b, 0); } };
  const night = (c, a) => { c.fillStyle = `rgba(18,22,70,${a})`; c.fillRect(-400, -400, W + 800, H + 800); };
  const sepia = (c) => { c.save(); c.globalCompositeOperation = 'color'; c.fillStyle = '#b98d4a'; c.fillRect(-400, -400, W + 800, H + 800); c.globalCompositeOperation = 'soft-light'; c.fillStyle = 'rgba(255,226,150,.55)'; c.fillRect(-400, -400, W + 800, H + 800); c.restore(); };
  const clock = (c, x, y, s, str) => C.at(c, x, y, s, 0, () => { C.rr(c, -130, -62, 260, 124, 18, '#14162b', 8); C.text(c, str, 0, 6, 82, { fill: '#ff5a4d', stroke: null, w: 900 }); });
  const lustre = (c, x, on = 1) => { C.line(c, [[x, 0], [x, 120]], 7); C.poly(c, [[x - 60, 190], [x - 34, 118], [x + 34, 118], [x + 60, 190]], '#ffcf33'); if (on) C.glow(c, x, 200, 420, 'rgba(255,220,140,.75)', on); };

  // ---------- cenas ----------
  const poeira = (c, t, n = 26, col = 'rgba(255,225,150,.75)') => { for (let i = 0; i < n; i++) C.circ(c, (U.hash(i, 21) * W + Math.sin(t * .7 + i) * 40 + W) % W, (U.hash(i, 22) * H - t * (18 + U.hash(i, 23) * 30) + H * 9) % H, 3 + U.hash(i, 24) * 5, col, 0); };
  const visor = (c, x, y, s, str, seta = 1, t = 0) => C.at(c, x, y, s, 0, () => { C.rr(c, -230, -110, 460, 220, 26, '#1a1d33', 11); C.glow(c, 0, 0, 260, 'rgba(255,60,50,.7)', .55); C.text(c, str, seta ? 45 : 0, 8, 170, { fill: '#ff5a4d', stroke: null, w: 900 }); if (seta) { const q = (t * 2) % 1; c.globalAlpha = 1 - q * .6; C.poly(c, [[-190, 20 - q * 24], [-145, -50 - q * 24], [-100, 20 - q * 24]], '#ff5a4d', 0); c.globalAlpha = 1; } });
  const quarto = (x) => { C.corredor85(x, W, H, { a: '#7d9a4a', b: '#5f7c36', d: '#cfd68a', floor: '#6d3f2a' }); C.rr(x, 60, 520, 250, 300, 10, '#fff2d6', 10, '#8a4b2a'); C.circ(x, 185, 640, 56, '#f0a04b', 6); C.poly(x, [[80, 800], [150, 700], [215, 800]], '#5f7c36', 6); };
  const olhos = (c, x, y, s, t, k = 1) => { for (const q of [-1, 1]) { C.ell(c, x + q * 62 * s, y, 50 * s, 55 * s * k, '#eef9ff', 0); C.circ(c, x + q * 62 * s, y, 30 * s * Math.min(1, k), '#8fd3ff', 0); C.circ(c, x + q * 62 * s, y, 13 * s * Math.min(1, k), '#0b1030', 0); } };
  // silhueta de maria-chiquinha acenando
  const vulto = (c, x, y, s, t, olho = 1) => C.at(c, x, y, s, 0, () => { const S0 = '#140a22'; C.circ(c, 0, 0, 120, S0, 0); for (const q of [-1, 1]) C.circ(c, q * 138, -62, 74, S0, 0); C.poly(c, [[-90, 100], [90, 100], [150, 520], [-150, 520]], S0, 0); const w = Math.sin(t * 7) * 46; C.line(c, [[80, 170], [190, 90], [200 + w, -120]], 52, S0); C.circ(c, 202 + w, -140, 36, S0, 0); if (olho) { C.ell(c, -44, 4, 22, 26 * olho, '#e8f8ff', 0); C.ell(c, 44, 4, 22, 26 * olho, '#e8f8ff', 0); } });
  const pegChao = (c, x, y, s, rot, flip) => { c.save(); c.translate(x, y); c.scale(1, .5); c.rotate(rot); C.sola(c, 0, 0, s, '#8fd3ff', '#4e8fc7', { flip }); c.restore(); };
  const branco = (c, u, k = .85) => { if (u >= 0 && u < .12) { c.fillStyle = `rgba(255,255,255,${k - u * 7})`; c.fillRect(0, 0, W, H); } };

  const scenes = {
    venceu(c, t, u) {
      rays(c, 540, 820, '#a3203a', '#c22d49', t); const k = pop(u * 5 + .35), b = pop((t - ev.A0 + .05) * 6);
      C.at(c, 540, 590, .9 * k * (1 + .03 * Math.sin(t * 9)) * (1 + .12 * (t > ev.A0) * (1 - cl((t - ev.A0) * 4))), Math.sin(t * 5) * .03, () => { C.circ(c, 14, 20, 268, 'rgba(10,12,30,.4)', 0); C.circ(c, 0, 0, 262, '#e63946', 14); C.circ(c, 0, 0, 224, null, 10, '#fff'); C.text(c, 'A', 0, 22, 370, { stroke: null, w: 900 }); });
      C.toon(c, 'nina', { x: 390, y: 1810, s: 1.16, t, talk: talk(t), brow: 'worry', mouth: 'wavy', look: [.25, -.8], sweat: 1, armL: [-60, 170], armR: [70, 180] }); C.dog(c, { x: 830, y: 1820, s: .95, t, flip: 1, look: [.3, -.9] });
      if (b > 0) C.tag(c, 'VENCEU!', 745, 850, 100, (t - ev.A0 + .05) * 4, { rot: -.09 });
      C.tag(c, 'CAPÍTULO 2', 540, 285, 66, u * 5 + .5, { fill: '#fff', rot: -.03 });
    },
    aperta(c, t, u, d) {
      const p = cl((t - ev.press) / .12), on = t >= ev.press, [a, b] = shake(t, ev.press, 30, .5); c.save(); c.translate(a, b);
      cam(c, 1 + ease(u / d) * .18, 540, 900, () => { still(c, 'bgdedo', (x) => C.interior(x, W, H, 'rgba(15,18,60,.35)'), 10); C.painel(c, 540, 1130, 1.75, { tape: 0, glow: on ? 1 : .35 + .2 * Math.sin(t * 9), press: p });
        const k = ease(cl((t - cut.aperta.t) / (ev.press - cut.aperta.t))), fx = lerp(1250, 690, k), fy = lerp(1550, 610, k) + Math.sin(t * 40) * 5 * (1 - p); const q = () => { c.beginPath(); c.moveTo(1240, 1750); c.quadraticCurveTo(fx + 260, fy + 420, fx + 70, fy + 60); c.lineCap = 'round'; };
        q(); c.lineWidth = 164; c.strokeStyle = INK; c.stroke(); q(); c.lineWidth = 146; c.strokeStyle = '#ffc62e'; c.stroke(); C.line(c, [[fx + 60, fy + 50], [fx - 66, fy - 34]], 66); C.circ(c, fx + 60, fy + 56, 84, '#a9693f', 8); C.line(c, [[fx + 40, fy + 36], [fx - 66, fy - 34]], 51, '#a9693f'); for (const i of [0, 1, 2]) C.line(c, [[fx + 14 + i * 26, fy + 84 + i * 9], [fx + 50 + i * 22, fy + 60 + i * 6]], 7, '#7a4527'); });
      if (on) { const r = cl((t - ev.press) / .6); c.globalAlpha = 1 - r; C.circ(c, 540, 530, 180 + r * 900, null, 26, '#ff8a7a'); c.globalAlpha = 1; c.fillStyle = `rgba(255,30,50,${.3 * (1 - r) + .1})`; c.fillRect(-60, -60, W + 120, H + 120); }
      c.restore(); if (on) C.text(c, 'CLIQUE!', 375, 1210, 150, { fill: '#ffcf33', w: 900, rot: -.1, s: pop((t - ev.press) * 7) });
    },
    sobe(c, t, u, d) {
      const n = Math.min(9, 4 + Math.floor(u / d * 6)), j = Math.sin(t * 47) * 5;
      c.save(); c.translate(j, Math.cos(t * 39) * 5); still(c, 'bgsobe', (x) => C.interior(x, W, H, 'rgba(60,20,60,.28)')); c.save(); c.beginPath(); c.rect(174, 234, W - 348, 712); c.clip(); for (let i = 0; i < 4; i++) { const y = ((u * 1500 + i * 420) % 1680) - 400; c.fillStyle = 'rgba(255,240,190,.5)'; c.fillRect(0, y, W, 110); } c.restore();
      visor(c, 540, 390, .95, String(n), 1, t); C.toon(c, 'nina', { x: 370, y: 1740, s: 1.24, t, look: [.2, -1], brow: 'worry', mouth: 'wavy', talk: talk(t), sweat: 1, armR: [225, 120], hold: (x, top) => C.lanterna(x, 270, top + 110, -1.1, 1, 520) }); C.dog(c, { x: 820, y: 1760, s: 1, t, flip: 1, look: [0, -1], scared: 1 }); c.restore();
      for (let i = 0; i < 6; i++) { const y = ((t * 2600 + i * 400) % 2400) - 300; C.line(c, [[i % 2 ? 40 : 1040, y], [i % 2 ? 40 : 1040, y + 200]], 12, 'rgba(255,255,255,.65)'); }
    },
    numero(c, t, u) {
      const n = t >= ev.n12 ? 12 : t >= ev.n11 ? 11 : 10, q = t - ev['n' + n], p = 1 + .16 * (1 - cl(q * 5)); c.fillStyle = '#12142a'; c.fillRect(0, 0, W, H);
      for (let i = 0; i < 9; i++) { const y = ((t * 1900 + i * 260) % 2340) - 260; c.fillStyle = 'rgba(90,100,170,.22)'; c.fillRect(0, y, W, 90); }
      visor(c, 540, 700, 1.95 * p, String(n), 1, t); for (const [i, k] of [[0, 10], [1, 11], [2, 12]]) C.circ(c, 400 + i * 140, 1080, 42, n >= k ? '#ffcf33' : '#3b4080', 9);
    },
    treze(c, t, u, d) {
      const on = t >= ev.n13, [a, b] = shake(t, ev.n13, 44, .55); c.save(); c.translate(a, b);
      if (on) rays(c, 540, 700, '#5a0f24', '#8c1f30', t * 1.5); else { c.fillStyle = '#12142a'; c.fillRect(-60, -60, W + 120, H + 120); }
      const f = !on && Math.floor(t * 22) % 3 === 0; visor(c, 540, 700, (on ? 2.05 + .1 * (1 - cl((t - ev.n13) * 4)) : 1.95) + u * .03, on ? '13' : f ? '--' : '12', on ? 0 : 1, t); if (on) C.glow(c, 540, 700, 900, 'rgba(255,40,60,.9)', .6 + .2 * Math.sin(t * 14)); c.restore(); if (on) branco(c, t - ev.n13, .7);
      if (on) { C.toon(c, 'nina', { x: 340, y: 1790, s: 1, t, look: [.3, -1], mouth: 'o', brow: 'up', big: 1.15, blink: 0, armL: [-110, 30], armR: [110, 30], armsTop: 1, noShadow: 1 }); C.dog(c, { x: 800, y: 1800, s: .95, t, flip: 1, scared: 1, look: [0, -1] }); }
    },
    abre(c, t, u, d) {
      const op = ease((t - ev.abre + .15) / .75), z = lerp(1, 1.22, ease(u / d));
      cam(c, z, 540, 860, () => {
        still(c, 'c85', (x) => { C.corredor85(x, W, H); C.porta(x, 200, 1420, .82, { n: '131', cor: '#2f7f78' }); C.porta(x, 880, 1420, .82, { n: '132', cor: '#2f7f78' }); C.rr(x, 455, 720, 170, 230, 10, '#fff2d6', 9, '#8a4b2a'); C.circ(x, 540, 830, 54, '#e8622c', 6); C.luminaria85(x, 540, .9); C.rr(x, 470, 1235, 140, 180, 12, '#b9612e'); for (const a of [-80, -30, 30, 85]) C.line(x, [[540, 1235], [540 + a, 1060 + Math.abs(a)]], 24, '#3f8f5b'); });
        poeira(c, t); C.glow(c, 540, 900, 900, 'rgba(255,200,110,.6)', .5);
        const o = op * 560; for (const s of [-1, 1]) { const x0 = s < 0 ? -20 - o : 540 + o; C.rr(c, x0, -20, 560, H + 40, 0, '#93a0ba', 10); C.rr(c, x0 + 90, 130, 380, 1500, 18, '#a9b5cc', 7); }
        if (op < 1) { c.globalAlpha = 1 - op * .3; C.line(c, [[540 - o, 0], [540 - o, H]], 12, '#ffe7a8'); C.line(c, [[540 + o, 0], [540 + o, H]], 12, '#ffe7a8'); c.globalAlpha = 1; }
      });
      C.toon(c, 'nina', { x: 330, y: 1900, s: 1.02, t, back: 1, armL: [-190, 60], armR: [190, 60] }); C.dog(c, { x: 790, y: 1880, s: .92, t, flip: 1, look: [.5, -.8] });
      if (t > ev.tag1985 - .05) { C.tag(c, '1985', 540, 470, 210, (t - ev.tag1985 + .05) * 4, { rot: -.06 }); }
    },
    fone(c, t, u) { still(c, 'papelA', (x) => C.papel(x, W, H, '#2f8f86', '#226b66', '#f0c56a')); C.rr(c, -30, 1120, W + 60, 900, 0, '#8a4b2a', 10); C.line(c, [[0, 1180], [W, 1180]], 8, '#6d381e'); C.ell(c, 540, 1135, 400, 46, '#fff2d6', 8); C.telefone(c, 540, 850, lerp(1.34, 1.44, u), t); },
    tv(c, t, u) { still(c, 'papelB', (x) => { C.papel(x, W, H); x.fillStyle = '#7b2f2a'; x.fillRect(0, 1330, W, 700); C.line(x, [[0, 1330], [W, 1330]], 9); }); C.glow(c, 540, 850, 760, 'rgba(160,230,240,.8)', .5); C.tv(c, 540, 930, lerp(1.14, 1.2, u), t, () => { vulto(c, -95, 40, .8, t, 1); }); },
    relogios(c, t, u, d) {
      cam(c, lerp(1, 1.18, ease(u / d)), 540, 800, () => { still(c, 'papelC', (x) => C.papel(x, W, H, '#6b4a8a', '#553872', '#e0a33e')); [[250, 470, 150, '#e63946'], [800, 400, 185, '#2a9d8f'], [540, 830, 235, '#ffcf33'], [190, 1120, 165, '#4e79a7'], [880, 1130, 170, '#e8622c'], [860, 720, 95, '#ff6b9a'], [170, 780, 95, '#8fc99a']].forEach(([x, y, r, k], i) => C.relogio(c, x, y, r * pop(u * 5 - i * .22 + .4), t, k)); });
      if (t > S.w('a6', 12)) C.tag(c, '3:13', 540, 1270, 130, (t - S.w('a6', 12)) * 5, { fill: '#e63946', col: '#fff', rot: -.05 });
    },
    chao(c, t, u, d) {
      cam(c, lerp(1, 1.1, ease(u / d)), 540, 1100, () => { still(c, 'c85b', (x) => { C.corredor85(x, W, H, { fy: 1150 }); C.porta(x, 830, 1150, .78, { n: '131', cor: '#2f7f78' }); C.luminaria85(x, 400, .7); });
        ev.pegadas.forEach((q, i) => { if (t > q) pegChao(c, 985 - i * 165, 1270 + (i % 2) * 95, .62 * lerp(1.6, 1, out((t - q) * 7)), -1.45, i % 2); });
        C.toon(c, 'nina', { x: 240, y: 1600, s: 1.16, t, look: [.8, .9], brow: 'up', mouth: 'o', talk: talk(t), tilt: .1, armR: [225, 120], hold: (x, top) => C.lanterna(x, 265, top + 125, .1, 1, 640) }); C.dog(c, { x: 850, y: 1830, s: .88, t, flip: 1, look: [.2, -.9] }); });
    },
    pe(c, t, u, d) {
      const tira = ease((t - ev.bota + .25) / .4), k = ease((t - S.w('a7', 9) + .1) / (ev.pisa - S.w('a7', 9))), ok = t >= ev.serviu, z = 1 + .1 * ease((t - ev.pisa) / 1.6);
      cam(c, z, 540, 840, () => {
        still(c, 'tapete', (x) => { x.fillStyle = '#7b2f2a'; x.fillRect(0, 0, W, H); for (let j = 0; j < 9; j++) for (let i = 0; i < 5; i++) { const a = i * 270, b = j * 240; C.poly(x, [[a, b - 110], [a + 120, b], [a, b + 110], [a - 120, b]], j % 2 ? '#a8453a' : '#913a33', 7, '#5a1f20'); C.poly(x, [[a, b - 46], [a + 50, b], [a, b + 46], [a - 50, b]], '#e0a33e', 0); } });
        C.glow(c, 540, 800, 760, 'rgba(255,240,190,.7)', .45);
        C.sola(c, 335, 560, 1.9, '#8fd3ff', '#4e8fc7', { flip: 1, a: .8 }); C.sola(c, 620, 860, 2.15, '#8fd3ff', '#4e8fc7');
        // bota largada
        const bx = lerp(620, 250, tira), by = lerp(1700, 1290, tira); C.at(c, bx, by, 1, -.5 * tira, () => { C.ell(c, 0, 0, 120, 210, '#e63946', 10); C.ell(c, 0, 70, 84, 96, '#8f1f2c', 8); C.ell(c, 0, -120, 66, 40, '#ff7a7a', 0); });
        const fy = lerp(2150, 860, k); if (k > 0) { C.at(c, 620, fy, 1, 0, () => { C.line(c, [[0, 330], [10, 1400]], 236); C.line(c, [[0, 330], [10, 1400]], 218, '#a9693f'); C.line(c, [[4, 820], [10, 1400]], 290); C.line(c, [[4, 820], [10, 1400]], 270, '#2a9d8f'); }); C.sola(c, 620, fy, 2.15, '#a9693f', INK, { unhas: 1 }); C.line(c, [[620, fy + 250], [622, fy + 420]], 190, '#a9693f'); }
        if (t > ev.pisa) { const q = cl((t - ev.pisa) / .7); c.globalAlpha = 1 - q; C.ell(c, 620, 860, 240 + q * 330, 420 + q * 300, null, 14, '#8fd3ff'); for (let i = 0; i < 9; i++) { const a = i / 9 * 6.28; C.circ(c, 620 + Math.cos(a) * (220 + q * 330), 860 + Math.sin(a) * (380 + q * 260), 16 * (1 - q) + 4, '#8fd3ff', 5); } c.globalAlpha = 1; }
      });
      if (ok) C.tag(c, 'SERVIU!', 410, 330, 120, (t - ev.serviu) * 5, { rot: -.1 });
    },
    portanina(c, t, u, d) {
      cam(c, lerp(1, 1.34, ease(u / d)), 540, 700, () => { still(c, 'pers85', (x) => { x.save(); C.papel(x, W, H, '#c77a3a', '#a5542a', '#e6b55f'); x.restore(); C.poly(x, [[0, 0], [W, 0], [740, 420], [340, 420]], '#6a3a24'); C.poly(x, [[0, H], [W, H], [740, 1050], [340, 1050]], '#7a4a30'); C.poly(x, [[190, H], [890, H], [630, 1050], [450, 1050]], '#a8453a'); C.rr(x, 340, 420, 400, 630, 0, '#d98a43'); C.line(x, [[0, 0], [340, 420]], 9); C.line(x, [[W, 0], [740, 420]], 9); C.porta(x, 540, 1050, .66, { n: '13', nome: 'NINA', cor: '#c0653f' }); C.rr(x, 60, 560, 130, 310, 8, '#2f7f78'); C.rr(x, 890, 560, 130, 310, 8, '#2f7f78'); });
        ev.saem.forEach((q, i) => { if (t < q) return; const k = 1 - i / 5, y = lerp(1720, 1110, Math.pow(k, .75)), s = lerp(1.9, .55, k) * lerp(1.7, 1, out((t - q) * 7)); C.pegada(c, 540 + (i % 2 ? 1 : -1) * lerp(125, 34, k), y, s, 1, Math.PI + (i % 2 ? -.12 : .12)); }); night(c, .2); C.glow(c, 540, 820, 430, 'rgba(255,90,90,.8)', .45 + .25 * Math.sin(t * 7)); });
      if (t > ev.nome) C.tag(c, 'NINA?!', 790, 420, 110, (t - ev.nome) * 5, { rot: .08 });
    },
    rosna(c, t, u, d) {
      const r = t > ev.rosna - .05 ? 1 : 0, j = r * Math.sin(t * 70) * 7; rays(c, 540, 1000, '#4a1f3d', '#5f2a4c', t * .5); C.glow(c, 540, 1000, 800, 'rgba(255,90,70,.6)', .6);
      C.dog(c, { x: 330 + j, y: 1800, s: lerp(2.2, 2.35, u / d), t, bravo: 1, bark: r * (.28 + .12 * Math.sin(t * 40)), look: [.7, -.3] }); if (r) C.text(c, 'GRRRR!', 540 + Math.sin(t * 60) * 8, 430, 190, { fill: '#ff5a4d', w: 900, rot: -.07, s: pop((t - ev.rosna + .05) * 6) });
    },
    abrir(c, t, u, d) {
      const o = ease((t - ev.abrir + .1) / .6); cam(c, lerp(1, 1.16, u / d), 540, 950, () => { still(c, 'c85d', (x) => C.corredor85(x, W, H)); C.at(c, 560, 1420, 1.15, 0, () => { C.rr(c, -230, -800, 460, 800, 8, '#2a2140', 10); c.fillStyle = '#ffe9a8'; c.fillRect(-205, -775, 410, 775); const w = 410 * (1 - o * .82); C.rr(c, -205, -775, w, 775, 6, '#c0653f', 8); if (o < .5) C.text(c, '13', -205 + w / 2, -560, 110 * (1 - o), { fill: '#ffcf33', lw: 14 }); C.circ(c, -205 + w - 34, -390, 19, '#ffcf33', 6); });
        if (o > 0) { C.glow(c, 620, 950, 1000, 'rgba(255,230,150,.95)', o); c.globalAlpha = o * .55; C.poly(c, [[400, 1420], [795, 1420], [1080, 1920], [150, 1920]], '#ffe9a8', 0); c.globalAlpha = 1; } });
      C.toon(c, 'nina', { x: 300, y: 1840, s: 1.15, t, back: 1, armR: [205, lerp(60, -20, o)] }); C.dog(c, { x: 830, y: 1850, s: .95, t, flip: 1, scared: 1, look: [.3, -.8] });
    },
    zelador(c, t, u, d) {
      const [a, b] = shake(t, ev.zelador, 24, .4); c.save(); c.translate(a, b); cam(c, lerp(1.22, 1.08, out(u * 2.5)), 540, 1000, () => { still(c, 'quarto', quarto); C.glow(c, 540, 900, 900, 'rgba(255,220,130,.8)', .6); C.balde(c, 850, 1600, 1.2); C.line(c, [[800, 1570], [880, 700]], 26); C.line(c, [[800, 1570], [880, 700]], 14, '#e0a33e'); C.toon(c, 'zelador', { x: 500, y: 1610, s: 1.22, t, look: [0, .1], mouth: 'smile', brow: 'up', blink: 0 }); poeira(c, t, 20); }); c.restore(); branco(c, u);
    },
    compara(c, t, u, d) {
      const k = out(u * 5), h = t > ev.hoje - .1; c.save(); c.translate(-(1 - k) * 540, 0); c.beginPath(); c.rect(0, 0, 540, H); c.clip(); c.fillStyle = '#d9bd85'; c.fillRect(0, 0, 540, H); c.save(); c.translate(-270, 0); C.corredor(c, W, H, { wall: '#cfae7a', wall2: '#c4a06a', floor: '#8a6844' }); c.restore(); C.toon(c, 'zelador', { x: 270, y: 1660, s: 1.1, t: 1, blink: 0, mouth: 'smile', look: [0, .1] }); sepia(c); c.restore();
      c.save(); c.translate((1 - k) * 540, 0); c.beginPath(); c.rect(540, 0, 540, H); c.clip(); c.save(); c.translate(270, 0); still(c, 'quarto', quarto); c.restore(); C.toon(c, 'zelador', { x: 810, y: 1660, s: 1.1, t, blink: undefined, mouth: 'smile', look: [0, .1] }); c.restore();
      C.line(c, [[540, 0], [540, H]], 24); C.line(c, [[540, 0], [540, H]], 11, '#fff'); C.tag(c, '1985', 270, 400, 100, u * 4, { rot: -.06 }); C.tag(c, 'HOJE', 810, 400, 100, (t - ev.hoje + .1) * 5, { fill: '#e63946', col: '#fff', rot: .06 });
      if (h) C.at(c, 540, 690, pop((t - ev.hoje) * 5), 0, () => { C.circ(c, 0, 0, 92, '#fff', 9); C.line(c, [[-42, -20], [42, -20]], 20); C.line(c, [[-42, 22], [42, 22]], 20); });
    },
    zfala(c, t, u, d) { cam(c, lerp(1, 1.09, u / d), 540, 950, () => { still(c, 'quartoB', quarto, 9); C.toon(c, 'zelador', { x: 540, y: 2210, s: 1.66, t, talk: talk(t, 'zelador'), mouth: 'grin', brow: 'up', blink: 0, look: [0, .2], armL: [-230, 10], armR: [230, 10 + Math.sin(t * 8) * 16], tilt: Math.sin(t * 5) * .05 }); }); C.tag(c, '5 MINUTOS!', 540, 330, 104, (t - ev.cinco) * 5, { rot: -.05 }); },
    cinco(c, t, u, d) {
      const [a, b] = shake(t, cut.cinco.t, 26, .35); c.save(); c.translate(a, b); rays(c, 540, 1000, '#274b8f', '#3160ad', t * .6); C.toon(c, 'nina', { x: 540, y: 2010, s: 1.7 + u * .03, t, mouth: 'o', brow: t > ev.anos41 - .3 ? 'angry' : 'up', big: 1.16, blink: 0, talk: talk(t), armL: [-235, 20], armR: [235, 20], look: [0, 0] }); c.restore();
      C.tag(c, '41 ANOS!', 540, 375, 150, (t - ev.anos41) * 5, { fill: '#e63946', col: '#fff', rot: -.06 });
    },
    relogio(c, t, u, d) {
      cam(c, lerp(1, 1.1, ease(u / d)), 540, 850, () => { still(c, 'quarto', quarto); C.relogio(c, 740, 620, 235, t, '#e8622c'); C.toon(c, 'zelador', { x: 330, y: 1700, s: 1.14, t, talk: talk(t, 'zelador'), mouth: 'flat', brow: 'worry', look: [.8, -.6], armR: [215, -130] }); });
      C.tag(c, '3:13', 745, 935, 120, (t - ev.h313) * 5, { rot: .05 });
    },
    lembra(c, t, u, d) {
      const hop = Math.abs(Math.sin(u * 6)) * 90; cam(c, lerp(1, 1.1, u / d), 540, 1000, () => { still(c, 'c85m', (x) => { C.corredor85(x, W, H); C.porta(x, 840, 1420, .9, { n: '13', nome: 'NINA', cor: '#c0653f' }); C.luminaria85(x, 420, .8); });
        [[250, 1700], [400, 1660], [550, 1700]].forEach(([x, y], i) => { C.poly(c, [[x - 66, y + 30], [x - 46, y - 30], [x + 76, y - 30], [x + 62, y + 30]], null, 7, '#fff'); C.text(c, String(i + 1), x + 6, y, 44, { stroke: null }); });
        C.toon(c, 'zelador', { x: 760, y: 1600, s: .98, t, mouth: 'grin', look: [-.8, .4], armL: [-150, 40 + Math.sin(t * 9) * 20] }); C.line(c, [[905, 1610], [850, 980]], 16, '#8a5a2a'); C.toon(c, 'nina85', { x: lerp(240, 480, u / d), y: 1700 - hop, s: .98, t, mouth: 'grin', brow: 'up', armL: [-205, 10], armR: [205, 10], noShadow: hop > 20 }); poeira(c, t); sepia(c); });
      const g = c.createRadialGradient(540, 900, 480, 540, 900, 1150); g.addColorStop(0, 'rgba(255,244,214,0)'); g.addColorStop(1, 'rgba(255,244,214,.95)'); c.fillStyle = g; c.fillRect(0, 0, W, H); branco(c, u, .9); if (t > ev.morava) C.tag(c, 'EU MORAVA AQUI', 540, 390, 84, (t - ev.morava) * 5, { fill: '#fff7e6', rot: -.04 });
    },
    desce(c, t, u, d) {
      const esq = t >= ev.esquecer, f = ease((t - ev.fechaFlash - .5) / .8), fall = cl((t - ev.esquecer + .3) / 1.1), n = Math.max(4, Math.round(13 - fall * 9));
      cam(c, lerp(1, 1.14, u / d), 540, 950, () => { still(c, 'c85e', (x) => C.corredor85(x, W, H)); C.elev(c, 540, 1420, 1.08, { open: 1 - f, num: String(n), dentro: () => C.toon(c, 'nina85', { x: 0, y: -28, s: .88, t, mouth: 'smile', brow: 'worry', armR: [175, -90 + Math.sin(t * 9) * 20], noShadow: 1 }) }); sepia(c); });
      const k = cl((t - ev.esquecer) / .9); if (esq) { c.fillStyle = `rgba(255,248,228,${k * .82})`; c.fillRect(0, 0, W, H); C.toon(c, 'nina85', { x: 540, y: 1990, s: 1.6, t, mouth: 'flat', brow: 'worry', look: [Math.sin(t * 3) * .5, -.4], noShadow: 1, blink: k > .8 ? 1 : 0 }); c.fillStyle = `rgba(255,248,228,${.15 + k * .35})`; c.fillRect(0, 0, W, H); for (let i = 0; i < 5; i++) C.text(c, '?', 190 + i * 175, 470 + Math.sin(t * 4 + i * 2) * 50 - (i % 2) * 110, 190, { fill: '#ffcf33', w: 900, rot: Math.sin(i * 3) * .25, s: pop((t - ev.esquecer) * 4 - i * .25) }); }
      const g = c.createRadialGradient(540, 900, 480, 540, 900, 1150); g.addColorStop(0, 'rgba(255,244,214,0)'); g.addColorStop(1, 'rgba(255,244,214,.95)'); c.fillStyle = g; c.fillRect(0, 0, W, H);
    },
    janela(c, t, u, d) { cam(c, lerp(1, 1.12, u / d), 540, 950, () => { still(c, 'quartoN', (x) => { quarto(x); x.fillStyle = 'rgba(18,22,70,.45)'; x.fillRect(0, 0, W, H); }, 8); const v = ease((t - S.w('a14', 2)) / .35); C.toon(c, 'nina', { x: 480, y: 2000, s: 1.66, t, talk: talk(t), mouth: 'flat', brow: 'angry', look: [v * .95, -.1], tilt: -.04 + v * .09, blink: 0 }); }); C.at(c, 870, 480, pop(u * 4), .12, () => C.text(c, '!', 0, 0, 330, { fill: '#ffcf33', w: 900 })); },
    vulto(c, t, u, d) {
      cam(c, lerp(1.02, 1.5, ease(u / d)), 540, 760, () => { still(c, 'quartoJ', (x) => { C.corredor85(x, W, H, { a: '#7d9a4a', b: '#5f7c36', d: '#cfd68a', floor: '#6d3f2a' }); x.fillStyle = 'rgba(18,22,70,.5)'; x.fillRect(0, 0, W, H); }); C.glow(c, 540, 780, 760, 'rgba(255,60,80,.8)', .5); C.janela(c, 540, 780, 1.16, { aberta: ease(u * 2 + .2), dentro: () => vulto(c, 0, 40, .95, t, t > ev.acena ? 1 : .001) }); });
    },
    dupla(c, t, u, d) {
      const on = t >= ev.dupla, q = t - ev.dupla, [a, b] = shake(t, ev.dupla, 46, .5);
      if (!on) { c.fillStyle = '#05060f'; c.fillRect(0, 0, W, H); olhos(c, 540, 1010, 1.75, t, pop(u * 4)); return; }
      c.save(); c.translate(a, b); rays(c, 540, 1000, '#12234f', '#1d3a78', t * .4); C.glow(c, 540, 1000, 900, 'rgba(120,200,255,.7)', .6);
      C.toon(c, 'dupla', { x: 540, y: 2060, s: 1.75 + q * .05, t, talk: talk(t, 'dupla') * .7, mouth: 'grin', brow: 'up', big: 1.12, blink: 0, look: [0, 0], tilt: ease(q * 1.2) * .2 }); for (let i = 0; i < 7; i++) { const y = (t * 520 + i * 260) % 1700; C.ell(c, 210 + i * 112, 500 + y, 9, 20, '#8fd3ff', 5, '#4e8fc7'); } c.restore(); branco(c, q);
      C.text(c, 'OUTRA NINA?!', 540, 360, 128, { fill: '#8fd3ff', w: 900, rot: -.04, s: pop((q - .35) * 5) });
    },
    vez(c, t, u, d) {
      cam(c, lerp(1, 1.1, ease(u / d)), 540, 1050, () => { still(c, 'quartoV', (x) => { C.corredor85(x, W, H, { a: '#7d9a4a', b: '#5f7c36', d: '#cfd68a', floor: '#6d3f2a' }); x.fillStyle = 'rgba(14,22,80,.55)'; x.fillRect(0, 0, W, H); }); C.glow(c, 800, 1000, 700, 'rgba(120,200,255,.8)', .6);
        C.ell(c, 770, 1660, 230, 44, '#8fd3ff', 7, '#4e8fc7'); C.toon(c, 'nina', { x: 300 + Math.sin(t * 50) * 3, y: 1680, s: 1.06, t, look: [.9, 0], mouth: 'wavy', brow: 'worry', big: 1.12, blink: 0, sweat: 1, armL: [-190, 20], armR: [70, 120], tilt: -.08 }); C.toon(c, 'dupla', { x: lerp(850, 775, ease(u / d)), y: 1660, s: 1.06, t, flip: 1, look: [.8, 0], talk: talk(t, 'dupla'), mouth: 'grin', brow: 'up', big: 1.08, blink: 0, tilt: -.12, noShadow: 1, armR: [215, 40] }); });
      C.tag(c, 'MINHA VEZ!', 730, 640, 88, (t - S.w('m2', 4)) * 5, { fill: '#8fd3ff', rot: .06 });
    },
    fecha(c, t, u, d) {
      const f = ease((t - ev.fecha + .25) / 1.5) * .8; cam(c, lerp(1, 1.16, ease(u / d)), 540, 1050, () => { still(c, 'c85f', (x) => { C.corredor85(x, W, H); x.fillStyle = 'rgba(18,22,70,.4)'; x.fillRect(0, 0, W, H); }); C.elev(c, 540, 1420, 1.1, { open: 1 - f, num: '13' }); C.glow(c, 540, 950, 950, 'rgba(255,214,130,.95)', 1 - f * .8); c.globalAlpha = .55 * (1 - f); C.poly(c, [[300, 1424], [780, 1424], [980, 1920], [100, 1920]], '#ffe7a8', 0); c.globalAlpha = 1;
        pegChao(c, 640, 1830, .6, 0, 0); pegChao(c, 455, 1730, .52, 0, 1); C.toon(c, 'dupla', { x: 540, y: lerp(1640, 1540, u / d), s: lerp(.98, .86, u / d), t, walk: t * 6, back: 1 }); });
      if (t > ev.fecha - .1) { for (const s of [-1, 1]) { const q = (t * 2) % 1; C.poly(c, [[540 + s * (430 - q * 60), 640], [540 + s * (350 - q * 60), 700], [540 + s * (430 - q * 60), 760]], '#ffcf33', 9); } C.text(c, 'FECHANDO!', 540, 345, 140, { fill: '#ff5a4d', w: 900, rot: -.05, s: pop((t - ev.fecha + .1) * 5) }); }
    },
    escolha(c, t, u) {
      const a = out((t - ev.A + .1) * 4), b = out((t - ev.B + .1) * 4), hot = t > ev.comenta, pu = hot ? 1 + .05 * Math.sin((t - ev.comenta) * 9) : 1;
      if (a < 1 || b < 1) rays(c, 540, 1000, '#2b2560', '#39317a', t);
      if (a < 1) { C.toon(c, 'nina', { x: 540, y: 1980, s: 1.6, t, talk: talk(t), brow: 'worry', mouth: 'wavy', look: [Math.sin(t * 5) * .8, .1], armL: [-250, 40], armR: [250, 40] }); for (const s of [-1, 1]) C.text(c, '?', 540 + s * 330, 520 + Math.sin(t * 5 + s) * 24, 260, { fill: '#ffcf33', w: 900, rot: s * .18, s: pop(u * 4) }); }
      const half = (k, y0, dir, fn) => { if (k <= 0) return; c.save(); c.translate(dir * (1 - k) * W, 0); c.beginPath(); c.rect(0, y0, W, 960); c.clip(); fn(); c.restore(); };
      half(a, 0, -1, () => { c.save(); c.translate(0, -560); C.corredor85(c, W, H, { fy: 1420 }); c.restore(); c.fillStyle = '#7b2f2a'; c.fillRect(0, 862, W, 100); C.elev(c, 885, 866, .5, { open: .42, num: '13' }); C.glow(c, 885, 640, 430, 'rgba(255,214,130,.9)', .6); const h = (k) => -Math.abs(Math.sin(t * 9 + k)) * 24; C.toon(c, 'zelador', { x: 215, y: 950 + h(1), s: .6, t, walk: t * 14, look: [1, 0], mouth: 'o', brow: 'up', armL: [-170, 30], armR: [200, 20], rot: .06, noShadow: 1 }); C.toon(c, 'nina', { x: 510, y: 950 + h(0), s: .68, t, walk: t * 15, look: [1, -.1], mouth: 'grin', brow: 'angry', armL: [-180, 40], armR: [210, -10], rot: .08, noShadow: 1 }); for (let i = 0; i < 4; i++) C.line(c, [[-40 + i * 20, 560 + i * 90], [90 + i * 14, 560 + i * 90]], 10, 'rgba(255,255,255,.8)'); });
      if (b > 0 && a >= 1 && b < 1) { c.fillStyle = '#2b2560'; c.fillRect(0, 960, W, 960); } else if (a > 0 && b <= 0) { c.save(); c.globalAlpha = a; c.fillStyle = '#2b2560'; c.fillRect(0, 960, W, 960); C.text(c, '?', 540, 1210, 330, { fill: '#ffcf33', w: 900, rot: Math.sin(t * 4) * .1 }); c.restore(); }
      half(b, 960, 1, () => { rays(c, 800, 1400, '#12234f', '#1d3a78', t * .5); C.glow(c, 800, 1400, 620, 'rgba(120,200,255,.8)', .6); c.fillStyle = '#0d1a3d'; c.beginPath(); c.ellipse(540, 1760, 900, 130, 0, 0, 7); c.fill(); c.fillRect(0, 1750, W, 200); C.toon(c, 'nina', { x: 330, y: 1680, s: .7, t, look: [1, 0], mouth: 'flat', brow: 'angry', blink: 0, armR: [215, 60], hold: (x, top) => C.lanterna(x, 268, top + 50, -.02, 1, 460), noShadow: 1 }); C.toon(c, 'dupla', { x: 790, y: 1680, s: .7, t, flip: 1, look: [.8, 0], mouth: 'grin', brow: 'up', blink: 0, big: 1.08, tilt: Math.sin(t * 2) * .12, noShadow: 1 }); });
      if (a >= .9) { C.line(c, [[0, 960], [W * Math.max(b, a), 960]], 22); C.line(c, [[0, 960], [W, 960]], 10, '#fff'); }
      const card = (k, L, txt, y, col, s) => { if (k <= 0) return; C.at(c, 170, y, s * pop(k), -.05, () => { C.circ(c, 8, 12, 118, 'rgba(10,12,30,.4)', 0); C.circ(c, 0, 0, 116, col, 10); C.circ(c, 0, 0, 98, null, 6, '#fff'); C.text(c, L, 0, 12, 170, { stroke: null, w: 900 }); }); C.at(c, 555, y, s * pop(k), 0, () => { const z = 50; c.font = `900 ${z}px Poppins`; const w = c.measureText(txt).width + 60; C.rr(c, -250, -54, w, 108, 26, '#fff', 8); C.text(c, txt, -220, 5, z, { fill: INK, stroke: null, w: 900, align: 'left' }); }); };
      card((t - ev.A) * 4, 'A', 'CORRER PRO ELEVADOR', 300, '#e63946', pu); card((t - ev.B) * 4, 'B', 'DESCOBRIR QUEM É', 1115, '#2b6fd6', hot ? 1 + .05 * Math.sin((t - ev.comenta) * 9 + 3.14) : 1);
      if (hot) C.tag(c, 'COMENTA A OU B!', 540, 955, 76, (t - ev.comenta) * 5, { rot: -.03 });
      if (t > ev.cap3 + .55) C.tag(c, 'CAPÍTULO 3: VOCÊ DECIDE', 540, 1455, 60, (t - ev.cap3 - .55) * 4, { fill: '#fff', rot: .02 });
    },
  };

  const legenda = (c, t) => {
    const k = S.caps.find((q) => t >= q.t && t < q.end); if (!k) return; const sz = 84; c.font = `800 ${sz}px Poppins`; const sp = 24, ws = k.words.map((w) => c.measureText(w[0]).width), tot = ws.reduce((a, b) => a + b, 0) + sp * (ws.length - 1);
    let act = 0; k.words.forEach((w, i) => { if (t >= w[1] - .03) act = i; });
    const s = lerp(.86, 1, out((t - k.t) * 9)) * Math.min(1, 900 / tot); C.at(c, 540, 1455, s, 0, () => { let x = -tot / 2; k.words.forEach((w, i) => { C.text(c, w[0], x, 0, sz, { fill: i === act ? (k.who === 'dupla' ? '#8fd3ff' : '#ffd23f') : '#fff', lw: 22, align: 'left' }); x += ws[i] + sp; }); });
  };

  const HARD = { treze: 1, zelador: 1, cinco: 1, dupla: 1, tv: 1, relogios: 1 }, D = .11; let buf;
  Studio.film({
    fadeOut: 0, post: { vignette: .3, grain: .03, paper: 0 },
    init: async () => { for (const w of [700, 800, 900]) await Studio.loadFont('Poppins', `assets/poppins-latin-${w}-normal.woff2`, w); },
    draw(ctx, t) {
      const i = Math.max(0, S.cuts.findIndex((q) => t < q.end)), q = S.cuts[i], next = S.cuts[i + 1], rend = (c) => { c.save(); scenes[q.id](c, t, t - q.t, q.end - q.t); c.restore(); };
      // chicote borrado em volta dos cortes
      const into = i && !HARD[q.id] ? cl(1 - (t - q.t) / D) : 0, off = next && !HARD[next.id] ? cl(1 - (next.t - t) / D) : 0, k = Math.max(into, off);
      if (k > .02) {
        const s = G.scale, cw = Math.round(W * s), ch = Math.round(H * s); if (!buf || buf.width !== cw) buf = G.makeCanvas(cw, ch); const b = buf.getContext('2d'); b.setTransform(s, 0, 0, s, 0, 0); rend(b);
        const vert = i % 3 === 1, dir = into >= off ? 1 : -1, m = dir * k * k * 420; const n = 12; for (let j = 0; j < n; j++) { ctx.globalAlpha = 1 / (j + 1); const o = m + (j / (n - 1) - .5) * k * 330; const X = vert ? 0 : o, Y = vert ? o : 0; ctx.drawImage(buf, X, Y, W, H); if (vert) ctx.drawImage(buf, 0, Y + (Y > 0 ? -H : H), W, H); else ctx.drawImage(buf, X + (X > 0 ? -W : W), 0, W, H); } ctx.globalAlpha = 1;
      } else rend(ctx);
      legenda(ctx, t);
    },
  });
})();
