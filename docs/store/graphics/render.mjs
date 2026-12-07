// Usage: node docs/store/graphics/render.mjs [--preview] [locale ...]
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = fileURLToPath(new URL('.', import.meta.url));
const screens = join(here, '..', 'screens');
const edge = process.env.EDGE ?? 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const strings = JSON.parse(readFileSync(join(here, 'strings.json'), 'utf8'));

const slides = ['fg', '1', '2', '3', '4', '5', '6', '7', '8'];
const shots = ['01-home', '02-ocr-review', '03-item-details', '04-invoice-viewer',
  '05-reminders', '06-reports', '07-backup-step3', '08-app-lock'];
const args = process.argv.slice(2);
const preview = args.includes('--preview');
const named = args.filter((a) => a !== '--preview');
const locales = named.length ? named : Object.keys(strings);

const problems = locales.flatMap((locale) => [
  ...slides.filter((s) => !strings[locale]?.[s]?.[0] || !strings[locale][s][1])
    .map((s) => `${locale}: missing text for slide ${s} in strings.json`),
  ...slides.slice(1).filter((s) => (strings[locale]?.[s]?.[0]?.split('*').length ?? 1) % 2 === 0)
    .map((s) => `${locale}: unpaired * in headline of slide ${s}`),
  ...shots.filter((s) => !existsSync(join(screens, locale, `${s}.png`)))
    .map((s) => `${locale}: missing screens/${locale}/${s}.png`),
]);
if (problems.length) {
  console.error(problems.join('\n'));
  process.exit(1);
}

const page = (locale, slide) => {
  const [h, s, n] = strings[locale][slide];
  const url = pathToFileURL(join(here, 'template.html'));
  url.search = new URLSearchParams({ locale, slide, h, s, ...(n && { n }) });
  const [width, height] = slide === 'fg' ? [1024, 500] : [1080, 1920];
  return { url: url.href, width, height };
};

if (preview) {
  const frames = locales.map((locale) => `<h2>${locale}</h2><div>` + slides.map((slide) => {
    const { url, width, height } = page(locale, slide);
    return `<span style="width:${width / 4}px;height:${height / 4}px"><iframe src="${url.replaceAll('&', '&amp;')}" width="${width}" height="${height}"></iframe></span>`;
  }).join('') + '</div>').join('');
  const file = join(here, 'out', 'preview.html');
  mkdirSync(join(here, 'out'), { recursive: true });
  writeFileSync(file, '<!DOCTYPE html><meta charset="utf-8"><style>body{background:#222;color:#eee;font-family:sans-serif}'
    + 'div{display:flex;flex-wrap:wrap;gap:8px}span{overflow:hidden}iframe{border:0;transform:scale(.25);transform-origin:0 0}</style>' + frames);
  console.log(file);
  process.exit(0);
}

const profile = mkdtempSync(join(tmpdir(), 'sw-store-'));
for (const locale of locales) {
  const out = join(here, 'out', locale);
  mkdirSync(out, { recursive: true });
  for (const slide of slides) {
    const { url, width, height } = page(locale, slide);
    const name = slide === 'fg' ? `feature-graphic_${locale}.png` : `screenshot-0${slide}_${locale}.png`;
    const file = join(out, name);

    rmSync(file, { force: true });
    execFileSync(edge, ['--headless=new', '--disable-gpu', '--hide-scrollbars',
      `--user-data-dir=${profile}`, '--allow-file-access-from-files',
      '--force-device-scale-factor=1', `--window-size=${width},${height}`,
      '--virtual-time-budget=5000', `--screenshot=${file}`, url], { stdio: 'ignore', timeout: 60000 });

    // PNG IHDR: width, height, then colour type (2 = RGB, no alpha, as Play requires).
    const png = readFileSync(file);
    const got = [png.readUInt32BE(16), png.readUInt32BE(20), png[25]];
    if (got.join() !== [width, height, 2].join()) {
      throw new Error(`${name}: got ${got[0]}x${got[1]} colour type ${got[2]}, want ${width}x${height} type 2`);
    }
    console.log(`${locale}/${name}`);
  }
}
try {
  rmSync(profile, { recursive: true, force: true });
} catch {
  // Edge may still hold the profile for a moment; the OS temp dir cleans it up.
}

const pending = readdirSync(screens).filter((d) => d !== 'Design' && !strings[d]);
if (pending.length) console.log(`No text yet, skipped: ${pending.join(' ')}`);
