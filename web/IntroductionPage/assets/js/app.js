(function () {
  var LANGS = [
    ["en", "English"], ["vi", "Tiếng Việt"], ["zh", "简体中文"], ["zh_TW", "繁體中文"], ["ja", "日本語"],
    ["ko", "한국어"], ["es", "Español"], ["fr", "Français"], ["de", "Deutsch"], ["pt", "Português"],
    ["ru", "Русский"], ["ar", "العربية"], ["hi", "हिन्दी"], ["id", "Bahasa Indonesia"], ["th", "ไทย"],
    ["ms", "Bahasa Melayu"], ["it", "Italiano"], ["tr", "Türkçe"], ["pl", "Polski"], ["nl", "Nederlands"]
  ];
  var CODES = LANGS.map(function (l) { return l[0]; });
  var body = document.body;
  var root = body.dataset.root || "";
  var cfg = window.SITE_CONFIG || {};

  function normalize(raw) {
    if (!raw) return "en";
    var v = raw.replace(/-/g, "_");
    var hit = CODES.filter(function (c) { return c.toLowerCase() === v.toLowerCase(); })[0];
    if (hit) return hit;
    var p = v.split("_")[0].toLowerCase();
    if (p === "zh") return /tw|hk|mo|hant/i.test(v) ? "zh_TW" : "zh";
    return CODES.indexOf(p) > -1 ? p : "en";
  }

  var qs = new URLSearchParams(location.search);
  var current = normalize(qs.get("language") || qs.get("lang") || qs.get("locale"));

  var sel = document.getElementById("lang");
  LANGS.forEach(function (l) {
    var o = document.createElement("option");
    o.value = l[0]; o.textContent = l[1];
    sel.appendChild(o);
  });
  sel.addEventListener("change", function () { current = sel.value; history.replaceState(null, "", "?language=" + current + location.hash); load(); });

  function apply(t) {
    document.documentElement.lang = current.replace("_", "-");
    document.documentElement.dir = current === "ar" ? "rtl" : "ltr";
    sel.value = current;
    document.title = t.metaTitle;
    document.querySelectorAll("[data-i18n]").forEach(function (el) { var v = t[el.dataset.i18n]; if (v != null) el.textContent = v; });
    document.querySelectorAll("[data-i18n-label]").forEach(function (el) { var v = t[el.dataset.i18nLabel]; if (v) el.setAttribute("aria-label", v); });
    document.querySelectorAll("[data-i18n-alt]").forEach(function (el) { var v = t[el.dataset.i18nAlt]; if (v) el.setAttribute("alt", v); });
    document.querySelectorAll("[data-i18n-content]").forEach(function (el) { var v = t[el.dataset.i18nContent]; if (v) el.setAttribute("content", v); });
    document.querySelectorAll("[data-keep-lang]").forEach(function (a) { a.href = a.getAttribute("href").split("?")[0] + "?language=" + current; });
    document.querySelectorAll("a.brand").forEach(function (a) { a.href = (root || "./") + "?language=" + current; });
  }

  function getJSON(u) { return fetch(u).then(function (r) { if (!r.ok) throw new Error(u); return r.json(); }); }

  function load() {
    getJSON(root + "content/" + current + ".json").then(apply).catch(function () {});
    var doc = body.dataset.doc;
    if (doc) {
      fetch(root + "legal/" + doc + "." + current + ".html").then(function (r) { if (!r.ok) throw 0; return r.text(); })
        .then(function (h) { document.getElementById("doc").innerHTML = h; }).catch(function () {});
    }
  }
  if (current !== "en" || body.dataset.doc) load(); else sel.value = "en";

  document.querySelectorAll("[data-store]").forEach(function (a) {
    var u = a.dataset.store === "android" ? cfg.androidUrl : cfg.iosUrl;
    if (u) { a.href = u; a.removeAttribute("aria-disabled"); a.querySelector("small").hidden = true; }
    else a.addEventListener("click", function (e) { e.preventDefault(); });
  });

  var burger = document.getElementById("burger"), drawer = document.getElementById("drawer");
  if (burger) {
    burger.addEventListener("click", function () {
      var open = drawer.classList.toggle("open");
      burger.setAttribute("aria-expanded", open);
    });
    drawer.addEventListener("click", function (e) { if (e.target.tagName === "A") { drawer.classList.remove("open"); burger.setAttribute("aria-expanded", "false"); } });
  }

  var items = document.querySelectorAll(".rv");
  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (!("IntersectionObserver" in window) || reduce) items.forEach(function (e) { e.classList.add("in"); });
  else {
    var io = new IntersectionObserver(function (es) { es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } }); }, { rootMargin: "0px 0px -8% 0px" });
    items.forEach(function (e) { io.observe(e); });
  }
})();
