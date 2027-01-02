// Elenco e peças de cenário: vetor chapado, contorno azul-marinho, olhos grandes.
(function () {
  const INK = '#1f2440', TAU = Math.PI * 2;
  const C = globalThis.C = { INK };
  const cl = C.cl = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
  C.ease = (x) => { x = cl(x); return x * x * (3 - 2 * x); };
  C.out = (x) => 1 - Math.pow(1 - cl(x), 3);
  C.pop = (x) => { x = cl(x); return x <= 0 ? 0 : 1 + 2.2 * Math.pow(x - 1, 3) + 1.2 * Math.pow(x - 1, 2); };
  const lerp = C.lerp = (a, b, k) => a + (b - a) * k;
  const shape = C.shape = (c, fill, lw = 7, stroke = INK) => { if (fill) { c.fillStyle = fill; c.fill(); } if (lw) { c.lineWidth = lw; c.strokeStyle = stroke; c.lineJoin = c.lineCap = 'round'; c.stroke(); } };
  C.rr = (c, x, y, w, h, r, fill, lw = 7, stroke) => { c.beginPath(); c.roundRect(x, y, w, h, r); shape(c, fill, lw, stroke); };
  C.circ = (c, x, y, r, fill, lw = 7, stroke) => { c.beginPath(); c.arc(x, y, r, 0, TAU); shape(c, fill, lw, stroke); };
  C.ell = (c, x, y, rx, ry, fill, lw = 7, stroke, rot = 0) => { c.beginPath(); c.ellipse(x, y, rx, ry, rot, 0, TAU); shape(c, fill, lw, stroke); };
  C.line = (c, pts, lw = 7, stroke = INK) => { c.beginPath(); pts.forEach((p, i) => (i ? c.lineTo(...p) : c.moveTo(...p))); c.lineWidth = lw; c.strokeStyle = stroke; c.lineJoin = c.lineCap = 'round'; c.stroke(); };
  C.poly = (c, pts, fill, lw = 7, stroke) => { c.beginPath(); pts.forEach((p, i) => (i ? c.lineTo(...p) : c.moveTo(...p))); c.closePath(); shape(c, fill, lw, stroke); };
  C.at = (c, x, y, s, r, fn) => { c.save(); c.translate(x, y); c.rotate(r || 0); c.scale(Array.isArray(s) ? s[0] : s, Array.isArray(s) ? s[1] : s); fn(); c.restore(); };
  C.text = (c, str, x, y, size, { fill = '#fff', stroke = INK, lw = size * 0.2, w = 800, align = 'center', rot = 0, s = 1 } = {}) => {
    c.save(); c.translate(x, y); c.rotate(rot); c.scale(s, s);
    c.font = `${w} ${size}px Poppins`; c.textAlign = align; c.textBaseline = 'middle'; c.lineJoin = 'round';
    if (stroke && lw) { c.lineWidth = lw; c.strokeStyle = stroke; c.strokeText(str, 0, 0); }
    c.fillStyle = fill; c.fillText(str, 0, 0); c.restore();
  };
  // etiqueta amarela
  C.tag = (c, str, x, y, size, k, { rot = -0.07, fill = '#ffcf33', col = INK } = {}) => {
    if (k <= 0) return; C.at(c, x, y, C.pop(k), rot, () => {
      c.font = `900 ${size}px Poppins`; const w = c.measureText(str).width + size * 0.8;
      C.rr(c, -w / 2 + 6, -size * 0.75 + 12, w, size * 1.5, 22, 'rgba(15,18,40,.35)', 0);
      C.rr(c, -w / 2, -size * 0.75, w, size * 1.5, 22, fill, 8);
      C.text(c, str, 0, size * 0.06, size, { fill: col, stroke: null, w: 900 });
    });
  };
  C.glow = (c, x, y, r, col, a = 1) => { const g = c.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, col); g.addColorStop(1, 'rgba(0,0,0,0)'); c.save(); c.globalAlpha = a; c.globalCompositeOperation = 'screen'; c.fillStyle = g; c.fillRect(x - r, y - r, 2 * r, 2 * r); c.restore(); };

  // ---------- personagem ----------
  C.P = {
    nina: { skin: '#a9693f', skin2: '#8f5532', hair: '#2b1b1e', do: 'puffs', shirt: '#ffc62e', shirt2: '#eda51c', pants: '#2a9d8f', shoe: '#e63946', iris: '#7a4a1e', style: 'capa', legH: 130, tw: 270, th: 275 },
    menina85: { skin: '#a9693f', skin2: '#8f5532', hair: '#2b1b1e', do: 'puffs', shirt: '#d98f8f', shirt2: '#c27777', pants: '#a9693f', shoe: '#3a3a4a', iris: '#7a4a1e', style: 'vestido', legH: 120, tw: 250, th: 260 },
    zelador: { skin: '#e8b48c', skin2: '#d09a72', hair: '#4a342a', do: 'curto', shirt: '#4e79a7', shirt2: '#3d638c', pants: '#36507a', shoe: '#3b2a22', iris: '#4c7a4c', style: 'macacao', legH: 300, tw: 290, th: 300, hat: 'bone', bigode: '#4a342a' },
    anselmo: { skin: '#f0c4a0', skin2: '#dba884', hair: '#f3f3f3', do: 'careca', shirt: '#6fa8dc', shirt2: '#5a8fc0', pants: '#6fa8dc', shoe: '#8b5a3c', iris: '#5b7fae', style: 'pijama', legH: 230, tw: 300, th: 300, barba: '#f4f1ea', glasses: '#8b5a3c' },
    sindica: { skin: '#f2c9a8', skin2: '#dfae8a', hair: '#b9bccb', do: 'coque', shirt: '#7b3fa0', shirt2: '#642f85', pants: '#f2c9a8', shoe: '#2b2140', iris: '#6a4c93', style: 'vestido', legH: 230, tw: 310, th: 330, glasses: '#e63946' },
  };
  C.toon = (c, who, o = {}) => {
    const p = { ...C.P[who], ...o }, { legH, tw, th } = p, s = p.s || 1, back = p.back;
    c.save(); c.translate(p.x || 0, p.y || 0); c.rotate(p.rot || 0); c.scale((p.flip ? -1 : 1) * s, s);
    const bob = p.walk != null ? -Math.abs(Math.sin(p.walk)) * 14 : Math.sin((p.t || 0) * 3.2) * 3;
    if (!p.noShadow) { c.fillStyle = 'rgba(15,18,40,.25)'; c.beginPath(); c.ellipse(0, 6, tw * 0.7, 26, 0, 0, TAU); c.fill(); }
    // pernas
    for (const sd of [-1, 1]) {
      const ph = p.walk != null ? Math.sin(p.walk + (sd > 0 ? Math.PI : 0)) : 0, lx = sd * tw * 0.2, fx = lx + ph * 40, fy = -Math.max(0, ph) * 26;
      C.line(c, [[lx, -legH - 30], [lerp(lx, fx, .5), -legH / 2], [fx, fy - 26]], 76); C.line(c, [[lx, -legH - 30], [lerp(lx, fx, .5), -legH / 2], [fx, fy - 26]], 62, p.pants);
      c.beginPath(); c.moveTo(fx - 50, fy); c.quadraticCurveTo(fx - 50, fy - 52, fx, fy - 52); c.quadraticCurveTo(fx + 54, fy - 48, fx + 54, fy); c.closePath(); shape(c, p.shoe);
      if (who === 'nina') { C.rr(c, fx - 44, fy - 92, 88, 52, 12, p.shoe); }
    }
    c.translate(0, bob);
    const top = -legH - th, hx = (p.lean || 0) * 30, hy = top - 118;
    // marias-chiquinhas atrás da cabeça
    const puff = (x, y, r) => { c.beginPath(); for (let i = 0; i <= 10; i++) { const a = i / 10 * TAU; const px = x + Math.cos(a) * r * 0.8, py = y + Math.sin(a) * r * 0.8; c.moveTo(px + r * .36, py); c.arc(px, py, r * 0.36, 0, TAU); } c.lineWidth = 14; c.strokeStyle = INK; c.stroke(); c.fillStyle = p.hair; c.fill(); c.beginPath(); c.arc(x, y, r * .9, 0, TAU); c.fill(); };
    if (p.do === 'puffs') for (const sd of [-1, 1]) { puff(hx + sd * 158, hy - 92, 76); C.circ(c, hx + sd * 116, hy - 62, 20, '#ff6b9a', 6); }
    if (p.do === 'coque') { C.circ(c, hx, hy - 170, 66, p.hair); C.line(c, [[hx - 84, hy - 205], [hx + 84, hy - 140]], 9, '#e63946'); }
    // tronco
    const w0 = tw * 0.42, w1 = p.style === 'capa' || p.style === 'vestido' ? tw * 0.62 : tw * 0.5, bot = -legH + (p.style === 'capa' ? 14 : p.style === 'vestido' ? 40 : 0);
    const torso = () => { c.beginPath(); c.moveTo(-w0 + 30, top); c.lineTo(w0 - 30, top); c.quadraticCurveTo(w0 + 14, top + 6, w0 + 14, top + 60); c.lineTo(w1, bot); c.quadraticCurveTo(0, bot + 16, -w1, bot); c.lineTo(-w0 - 14, top + 60); c.quadraticCurveTo(-w0 - 14, top + 6, -w0 + 30, top); c.closePath(); };
    torso(); shape(c, p.shirt);
    c.save(); torso(); c.clip(); c.fillStyle = p.shirt2; c.beginPath(); c.moveTo(w0 * .45, top); c.quadraticCurveTo(w1 * .35, bot - 90, w1 * .6, bot + 30); c.lineTo(w1 + 60, bot + 30); c.lineTo(w1 + 60, top); c.fill();
    if (p.style === 'pijama') { c.globalAlpha = .55; for (let i = -4; i < 5; i++) C.line(c, [[i * 44, top], [i * 44, bot]], 9, '#fff'); c.globalAlpha = 1; }
    if (p.style === 'macacao' && !back) { c.fillStyle = '#e9e2d0'; c.fillRect(-w0 - 20, top, 2 * w0 + 40, 60); C.rr(c, -80, top + 55, 160, 300, 18, p.pants); C.line(c, [[-74, top], [-74, top + 75]], 22, p.pants); C.line(c, [[74, top], [74, top + 75]], 22, p.pants); C.circ(c, -60, top + 80, 10, '#ffcf33', 4); C.circ(c, 60, top + 80, 10, '#ffcf33', 4); }
    if (p.style === 'capa') C.line(c, [[-w1 - 10, bot - 34], [w1 + 10, bot - 34]], 8, p.shirt2);
    c.restore(); torso(); shape(c, null);
    if (!back && (p.style === 'capa' || p.style === 'pijama')) { C.line(c, [[0, top + 26], [0, bot - 2]], 6); for (let i = 0; i < 3; i++) C.circ(c, 22, top + 70 + i * 62, 11, p.style === 'capa' ? '#fff' : '#2f5d8c', 5); }
    if (!back && p.style === 'capa') C.rr(c, -92, bot - 100, 66, 46, 10, p.shirt2, 6);
    if (p.style === 'capa') C.ell(c, 0, top + 12, 92, 26, p.shirt2, 7);
    if (who === 'sindica') for (let i = -3; i < 4; i++) C.circ(c, i * 24, top + 34 - Math.abs(i) * 7, 13, '#fff', 5);
    // braços: alvo da mão em coordenadas locais (x, y relativo ao topo do tronco)
    const arm = (sd, h) => {
      const sx = sd * (w0 - 4), sy = top + 52; const [ax, ay] = h || [sd * (w1 + 26), th * 0.72];
      const ex = (sx + ax) / 2 + sd * (h ? 62 : 26), ey = (sy + top + ay) / 2 + (ay < 0 ? 20 : 34), hyy = top + ay;
      const path = () => { c.beginPath(); c.moveTo(sx, sy); c.quadraticCurveTo(ex, ey, ax, hyy); c.lineCap = 'round'; };
      C.circ(c, ax + (ax - ex) * .12, hyy + (hyy - ey) * .12, 32, p.skin);
      path(); c.lineWidth = 76; c.strokeStyle = INK; c.stroke(); path(); c.lineWidth = 62; c.strokeStyle = sd > 0 ? p.shirt2 : p.shirt; c.stroke();
      if (h) { C.circ(c, ax + (ax - ex) * .3, hyy + (hyy - ey) * .3, 33, p.skin); }
    };
    const arms = () => { arm(-1, p.armL); arm(1, p.armR); };
    if (!p.armsTop) arms();
    // cabeça
    c.save(); c.translate(hx, hy); c.rotate(p.tilt || 0);
    for (const sd of [-1, 1]) C.circ(c, sd * 160, 16, 30, p.skin);
    C.ell(c, 0, 0, 166, 142, p.skin);
    c.save(); c.beginPath(); c.ellipse(0, 0, 163, 139, 0, 0, TAU); c.clip(); c.fillStyle = p.skin2; c.globalAlpha = .5; c.beginPath(); c.ellipse(-24, -18, 176, 150, 0, 0, TAU); c.rect(-300, -300, 600, 600); c.fill('evenodd'); c.globalAlpha = 1;
    if (back) { c.fillStyle = p.do === 'careca' ? p.skin : p.hair; c.fillRect(-200, -200, 400, 292); }
    else if (p.do === 'puffs') { c.fillStyle = p.hair; c.beginPath(); c.moveTo(-200, -200); c.lineTo(-200, -20); c.quadraticCurveTo(-130, -96, 0, -84); c.quadraticCurveTo(130, -96, 200, -20); c.lineTo(200, -200); c.fill(); C.line(c, [[0, -150], [0, -88]], 6, p.skin2); }
    else if (p.do === 'curto') { c.fillStyle = p.hair; c.fillRect(-200, -200, 400, 130); }
    else if (p.do === 'coque') { c.fillStyle = p.hair; c.beginPath(); c.moveTo(-200, -200); c.lineTo(-200, 10); c.quadraticCurveTo(-110, -50, -30, -110); c.quadraticCurveTo(110, -60, 200, 10); c.lineTo(200, -200); c.fill(); }
    c.restore();
    c.beginPath(); c.ellipse(0, 0, 166, 142, 0, 0, TAU); shape(c, null);
    if (back && p.do === 'puffs') C.line(c, [[0, -138], [0, 86]], 6, '#51353a');
    if (p.do === 'careca') for (const sd of [-1, 1]) for (const [a, b, r] of [[158, -34, 30], [168, 2, 27]]) C.circ(c, sd * a, b, r, p.hair, 6);
    if (!back) {
      const [lx, ly] = p.look || [0, 0], bl = p.blink ?? ((((p.t || 0) + (who.length * .37)) % 3.1) < 0.11 ? 1 : 0), big = p.big || 1;
      for (const sd of [-1, 1]) {
        const x = sd * 62, y = 8;
        if (bl) { c.beginPath(); c.arc(x, y - 6, 38, .25, Math.PI - .25); shape(c, null, 9); }
        else {
          C.ell(c, x, y, 50 * big, 55 * big, '#fff', 7);
          const ix = x + lx * 18, iy = y + ly * 18, ir = 30;
          C.circ(c, ix, iy, ir, p.iris, 5); C.circ(c, ix, iy, 16 / Math.sqrt(big), '#14162b', 0); C.circ(c, ix + 10, iy - 12, 9, '#fff', 0); C.circ(c, ix - 10, iy + 11, 5, 'rgba(255,255,255,.8)', 0);
          if (p.meio) { c.save(); c.beginPath(); c.ellipse(x, y, 50, 55, 0, 0, TAU); c.clip(); c.fillStyle = p.skin2; c.fillRect(x - 60, y - 60, 120, 50); C.line(c, [[x - 60, y - 10], [x + 60, y - 10]], 7); c.restore(); }
          if (who !== 'zelador' && who !== 'anselmo') C.line(c, [[x + sd * 42, y - 34], [x + sd * 60, y - 50]], 7);
        }
        if (p.glasses) C.circ(c, x, y, 62, null, 11, p.glasses);
        const br = p.brow || 'normal', by = y - (p.glasses ? 84 : 78) - (br === 'up' ? 12 : 0), sl = br === 'angry' ? 20 : br === 'worry' || br === 'up' ? -13 : -2;
        C.line(c, [[x - sd * 36, by + sl], [x, by - 7], [x + sd * 36, by - sl * .6]], 13, p.do === 'careca' ? '#dcdce6' : p.do === 'puffs' ? '#1a1012' : p.do === 'coque' ? '#5d6078' : p.hair);
        c.fillStyle = 'rgba(235,80,90,.32)'; c.beginPath(); c.ellipse(sd * 112, 62, 28, 17, 0, 0, TAU); c.fill();
      }
      if (p.glasses) C.line(c, [[-10, 6], [10, 6]], 10, p.glasses);
      c.beginPath(); c.arc(0, 48, 13, .3, Math.PI - .3); shape(c, null, 6, p.skin2);
      if (p.barba) { c.beginPath(); c.moveTo(-128, 62); c.quadraticCurveTo(-60, 74, 0, 72); c.quadraticCurveTo(60, 74, 128, 62); c.quadraticCurveTo(120, 200, 0, 214); c.quadraticCurveTo(-120, 200, -128, 62); shape(c, p.barba); }
      const m = p.mouth || 'smile', my = 94, tk = p.talk || 0;
      const mo = (w, h, teeth) => { c.beginPath(); c.moveTo(-w, my - 8); c.quadraticCurveTo(0, my - 2, w, my - 8); c.quadraticCurveTo(w * .8, my + h, 0, my + h); c.quadraticCurveTo(-w * .8, my + h, -w, my - 8); c.save(); shape(c, '#6d1b2b', 0); c.clip(); c.fillStyle = '#f0616d'; c.beginPath(); c.ellipse(0, my + h, w * .6, h * .45, 0, 0, TAU); c.fill(); if (teeth) { c.fillStyle = '#fff'; c.fillRect(-w, my - 14, 2 * w, 17); } c.restore(); shape(c, null, 6); };
      if (tk > .12 && m !== 'o') mo(26 + tk * 14, 8 + tk * 34, true);
      else if (m === 'o') C.ell(c, 0, my + 4, 19 + tk * 5, 20 + tk * 12, '#6d1b2b', 6);
      else if (m === 'grin') mo(48, 40, true);
      else if (m === 'smile') { c.beginPath(); c.arc(0, my - 24, 34, .5, Math.PI - .5); shape(c, null, 7); }
      else if (m === 'sad') { c.beginPath(); c.arc(0, my + 26, 30, Math.PI + .5, -.5); shape(c, null, 7); }
      else if (m === 'wavy') { c.beginPath(); c.moveTo(-34, my); c.bezierCurveTo(-14, my - 22, 10, my + 20, 34, my - 4); shape(c, null, 7); }
      else C.line(c, [[-26, my], [26, my]], 7);
      if (p.bigode) { c.beginPath(); c.moveTo(0, 62); c.quadraticCurveTo(-60, 56, -72, 90); c.quadraticCurveTo(-30, 92, 0, 80); c.quadraticCurveTo(30, 92, 72, 90); c.quadraticCurveTo(60, 56, 0, 62); shape(c, p.bigode, 5); }
      if (p.sweat) { const q = (p.t * 1.1) % 1; c.globalAlpha = 1 - q * .7; C.at(c, -186, -46 + q * 60, 1, 0, () => { c.beginPath(); c.moveTo(0, -30); c.quadraticCurveTo(24, 8, 0, 14); c.quadraticCurveTo(-24, 8, 0, -30); shape(c, '#8fd3ff', 5); }); c.globalAlpha = 1; }
    }
    if (p.hat === 'bone') C.bone(c, 0, -66);
    c.restore();
    if (p.armsTop) arms();
    if (p.hold) p.hold(c, top);
    c.restore();
  };
  C.bone = (c, x, y) => C.at(c, x, y, 1, 0, () => { c.beginPath(); c.moveTo(-150, 6); c.quadraticCurveTo(-140, -122, 0, -122); c.quadraticCurveTo(140, -122, 150, 6); c.closePath(); shape(c, '#8c2f39'); C.rr(c, -176, -8, 352, 30, 15, '#6d2430'); C.rr(c, -34, -84, 68, 48, 10, '#ffcf33', 6); });
  C.lanterna = (c, x, y, r, on = 1, len = 900) => C.at(c, x, y, 1, r, () => {
    if (on) { const g = c.createLinearGradient(40, 0, len, 0); g.addColorStop(0, 'rgba(255,244,190,.75)'); g.addColorStop(1, 'rgba(255,244,190,0)'); c.fillStyle = g; c.beginPath(); c.moveTo(56, -30); c.lineTo(len, -len * .28); c.lineTo(len, len * .28); c.lineTo(56, 30); c.fill(); }
    C.rr(c, -62, -21, 90, 42, 10, '#e63946'); C.poly(c, [[26, -22], [62, -38], [62, 38], [26, 22]], '#ff8a5c'); C.rr(c, -30, -30, 24, 12, 4, '#fff', 5);
  });
  // ---------- Pastel, o vira-lata caramelo ----------
  C.dog = (c, o = {}) => {
    const { x = 0, y = 0, s = 1, t = 0, bark = 0, walk = null, flip, look = [0, 0], scared, cape } = o, A = '#d98a3d', B = '#c07430', L = '#f6dcb4';
    c.save(); c.translate(x, y); c.scale((flip ? -1 : 1) * s, s);
    c.fillStyle = 'rgba(15,18,40,.25)'; c.beginPath(); c.ellipse(0, 4, 190, 22, 0, 0, TAU); c.fill();
    const wg = Math.sin(t * (scared ? 30 : 16)) * (scared ? .06 : .35);
    C.at(c, -140, -150, 1, -.6 + wg + (scared ? 1.5 : 0), () => { C.line(c, [[0, 0], [-40, -50], [-44, -110]], 46); C.line(c, [[0, 0], [-40, -50], [-44, -110]], 32, A); });
    [-110, -60, 60, 108].forEach((lx, i) => { const ph = walk != null ? Math.sin(walk + i * 1.7) * 26 : 0; C.line(c, [[lx, -100], [lx + ph, -20]], 56); C.line(c, [[lx, -100], [lx + ph, -20]], 42, i % 2 ? A : B); C.ell(c, lx + ph + 8, -14, 34, 18, L, 6); });
    C.rr(c, -165, -200, 330, 130, 64, A); c.save(); c.beginPath(); c.roundRect(-162, -197, 324, 124, 60); c.clip(); C.ell(c, 0, -62, 150, 34, L, 0); c.restore();
    c.translate(130 + bark * 16, -262 - bark * 18 + Math.sin(t * 4) * 3); c.rotate(-bark * .16);
    C.rr(c, -72, 78, 144, 30, 15, '#2a9d8f'); C.circ(c, 0, 116, 17, '#ffcf33', 6);
    C.ell(c, 0, 0, 122, 106, A);
    for (const sd of [-1, 1]) { c.beginPath(); c.moveTo(sd * 70, -88); c.quadraticCurveTo(sd * 190, -110, sd * 158, 34); c.quadraticCurveTo(sd * 118, 32, sd * 96, -20); c.closePath(); shape(c, B); }
    for (const sd of [-1, 1]) { C.ell(c, sd * 46, -16, 33, 37, '#fff', 6); C.circ(c, sd * 46 + look[0] * 10, -14 + look[1] * 10, 19, '#3a2413', 0); C.circ(c, sd * 46 + 7 + look[0] * 10, -23 + look[1] * 10, 6, '#fff', 0); C.line(c, o.bravo ? [[sd * 16, -52], [sd * 78, -84]] : [[sd * 30, -66 - (scared ? 8 : 0)], [sd * 62, -64 + (scared ? 8 : -4)]], o.bravo ? 15 : 9, o.bravo ? '#7a4217' : B); }
    if (bark > .1) C.ell(c, 0, 80, 34, 14 + 28 * bark, '#6d1b2b', 6);
    C.ell(c, 0, 48, 56, 36, L, 6); C.ell(c, 0, 30, 23, 16, INK, 0);
    if (o.bravo) { c.beginPath(); c.moveTo(-52, 62); c.quadraticCurveTo(0, 50, 52, 62); c.lineTo(44, 92); c.quadraticCurveTo(0, 104, -44, 92); c.closePath(); shape(c, '#6d1b2b', 6); for (const q of [-36, -14, 14, 36]) C.poly(c, [[q - 11, 60], [q + 11, 60], [q, 82]], '#fff', 4); } else if (!scared && bark <= .1) { c.beginPath(); c.moveTo(-16, 70); c.quadraticCurveTo(-18, 112, 0, 112); c.quadraticCurveTo(18, 112, 16, 70); shape(c, '#f0616d', 6); }
    if (!o.bravo) { c.beginPath(); c.moveTo(-24, 58); c.quadraticCurveTo(0, 78, 24, 58); shape(c, null, 6); }
    c.restore();
  };
  C.galinha = (c, x, y, s, t) => C.at(c, x, y - Math.abs(Math.sin(t * 9)) * 20 * s, s, Math.sin(t * 9) * .06, () => {
    C.line(c, [[-20, -40], [-20, 0], [0, 0]], 9, '#f08a24'); C.line(c, [[20, -40], [20, 0], [40, 0]], 9, '#f08a24');
    c.beginPath(); c.moveTo(-120, -170); c.quadraticCurveTo(-90, -20, 10, -34); c.quadraticCurveTo(100, -40, 96, -200); c.quadraticCurveTo(90, -260, 40, -250); c.quadraticCurveTo(0, -240, 0, -160); c.quadraticCurveTo(-50, -120, -120, -170); shape(c, '#fff');
    for (const i of [0, 1, 2]) C.circ(c, 32 + i * 22, -262 + Math.abs(i - 1) * 9, 15, '#e63946', 6); C.poly(c, [[94, -218], [136, -200], [94, -186]], '#f08a24', 6); C.circ(c, 58, -212, 17, '#fff', 5); C.circ(c, 62, -211, 8, INK, 0); C.ell(c, 100, -168, 10, 17, '#e63946', 5);
    c.beginPath(); c.moveTo(-50, -120); c.quadraticCurveTo(-10, -60, 40, -112); shape(c, null, 6);
  });

  // ---------- elevador e botões ----------
  C.painel = (c, x, y, s, { glow = 0, tape = 1, press = 0, t = 0, buraco } = {}) => C.at(c, x, y, s, 0, () => {
    C.rr(c, -250, -560, 500, 1120, 40, '#c3cad6', 9); C.rr(c, -222, -532, 444, 1064, 28, '#aab3c2', 5);
    for (const [a, b] of [[-205, -515], [205, -515], [-205, 515], [205, 515]]) C.circ(c, a, b, 11, '#e8ecf2', 4);
    for (let n = 1; n <= 12; n++) { const col = (n - 1) % 3, row = Math.floor((n - 1) / 3), bx = -130 + col * 130, by = 430 - row * 150; C.circ(c, bx, by, 53, '#eef1f6', 7); C.circ(c, bx, by, 41, '#fff', 4, '#b9c1cf'); C.text(c, String(n), bx, by + 4, 42, { fill: INK, stroke: null }); }
    const ty = -330;
    if (glow > 0) C.glow(c, 0, ty, 520, '#ff2a3a', glow);
    C.circ(c, 0, ty, 106 - press * 6, glow > .5 ? '#ff4d57' : '#8c2f39', 9); C.circ(c, 0, ty, 84 - press * 6, glow > .5 ? '#ff7a7a' : '#a83a46', 5); C.text(c, '13', 0, ty + 6, 92, { fill: glow > .5 ? '#fff' : '#f4d6d6', stroke: null, w: 900 });
    if (tape) for (const r of [-.45, .45]) C.at(c, 0, ty, 1, r, () => { C.rr(c, -215, -21, 430, 42, 4, '#ffcf33', 6); c.save(); c.beginPath(); c.rect(-212, -18, 424, 36); c.clip(); for (let i = -6; i < 7; i++) C.poly(c, [[i * 54, 24], [i * 54 + 24, 24], [i * 54 + 50, -24], [i * 54 + 26, -24]], INK, 0); c.restore(); });
  });
  C.interior = (c, W, H, tint) => {
    const g = c.createLinearGradient(0, 0, W, 0); g.addColorStop(0, '#6d7a93'); g.addColorStop(.5, '#a3b0c6'); g.addColorStop(1, '#66728b'); c.fillStyle = g; c.fillRect(0, 0, W, H);
    for (let i = 0; i <= 4; i++) C.line(c, [[i * W / 4, 0], [i * W / 4, H * .8]], 5, 'rgba(31,36,64,.45)');
    C.rr(c, 170, 230, W - 340, 720, 20, '#bcd3e6', 9); C.poly(c, [[260, 940], [520, 240], [620, 240], [360, 940]], 'rgba(255,255,255,.35)', 0); C.poly(c, [[430, 940], [690, 240], [720, 240], [460, 940]], 'rgba(255,255,255,.3)', 0);
    C.rr(c, 60, 1040, W - 120, 36, 18, '#dfe5ee', 7); c.fillStyle = '#3b4260'; c.fillRect(0, H * .8, W, H); C.line(c, [[0, H * .8], [W, H * .8]], 8);
    if (tint) { c.fillStyle = tint; c.fillRect(0, 0, W, H); }
  };
  // elevador visto do corredor: open 0..1
  C.elev = (c, x, y, s, { open = 0, num = '4', dentro, red } = {}) => C.at(c, x, y, s, 0, () => {
    C.rr(c, -300, -900, 600, 900, 14, '#4b5577', 10); c.save(); c.beginPath(); c.rect(-250, -850, 500, 850); c.clip();
    const g = c.createLinearGradient(0, -850, 0, 0); g.addColorStop(0, red ? '#ff8a7a' : '#fff0c0'); g.addColorStop(1, red ? '#a03040' : '#d9a860'); c.fillStyle = g; c.fillRect(-250, -850, 500, 850);
    C.line(c, [[-170, -850], [-170, -90]], 5); C.line(c, [[170, -850], [170, -90]], 5); C.poly(c, [[-250, 0], [-170, -90], [170, -90], [250, 0]], red ? '#6d2430' : '#9b6a3a'); C.line(c, [[-170, -380], [170, -380]], 14, '#8d6b4a');
    if (dentro) dentro();
    const d = open * 238; for (const sd of [-1, 1]) { C.rr(c, sd < 0 ? -250 - d : d, -852, 250, 860, 0, '#93a0ba', 8); C.rr(c, (sd < 0 ? -250 - d : d) + 40, -790, 170, 720, 10, '#a9b5cc', 5); }
    c.restore(); C.rr(c, -250, -850, 500, 850, 0, null, 9);
    C.rr(c, -120, -1040, 240, 116, 18, '#1a1d33', 9); C.text(c, num, 0, -978, 78, { fill: '#ff5a4d', stroke: null, w: 900 });
    C.rr(c, 330, -520, 64, 130, 14, '#c3cad6', 7); C.circ(c, 362, -480, 15, '#ffcf33', 5); C.circ(c, 362, -432, 15, '#eef1f6', 5);
  });
  C.corredor = (c, W, H, { wall = '#33406f', wall2 = '#2b3661', floor = '#4a3355', fy = 1420 } = {}) => {
    c.fillStyle = wall; c.fillRect(0, 0, W, H); for (let i = 0; i < 12; i += 2) { c.fillStyle = wall2; c.fillRect(i * 95, 0, 95, fy); }
    C.rr(c, -20, fy - 70, W + 40, 70, 0, '#56649a', 7); c.fillStyle = floor; c.fillRect(0, fy, W, H); C.line(c, [[0, fy], [W, fy]], 8);
    for (let i = 0; i < 4; i++) C.line(c, [[0, fy + 70 + i * i * 34 + i * 50], [W, fy + 70 + i * i * 34 + i * 50]], 4, 'rgba(20,20,45,.35)');
  };
  C.porta = (c, x, y, s, { nome, n = '', cor = '#9b5e3c', open = 0 } = {}) => C.at(c, x, y, s, 0, () => {
    C.rr(c, -230, -800, 460, 800, 8, '#2a2140', 10); if (open) { c.fillStyle = '#ffdf9a'; c.fillRect(-205, -775, 410, 775); }
    const w = 410 * (1 - open * .85); C.rr(c, -205, -775, w, 775, 6, cor, 8); if (!open) { C.rr(c, -160, -725, 320, 290, 10, null, 7, '#7a452a'); C.rr(c, -160, -385, 320, 320, 10, null, 7, '#7a452a'); C.circ(c, 165, -400, 19, '#ffcf33', 6); C.text(c, n, 0, -580, 100, { fill: '#ffcf33', lw: 14 }); }
    if (nome) { c.font = '800 46px Poppins'; const q = c.measureText(nome).width + 60; C.rr(c, -q / 2, -905, q, 80, 12, '#fff7e6', 7); C.text(c, nome, 0, -862, 46, { fill: INK, stroke: null }); }
  });
  C.pegada = (c, x, y, s, a = 1, r = 0) => { c.save(); c.globalAlpha = a; C.at(c, x, y, [s, s * .55], r, () => { C.ell(c, 0, 0, 34, 50, '#8fd3ff', 6, '#4e8fc7'); C.ell(c, 4, 74, 25, 28, '#8fd3ff', 6, '#4e8fc7'); for (let i = 0; i < 4; i++) C.circ(c, -30 + i * 20, -66 - (i === 1 || i === 2 ? 9 : 0), 11, '#8fd3ff', 4, '#4e8fc7'); C.ell(c, -10, -12, 8, 18, 'rgba(255,255,255,.7)', 0); }); c.restore(); };
})();
// ---------- novidades do capítulo 2 ----------
(function () {
  const C = globalThis.C, INK = C.INK, TAU = Math.PI * 2;
  // a dupla: a Nina de 1985, pálida e molhada (pegadas azuis)
  C.P.dupla = { ...C.P.menina85, skin: '#8d8299', skin2: '#736883', hair: '#1d1830', shirt: '#9db7d6', shirt2: '#829dbf', pants: '#8d8299', shoe: '#8d8299', iris: '#8fd3ff', legH: 130, tw: 255, th: 275 };
  C.P.nina85 = { ...C.P.menina85 };
  // papel de parede dos anos 80
  C.papel = (c, W, H, a = '#d98a43', b = '#b9612e', d = '#f3c877') => { c.fillStyle = a; c.fillRect(0, 0, W, H); for (let j = -1; j < 13; j++) for (let i = -1; i < W / 190 + 1; i++) { const x = i * 190 + (j % 2 ? 95 : 0), y = j * 165; C.ell(c, x, y, 82, 72, b, 0); C.ell(c, x, y, 56, 48, d, 0); C.ell(c, x, y, 27, 23, a, 0); } };
  C.corredor85 = (c, W, H, { fy = 1420, a, b, d, floor = '#7b2f2a' } = {}) => {
    C.papel(c, W, H, a, b, d); C.rr(c, -20, fy - 190, W + 40, 190, 0, '#8a4b2a', 8); for (let i = 0; i < 9; i++) C.rr(c, i * 130 - 20, fy - 165, 104, 140, 6, null, 6, '#6d381e');
    c.fillStyle = floor; c.fillRect(0, fy, W, H); C.line(c, [[0, fy], [W, fy]], 8); for (let i = 0; i < 4; i++) C.line(c, [[0, fy + 60 + i * i * 32 + i * 50], [W, fy + 60 + i * i * 32 + i * 50]], 10, i % 2 ? '#e0a33e' : '#a8453a');
  };
  C.luminaria85 = (c, x, on = 1) => { C.line(c, [[x, 0], [x, 110]], 7); c.beginPath(); c.moveTo(x - 95, 210); c.quadraticCurveTo(x - 90, 105, x, 105); c.quadraticCurveTo(x + 90, 105, x + 95, 210); c.closePath(); C.shape(c, '#e8622c'); if (on) { C.ell(c, x, 212, 40, 20, '#fff3c4', 5); C.glow(c, x, 230, 520, 'rgba(255,190,90,.8)', on); } };
  // relógio de parede; parado às 3:13, com o ponteiro dos segundos tremendo
  C.relogio = (c, x, y, r, t, cor = '#e63946', anda = 0, min = 13) => C.at(c, x, y, r / 100, 0, () => {
    C.circ(c, 6, 10, 108, 'rgba(15,18,40,.35)', 0); C.circ(c, 0, 0, 106, cor, 9); C.circ(c, 0, 0, 84, '#fff7e6', 6);
    for (let i = 0; i < 12; i++) { const a = i / 12 * TAU; C.line(c, [[Math.sin(a) * 68, -Math.cos(a) * 68], [Math.sin(a) * 76, -Math.cos(a) * 76]], i % 3 ? 5 : 10); }
    const h = (3 + min / 60) / 12 * TAU, m = min / 60 * TAU, s = anda ? (Math.floor(anda * 8) + Math.min(1, ((anda * 8) % 1) * 4)) / 60 * 5 * TAU : (12 / 60) * TAU + ((t * 2) % 1 < .18 ? .12 : 0);
    C.line(c, [[0, 0], [Math.sin(h) * 40, -Math.cos(h) * 40]], 14); C.line(c, [[0, 0], [Math.sin(m) * 60, -Math.cos(m) * 60]], 9); C.line(c, [[-Math.sin(s) * 14, Math.cos(s) * 14], [Math.sin(s) * 66, -Math.cos(s) * 66]], 5, '#e63946'); C.circ(c, 0, 0, 9, INK, 0);
  });
  C.telefone = (c, x, y, s, t) => C.at(c, x, y, s, 0, () => {
    C.ell(c, 0, 250, 330, 40, 'rgba(15,18,40,.35)', 0); c.beginPath(); c.moveTo(-290, 240); c.quadraticCurveTo(-280, 20, -170, -60); c.lineTo(170, -60); c.quadraticCurveTo(280, 20, 290, 240); c.closePath(); C.shape(c, '#d63a3a', 10);
    c.beginPath(); c.moveTo(-60, 232); c.quadraticCurveTo(-280, 232, -272, 190); c.lineTo(-240, 90); c.quadraticCurveTo(-220, 200, -60, 232); C.shape(c, '#b32a30', 0);
    C.rr(c, -215, -110, 90, 70, 16, '#b32a30', 8); C.rr(c, 125, -110, 90, 70, 16, '#b32a30', 8);
    C.at(c, 0, -140, 1, Math.sin(t * 2) * .012, () => { c.beginPath(); c.moveTo(-320, 40); c.quadraticCurveTo(-340, -70, -210, -72); c.quadraticCurveTo(0, -120, 210, -72); c.quadraticCurveTo(340, -70, 320, 40); c.quadraticCurveTo(250, 62, 190, 36); c.quadraticCurveTo(170, -12, 0, -14); c.quadraticCurveTo(-170, -12, -190, 36); c.quadraticCurveTo(-250, 62, -320, 40); c.closePath(); C.shape(c, '#e8504a', 10); });
    C.circ(c, 0, 90, 128, '#f6e6c8', 9); const r = Math.sin(Math.min(1, (t % 2.2) / 1.1) * Math.PI) * 1.6; for (let i = 0; i < 10; i++) { const a = -1.9 - i * .5 + r; C.circ(c, Math.cos(a) * 88, 90 + Math.sin(a) * 88, 21, '#3a2a3a', 5); } C.circ(c, 0, 90, 48, '#d63a3a', 7); C.text(c, '13', 0, 93, 42, { stroke: null, w: 900 });
  });
  C.tv = (c, x, y, s, t, dentro) => C.at(c, x, y, s, 0, () => {
    for (const q of [-1, 1]) { C.line(c, [[q * 20, -300], [q * 190, -560]], 11, INK); C.circ(c, q * 190, -560, 18, '#c3cad6', 6); C.line(c, [[q * 250, 280], [q * 300, 430]], 40); C.line(c, [[q * 250, 280], [q * 300, 430]], 24, '#6b3a20'); }
    C.rr(c, -400, -310, 800, 610, 50, '#96552d', 11); C.rr(c, -365, -275, 540, 540, 60, '#3a2418', 8);
    c.save(); c.beginPath(); c.roundRect(-335, -245, 480, 480, 80); c.fillStyle = '#9fc4c9'; c.fill(); c.clip(); if (dentro) dentro(); for (let i = 0; i < 26; i++) { c.fillStyle = `rgba(255,255,255,${.05 + .12 * U.hash(i, Math.floor(t * 15))})`; c.fillRect(-340, -250 + i * 20, 500, 7); } const b = ((t * .5) % 1) * 560 - 280; c.fillStyle = 'rgba(255,255,255,.2)'; c.fillRect(-340, b, 500, 46); C.poly(c, [[-300, 240], [-120, -250], [-60, -250], [-240, 240]], 'rgba(255,255,255,.14)', 0); c.restore();
    c.beginPath(); c.roundRect(-335, -245, 480, 480, 80); C.shape(c, null, 9); C.circ(c, 285, -190, 52, '#f3c877', 8); C.line(c, [[285, -190], [318, -222]], 9); C.circ(c, 285, -60, 40, '#f3c877', 8); C.line(c, [[285, -60], [285, -92]], 8); for (let i = 0; i < 5; i++) C.line(c, [[225, 70 + i * 36], [345, 70 + i * 36]], 9, '#5e311a');
  });
  // pé visto de cima: a pegada e o pé da Nina usam exatamente o mesmo desenho
  C.sola = (c, x, y, s, fill, line, { flip, a = 1, unhas } = {}) => { c.save(); c.globalAlpha *= a; C.at(c, x, y, [flip ? -s : s, s], 0, () => {
    c.beginPath(); c.moveTo(-66, -60); c.bezierCurveTo(-80, -150, 74, -170, 78, -66); c.bezierCurveTo(82, 20, 46, 40, 50, 130); c.bezierCurveTo(54, 220, -52, 220, -50, 130); c.bezierCurveTo(-48, 60, -58, 10, -66, -60); c.closePath(); C.shape(c, fill, 9, line);
    [[-50, -158, 33, 42], [6, -182, 23, 30], [44, -172, 20, 27], [74, -150, 18, 24], [96, -118, 16, 21]].forEach(([p, q, rx, ry]) => { C.ell(c, p, q, rx, ry, fill, 8, line, .1); if (unhas) C.ell(c, p, q - ry * .45, rx * .55, ry * .32, '#ffd9c9', 3, line); });
  }); c.restore(); };
  C.balde = (c, x, y, s) => C.at(c, x, y, s, 0, () => { c.beginPath(); c.arc(0, -120, 92, Math.PI, 0); C.shape(c, null, 9); C.poly(c, [[-95, -120], [95, -120], [72, 0], [-72, 0]], '#4fa3d1'); C.ell(c, 0, -120, 95, 22, '#8fd3ff'); });
  // janela com cortina; dentro = quem está atrás do vidro
  C.janela = (c, x, y, s, { aberta = 1, dentro } = {}) => C.at(c, x, y, s, 0, () => {
    C.rr(c, -310, -430, 620, 860, 10, '#5e311a', 11); c.save(); c.beginPath(); c.rect(-270, -390, 540, 780); c.clip(); const g = c.createLinearGradient(0, -390, 0, 390); g.addColorStop(0, '#1a1f52'); g.addColorStop(1, '#b02a44'); c.fillStyle = g; c.fillRect(-270, -390, 540, 780); for (let i = 0; i < 14; i++) C.circ(c, -260 + U.hash(i, 8) * 520, -380 + U.hash(i, 9) * 420, 3 + U.hash(i, 7) * 4, '#fff', 0); C.circ(c, -150, -270, 52, '#fff3c4', 6); if (dentro) dentro(); c.restore();
    C.line(c, [[0, -390], [0, -175]], 20); C.line(c, [[0, -390], [0, -175]], 8, '#8a4b2a'); C.line(c, [[-270, -175], [270, -175]], 20); C.line(c, [[-270, -175], [270, -175]], 8, '#8a4b2a'); C.rr(c, -270, -390, 540, 780, 0, null, 9); C.rr(c, -345, 420, 690, 46, 10, '#8a4b2a', 9);
    for (const q of [-1, 1]) { const w = 300 - aberta * 150; c.beginPath(); c.moveTo(q * 380, -470); c.lineTo(q * (380 - w), -470); c.quadraticCurveTo(q * (390 - w), 60, q * (345 - w * .3), 470); c.lineTo(q * 380, 470); c.closePath(); C.shape(c, '#c2343c', 9); for (let i = 1; i < 3; i++) C.line(c, [[q * (380 - w * i / 3), -460], [q * (375 - w * i / 4), 440]], 6, '#8e1f2d'); }
    C.rr(c, -420, -505, 840, 46, 23, '#e0a33e', 9);
  });
})();
// ---------- novidades do capítulo 3 ----------
(function () {
  const C = globalThis.C, INK = C.INK, TAU = Math.PI * 2;
  // a outra Nina depois do toque: recupera a cor, mas continua com o vestido azul
  C.P.dupla2 = { ...C.P.dupla, skin: '#a9693f', skin2: '#8f5532', hair: '#2b1b1e', shirt: '#7fb0ea', shirt2: '#6595d2', pants: '#a9693f', shoe: '#3a3a4a', iris: '#3f8fd0' };
  // lágrima grande
  C.lagrima = (c, x, y, s, a = 1) => { c.save(); c.globalAlpha *= a; C.at(c, x, y, s, 0, () => { c.beginPath(); c.moveTo(0, -34); c.quadraticCurveTo(30, 10, 0, 18); c.quadraticCurveTo(-30, 10, 0, -34); C.shape(c, '#8fd3ff', 6, '#4e8fc7'); }); c.restore(); };
  // foto antiga; dentro = o que aparece nela
  C.foto = (c, x, y, s, rot, dentro) => C.at(c, x, y, s, rot, () => { C.rr(c, -158, -178, 332, 392, 12, 'rgba(10,12,30,.35)', 0); C.rr(c, -170, -190, 340, 400, 12, '#fff7e6', 8); c.save(); c.beginPath(); c.rect(-140, -160, 280, 280); c.clip(); c.fillStyle = '#e0a860'; c.fillRect(-140, -160, 280, 280); dentro(); c.globalCompositeOperation = 'color'; c.fillStyle = '#b98d4a'; c.fillRect(-140, -160, 280, 280); c.restore(); C.rr(c, -140, -160, 280, 280, 0, null, 7); });
  // braço com a mão aberta; dir 1 = vem da esquerda
  C.maoBraco = (c, x, y, dir, skin, manga, { polegar = 1, dedos = 1, corpo = 1, abre = 0 } = {}) => {
    const q = (a, lw, f) => { C.line(c, a, lw + 16); C.line(c, a, lw, f); };
    if (corpo) { q([[x - dir * 1000, y + 330], [x - dir * 90, y + 30]], 118, skin); q([[x - dir * 1000, y + 330], [x - dir * 300, y + 100]], 190, manga); }
    if (dedos) for (let i = 3; i >= 0; i--) q([[x + dir * 30, y - 46 + i * 36], [x + dir * (178 - Math.abs(i - 1.3) * 16), y - 62 + i * 42 + (i - 1.5) * abre * 18]], 34, skin);
    if (corpo) { C.ell(c, x, y + 4, 108, 90, skin, 8); C.ell(c, x + dir * 26, y + 6, 74, 74, skin, 0); }
    if (polegar) q([[x - dir * 20, y - 58], [x + dir * 74, y - 128 - abre * 16]], 38, skin);
  };
  // rachadura em ziguezague que abre (k 0..1)
  C.racha = (c, pts, k, larg = 60, cor = '#2a1458') => {
    const n = Math.max(2, Math.ceil(pts.length * k)), P = pts.slice(0, n); const L = [], R = [];
    P.forEach(([x, y], i) => { const w = larg * k * (1 - i / pts.length) * (i % 2 ? 1 : .7) + 3; L.push([x - w, y]); R.unshift([x + w, y]); }); C.poly(c, [...L, ...R], cor, 9); C.poly(c, [...L, ...R], null, 3, '#b48cff');
  };
  // o andar sumindo: buracos de vazio roxo, com borda brilhante, e pedaços subindo
  C.sumindo = (c, W, H, t, k) => {
    for (let i = 0; i < 16; i++) { const g = Math.max(0, Math.min(1, k * 1.7 - U.hash(i, 51) * .8)); if (g <= 0) continue; const lado = i % 2 ? W : 0, x = lado + (i % 2 ? -1 : 1) * U.hash(i, 52) * 170, y = U.hash(i, 53) * H, r = (70 + U.hash(i, 54) * 130) * g, P = []; for (let j = 0; j < 9; j++) { const a = j / 9 * TAU, q = r * (.65 + .5 * U.hash(i * 9 + j, 55)) * (1 + .05 * Math.sin(t * 6 + j)); P.push([x + Math.cos(a) * q, y + Math.sin(a) * q]); } C.poly(c, P, '#1c0f3d', 12, '#8a5cf0'); for (let j = 0; j < 3; j++) C.circ(c, x + (U.hash(i, j + 60) - .5) * r, y + (U.hash(i, j + 70) - .5) * r, 4, '#fff', 0); }
    for (let i = 0; i < 18 * k; i++) { const x = U.hash(i, 61) * W, y = H - ((t * (160 + U.hash(i, 62) * 260) + U.hash(i, 63) * H) % (H + 200)), z = 12 + U.hash(i, 64) * 24; C.at(c, x, y, 1, t * 3 + i, () => C.poly(c, [[-z, -z * .6], [z, -z * .8], [z * .7, z], [-z * .8, z * .7]], ['#d98a43', '#b9612e', '#f3c877'][i % 3], 5)); }
  };
  C.placa = (c, x, y, s, k2, t) => C.at(c, x, y, s, 0, () => {
    C.rr(c, -408, -318, 840, 680, 34, 'rgba(10,12,30,.45)', 0); C.rr(c, -420, -340, 840, 680, 34, '#e2bd5a', 12); C.rr(c, -385, -305, 770, 610, 22, '#f3d98a', 6); for (const [a, b] of [[-355, -275], [355, -275], [-355, 275], [355, 275]]) { C.circ(c, a, b, 17, '#b98d34', 6); C.line(c, [[a - 9, b - 9], [a + 9, b + 9]], 5); }
    C.text(c, 'LOTAÇÃO MÁXIMA', 0, -215, 68, { fill: INK, stroke: null, w: 900 });
    for (const q of [-1, 1]) C.at(c, q * 190, 5, .74 + .35 * C.pop(k2 * 5 - (q > 0 ? .8 : 0)), 0, () => { C.circ(c, 0, -66, 46, '#2b6fd6', 8); c.beginPath(); c.roundRect(-66, -8, 132, 128, [56, 56, 14, 14]); C.shape(c, '#2b6fd6', 8); });
    C.text(c, '+', 0, 5, 120, { fill: INK, stroke: null, w: 900 }); C.text(c, '2 PESSOAS', 0, 235, 104, { fill: '#c2343c', stroke: null, w: 900, s: 1 + .08 * Math.max(0, 1 - k2 * 3) });
  });
})();
