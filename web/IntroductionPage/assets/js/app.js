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
    if (document.getElementById("rail")) document.getElementById("rail").dispatchEvent(new Event("scroll"));
  }

  // Screenshots per language (zh_TW shares zh), English when a language has none.
  var shots = body.dataset.shots ? JSON.parse(body.dataset.shots) : null;
  function setShots() {
    if (!shots) return;
    var dir = current.split("_")[0];
    if (!shots[dir]) dir = "en";
    body.dataset.kind = shots[dir];
    document.querySelectorAll("img[data-shot]").forEach(function (img) {
      var base = "assets/img/screens/" + dir + "/0" + img.dataset.shot;
      if (img.getAttribute("src") === base + ".webp") return;
      img.srcset = base + ".webp 450w, " + base + "@2x.webp 900w";
      img.src = base + ".webp";
    });
  }
  setShots();
  sel.addEventListener("change", setShots);

  function getJSON(u) { return fetch(u).then(function (r) { if (!r.ok) throw new Error(u); return r.json(); }); }

  function load() {
    getJSON(root + "content/" + current + ".json").then(apply).catch(function () {});
    var doc = body.dataset.doc;
    if (doc) {
      fetch(root + "legal/" + doc + "." + current + ".html").then(function (r) { if (!r.ok) throw 0; return r.text(); })
        .then(function (h) { document.getElementById("doc").innerHTML = h; toc(); }).catch(function () {});
    }
  }
  // Legal pages: number the sections and list them in the side index.
  var tocObs;
  function toc() {
    var nav = document.getElementById("toc");
    if (!nav) return;
    var ol = nav.querySelector("ol"), heads = document.querySelectorAll("#doc h2");
    ol.textContent = "";
    if (tocObs) tocObs.disconnect();
    heads.forEach(function (h, i) {
      h.id = "s" + (i + 1);
      var a = document.createElement("a");
      a.href = "#" + h.id; a.textContent = h.textContent;
      var li = document.createElement("li"); li.appendChild(a); ol.appendChild(li);
    });
    nav.hidden = !heads.length;
    if (!("IntersectionObserver" in window)) return;
    var as = ol.querySelectorAll("a");
    tocObs = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        as.forEach(function (a) { if (a.getAttribute("href") === "#" + e.target.id) a.setAttribute("aria-current", "true"); else a.removeAttribute("aria-current"); });
      });
    }, { rootMargin: "-20% 0px -70% 0px" });
    heads.forEach(function (h) { tocObs.observe(h); });
  }
  toc();

  if (current !== "en" || body.dataset.doc) load(); else sel.value = "en";

  document.querySelectorAll("[data-store]").forEach(function (a) {
    var u = a.dataset.store === "android" ? cfg.androidUrl : cfg.iosUrl;
    if (u) { a.href = u; a.removeAttribute("aria-disabled"); var s = a.querySelector("small"); if (s) s.hidden = true; }
    else a.addEventListener("click", function (e) { e.preventDefault(); });
  });

  var burger = document.getElementById("burger"), drawer = document.getElementById("drawer");
  if (burger) {
    var setMenu = function (open) { drawer.classList.toggle("open", open); burger.setAttribute("aria-expanded", open); };
    burger.addEventListener("click", function () { setMenu(!drawer.classList.contains("open")); });
    drawer.addEventListener("click", function (e) { if (e.target.tagName === "A") setMenu(false); });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape" && drawer.classList.contains("open")) { setMenu(false); burger.focus(); } });
  }

  var rail = document.getElementById("rail");
  if (rail) {
    var prev = document.getElementById("prev"), next = document.getElementById("next");
    var sync = function () {
      var x = Math.abs(rail.scrollLeft);
      prev.setAttribute("aria-disabled", x < 2);
      next.setAttribute("aria-disabled", x > rail.scrollWidth - rail.clientWidth - 2);
    };
    var move = function (dir) {
      var step = rail.children[1].offsetLeft - rail.children[0].offsetLeft; // negative in RTL
      rail.scrollBy({ left: dir * step });
    };
    prev.addEventListener("click", function () { move(-1); });
    next.addEventListener("click", function () { move(1); });
    rail.addEventListener("scroll", sync, { passive: true });
    window.addEventListener("resize", sync);
    sync();
  }

  // Desktop showcase: the chapter in the middle of the viewport drives the card deck and the index.
  var chapters = document.querySelectorAll(".ch");
  if (chapters.length && "IntersectionObserver" in window) {
    var deck = document.querySelectorAll(".deck-shot"), toc = document.querySelectorAll(".toc a"), count = document.getElementById("count");
    var show = function (n) {
      chapters.forEach(function (c, i) { c.classList.toggle("on", i === n); });
      deck.forEach(function (d, i) { d.dataset.pos = i - n; });
      toc.forEach(function (a, i) { a.classList.toggle("on", i === n); });
      count.textContent = "0" + (n + 1);
    };
    var watch = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) show([].indexOf.call(chapters, e.target)); });
    }, { rootMargin: "-50% 0px -50% 0px" });
    chapters.forEach(function (c) { watch.observe(c); });
    toc.forEach(function (a, i) { a.addEventListener("click", function (e) { e.preventDefault(); chapters[i].scrollIntoView({ block: "center" }); }); });
    show(0);
  }

  var links = document.querySelectorAll('.nav a[href^="#"]');
  if (links.length && "IntersectionObserver" in window) {
    var spy = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        links.forEach(function (a) {
          if (a.getAttribute("href") !== "#" + e.target.id) return;
          if (e.isIntersecting) a.setAttribute("aria-current", "true"); else a.removeAttribute("aria-current");
        });
      });
    }, { rootMargin: "-45% 0px -50% 0px" });
    links.forEach(function (a) { var t = document.querySelector(a.getAttribute("href")); if (t) spy.observe(t); });
  }

  var items = document.querySelectorAll(".rv");
  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (!("IntersectionObserver" in window) || reduce) items.forEach(function (e) { e.classList.add("in"); });
  else {
    document.documentElement.classList.add("js");
    var io = new IntersectionObserver(function (es) { es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } }); }, { rootMargin: "0px 0px -8% 0px" });
    items.forEach(function (e) { io.observe(e); });
  }
})();
