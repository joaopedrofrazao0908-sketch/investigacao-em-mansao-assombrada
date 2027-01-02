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

  // ---------- peças do capítulo 3 ----------
  const verdeN = (x) => { quarto(x); x.fillStyle = 'rgba(18,22,70,.5)'; x.fillRect(0, 0, W, H); };
  const verde = (x, a = .2) => { quarto(x); x.fillStyle = `rgba(18,22,70,${a})`; x.fillRect(0, 0, W, H); };
  const memoria = (c) => { const g = c.createRadialGradient(540, 900, 480, 540, 900, 1150); g.addColorStop(0, 'rgba(255,244,214,0)'); g.addColorStop(1, 'rgba(255,244,214,.95)'); c.fillStyle = g; c.fillRect(0, 0, W, H); };
  const gotas = (c, t) => { for (let i = 0; i < 7; i++) C.ell(c, 210 + i * 112, 500 + (t * 420 + i * 260) % 1700, 9, 20, '#8fd3ff', 5, '#4e8fc7'); };
  const colapso = (t) => cl((t - ev.grito) / (ev.B - ev.grito)); // quanto do andar já sumiu
  const tremor = (t, a = 9) => [Math.sin(t * 67) * a, Math.cos(t * 59) * a];
  let largo; const corredorLargo = (c, off) => { const s = G.scale, L = W + 2470; if (!largo || largo.s !== s) { const a = G.makeCanvas(Math.round(L * s), Math.round(H * s)), x = a.getContext('2d'); x.scale(s, s); C.corredor85(x, L, H, { fy: 1180 }); for (let i = 0; i * 195 - 20 < L; i++) C.rr(x, i * 130 - 20, 1015, 104, 140, 6, null, 6, '#6d381e'); x.fillStyle = 'rgba(60,20,90,.22)'; x.fillRect(0, 0, L, H); largo = { a, s, L }; } c.drawImage(largo.a, -(off % 2470), 0, L, H); };
  const treme = (c, x, y) => { c.translate(540 + x, 960 + y); c.scale(1.035, 1.035); c.translate(-540, -960); };
  const num = (c, n, x, y, k, col) => { if (k > 0) C.at(c, x, y, C.pop(k), Math.sin(n) * .08, () => { C.circ(c, 6, 9, 76, 'rgba(10,12,30,.4)', 0); C.circ(c, 0, 0, 74, col, 9); C.text(c, String(n), 0, 7, 104, { stroke: null, w: 900 }); }); };

  const scenes = {
    ficou(c, t, u, d) {
      rays(c, 540, 820, '#1f4fa8', '#2b62c4', t); const k = pop(u * 5 + .35), f = t - ev.fiquei;
      C.at(c, 540, 590, .9 * k * (1 + .03 * Math.sin(t * 9)) * (1 + .12 * (t > ev.B0) * (1 - cl((t - ev.B0) * 4))), Math.sin(t * 5) * .03, () => { C.circ(c, 14, 20, 268, 'rgba(10,12,30,.4)', 0); C.circ(c, 0, 0, 262, '#2b6fd6', 14); C.circ(c, 0, 0, 224, null, 10, '#fff'); C.text(c, 'B', 0, 22, 370, { stroke: null, w: 900 }); });
      C.toon(c, 'nina', { x: 390, y: 1810, s: 1.16, t, talk: talk(t), brow: f > -.1 ? 'angry' : 'worry', mouth: 'flat', look: [.3, f > -.1 ? 0 : -.7], armL: [-60, 170], armR: [215, 120], hold: (x, top) => C.lanterna(x, 265, top + 110, -.4, 1, 420) }); C.dog(c, { x: 850, y: 1820, s: .95, t, flip: 1, look: [.3, -.9] });
      if (f > -.05) C.tag(c, 'FIQUEI!', 760, 860, 100, (f + .05) * 4, { rot: -.09 });
      C.tag(c, 'CAPÍTULO 3', 540, 285, 66, u * 5 + .5, { fill: '#fff', rot: -.03 });
    },
    quem(c, t, u, d) {
      cam(c, lerp(1, 1.1, ease(u / d)), 540, 1050, () => { still(c, 'quartoV', (x) => { C.corredor85(x, W, H, { a: '#7d9a4a', b: '#5f7c36', d: '#cfd68a', floor: '#6d3f2a' }); x.fillStyle = 'rgba(18,22,70,.5)'; x.fillRect(0, 0, W, H); }); C.glow(c, 820, 1050, 620, 'rgba(120,200,255,.8)', .6);
        C.ell(c, 800, 1660, 230, 44, '#8fd3ff', 7, '#4e8fc7'); C.toon(c, 'dupla', { x: 800, y: 1660, s: 1.06, t, flip: 1, look: [.8, 0], mouth: 'smile', brow: 'worry', big: 1.08, noShadow: 1, tilt: -.1 });
        C.toon(c, 'nina', { x: 290, y: 1680, s: 1.1, t, look: [.9, -.05], talk: talk(t), mouth: 'flat', brow: 'angry', blink: 0, armR: [215, 60], hold: (x, top) => C.lanterna(x, 268, top + 50, -.05, 1, 620) }); });
      for (const s of [-1, 1]) C.text(c, '?', 540 + s * 250, 520 + Math.sin(t * 5 + s) * 24, 240, { fill: '#ffcf33', w: 900, rot: s * .16, s: pop(u * 4 - (s > 0) * .5) });
    },
    sou(c, t, u, d) {
      const [a, b] = shake(t, ev.sou, 40, .5), T = ease(u) * .1, o = { x: 540, y: 2060, s: 1.72 + u * .04, t, talk: talk(t, 'dupla') * .8, mouth: 'flat', brow: 'up', big: 1.1, blink: 0, look: [0, 0], tilt: T };
      c.save(); c.translate(a, b); const meio = (x0, w, fn) => { c.save(); c.beginPath(); c.rect(x0, -60, w, H + 120); c.clip(); fn(); c.restore(); };
      meio(-60, 600, () => { rays(c, 540, 1000, '#a3412a', '#c2562f', t * .4); C.toon(c, 'nina', o); }); meio(540, 600, () => { rays(c, 540, 1000, '#12234f', '#1d3a78', t * .4); C.glow(c, 800, 1000, 700, 'rgba(120,200,255,.7)', .6); C.toon(c, 'dupla', o); });
      C.line(c, [[540, -60], [540, H + 60]], 24); C.line(c, [[540, -60], [540, H + 60]], 10, '#fff'); c.restore(); branco(c, u);
      C.tag(c, 'NINA', 270, 400, 104, (u - .3) * 5, { rot: -.05 }); C.tag(c, 'NINA', 810, 400, 104, (u - .5) * 5, { fill: '#8fd3ff', rot: .05 });
    },
    esqueceu(c, t, u, d) {
      cam(c, lerp(1, 1.14, ease(u / d)), 540, 950, () => { still(c, 'verdeB', verdeN, 9); C.glow(c, 540, 1000, 800, 'rgba(120,200,255,.7)', .6); C.toon(c, 'dupla', { x: 540, y: 2030, s: 1.7, t, talk: talk(t, 'dupla') * .8, mouth: 'sad', brow: 'worry', big: 1.14, blink: 0, look: [0, -.25], tilt: -.06 }); const q = cl((u - .5) / 1.1); if (q > 0) C.lagrima(c, 672, 1262 + q * q * 130, .95, 1 - cl(q * 4 - 3)); });
    },
    desceu(c, t, u, d) {
      const f = ease((t - ev.desci + .55) / .9), n = Math.round(lerp(13, 4, cl((t - ev.desci + .1) / .8)));
      cam(c, lerp(1, 1.14, u / d), 540, 950, () => { still(c, 'c85e', (x) => C.corredor85(x, W, H)); C.elev(c, 540, 1420, 1.08, { open: 1 - f, num: String(n), dentro: () => C.toon(c, 'nina85', { x: 0, y: -28, s: .88, t, mouth: 'smile', brow: 'worry', armR: [175, -90 + Math.sin(t * 9) * 20], noShadow: 1 }) }); sepia(c); });
      memoria(c); branco(c, u, .9); C.tag(c, '1985', 540, 330, 150, (t - ev.a1985) * 4, { rot: -.05, fill: '#fff7e6' });
    },
    lembr(c, t, u, d) {
      still(c, 'c85L', (x) => { C.corredor85(x, W, H); x.fillStyle = 'rgba(40,24,80,.5)'; x.fillRect(0, 0, W, H); }, 8); C.glow(c, 540, 800, 900, 'rgba(255,214,140,.8)', .55); poeira(c, t, 30);
      const F = [[290, 520, -.1, () => { C.toon(c, 'zelador', { x: 0, y: 330, s: .52, t, mouth: 'grin', look: [0, 0], blink: 0 }); }], [770, 640, .09, () => { C.toon(c, 'nina85', { x: 0, y: 190, s: .46, t, mouth: 'grin', brow: 'up', armL: [-205, 10], armR: [205, 10], blink: 0 }); }], [310, 1060, .07, () => { C.telefone(c, 0, 10, .4, 0); }], [770, 1190, -.08, () => { C.relogio(c, 0, -20, 105, 0, '#e8622c'); }]];
      F.forEach(([x, y, r, fn], i) => { const q = t - ev.fotos[i]; if (q > 0) C.foto(c, x, y + Math.sin(t * 1.8 + i * 2) * 18 - q * 14, 1.2 * pop(q * 4), r + Math.sin(t * 1.5 + i) * .03, fn); });
    },
    sozinha(c, t, u, d) {
      cam(c, lerp(1.32, 1, ease(u / d)), 540, 1150, () => { still(c, 'c85S', (x) => { C.corredor85(x, W, H); C.porta(x, 150, 1420, .72, { n: '131', cor: '#2f7f78' }); C.porta(x, 930, 1420, .72, { n: '132', cor: '#2f7f78' }); x.fillStyle = 'rgba(14,16,60,.66)'; x.fillRect(0, 0, W, H); });
        c.globalAlpha = .34; C.poly(c, [[470, 0], [610, 0], [820, 1640], [260, 1640]], '#cfeaff', 0); C.ell(c, 540, 1640, 280, 56, '#cfeaff', 0); c.globalAlpha = 1; C.toon(c, 'dupla', { x: 540, y: 1640, s: .74, t, mouth: 'sad', brow: 'worry', look: [0, .5], tilt: .08, blink: 0 }); });
    },
    acena(c, t, u, d) {
      const k = cl((u - .12) / (d - .5)), ano = Math.round(lerp(1985, 2026, k)), dia = .5 + .5 * Math.sin(k * 40);
      cam(c, lerp(1.02, 1.22, ease(u / d)), 540, 800, () => { still(c, 'quartoJ3', (x) => { C.corredor85(x, W, H, { a: '#7d9a4a', b: '#5f7c36', d: '#cfd68a', floor: '#6d3f2a' }); x.fillStyle = 'rgba(18,22,70,.5)'; x.fillRect(0, 0, W, H); }); C.janela(c, 540, 850, 1.1, { aberta: 1, dentro: () => { c.fillStyle = `rgba(255,205,120,${dia * .75})`; c.fillRect(-270, -390, 540, 780); vulto(c, 0, 40, .95, t, 1); } }); });
      C.tag(c, String(ano), 540, 285, 130, u * 5, { rot: -.03, fill: k >= 1 ? '#e63946' : '#ffcf33', col: k >= 1 ? '#fff' : INK });
    },
    assusta(c, t, u, d) {
      cam(c, lerp(1, 1.1, ease(u / d)), 560, 1050, () => { still(c, 'verdeC', (x) => verde(x, .34)); C.glow(c, 800, 1050, 620, 'rgba(120,200,255,.7)', .5);
        C.toon(c, 'dupla', { x: 790, y: 1660, s: 1.1, t, flip: 1, look: [.5, .5], mouth: 'sad', brow: 'worry', big: 1.1, tilt: .1, armL: [-50, 190], armR: [50, 190] }); C.toon(c, 'nina', { x: 300, y: 1680, s: 1.1, t, look: [.9, 0], talk: talk(t), mouth: 'flat', brow: 'worry', armR: [170, 250], hold: (x, top) => C.lanterna(x, 205, top + 280, 1, 1, 260) }); });
    },
    voltasse(c, t, u, d) {
      cam(c, lerp(1, 1.12, ease(u / d)), 540, 950, () => { still(c, 'verdeD', (x) => verde(x, .25), 9); C.glow(c, 540, 900, 850, 'rgba(255,214,150,.8)', .5); poeira(c, t); C.toon(c, 'nina', { x: 540, y: 2020, s: 1.66, t, talk: talk(t), mouth: 'smile', brow: 'worry', big: 1.12, blink: 0, look: [.25, 0], tilt: .05, armL: [-40, 130], armR: [60, 120], armsTop: 1 }); const q = cl((u - .55) / 1.2); if (q > 0) C.lagrima(c, 408, 1275 + q * q * 120, .95, 1 - cl(q * 4 - 3)); });
    },
    mao(c, t, u, d) {
      const a = ease((t - ev.estende + .2) / .5), b = ease((t - ev.segura + .28) / .42), perto = cl((ev.luz - t) / .2);
      still(c, 'maoBg', (x) => { C.papel(x, W, H, '#7d9a4a', '#5f7c36', '#cfd68a'); x.fillStyle = 'rgba(18,22,70,.5)'; x.fillRect(0, 0, W, H); }, 14); cam(c, lerp(1.35, 1.62, ease(u / d)), 540, 930, () => { C.glow(c, 540, 860, 800, 'rgba(255,222,160,.9)', .35 + b * .4);
        C.maoBraco(c, lerp(1500, 655, b), 880, -1, '#8d8299', '#9db7d6', { abre: 1 - b, polegar: 0 });
        C.maoBraco(c, lerp(-420, b > 0 ? lerp(330, 440, b) : 330, a), 880 + Math.sin(t * 20) * 3 * (1 - b), 1, '#a9693f', '#ffc62e', { abre: 1 - b }); if (b > .85) C.maoBraco(c, 655, 880, -1, '#8d8299', '#9db7d6', { corpo: 0, dedos: 0 }); });
      if (b > .9) C.glow(c, 540, 860, 500 + (1 - perto) * 700, 'rgba(255,250,230,1)', .4 + .6 * (1 - perto));
    },
    cor(c, t, u, d) {
      const k = ease((u - .12) / .6), y = lerp(2000, 380, k); rays(c, 540, 1000, '#e0892e', '#f0a94a', t * .7); C.glow(c, 540, 950, 1000, 'rgba(255,240,190,1)', .7);
      const o = { x: 540, y: 2020 - Math.sin(k * 3.14) * 40, s: 1.7, t, mouth: k > .5 ? 'grin' : 'o', brow: 'up', big: 1.14, blink: 0, look: [0, -.1] }; C.toon(c, 'dupla2', o);
      c.save(); c.beginPath(); c.moveTo(0, 0); c.lineTo(W, 0); c.lineTo(W, y); for (let i = 9; i >= 0; i--) c.lineTo(i * 120, y + Math.sin(i * 1.7 + t * 12) * 30); c.closePath(); c.clip(); C.toon(c, 'dupla', o); c.restore();
      for (let i = 0; i < 22; i++) { const a = i * 2.4, r = 260 + u * (500 + U.hash(i, 3) * 700), z = 20 * (1 - cl(u / 1.3)) + 5; C.at(c, 540 + Math.cos(a) * r, 950 + Math.sin(a) * r * 1.2, z / 20, a + t * 3, () => C.poly(c, [[0, -26], [8, -8], [26, 0], [8, 8], [0, 26], [-8, 8], [-26, 0], [-8, -8]], i % 2 ? '#fff' : '#ffcf33', 5)); } branco(c, u, 1);
    },
    anda(c, t, u, d) {
      const on = t >= ev.tic, q = on ? t - ev.tic + .05 : 0, min = 13 + ease((t - ev.h314 + .15) / .3);
      cam(c, lerp(1, 1.14, ease(u / d)), 540, 830, () => { still(c, 'papelC', (x) => C.papel(x, W, H, '#6b4a8a', '#553872', '#e0a33e')); [[250, 470, 150, '#e63946'], [800, 400, 185, '#2a9d8f'], [190, 1150, 165, '#4e79a7'], [880, 1160, 170, '#e8622c'], [880, 740, 95, '#ff6b9a'], [165, 800, 95, '#8fc99a'], [540, 830, 265, '#ffcf33']].forEach(([x, y, r, k], i) => C.at(c, x, y, 1, on ? Math.sin(q * 50 + i) * .035 : 0, () => C.relogio(c, 0, 0, r * (i === 6 ? 1 : pop(u * 6 + .5 - i * .1)), t, k, q, min))); });
      C.tag(c, '3:14!', 540, 1250, 130, (t - ev.h314) * 5, { fill: '#e63946', col: '#fff', rot: -.05 });
    },
    zgrita(c, t, u, d) {
      const [a, b] = shake(t, ev.grito, 44, .5), [e, f] = tremor(t, 7); c.save(); treme(c, a + e, b + f); rays(c, 540, 950, '#7d1f2c', '#a12a36', t * 1.2); C.sumindo(c, W, H, t, colapso(t) + .12);
      C.toon(c, 'zelador', { x: 540, y: 2260, s: 1.64, t, talk: talk(t, 'zelador') * 1.2, mouth: 'o', brow: 'worry', big: 1.18, blink: 0, look: [0, 0], armL: [-240, -40 + Math.sin(t * 22) * 24], armR: [240, -40 + Math.cos(t * 22) * 24], sweat: 1, armsTop: 1 }); c.restore(); branco(c, u);
      C.text(c, 'CORRE!', 540, 330, 190, { fill: '#ffcf33', w: 900, rot: -.05, s: pop((t - ev.corre) * 6) });
    },
    papel(c, t, u, d) {
      const [e, f] = tremor(t, 8); c.save(); treme(c, e, f); still(c, 'cinza', (x) => { C.corredor(x, W, H, { wall: '#4a5578', wall2: '#414b6c', floor: '#3a3350', fy: 1420 }); for (let i = 0; i < 9; i++) C.line(x, [[U.hash(i, 1) * W, U.hash(i, 2) * 1200], [U.hash(i, 1) * W + 60, U.hash(i, 2) * 1200 + 90], [U.hash(i, 1) * W + 20, U.hash(i, 2) * 1200 + 170]], 6, 'rgba(20,20,45,.6)'); }); C.sumindo(c, W, H, t, colapso(t));
      for (let i = 0; i < 5; i++) { const k = ease((t - cut.papel.t - .1 - [.25, 0, .45, .12, .6][i]) / 1.1), y = k * 1330 - 10, x = i * 216; c.save(); c.beginPath(); c.rect(x, y, 217, 1420 - y); c.clip(); still(c, 'papelB2', (q) => C.papel(q, W, H)); c.restore(); if (k > 0) { C.line(c, [[x, y], [x, 1420]], 7); C.line(c, [[x + 216, y], [x + 216, 1420]], 7); const r = 30 + k * 46; C.rr(c, x - 8, y - r, 232, r * 2, r, '#f6e6c8', 9); C.line(c, [[x + 10, y], [x + 206, y]], 6, '#c9a877'); } }
      C.line(c, [[-20, 1420], [W + 20, 1420]], 9); C.toon(c, 'nina', { x: 300, y: 1690, s: 1, t, talk: talk(t), mouth: 'o', brow: 'worry', big: 1.12, blink: 0, look: [.3, -.9], armL: [-190, 20], armR: [190, 20] }); C.toon(c, 'dupla2', { x: 780, y: 1690, s: 1, t, mouth: 'o', brow: 'worry', big: 1.12, blink: 0, look: [-.3, -.9], armL: [-190, 20], armR: [190, 20] }); c.restore();
    },
    tvoff(c, t, u, d) {
      const k = cl((t - ev.apaga + .1) / .22), k2 = cl((t - ev.apaga - .12) / .18), [e, f] = tremor(t, 9); c.save(); treme(c, e, f); still(c, 'papelB', (x) => { C.papel(x, W, H); x.fillStyle = '#7b2f2a'; x.fillRect(0, 1330, W, 700); C.line(x, [[0, 1330], [W, 1330]], 9); }); C.sumindo(c, W, H, t, colapso(t)); C.glow(c, 540, 850, 760, 'rgba(160,230,240,.8)', .5 * (1 - k));
      C.tv(c, 540, 930, lerp(1.14, 1.22, u), t, () => { if (k < 1) vulto(c, -95, 40, .8, t, 1); if (k > 0) { c.fillStyle = '#0d0f1e'; const h = 245 * (1 - k); c.fillRect(-340, -250, 500, 245 - h); c.fillRect(-340, h - 5, 500, 260); if (k2 < 1) { c.fillStyle = '#fff'; const w = 240 * (1 - k2); c.fillRect(-95 - w, -12 - h * .6, w * 2, 14 + h * 1.2); } } }); c.restore();
      if (k >= 1) C.text(c, 'PUF!', 540, 360, 160, { fill: '#8fd3ff', w: 900, rot: -.06, s: pop((t - ev.apaga - .12) * 6) });
    },
    racha(c, t, u, d) {
      const k = out((t - ev.racha + .2) / .5), [a, b] = shake(t, ev.racha, 34, .45), [e, f] = tremor(t, 8); c.save(); treme(c, a + e, b + f);
      cam(c, lerp(1, 1.1, ease(u / d)), 540, 1100, () => { still(c, 'c85R', (x) => { C.corredor85(x, W, H, { fy: 1080 }); C.porta(x, 180, 1080, .7, { n: '131', cor: '#2f7f78' }); C.porta(x, 900, 1080, .7, { n: '132', cor: '#2f7f78' }); x.fillStyle = 'rgba(60,20,90,.25)'; x.fillRect(0, 0, W, H); }); C.sumindo(c, W, H, t, colapso(t));
        C.glow(c, 540, 1500, 700, 'rgba(150,100,255,.9)', k * .7); C.racha(c, [[560, 1940], [470, 1780], [610, 1640], [480, 1500], [590, 1380], [500, 1260], [560, 1160], [530, 1090]], k, 190); const j = (1 - cl(k * 1.2)) * 0 + k * 40;
        C.toon(c, 'nina', { x: 285 - j, y: 1600 - Math.sin(k * 3.14) * 60, s: 1.02, t, talk: talk(t), mouth: 'o', brow: 'up', big: 1.15, blink: 0, look: [.7, .8], armL: [-210, 0], armR: [200, 10], rot: -k * .07 }); C.dog(c, { x: 800 + j, y: 1620 - Math.sin(k * 3.14) * 50, s: .98, t, flip: 1, scared: 1, look: [.4, .6] }); }); c.restore();
      C.text(c, 'CRAC!', 540, 420, 200, { fill: '#ffcf33', w: 900, rot: -.07, s: pop((t - ev.racha) * 6) });
    },
    corre(c, t, u, d) {
      const [e, f] = tremor(t, 7), h = (k) => -Math.abs(Math.sin(t * 9 + k)) * 46; c.save(); treme(c, e, f);
      cam(c, 1.06, 540, 960, () => { corredorLargo(c, u * 1500); for (let i = 0; i < 3; i++) { const x = ((i * 900 - u * 1500) % 2700 + 2700) % 2700 - 400; C.porta(c, x, 1180, .74, { cor: '#2f7f78' }); } C.sumindo(c, W, H, t, colapso(t));
        // o vazio engole o chão atrás deles
        const B = []; for (let i = 0; i < 9; i++) B.push([40 + (i % 2) * 70 + Math.sin(t * 9 + i) * 18, i * 245 - 20]); C.poly(c, [[-80, -40], ...B, [-80, 1960]], '#1c0f3d', 14, '#8a5cf0');
        for (let i = 0; i < 7; i++) { const x = W + 200 - ((t * 2600 + i * 330) % 1700), y = 260 + i * 190; C.line(c, [[x, y], [x + 190, y]], 11, 'rgba(255,255,255,.55)'); }
        C.toon(c, 'zelador', { x: 215, y: 1375 + h(1), s: .76, t, walk: t * 13, look: [1, 0], mouth: 'o', brow: 'worry', armL: [-170, 20], armR: [200, 30], rot: .07, noShadow: 1, blink: 0 }); C.toon(c, 'dupla2', { x: 448, y: 1385 + h(2), s: .72, t, walk: t * 14, look: [1, 0], mouth: 'grin', brow: 'worry', armL: [-190, 40], armR: [205, 0], rot: .08, noShadow: 1, blink: 0 }); C.toon(c, 'nina', { x: 715, y: 1390 + h(0), s: .76, t, walk: t * 15, look: [1, -.1], talk: talk(t), mouth: 'flat', brow: 'angry', armL: [-190, 40], armR: [215, -10], rot: .08, noShadow: 1, blink: 0 }); C.dog(c, { x: 915, y: 1425 + h(3) * .7, s: .58, t, look: [.8, -.2] });
      }); c.restore();
      C.tag(c, 'EU', 735, 700, 78, (t - ev.eu) * 5, { rot: -.05 }); C.tag(c, 'ELA', 480, 690, 78, (t - ev.ela) * 5, { fill: '#8fd3ff', rot: .04 }); C.tag(c, 'ZELADOR', 262, 560, 66, (t - ev.zel) * 5, { fill: '#fff', rot: -.04 }); C.tag(c, 'PASTEL', 890, 1180, 56, (t - ev.pastel) * 5, { fill: '#ffb14a', rot: .05 });
    },
    olha(c, t, u, d) {
      const [e, f] = tremor(t, 4); c.save(); treme(c, e, f); cam(c, lerp(1, 1.14, ease(u / d)), 540, 950, () => { still(c, 'intB', (x) => C.interior(x, W, H, 'rgba(90,50,20,.18)'), 9); C.glow(c, 540, 200, 900, 'rgba(255,220,140,.9)', .6); C.toon(c, 'nina', { x: 540, y: 2030, s: 1.66, t, talk: talk(t), mouth: 'flat', brow: 'worry', big: 1.12, blink: 0, look: [.15, -1], sweat: 1, tilt: -.04 }); }); c.restore();
      C.at(c, 850, 470, pop(u * 4), .12, () => C.text(c, '!', 0, 0, 330, { fill: '#ffcf33', w: 900 }));
    },
    placa(c, t, u, d) {
      const [e, f] = tremor(t, 4); c.save(); treme(c, e, f); cam(c, lerp(1, 1.12, ease(u / d)), 540, 800, () => { still(c, 'intC', (x) => { const g = x.createLinearGradient(0, 0, W, 0); g.addColorStop(0, '#6d7a93'); g.addColorStop(.5, '#a3b0c6'); g.addColorStop(1, '#66728b'); x.fillStyle = g; x.fillRect(0, 0, W, H); for (let i = 1; i < 4; i++) C.line(x, [[i * W / 4, 0], [i * W / 4, H]], 5, 'rgba(31,36,64,.45)'); C.rr(x, 60, 1560, W - 120, 46, 22, '#dfe5ee', 8); }); C.glow(c, 540, 780, 900, 'rgba(255,230,160,.8)', .4); C.placa(c, 540, 790, 1.08, cl(t - ev.duas, 0, 9), t); }); c.restore();
    },
    tres(c, t, u, d) {
      const [e, f] = tremor(t, 4); c.save(); treme(c, e, f); cam(c, lerp(1, 1.07, ease(u / d)), 540, 1000, () => { still(c, 'intD', (x) => C.interior(x, W, H, 'rgba(60,20,60,.2)')); C.toon(c, 'zelador', { x: 860, y: 1690, s: .86, t, mouth: 'flat', brow: 'worry', look: [-.7, .2] }); C.toon(c, 'nina', { x: 220, y: 1700, s: .96, t, talk: talk(t), mouth: 'sad', brow: 'worry', look: [.8, 0] }); C.toon(c, 'dupla2', { x: 545, y: 1710, s: .96, t, mouth: 'sad', brow: 'worry', look: [-.3, .1] }); C.dog(c, { x: 400, y: 1850, s: .62, t, look: [.3, -.9] });
        num(c, 1, 220, 800, (t - ev.n1) * 5, '#2b6fd6'); num(c, 2, 545, 800, (t - ev.n2) * 5, '#2b6fd6'); num(c, 3, 860, 760, (t - ev.n3) * 5, '#e63946'); }); c.restore();
      C.tag(c, 'PASTEL VAI NO COLO', 540, 480, 66, (t - ev.colo) * 6, { fill: '#ffb14a', rot: -.03 });
    },
    zfica(c, t, u, d) {
      cam(c, lerp(1, 1.13, ease(u / d)), 540, 950, () => { still(c, 'quartoZ', (x) => verde(x, .12), 8); C.sumindo(c, W, H, t, colapso(t)); C.glow(c, 540, 900, 850, 'rgba(255,214,150,.8)', .5); C.toon(c, 'zelador', { x: 540, y: 2220, s: 1.64, t, talk: talk(t, 'zelador'), mouth: 'smile', brow: 'worry', big: 1.06, look: [-.3, 0], armL: [-60, 150], armR: [225, -40 + Math.sin(t * 5) * 20], tilt: .05, armsTop: 1 }); });
    },
    deq(c, t, u, d) {
      cam(c, lerp(1, 1.14, ease(u / d)), 540, 950, () => { still(c, 'quartoY', (x) => verde(x, .4), 9); C.sumindo(c, W, H, t, colapso(t)); C.glow(c, 540, 950, 850, 'rgba(120,200,255,.75)', .55); C.toon(c, 'dupla2', { x: 540, y: 2020, s: 1.7, t, talk: talk(t, 'dupla') * .9, mouth: 'sad', brow: 'worry', big: 1.2, blink: 0, look: [0, -.3], tilt: -.06, armL: [-40, 120], armR: [50, 120], armsTop: 1 }); for (const [x, o] of [[412, .1], [668, .5]]) { const q = cl((u - o) / 1.1); if (q > 0) C.lagrima(c, x, 1280 + q * q * 120, .95, 1 - cl(q * 4 - 3)); } });
    },
    escolha(c, t, u) {
      const a = out((t - ev.A + .1) * 4), b = out((t - ev.B + .1) * 4), hot = t > ev.comenta, pu = hot ? 1 + .05 * Math.sin((t - ev.comenta) * 9) : 1;
      if (a < 1 || b < 1) rays(c, 540, 1000, '#2b2560', '#39317a', t);
      if (a < 1) { C.toon(c, 'nina', { x: 540, y: 1980, s: 1.6, t, talk: talk(t), brow: 'worry', mouth: 'wavy', look: [Math.sin(t * 5) * .8, .1], armL: [-250, 40], armR: [250, 40] }); for (const s of [-1, 1]) C.text(c, '?', 540 + s * 330, 520 + Math.sin(t * 5 + s) * 24, 260, { fill: '#ffcf33', w: 900, rot: s * .18, s: pop(u * 4) }); }
      const half = (k, y0, dir, fn) => { if (k <= 0) return; c.save(); c.translate(dir * (1 - k) * W, 0); c.beginPath(); c.rect(0, y0, W, 960); c.clip(); fn(); c.restore(); };
      // dentro do elevador (esquerda) vão dois; do lado de fora (direita) fica um
      const painel = (y0, par, fora, pe) => {
        const g = c.createLinearGradient(0, y0, 0, y0 + 960); g.addColorStop(0, '#fff0c0'); g.addColorStop(1, '#d9a860'); c.fillStyle = g; c.fillRect(0, y0, 720, 960); for (const x of [150, 420]) C.line(c, [[x, y0], [x, y0 + 960]], 5, 'rgba(120,80,40,.5)'); C.line(c, [[0, pe - 250], [700, pe - 250]], 16, '#8d6b4a'); c.fillStyle = '#9b6a3a'; c.fillRect(0, pe - 40, 720, 500); C.line(c, [[0, pe - 40], [720, pe - 40]], 8);
        c.fillStyle = '#1c0f3d'; c.fillRect(700, y0, 400, 960); for (let i = 0; i < 16; i++) C.circ(c, 720 + U.hash(i, 31) * 350, y0 + ((U.hash(i, 32) * 960 - t * 40 * (1 + i % 3)) % 960 + 960) % 960, 3 + i % 4, i % 3 ? '#b48cff' : '#fff', 0); C.glow(c, 900, pe - 260, 380, 'rgba(160,110,255,.9)', .5); C.ell(c, 900, pe + 6, 168, 36, '#8a4b2a', 8); C.poly(c, [[738, pe + 14], [1062, pe + 14], [980, pe + 74], [820, pe + 88]], '#6d381e', 8);
        fora(); C.rr(c, 655, y0 - 30, 74, 1020, 0, '#93a0ba', 9); C.line(c, [[680, y0], [680, y0 + 960]], 5, '#6d7a93'); par(); };
      half(a, 0, -1, () => painel(0, () => { C.toon(c, 'dupla2', { x: 470, y: 925, s: .64, t, mouth: 'grin', brow: 'worry', look: [-.3, 0], noShadow: 1 }); C.toon(c, 'nina', { x: 190, y: 925, s: .64, t, mouth: 'smile', brow: 'worry', look: [.9, 0], noShadow: 1 }); }, () => C.toon(c, 'zelador', { x: 900, y: 890, s: .5, t, mouth: 'smile', brow: 'worry', look: [-.6, 0], armR: [200, -110 + Math.sin(t * 7) * 30], noShadow: 1 }), 890));
      if (b > 0 && a >= 1 && b < 1) { c.fillStyle = '#2b2560'; c.fillRect(0, 960, W, 960); } else if (a > 0 && b <= 0) { c.save(); c.globalAlpha = a; c.fillStyle = '#2b2560'; c.fillRect(0, 960, W, 960); C.text(c, '?', 540, 1210, 330, { fill: '#ffcf33', w: 900, rot: Math.sin(t * 4) * .1 }); c.restore(); }
      half(b, 960, 1, () => painel(960, () => { C.toon(c, 'zelador', { x: 475, y: 1700, s: .52, t, mouth: 'smile', brow: 'up', look: [-.5, .2], noShadow: 1 }); C.toon(c, 'nina', { x: 190, y: 1690, s: .64, t, mouth: 'sad', brow: 'worry', look: [.9, -.1], noShadow: 1 }); }, () => { C.toon(c, 'dupla2', { x: 900, y: 1655, s: .58, t, mouth: 'sad', brow: 'worry', big: 1.1, look: [-.6, 0], armR: [200, -110 + Math.sin(t * 7) * 30], noShadow: 1 }); C.lagrima(c, 851, 1394 + ((t * .8) % 1) * 46, .42, 1 - (t * .8) % 1); }, 1655));
      if (a >= .9) { C.line(c, [[0, 960], [W * Math.max(b, a), 960]], 22); C.line(c, [[0, 960], [W, 960]], 10, '#fff'); }
      const card = (k, L, txt, y, col, s) => { if (k <= 0) return; C.at(c, 170, y, s * pop(k), -.05, () => { C.circ(c, 8, 12, 118, 'rgba(10,12,30,.4)', 0); C.circ(c, 0, 0, 116, col, 10); C.circ(c, 0, 0, 98, null, 6, '#fff'); C.text(c, L, 0, 12, 170, { stroke: null, w: 900 }); }); C.at(c, 555, y, s * pop(k), 0, () => { const z = 50; c.font = `900 ${z}px Poppins`; const w = c.measureText(txt).width + 60; C.rr(c, -250, -54, w, 108, 26, '#fff', 8); C.text(c, txt, -220, 5, z, { fill: INK, stroke: null, w: 900, align: 'left' }); }); };
      card((t - ev.A) * 4, 'A', 'DESCER COM ELA', 300, '#e63946', pu); card((t - ev.B) * 4, 'B', 'COM O ZELADOR', 1115, '#2b6fd6', hot ? 1 + .05 * Math.sin((t - ev.comenta) * 9 + 3.14) : 1);
      if (hot) C.tag(c, 'COMENTA A OU B!', 540, 955, 76, (t - ev.comenta) * 5, { rot: -.03 });
      if (t > ev.cap4 + .55) C.tag(c, 'CAPÍTULO 4: QUEM DESCE?', 540, 1455, 60, (t - ev.cap4 - .55) * 4, { fill: '#fff', rot: .02 });
    },
  };

  const legenda = (c, t) => {
    const k = S.caps.find((q) => t >= q.t && t < q.end); if (!k) return; const sz = 84; c.font = `800 ${sz}px Poppins`; const sp = 24, ws = k.words.map((w) => c.measureText(w[0]).width), tot = ws.reduce((a, b) => a + b, 0) + sp * (ws.length - 1);
    let act = 0; k.words.forEach((w, i) => { if (t >= w[1] - .03) act = i; });
    const s = lerp(.86, 1, out((t - k.t) * 9)) * Math.min(1, 900 / tot); C.at(c, 540, 1455, s, 0, () => { let x = -tot / 2; k.words.forEach((w, i) => { C.text(c, w[0], x, 0, sz, { fill: i === act ? (k.who === 'dupla' ? '#8fd3ff' : '#ffd23f') : '#fff', lw: 22, align: 'left' }); x += ws[i] + sp; }); });
  };

  const HARD = { sou: 1, cor: 1, zgrita: 1, tvoff: 1, racha: 1, placa: 1 }, D = .11; let buf;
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
