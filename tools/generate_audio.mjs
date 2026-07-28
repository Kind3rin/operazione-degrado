import { mkdir, writeFile } from "node:fs/promises";

const SAMPLE_RATE = 22050;
const OUTPUT = new URL("../game/assets/audio/", import.meta.url);

function clamp(value, min = -1, max = 1) {
  return Math.max(min, Math.min(max, value));
}

function square(phase) {
  return Math.sin(phase) >= 0 ? 1 : -1;
}

function triangle(phase) {
  return 2 / Math.PI * Math.asin(Math.sin(phase));
}

function noiseAt(index, seed = 1) {
  let value = (index + seed * 1013) | 0;
  value = Math.imul(value ^ (value >>> 16), 0x45d9f3b);
  value = Math.imul(value ^ (value >>> 16), 0x45d9f3b);
  return ((value ^ (value >>> 16)) >>> 0) / 0x7fffffff - 1;
}

function envelope(time, duration, attack = 0.01, release = 0.15) {
  const fadeIn = Math.min(1, time / attack);
  const fadeOut = Math.min(1, (duration - time) / release);
  return Math.max(0, Math.min(fadeIn, fadeOut));
}

function wavBuffer(duration, synth) {
  const sampleCount = Math.ceil(duration * SAMPLE_RATE);
  const dataSize = sampleCount * 2;
  const buffer = Buffer.alloc(44 + dataSize);
  buffer.write("RIFF", 0);
  buffer.writeUInt32LE(36 + dataSize, 4);
  buffer.write("WAVEfmt ", 8);
  buffer.writeUInt32LE(16, 16);
  buffer.writeUInt16LE(1, 20);
  buffer.writeUInt16LE(1, 22);
  buffer.writeUInt32LE(SAMPLE_RATE, 24);
  buffer.writeUInt32LE(SAMPLE_RATE * 2, 28);
  buffer.writeUInt16LE(2, 32);
  buffer.writeUInt16LE(16, 34);
  buffer.write("data", 36);
  buffer.writeUInt32LE(dataSize, 40);
  for (let index = 0; index < sampleCount; index += 1) {
    const time = index / SAMPLE_RATE;
    buffer.writeInt16LE(Math.round(clamp(synth(time, duration, index)) * 32767), 44 + index * 2);
  }
  return buffer;
}

const sounds = {
  lemon_shot: [0.2, (t, d, i) => {
    const frequency = 1050 - 650 * (t / d);
    const tone = square(2 * Math.PI * frequency * t) * 0.42;
    const fizz = noiseAt(i, 7) * 0.2 * (1 - t / d);
    return (tone + fizz) * envelope(t, d, 0.004, 0.1);
  }],
  enemy_hit: [0.14, (t, d, i) => {
    const thump = Math.sin(2 * Math.PI * (160 - 70 * t / d) * t) * 0.55;
    return (thump + noiseAt(i, 19) * 0.38) * envelope(t, d, 0.002, 0.12);
  }],
  player_hurt: [0.28, (t, d) => {
    const frequency = 330 - 210 * (t / d);
    return triangle(2 * Math.PI * frequency * t) * 0.6 * envelope(t, d, 0.004, 0.2);
  }],
  enemy_down: [0.5, (t, d, i) => {
    const step = Math.floor(t / 0.08);
    const frequency = Math.max(70, 360 - step * 48);
    return (square(2 * Math.PI * frequency * t) * 0.42 + noiseAt(i, 31) * 0.12) * envelope(t, d, 0.005, 0.18);
  }],
  ui_confirm: [0.16, (t, d) => {
    const frequency = t < 0.08 ? 660 : 990;
    return square(2 * Math.PI * frequency * t) * 0.32 * envelope(t, d, 0.002, 0.05);
  }],
  boss_alert: [0.82, (t, d) => {
    const pulse = 0.7 + 0.3 * Math.sin(2 * Math.PI * 6 * t);
    return (triangle(2 * Math.PI * 92 * t) * 0.5 + square(2 * Math.PI * 46 * t) * 0.2) * pulse * envelope(t, d, 0.04, 0.25);
  }],
  meme_full: [0.9, (t, d) => {
    const notes = [523.25, 659.25, 783.99, 1046.5];
    const note = notes[Math.min(notes.length - 1, Math.floor(t / 0.18))];
    return (square(2 * Math.PI * note * t) * 0.28 + triangle(2 * Math.PI * note / 2 * t) * 0.18) * envelope(t, d, 0.004, 0.2);
  }],
  ape_rev: [0.78, (t, d, i) => {
    const rev = 54 + 52 * (t / d) + 7 * Math.sin(2 * Math.PI * 5 * t);
    const engine = triangle(2 * Math.PI * rev * t) * 0.44
      + square(2 * Math.PI * rev * 0.5 * t) * 0.16;
    const rattle = noiseAt(i, 91) * 0.11 * (0.4 + 0.6 * t / d);
    return (engine + rattle) * envelope(t, d, 0.02, 0.12);
  }],
  ape_horn: [0.4, (t, d) => {
    const tone = square(2 * Math.PI * 220 * t) * 0.34
      + triangle(2 * Math.PI * 277.18 * t) * 0.3;
    return tone * envelope(t, d, 0.01, 0.1);
  }],
  ape_skid: [0.48, (t, d, i) => {
    const scrape = noiseAt(i, 123) * (0.55 - 0.25 * t / d);
    const wheel = Math.sin(2 * Math.PI * (920 - 650 * t / d) * t) * 0.18;
    return (scrape + wheel) * envelope(t, d, 0.002, 0.16);
  }]
};

function musicSample(t, duration, index) {
  const beat = 0.25;
  const bassNotes = [65.41, 65.41, 77.78, 87.31, 65.41, 98, 87.31, 77.78];
  const melodyNotes = [261.63, 329.63, 392, 329.63, 293.66, 349.23, 440, 392];
  const bass = bassNotes[Math.floor(t / (beat * 2)) % bassNotes.length];
  const melody = melodyNotes[Math.floor(t / beat) % melodyNotes.length];
  const localBeat = t % beat;
  const bassVoice = square(2 * Math.PI * bass * t) * 0.16;
  const leadVoice = triangle(2 * Math.PI * melody * t) * 0.13 * Math.exp(-localBeat * 5);
  const kickPhase = t % (beat * 2);
  const kick = kickPhase < 0.09 ? Math.sin(2 * Math.PI * (90 - kickPhase * 500) * kickPhase) * 0.35 * (1 - kickPhase / 0.09) : 0;
  const hat = localBeat < 0.035 ? noiseAt(index, 73) * 0.08 * (1 - localBeat / 0.035) : 0;
  return (bassVoice + leadVoice + kick + hat) * envelope(t, duration, 0.02, 0.08);
}

await mkdir(OUTPUT, { recursive: true });
for (const [name, [duration, synth]] of Object.entries(sounds)) {
  await writeFile(new URL(`${name}.wav`, OUTPUT), wavBuffer(duration, synth));
}
await writeFile(new URL("market_loop.wav", OUTPUT), wavBuffer(16, musicSample));

console.log(`Generated ${Object.keys(sounds).length + 1} original WAV files at ${SAMPLE_RATE} Hz.`);
