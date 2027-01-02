// Trilha, efeitos e narração -> out/music.wav (tudo nos tempos de score.js)
const path = require('path');
const { SR, Bus, reverb, pingpong } = require('./engine/audio/dsp');
const I = require('./engine/audio/instruments'), MIX = require('./engine/audio/mix'), sc = require('./score');
const { DURATION, ev, cut, cuts, lines } = sc, N = Math.ceil(DURATION * SR), bus = () => new Bus(N);
const B = { drums: bus(), bass: bus(), keys: bus(), pad: bus(), fx: bus(), voice: bus() }, verb = bus(), dly = bus();
const SEM = !!process.env.SEM_MUSICA; // só narração e efeitos
const put = (b, x, t, g, pan = 0, v = 0) => { if (SEM && [B.drums, B.bass, B.keys, B.pad].includes(b)) return; if (t < 0 || t >= DURATION) return; if (x.L) { b.addStereo(x.L, x.R, t, g); if (v) verb.addStereo(x.L, x.R, t, g * v); } else { b.addMono(x, t, g, pan); if (v) verb.addMono(x, t, g * v); } };
const memo = {}, M = (k, f) => memo[k] || (memo[k] = f());
const m = (n) => { const q = /([A-G])(#?)(\d)/.exec(n); return 12 * (+q[3] + 1) + { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 }[q[1]] + (q[2] ? 1 : 0); };
// ---------- música: Lá menor, 104 bpm, travessa -> tensa ----------
const beat = 60 / 104, st = beat / 2, CH = [['A2', ['A3', 'C4', 'E4']], ['F2', ['A3', 'C4', 'F4']], ['D2', ['A3', 'D4', 'F4']], ['E2', ['G#3', 'B3', 'E4']]];
const groove = (from, to, { drums = 1, lead = 1, g = 1 } = {}) => {
  for (let i = 0; from + i * st < to - .05; i++) {
    const t = from + i * st, s = i % 8, bar = Math.floor(i / 8), [r, tri] = CH[bar % 4], R = m(r) + 12;
    if ([0, 3, 4, 6].includes(s)) put(B.bass, M('b' + (R + (s === 4 ? 7 : 0)), () => I.bass(R + (s === 4 ? 7 : 0), st * .8, { sub: .8 })), t, .5 * g);
    if (s % 2 === 1) for (const n of tri) put(B.keys, M('pz' + n, () => I.pizz(m(n) + 12)), t, .2 * g, .25, .25);
    if (lead) { const L = [[0, 'A4'], [1, 'C5'], [2, 'B4'], [4, 'E5'], [6, 'D#5'], [7, 'E5']], L2 = [[0, 'A4'], [2, 'F4'], [3, 'E4'], [4, 'D4'], [6, 'G#4']]; for (const [k, n] of bar % 2 ? L2 : L) if (k === s) put(B.keys, M('mb' + n, () => I.marimba(m(n), { thock: 0 })), t, .26 * g, -.2, .3); }
    if (drums) { if (s === 0 || s === 5) put(B.drums, M('k', () => I.kick()), t, .7 * g); if (s === 2 || s === 6) put(B.drums, M('c', () => I.clap()), t, .3 * g, 0, .3); put(B.drums, M('h' + (i % 2), () => I.shaker(1, 15 + i % 2)), t, .14 * g, .3); }
  }
};
const tense = (from, to, notes, g = .12) => { for (const n of notes) put(B.pad, I.padNote(m(n), to - from, { cutoff: 700, attack: .6, release: .7 }), from, g); };
const box = (from, to) => { const L = ['E5', 'C5', 'B4', 'A4', 'D#5', 'C5', 'B4', 'G#4']; for (let i = 0; from + i * beat < to; i++) put(B.keys, M('bx' + L[i % 8], () => I.musicBox(m(L[i % 8]) + 12)), from + i * beat, .13, i % 2 ? .3 : -.3, .8); };
// --- andar de 1985: órgão/caixinha desafinada e valsa lenta ---
const sonho = (from, to, g = 1) => { const L = ['A4', 'E5', 'C5', 'D5', 'C5', 'A4', 'F4', 'E4']; for (let i = 0; from + i * beat < to - .1; i++) { const t = from + i * beat; put(B.keys, M('so' + L[i % 8], () => I.musicBox(m(L[i % 8]) + 12)), t, .15 * g, i % 2 ? .3 : -.3, .9); if (i % 4 === 0) for (const n of CH[(i / 4) % 4][1]) put(B.keys, M('sm' + n, () => I.marimba(m(n), { thock: 0 })), t, .15 * g, 0, .6); } };
groove(0, ev.press - .1); tense(ev.press, cut.numero.t, ['A1', 'A2', 'E3'], .16); tense(cut.numero.t, ev.n13 - .12, ['E2', 'B2', 'F3'], .17);
tense(ev.n13, cut.abre.t, ['A1', 'D#3', 'E3'], .2);
sonho(ev.abre, cut.fone.t); tense(ev.abre, cut.fone.t, ['F2', 'C3', 'A3'], .1); groove(cut.fone.t, cut.chao.t, { g: .95 });
tense(cut.chao.t, cut.portanina.t, ['A1', 'A2', 'E3', 'C4'], .13); box(cut.chao.t + .3, cut.portanina.t - .2); tense(cut.portanina.t, cut.zelador.t - .1, ['E2', 'E3', 'F3'], .17);
groove(cut.zelador.t + .1, cut.cinco.t, { g: .9 }); groove(cut.cinco.t, cut.lembra.t - .1, { lead: 0, g: .8 });
sonho(cut.lembra.t + .1, cut.janela.t - .2, 1.15); tense(cut.lembra.t, cut.janela.t, ['F2', 'C3', 'E3', 'A3'], .12);
tense(cut.janela.t, cut.dupla.t - .05, ['E2', 'B2', 'F3'], .18); tense(ev.dupla, cut.fecha.t, ['A1', 'A#1', 'E2', 'D#3'], .22);
groove(cut.fecha.t, cut.escolha.t - .1, { lead: 0, g: 1.05 }); groove(cut.escolha.t, ev.comenta, { lead: 0, g: .8 }); groove(ev.comenta, DURATION - .75, { g: 1.1 });
for (const [p, q] of [[cut.chao.t, cut.zelador.t - .3], [cut.janela.t, cut.dupla.t - .1], [ev.dupla + .8, cut.escolha.t]]) for (let t = p; t < q; t += .85) put(B.fx, M('hb', () => I.heartbeat()), t, .3);
for (let t = cut.escolha.t; t < DURATION - .8; t += beat) put(B.fx, M('wt', () => I.woodTick(1.2)), t, .3, .3);
for (const n of ['A2', 'E3', 'A3', 'C4', 'B4']) put(B.keys, I.marimba(m(n), { thock: 0 }), DURATION - .75, .3, 0, .6);
put(B.drums, I.kick({ punch: 1.2 }), DURATION - .75, .8);
// ---------- efeitos ----------
const fx = (x, t, g, p = 0, v = 0) => put(B.fx, x, t, g, p, v), ding = (t) => { for (const [d, n] of [[0, 'E6'], [.22, 'C6']]) fx(I.bell(440 * 2 ** ((m(n) - 69) / 12), .7, 1), t + d, .4, 0, .5); };
cuts.forEach((c, i) => { if (i && c.id !== 'dupla') fx(I.noiseSweep(.26, i % 2 ? 500 : 2600, i % 2 ? 3200 : 600, { q: .9, pink: true, seed: 20 + i }), c.t - .13, .3, i % 2 ? -.3 : .3); });
const bigHit = (t, g = 1) => { fx(I.thud(70, .14), t, .9 * g); fx(I.subBoom(1.6), t, .55 * g); fx(I.crash(9), t, .22 * g, 0, .3); };
const bark = (t, k) => { fx(I.voice(60, .13, { syl: 'a', type: 'tenor', glide: -9, breath: .4, shout: 1.5, seed: k }), t, .6, .4, .2); fx(I.voice(48, .11, { syl: 'o', type: 'tenor', glide: -6, breath: .5, shout: 1.5, seed: k + 5 }), t + .02, .5, .4); };
const pop = (t, p = 1500) => fx(I.pop(p), t, .55);
[ev.A0, ev.tag1985, sc.w('a6', 12), ev.nome, ev.hoje, ev.cinco, ev.h313, ev.morava, sc.w('m2', 4), ev.cap3 + .55].forEach((t) => pop(t));
fx(I.thud(80, .12), .02, .8); fx(I.crash(5), .02, .18, 0, .3);
// botão, subida e o 13
fx(I.tvClick(), ev.press, 1); fx(I.thud(110, .1), ev.press, .8); fx(I.bwomp(), ev.press + .02, .35, 0, .4);
fx(I.noiseSweep(cut.treze.t - cut.sobe.t, 180, 900, { q: 1.2, pink: true, seed: 71 }), cut.sobe.t, .22); for (let i = 1; i < 7; i++) fx(I.woodTick(.7), cut.sobe.t + i * (cut.numero.t - cut.sobe.t) / 6.2, .4);
[ev.n10, ev.n11, ev.n12].forEach((t, i) => { fx(I.marimba(m(['A4', 'C5', 'E5'][i])), t, .55, 0, .4); fx(I.woodTick(.6), t, .5); });
bigHit(ev.n13, 1); for (const n of ['D#5', 'E5', 'A#5']) fx(I.strings(m(n), .9, { attack: .02 }), ev.n13, .12, 0, .6);
ding(ev.abre - .2); fx(I.noiseSweep(.8, 240, 700, { pink: true, seed: 44 }), ev.abre - .1, .45);
// 1985: campainha do telefone, chiado da TV, tique-taque
for (let i = 0; i < 12; i++) fx(I.bell(i % 2 ? 1560 : 1320, .09, .8), cut.fone.t + .05 + i * .055, .2, -.2, .15);
fx(I.noiseSweep(cut.relogios.t - cut.tv.t, 3000, 5200, { q: .6, seed: 81 }), cut.tv.t, .16); fx(I.tvClick(), cut.tv.t, .8); for (let t = cut.relogios.t; t < cut.chao.t - .1; t += .25) fx(I.woodTick(Math.round((t - cut.relogios.t) / .25) % 2 ? 1.3 : 1), t, .45, .2);
// pegadas e pé
const passo = (t, i, g = .6) => { fx(I.thud(150 - i * 8, .05, 30 + i), t, g, i % 2 ? .4 : -.4, .4); fx(I.noiseSweep(.13, 1800, 700, { seed: 60 + i }), t, .3, i % 2 ? .4 : -.4, .4); };
ev.pegadas.forEach((t, i) => passo(t, i)); ev.saem.forEach((t, i) => passo(t, i, .5)); fx(I.noiseSweep(.3, 900, 2400, { pink: true, seed: 91 }), ev.bota - .1, .3); fx(I.pop(520), ev.bota + .15, .5); fx(I.thud(120, .08), ev.pisa, .9, 0, .3); fx(I.noiseSweep(.3, 2200, 500, { seed: 92 }), ev.pisa, .4, 0, .4); ding(ev.serviu - .05);
// rosnado
for (let i = 0; i < 16; i++) fx(I.voice(33 + (i % 3), .07, { syl: 'o', type: 'tenor', glide: -2, breath: .6, shout: 1.3, seed: 120 + i }), ev.rosna - .05 + i * .045, .42, .1, .1); bark(ev.rosna + .8, 9);
// porta rangendo + revelação do zelador
fx(I.noiseSweep(.7, 500, 1500, { q: 6, seed: 95 }), ev.abrir - .05, .5, 0, .4); bigHit(ev.zelador, .9); for (const n of ['A4', 'C5', 'E5']) fx(I.strings(m(n), .7, { attack: .02 }), ev.zelador, .1, 0, .5);
bigHit(cut.cinco.t, .55); fx(I.boing(), cut.cinco.t + .05, .2); fx(I.thud(90, .12), ev.anos41, .8);
// lembrança
fx(I.noiseSweep(.9, 400, 4200, { shape: (x) => x * x, pink: true, seed: 97 }), cut.lembra.t - .9, .3); fx(I.noiseSweep(.7, 700, 240, { pink: true, seed: 98 }), ev.fechaFlash + .4, .35); for (let i = 0; i < 9; i++) fx(I.marimba(m('E5') - i), ev.esquecer - .3 + i * .12, .28, 0, .6);
fx(I.noiseSweep(.9, 200, 4000, { shape: (x) => x * x, pink: true, seed: 99 }), cut.dupla.t - .95, .3);
// a outra Nina
bigHit(ev.dupla, 1.15); for (const n of ['B4', 'C5', 'F#5', 'G5']) fx(I.strings(m(n), .6, { attack: .01, release: .5 }), ev.dupla, .14, 0, .7);
for (let i = 0; i < 6; i++) fx(I.pop(900 + (i % 3) * 180), cut.vez.t + .2 + i * .42, .16, i % 2 ? .5 : -.5, .7);
ding(ev.fecha - .1); fx(I.noiseSweep(1.3, 260, 620, { pink: true, seed: 101 }), ev.fecha, .5); for (let t = ev.fecha; t < cut.escolha.t - .1; t += .3) fx(I.bell(1180, .12, .7), t, .22, .2, .2);
[ev.A, ev.B].forEach((t, i) => { fx(I.thud(90 + i * 20, .1), t - .06, .8); fx(I.marimba(m(i ? 'E5' : 'A4')), t, .4, 0, .4); });
fx(I.crash(5), ev.comenta, .2, 0, .3); fx(I.thud(80, .12), ev.comenta, .7);
// ---------- narração ----------
for (const l of lines) { const a = MIX.loadAudio(path.join(__dirname, 'voice', 'final', l.id + '.wav'), {}); B.voice.addStereo(a.L, a.R, l.t0, l.who === 'dupla' ? 1.15 : 1); if (l.who === 'dupla') { verb.addStereo(a.L, a.R, l.t0, .5); dly.addStereo(a.L, a.R, l.t0, .35); } }
MIX.duck([B.drums, B.bass, B.keys, B.pad], B.voice, { depth: .45 });
for (const b of [B.pad, B.keys, B.drums, B.bass]) MIX.gate(b, cut.dupla.t, ev.dupla); // silêncio antes da outra Nina
const stems = { ...B, verb: reverb(verb, { room: .82, damp: .35 }), dly: pingpong(dly, .33, .4, 2500) };
const GAIN = { drums: .42, bass: .5, keys: .75, pad: 1.5, fx: .5, voice: 1.25, verb: .5, dly: .6 }, out = path.join(__dirname, 'out');
const mix = MIX.mixdown(stems, GAIN, { stemDir: process.env.STEMS ? out : null }); MIX.highpass(mix, 28); MIX.fadeOut(mix, DURATION - .35, DURATION);
const r = MIX.master(mix, .8, undefined, { lufs: -14 }); MIX.writeWav(path.join(out, SEM ? 'sem-musica.wav' : 'music.wav'), mix); console.log('ok', DURATION, r);
