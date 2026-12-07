// Converts the store screenshots to WebP under assets/img/screens/<dir>/01..08(@2x).webp and writes manifest.json.
// Needs ImageMagick (`magick`). Run: node tools/screens.mjs, then node tools/build.mjs.
import { execFileSync } from "node:child_process";
import { mkdirSync, readdirSync, existsSync, writeFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const out = join(root, "assets/img/screens");
const manifest = {};

function convert(src, dest, width) {
  execFileSync("magick", [src, "-resize", `${width}x`, "-strip", "-quality", "78", dest]);
}

// Store art (poster with headline, 1080x1920): one folder per store locale, named screenshot-0N_<dir>.png.
const store = join(root, "store-screen");
for (const dir of readdirSync(store)) {
  if (dir === "zh") continue; // Chinese uses the plain app screenshots below.
  const key = dir === "en-US" ? "en" : dir;
  mkdirSync(join(out, key), { recursive: true });
  for (let n = 1; n <= 8; n++) {
    const src = join(store, dir, `screenshot-0${n}_${dir}.png`);
    if (!existsSync(src)) throw new Error(`missing ${src}`);
    convert(src, join(out, key, `0${n}.webp`), 450);
    convert(src, join(out, key, `0${n}@2x.webp`), 900);
  }
  manifest[key] = "poster";
}

// Chinese: plain app screenshots (1280x2856), reordered to the store order of the chapters.
const zhSrc = join(root, "..", "..", "docs/store/screens/zh");
const zhOrder = ["01-home", "02-ocr-review", "05-reminders", "03-item-details", "04-invoice-viewer", "06-reports", "08-app-lock", "07-backup-step3"];
mkdirSync(join(out, "zh"), { recursive: true });
zhOrder.forEach((name, i) => {
  const src = join(zhSrc, `${name}.png`);
  convert(src, join(out, "zh", `0${i + 1}.webp`), 400);
  convert(src, join(out, "zh", `0${i + 1}@2x.webp`), 800);
});
manifest.zh = "phone";

writeFileSync(join(out, "manifest.json"), JSON.stringify(manifest) + "\n");
console.log("screens:", Object.keys(manifest).join(", "));
