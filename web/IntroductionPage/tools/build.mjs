// Generates index.html, privacy/, terms/, legal fragments, sitemap.xml and robots.txt. Run: node tools/build.mjs
import { readFileSync, writeFileSync, mkdirSync, readdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const legalSrc = process.env.LEGAL_DIR || join(root, "..", "..", "docs", "legal");
const cfg = new Function("window", readFileSync(join(root, "assets/js/config.js"), "utf8") + "; return window.SITE_CONFIG;")({});
const site = cfg.siteUrl.replace(/\/$/, "");
const en = JSON.parse(readFileSync(join(root, "content/en.json"), "utf8"));
const read = (p) => readFileSync(join(root, p), "utf8");
const write = (p, s) => { mkdirSync(dirname(join(root, p)), { recursive: true }); writeFileSync(join(root, p), s); };
const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

function fill(html) {
  html = html.replace(/(<([a-z0-9]+)\b[^>]*\bdata-i18n="(\w+)"[^>]*>)([^<]*)(<\/\2>)/g, (m, open, tag, k, _old, close) => en[k] != null ? open + esc(en[k]) + close : m);
  html = html.replace(/<(meta)\b([^>]*)\bcontent="[^"]*"([^>]*)\bdata-i18n-content="(\w+)"([^>]*)>/g, (m, t, a, b, k, c) => `<meta${a}content="${esc(en[k])}"${b}data-i18n-content="${k}"${c}>`);
  html = html.replace(/(<img\b[^>]*\balt=")("[^>]*\bdata-i18n-alt="(\w+)")/g, (m, a, b, k) => a + esc(en[k]) + b);
  html = html.replace(/(\baria-label=")([^"]*)("[^>]*\bdata-i18n-label="(\w+)")/g, (m, a, _o, b, k) => a + esc(en[k]) + b);
  return html.replace(/<meta name="description" content="" data-i18n-content="metaDesc">/, `<meta name="description" content="${esc(en.metaDesc)}" data-i18n-content="metaDesc">`);
}

const jsonld = JSON.stringify({
  "@context": "https://schema.org", "@type": "MobileApplication", name: "Smart Warranty",
  operatingSystem: "ANDROID", applicationCategory: "UtilitiesApplication", description: en.metaDesc,
  offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
  publisher: { "@type": "Organization", name: "Xocami Studio", email: "support@xocami.com" },
  ...(cfg.androidUrl ? { installUrl: cfg.androidUrl } : {})
});

const shots = read("assets/img/screens/manifest.json").trim();
write("index.html", fill(read("src/index.src.html")).replaceAll("{{SITE}}", site).replaceAll("{{ANDROID_URL}}", cfg.androidUrl).replace("{{JSONLD}}", jsonld).replace("{{SHOTS}}", esc(shots)));

function md(src) {
  const inline = (s) => esc(s).replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>").replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2">$1</a>').replace(/support@xocami\.com/g, '<a href="mailto:support@xocami.com"><!--email_off-->support@xocami.com<!--/email_off--></a>');
  const out = []; let list = null;
  const close = () => { if (list) { out.push(`</${list}>`); list = null; } };
  for (const line of src.split(/\r?\n/)) {
    let m;
    if (!line.trim()) { close(); continue; }
    if ((m = line.match(/^(#{1,3})\s+(.*)/))) { close(); out.push(`<h${m[1].length}>${inline(m[2])}</h${m[1].length}>`); continue; }
    if ((m = line.match(/^\s*[-*]\s+(.*)/))) { if (list !== "ul") { close(); out.push("<ul>"); list = "ul"; } out.push(`<li>${inline(m[1])}</li>`); continue; }
    if ((m = line.match(/^\s*\d+[.)]\s+(.*)/))) { if (list !== "ol") { close(); out.push("<ol>"); list = "ol"; } out.push(`<li>${inline(m[1])}</li>`); continue; }
    close(); out.push(`<p>${inline(line)}</p>`);
  }
  close();
  return out.join("\n");
}

const docs = [["privacy", "privacy-policy"], ["terms", "terms-of-service"]];
const locales = readdirSync(join(root, "content")).map((f) => f.replace(".json", ""));
for (const [dir, base] of docs) {
  for (const loc of locales) {
    const src = readFileSync(join(legalSrc, `${base}.${loc}.md`), "utf8");
    write(`legal/${base}.${loc}.html`, md(src) + "\n");
    write(`legal/${base}.${loc}.md`, src);
  }
  const key = dir;
  const page = read("src/legal.src.html").replaceAll("{{DOC}}", base).replaceAll("{{DIR}}", dir).replaceAll("{{KEY}}", key).replaceAll("{{TITLE}}", en[key]).replaceAll("{{SITE}}", site).replace("{{FALLBACK}}", readFileSync(join(root, `legal/${base}.en.html`), "utf8"));
  write(`${dir}/index.html`, fill(page));
}

const urls = ["", "privacy/", "terms/"];
write("sitemap.xml", `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls.map((u) => `  <url><loc>${site}/${u}</loc></url>`).join("\n")}\n</urlset>\n`);
write("robots.txt", `User-agent: *\nAllow: /\nSitemap: ${site}/sitemap.xml\n`);
console.log("built", locales.length, "locales");
