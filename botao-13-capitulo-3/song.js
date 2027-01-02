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
groove(0, cut.quem.t - .1); tense(cut.quem.t, cut.sou.t - .05, ['E2', 'B2', 'F3'], .18);
tense(ev.sou, cut.desceu.t, ['A1', 'E2', 'C4', 'E4'], .15); box(cut.esqueceu.t, cut.desceu.t - .2);
sonho(cut.desceu.t + .1, ev.luz - .25, 1.1); tense(cut.desceu.t, cut.acena.t, ['F2', 'C3', 'E3', 'A3'], .12); tense(cut.acena.t, cut.mao.t, ['D2', 'A2', 'D3', 'F3'], .12); tense(cut.mao.t, ev.luz - .1, ['E2', 'B2', 'E3', 'G#3'], .15);
tense(ev.luz, cut.zgrita.t - .1, ['A2', 'E3', 'A3', 'C#4', 'E4'], .17); for (let i = 0; i < 8; i++) put(B.keys, I.musicBox(m(['A4', 'C#5', 'E5', 'A5', 'B5', 'C#6', 'E6', 'A6'][i])), ev.luz + .05 + i * .11, .2, i % 2 ? .35 : -.35, .9);
groove(cut.zgrita.t + .1, cut.corre.t, { lead: 0, g: 1 }); groove(cut.corre.t, cut.olha.t - .05, { g: 1.15 }); for (let t = cut.zgrita.t + .1; t < cut.olha.t - .2; t += st) put(B.drums, M('hx', () => I.shaker(1, 31)), t + st / 2, .2, -.3);
tense(cut.zgrita.t, cut.olha.t, ['A1', 'E2', 'D#3'], .12); tense(cut.olha.t, cut.tres.t, ['E2', 'B2', 'F3'], .17); tense(cut.tres.t, cut.zfica.t, ['D2', 'A2', 'F3'], .15);
sonho(cut.zfica.t + .1, cut.escolha.t - .1, 1.15); tense(cut.zfica.t, cut.deq.t, ['F2', 'C3', 'A3', 'C4'], .14); tense(cut.deq.t, cut.escolha.t, ['D2', 'A2', 'D3', 'F3'], .15);
groove(cut.escolha.t, ev.comenta, { lead: 0, g: .8 }); groove(ev.comenta, DURATION - .75, { g: 1.1 });
for (const [p, q] of [[cut.quem.t, cut.sou.t - .2], [cut.mao.t, ev.luz - .3], [cut.olha.t, cut.zfica.t]]) for (let t = p; t < q; t += .85) put(B.fx, M('hb', () => I.heartbeat()), t, .3);
for (let t = cut.escolha.t; t < DURATION - .8; t += beat) put(B.fx, M('wt', () => I.woodTick(1.2)), t, .3, .3);
for (const n of ['A2', 'E3', 'A3', 'C4', 'B4']) put(B.keys, I.marimba(m(n), { thock: 0 }), DURATION - .75, .3, 0, .6);
put(B.drums, I.kick({ punch: 1.2 }), DURATION - .75, .8);
// ---------- efeitos ----------
const fx = (x, t, g, p = 0, v = 0) => put(B.fx, x, t, g, p, v), ding = (t) => { for (const [d, n] of [[0, 'E6'], [.22, 'C6']]) fx(I.bell(440 * 2 ** ((m(n) - 69) / 12), .7, 1), t + d, .4, 0, .5); };
cuts.forEach((c, i) => { if (i && !['sou', 'cor', 'zgrita'].includes(c.id)) fx(I.noiseSweep(.26, i % 2 ? 500 : 2600, i % 2 ? 3200 : 600, { q: .9, pink: true, seed: 20 + i }), c.t - .13, .3, i % 2 ? -.3 : .3); });
const bigHit = (t, g = 1) => { fx(I.thud(70, .14), t, .9 * g); fx(I.subBoom(1.6), t, .55 * g); fx(I.crash(9), t, .22 * g, 0, .3); };
const bark = (t, k) => { fx(I.voice(60, .13, { syl: 'a', type: 'tenor', glide: -9, breath: .4, shout: 1.5, seed: k }), t, .6, .4, .2); fx(I.voice(48, .11, { syl: 'o', type: 'tenor', glide: -6, breath: .5, shout: 1.5, seed: k + 5 }), t + .02, .5, .4); };
const pop = (t, p = 1500) => fx(I.pop(p), t, .55);
[ev.B0, ev.fiquei, ev.a1985, ...ev.fotos, ev.h314, ev.eu, ev.ela, ev.zel, ev.n1, ev.n2, ev.n3, ev.duas, ev.colo, ev.cap4 + .55].forEach((t) => pop(t));
fx(I.thud(80, .12), .02, .8); fx(I.crash(5), .02, .18, 0, .3);
// meia Nina, meia outra
bigHit(ev.sou, 1); for (const n of ['A4', 'C5', 'E5']) fx(I.strings(m(n), .7, { attack: .01, release: .5 }), ev.sou, .12, 0, .7);
fx(I.noiseSweep(.9, 400, 4200, { shape: (x) => x * x, pink: true, seed: 97 }), cut.desceu.t - .9, .22); ding(ev.desci - .35); fx(I.noiseSweep(.9, 620, 240, { pink: true, seed: 98 }), ev.desci - .3, .35);
ev.fotos.forEach((t, i) => fx(I.noiseSweep(.16, 2600, 900, { seed: 40 + i }), t - .03, .25, i % 2 ? .4 : -.4));
for (let i = 0; i < 20; i++) fx(I.woodTick(i % 2 ? 1.3 : 1), cut.acena.t + .12 + i * (cut.assusta.t - cut.acena.t - .5) / 20, .28, .3); // os anos passando
// as mãos
fx(I.noiseSweep(.45, 700, 1800, { pink: true, seed: 90 }), ev.estende - .2, .25, -.4); fx(I.noiseSweep(.45, 700, 1800, { pink: true, seed: 91 }), ev.segura - .28, .25, .4);
bigHit(ev.luz, .9); fx(I.crash(5), ev.luz, .22, 0, .5); for (const n of ['A4', 'C#5', 'E5', 'A5']) fx(I.strings(m(n), 1.1, { attack: .01, release: .6 }), ev.luz, .11, 0, .7);
// os relógios voltam a andar
for (let t = ev.tic - .05, i = 0; t < cut.zgrita.t - .15; t += .125, i++) fx(I.woodTick(i % 2 ? 1.35 : 1), t, .5, i % 2 ? .3 : -.3); ding(ev.h314 + .45);
// o andar desmorona
bigHit(ev.grito, 1.1); for (let t = ev.grito, i = 0; t < cut.olha.t; t += 1.1, i++) { fx(I.noiseSweep(1.3, 90, 190, { pink: true, seed: 110 + i }), t, .5); fx(I.thud(55, .2, 70 + i), t + .5, .4, i % 2 ? .4 : -.4, .3); }
for (let i = 0; i < 5; i++) fx(I.noiseSweep(.5, 900 + i * 200, 3400, { q: 1.4, seed: 130 + i }), cut.papel.t + .1 + [.12, 0, .25, .6, .45][i], .3, (i - 2) * .25);
fx(I.tvClick(), ev.apaga, 1); fx(I.noiseSweep(.3, 5200, 300, { q: 2, seed: 81 }), ev.apaga - .05, .35);
fx(I.noiseSweep(.3, 2400, 260, { seed: 140 }), ev.racha - .15, .55); fx(I.thud(62, .2), ev.racha + .3, .9, 0, .3); for (let i = 0; i < 7; i++) fx(I.woodTick(.55), ev.racha - .1 + i * .05, .5, (i % 3 - 1) * .4);
for (let t = cut.corre.t, i = 0; t < cut.olha.t - .1; t += .17, i++) fx(I.thud(150 - (i % 4) * 9, .05, 30 + i % 6), t, .32, i % 2 ? .35 : -.35, .2); bark(ev.pastel + .45, 9);
fx(I.bwomp(), cut.olha.t + .05, .25, 0, .4); fx(I.boing(), ev.colo, .25); bark(ev.colo + .35, 11);
[ev.A, ev.B].forEach((t, i) => { fx(I.thud(90 + i * 20, .1), t - .06, .8); fx(I.marimba(m(i ? 'E5' : 'A4')), t, .4, 0, .4); });
fx(I.crash(5), ev.comenta, .2, 0, .3); fx(I.thud(80, .12), ev.comenta, .7);
// ---------- narração ----------
for (const l of lines) { const a = MIX.loadAudio(path.join(__dirname, 'voice', 'final', l.id + '.wav'), {}); B.voice.addStereo(a.L, a.R, l.t0, l.who === 'dupla' ? 1.15 : 1); if (l.who === 'dupla') { verb.addStereo(a.L, a.R, l.t0, .5); dly.addStereo(a.L, a.R, l.t0, .35); } }
MIX.duck([B.drums, B.bass, B.keys, B.pad], B.voice, { depth: .45 });
for (const b of [B.pad, B.keys, B.drums, B.bass]) { MIX.gate(b, ev.sou - .22, ev.sou); MIX.gate(b, ev.luz - .16, ev.luz); MIX.gate(b, ev.grito - .14, ev.grito); } // respiro antes dos três impactos
const stems = { ...B, verb: reverb(verb, { room: .82, damp: .35 }), dly: pingpong(dly, .33, .4, 2500) };
const GAIN = { drums: .42, bass: .5, keys: .75, pad: 1.5, fx: .5, voice: 1.25, verb: .5, dly: .6 }, out = path.join(__dirname, 'out');
const mix = MIX.mixdown(stems, GAIN, { stemDir: process.env.STEMS ? out : null }); MIX.highpass(mix, 28); MIX.fadeOut(mix, DURATION - .35, DURATION);
const r = MIX.master(mix, .8, undefined, { lufs: -14 }); MIX.writeWav(path.join(out, SEM ? 'sem-musica.wav' : 'music.wav'), mix); console.log('ok', DURATION, r);
