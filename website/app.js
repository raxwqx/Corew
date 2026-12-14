/* ============================================================
   Corew — website behaviour
   intro · typewriter · cursor light · gallery · tilt · i18n
   ============================================================ */
(function () {
  "use strict";

  const DICT = window.CorewI18N || {};
  const SUPPORTED = ["tr", "en", "ru"];
  const LANG_KEY = "corew.lang";
  const reduced = window.matchMedia("(prefers-reduced-motion: reduce)");
  const finePointer = window.matchMedia("(hover: hover) and (pointer: fine)");

  const $ = (sel, root) => (root || document).querySelector(sel);
  const $$ = (sel, root) => Array.from((root || document).querySelectorAll(sel));

  const SCREENS = ["home", "player", "search", "library", "settings", "import"];

  let lang = "en";
  let screenIndex = 0;
  let introDone = false;
  let typeTimer = 0;
  let typeGen = 0;
  let toastTimer = 0;
  let heroTimer = 0;
  let observersReady = false;
  const introTimers = [];

  /* ---------------- storage / language ---------------- */

  function storeGet(key) {
    try { return window.localStorage.getItem(key); } catch (error) { return null; }
  }

  function storeSet(key, value) {
    try { window.localStorage.setItem(key, value); } catch (error) { /* private mode */ }
  }

  function detectLang() {
    const saved = storeGet(LANG_KEY);
    if (SUPPORTED.indexOf(saved) !== -1) return saved;
    const list = (navigator.languages && navigator.languages.length)
      ? navigator.languages
      : [navigator.language || "en"];
    for (let i = 0; i < list.length; i += 1) {
      const code = String(list[i]).slice(0, 2).toLowerCase();
      if (SUPPORTED.indexOf(code) !== -1) return code;
    }
    return "en";
  }

  function t(key) {
    const active = DICT[lang] || {};
    const fallback = DICT.en || {};
    return active[key] !== undefined ? active[key] : (fallback[key] !== undefined ? fallback[key] : key);
  }

  function tArr(key) {
    const value = t(key);
    return Array.isArray(value) ? value : [];
  }

  function applyLanguage(next, options) {
    const opts = options || {};
    lang = SUPPORTED.indexOf(next) !== -1 ? next : "en";
    document.documentElement.lang = lang;

    $$("[data-i18n]").forEach(function (el) {
      const value = t(el.getAttribute("data-i18n"));
      if (typeof value === "string") el.textContent = value;
    });

    if (t("meta.title")) document.title = t("meta.title");
    const desc = $('meta[name="description"]');
    if (desc && t("meta.desc")) desc.setAttribute("content", t("meta.desc"));

    $$("[data-lang]").forEach(function (btn) {
      btn.setAttribute("aria-pressed", String(btn.getAttribute("data-lang") === lang));
    });

    const menuToggle = $("#menuToggle");
    if (menuToggle) menuToggle.setAttribute("aria-label", t("a11y.menu"));
    const prev = $(".stage__nav--prev");
    const nextBtn = $(".stage__nav--next");
    if (prev) prev.setAttribute("aria-label", t("a11y.prevScreen"));
    if (nextBtn) nextBtn.setAttribute("aria-label", t("a11y.nextScreen"));

    refreshIndicator();
    buildTicker();
    updateScreens();

    if (introDone) startTypewriter();
    if (!opts.silent) storeSet(LANG_KEY, lang);
  }

  function refreshIndicator() {
    const wrap = $("#langSwitch");
    if (!wrap) return;
    const active = wrap.querySelector('button[aria-pressed="true"]');
    const indicator = wrap.querySelector(".lang__indicator");
    if (!active || !indicator) return;
    indicator.style.width = active.offsetWidth + "px";
    indicator.style.transform = "translateX(" + (active.offsetLeft - 3) + "px)";
  }

  function setupLanguage() {
    document.addEventListener("click", function (event) {
      const btn = event.target.closest("[data-lang]");
      if (!btn) return;
      const code = btn.getAttribute("data-lang");
      if (SUPPORTED.indexOf(code) === -1) return;
      if (code !== lang) applyLanguage(code);
      closeMenu();
    });
  }

  /* ---------------- ticker ---------------- */

  function buildTicker() {
    const track = $("#tickerTrack");
    if (!track) return;
    const items = tArr("ticker");
    const frag = document.createDocumentFragment();
    for (let pass = 0; pass < 2; pass += 1) {
      items.forEach(function (label) {
        const span = document.createElement("span");
        span.className = "ticker__item";
        span.textContent = label;
        frag.appendChild(span);
      });
    }
    track.replaceChildren(frag);
  }

  /* ---------------- menu ---------------- */

  function closeMenu() {
    const toggle = $("#menuToggle");
    const menu = $("#mobileMenu");
    if (!toggle || !menu) return;
    toggle.setAttribute("aria-expanded", "false");
    menu.classList.remove("is-open");
    menu.setAttribute("aria-hidden", "true");
    document.body.classList.remove("no-scroll");
  }

  function setupMenu() {
    const toggle = $("#menuToggle");
    const menu = $("#mobileMenu");
    if (!toggle || !menu) return;

    function setMenu(open) {
      toggle.setAttribute("aria-expanded", String(open));
      menu.classList.toggle("is-open", open);
      menu.setAttribute("aria-hidden", String(!open));
      document.body.classList.toggle("no-scroll", open);
    }

    toggle.addEventListener("click", function () {
      setMenu(toggle.getAttribute("aria-expanded") !== "true");
    });

    $$("#mobileMenu a").forEach(function (link) {
      link.addEventListener("click", function () { setMenu(false); });
    });

    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape") setMenu(false);
    });

    window.addEventListener("resize", function () {
      if (window.innerWidth > 900) setMenu(false);
    });
  }

  /* ---------------- toast / copy ---------------- */

  function toast(message) {
    const el = $("#toast");
    if (!el || !message) return;
    window.clearTimeout(toastTimer);
    el.textContent = message;
    el.classList.add("is-visible");
    toastTimer = window.setTimeout(function () {
      el.classList.remove("is-visible");
    }, 2400);
  }

  function copyText(text) {
    if (navigator.clipboard && window.isSecureContext) {
      return navigator.clipboard.writeText(text).then(function () { return true; }).catch(function () {
        return legacyCopy(text);
      });
    }
    return Promise.resolve(legacyCopy(text));
  }

  function legacyCopy(text) {
    const area = document.createElement("textarea");
    area.value = text;
    area.setAttribute("readonly", "");
    area.style.position = "fixed";
    area.style.top = "-1000px";
    area.style.opacity = "0";
    document.body.appendChild(area);
    area.select();
    let ok = false;
    try { ok = document.execCommand("copy"); } catch (error) { ok = false; }
    area.remove();
    return ok;
  }

  function setupCopy() {
    document.addEventListener("click", function (event) {
      const btn = event.target.closest("[data-copy]");
      if (!btn) return;
      copyText(btn.getAttribute("data-copy")).then(function (ok) {
        toast(t(ok ? "toast.copied" : "toast.copyFail"));
      });
    });
  }
  /* ---------------- screenshot gallery ---------------- */

  function screenSrc(name) {
    const folder = lang === "tr" ? "tr" : "en";
    return "assets/screens/" + folder + "/" + name + ".webp";
  }

  function screenTitle(name) {
    return t("screen." + name + ".title");
  }

  function syncScreenPill() {
    const tabs = $("#screenTabs");
    if (!tabs) return;
    const active = tabs.querySelector("button.is-active");
    const pill = tabs.querySelector(".screen-tabs__pill");
    if (!active || !pill) return;
    pill.style.width = active.offsetWidth + "px";
    pill.style.height = active.offsetHeight + "px";
    pill.style.top = active.offsetTop + "px";
    pill.style.bottom = "auto";
    pill.style.transform = "translateX(" + (active.offsetLeft - 5) + "px)";
  }

  function renderDots() {
    const dots = $("#stageDots");
    if (!dots) return;
    const frag = document.createDocumentFragment();
    SCREENS.forEach(function (name, index) {
      const dot = document.createElement("button");
      dot.type = "button";
      dot.setAttribute("role", "tab");
      dot.setAttribute("data-dot", String(index));
      dot.setAttribute("aria-label", screenTitle(name));
      dot.setAttribute("aria-selected", String(index === screenIndex));
      if (index === screenIndex) dot.className = "is-active";
      frag.appendChild(dot);
    });
    dots.replaceChildren(frag);
  }

  function renderScreen(index) {
    const count = SCREENS.length;
    screenIndex = ((index % count) + count) % count;
    const name = SCREENS[screenIndex];
    const prevName = SCREENS[(screenIndex - 1 + count) % count];
    const nextName = SCREENS[(screenIndex + 1) % count];

    $$("#screenTabs button[data-screen]").forEach(function (btn) {
      const on = btn.getAttribute("data-screen") === name;
      btn.classList.toggle("is-active", on);
      btn.setAttribute("aria-selected", String(on));
    });

    $$('#stageScreen img[data-gallery]').forEach(function (img) {
      const on = img.getAttribute("data-gallery") === name;
      img.classList.toggle("is-active", on);
      img.alt = on ? screenTitle(name) + " — Corew" : "";
    });

    const left = $('img[data-side="left"]');
    const right = $('img[data-side="right"]');
    if (left) { left.src = screenSrc(prevName); left.alt = ""; }
    if (right) { right.src = screenSrc(nextName); right.alt = ""; }

    const indexEl = $("#stageIndex");
    const titleEl = $("#stageTitle");
    const descEl = $("#stageDesc");
    if (indexEl) indexEl.textContent = String(screenIndex + 1).padStart(2, "0");
    if (titleEl) titleEl.textContent = screenTitle(name);
    if (descEl) descEl.textContent = t("screen." + name + ".desc");

    $$("#stageDots button").forEach(function (dot, i) {
      const on = i === screenIndex;
      dot.classList.toggle("is-active", on);
      dot.setAttribute("aria-selected", String(on));
      dot.setAttribute("aria-label", screenTitle(SCREENS[i]));
    });

    syncScreenPill();
  }

  function updateScreens() {
    $$("#heroScreen img[data-hero-screen]").forEach(function (img) {
      img.src = screenSrc(img.getAttribute("data-hero-screen"));
    });
    $$("#stageScreen img[data-gallery]").forEach(function (img) {
      img.src = screenSrc(img.getAttribute("data-gallery"));
    });
    renderDots();
    renderScreen(screenIndex);
  }

  function setupScreens() {
    const tabs = $("#screenTabs");
    if (tabs) {
      tabs.addEventListener("click", function (event) {
        const btn = event.target.closest("button[data-screen]");
        if (!btn) return;
        const index = SCREENS.indexOf(btn.getAttribute("data-screen"));
        if (index !== -1) renderScreen(index);
      });
    }

    const dots = $("#stageDots");
    if (dots) {
      dots.addEventListener("click", function (event) {
        const dot = event.target.closest("[data-dot]");
        if (!dot) return;
        renderScreen(Number(dot.getAttribute("data-dot")) || 0);
      });
    }

    $$("[data-screen-nav]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        renderScreen(screenIndex + Number(btn.getAttribute("data-screen-nav")));
      });
    });

    const stage = $("#stage");
    if (stage) {
      stage.addEventListener("keydown", function (event) {
        if (event.key === "ArrowRight") { event.preventDefault(); renderScreen(screenIndex + 1); }
        if (event.key === "ArrowLeft") { event.preventDefault(); renderScreen(screenIndex - 1); }
        if (event.key === "Home") { event.preventDefault(); renderScreen(0); }
        if (event.key === "End") { event.preventDefault(); renderScreen(SCREENS.length - 1); }
      });

      let startX = 0;
      let startY = 0;
      let pointerId = null;
      stage.addEventListener("pointerdown", function (event) {
        pointerId = event.pointerId;
        startX = event.clientX;
        startY = event.clientY;
      });
      stage.addEventListener("pointerup", function (event) {
        if (pointerId === null || event.pointerId !== pointerId) return;
        pointerId = null;
        const dx = event.clientX - startX;
        const dy = event.clientY - startY;
        if (Math.abs(dx) > 56 && Math.abs(dx) > Math.abs(dy) * 1.4) {
          renderScreen(screenIndex + (dx < 0 ? 1 : -1));
        }
      });
      stage.addEventListener("pointercancel", function () { pointerId = null; });
    }

    renderScreen(0);
  }

  /* ---------------- hero screen rotation ---------------- */

  function rotateHero() {
    const images = $$("#heroScreen img[data-hero-screen]");
    if (images.length < 2) return;
    let current = 0;
    images.forEach(function (img, i) { if (img.classList.contains("is-active")) current = i; });
    const next = (current + 1) % images.length;
    images.forEach(function (img, i) { img.classList.toggle("is-active", i === next); });
  }

  function startHeroRotation() {
    if (heroTimer || reduced.matches) return;
    if ($$("#heroScreen img[data-hero-screen]").length < 2) return;
    heroTimer = window.setInterval(function () {
      if (document.hidden) return;
      if (window.scrollY > window.innerHeight * 1.35) return;
      rotateHero();
    }, 5000);
  }

  /* ---------------- cursor light ---------------- */

  function initCursor() {
    if (reduced.matches || !finePointer.matches) return;
    const glow = $("#cursorGlow");
    const core = $("#cursorCore");
    if (!glow || !core) return;

    let targetX = window.innerWidth / 2;
    let targetY = window.innerHeight / 2;
    let glowX = targetX;
    let glowY = targetY;
    let coreX = targetX;
    let coreY = targetY;
    let active = false;

    window.addEventListener("pointermove", function (event) {
      if (event.pointerType === "touch") return;
      targetX = event.clientX;
      targetY = event.clientY;
      if (!active) {
        active = true;
        glowX = coreX = targetX;
        glowY = coreY = targetY;
        document.body.classList.add("has-pointer");
      }
      document.body.classList.toggle("cursor-hot", Boolean(event.target.closest("a, button, [data-tilt], .faq__q, .token")));
    }, { passive: true });

    function hide() {
      active = false;
      document.body.classList.remove("has-pointer", "cursor-hot");
    }
    document.addEventListener("pointerleave", hide);
    window.addEventListener("blur", hide);

    function frame() {
      glowX += (targetX - glowX) * 0.1;
      glowY += (targetY - glowY) * 0.1;
      coreX += (targetX - coreX) * 0.34;
      coreY += (targetY - coreY) * 0.34;
      glow.style.transform = "translate3d(" + glowX + "px," + glowY + "px,0)";
      core.style.transform = "translate3d(" + coreX + "px," + coreY + "px,0)";
      window.requestAnimationFrame(frame);
    }
    window.requestAnimationFrame(frame);
  }

  /* ---------------- silver dust ---------------- */

  function initDust() {
    const canvas = $("#dust");
    if (!canvas) return;
    if (reduced.matches) { canvas.style.display = "none"; return; }
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    let width = 0;
    let height = 0;
    let particles = [];
    let raf = 0;
    let running = true;

    function spec() {
      return {
        x: Math.random() * width,
        y: Math.random() * height,
        r: Math.random() * 1.5 + 0.3,
        vx: (Math.random() - 0.5) * 0.09,
        vy: -(Math.random() * 0.16 + 0.03),
        a: Math.random() * 0.32 + 0.06,
        tw: Math.random() * Math.PI * 2,
        ts: Math.random() * 0.012 + 0.004
      };
    }

    function resize() {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      width = window.innerWidth;
      height = window.innerHeight;
      canvas.width = Math.floor(width * dpr);
      canvas.height = Math.floor(height * dpr);
      canvas.style.width = width + "px";
      canvas.style.height = height + "px";
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      const count = Math.max(24, Math.min(88, Math.round((width * height) / 26000)));
      particles = Array.from({ length: count }, spec);
    }

    function frame() {
      ctx.clearRect(0, 0, width, height);
      particles.forEach(function (p) {
        p.x += p.vx;
        p.y += p.vy;
        p.tw += p.ts;
        if (p.y < -12) { p.y = height + 12; p.x = Math.random() * width; }
        if (p.x < -12) p.x = width + 12;
        if (p.x > width + 12) p.x = -12;
        const twinkle = 0.55 + 0.45 * Math.sin(p.tw);
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(226,230,236," + (p.a * twinkle).toFixed(3) + ")";
        ctx.fill();
      });
      raf = window.requestAnimationFrame(frame);
    }

    resize();
    frame();

    let resizeTimer = 0;
    window.addEventListener("resize", function () {
      window.clearTimeout(resizeTimer);
      resizeTimer = window.setTimeout(resize, 180);
    });

    document.addEventListener("visibilitychange", function () {
      if (document.hidden) {
        window.cancelAnimationFrame(raf);
        running = false;
      } else if (!running) {
        running = true;
        frame();
      }
    });
  }

  /* ---------------- tilt / magnetic ---------------- */

  function initTilt() {
    if (reduced.matches || !finePointer.matches) return;
    $$("[data-tilt]").forEach(function (el) {
      if (el.dataset.tiltBound) return;
      el.dataset.tiltBound = "1";
      const max = el.classList.contains("bento__card") ? 3.4 : 5.5;
      el.addEventListener("pointermove", function (event) {
        const rect = el.getBoundingClientRect();
        const px = (event.clientX - rect.left) / rect.width;
        const py = (event.clientY - rect.top) / rect.height;
        el.style.setProperty("--ry", ((px - 0.5) * max * 2).toFixed(2) + "deg");
        el.style.setProperty("--rx", ((0.5 - py) * max * 2).toFixed(2) + "deg");
        el.style.setProperty("--mx", (px * 100).toFixed(1) + "%");
        el.style.setProperty("--my", (py * 100).toFixed(1) + "%");
      });
      el.addEventListener("pointerleave", function () {
        el.style.setProperty("--rx", "0deg");
        el.style.setProperty("--ry", "0deg");
      });
    });
  }

  function initMagnetic() {
    if (reduced.matches || !finePointer.matches) return;
    $$("[data-magnetic]").forEach(function (el) {
      if (el.dataset.magneticBound) return;
      el.dataset.magneticBound = "1";
      el.addEventListener("pointermove", function (event) {
        const rect = el.getBoundingClientRect();
        const x = (event.clientX - rect.left - rect.width / 2) * 0.2;
        const y = (event.clientY - rect.top - rect.height / 2) * 0.3;
        el.style.setProperty("--mx", x.toFixed(1) + "px");
        el.style.setProperty("--my", y.toFixed(1) + "px");
      });
      el.addEventListener("pointerleave", function () {
        el.style.setProperty("--mx", "0px");
        el.style.setProperty("--my", "0px");
      });
    });
  }
  /* ---------------- FAQ ---------------- */

  function setupFaq() {
    $$(".faq__item").forEach(function (item) {
      const button = item.querySelector(".faq__q");
      if (!button) return;
      button.addEventListener("click", function () {
        const willOpen = !item.classList.contains("is-open");
        $$(".faq__item").forEach(function (other) {
          if (other === item) return;
          other.classList.remove("is-open");
          const q = other.querySelector(".faq__q");
          if (q) q.setAttribute("aria-expanded", "false");
        });
        item.classList.toggle("is-open", willOpen);
        button.setAttribute("aria-expanded", String(willOpen));
      });
    });
  }

  /* ---------------- typewriter ---------------- */

  function startTypewriter() {
    if (!introDone) return;
    const el = $("#typed");
    if (!el) return;
    const phrases = tArr("typewriter");
    if (!phrases.length) return;

    typeGen += 1;
    const gen = typeGen;
    window.clearTimeout(typeTimer);

    if (reduced.matches) {
      el.textContent = phrases[0];
      return;
    }

    let phraseIndex = 0;
    let charIndex = 0;
    let deleting = false;
    el.textContent = "";

    function tick() {
      if (gen !== typeGen) return;
      const phrase = phrases[phraseIndex % phrases.length];

      if (!deleting) {
        charIndex += 1;
        el.textContent = phrase.slice(0, charIndex);
        if (charIndex >= phrase.length) {
          deleting = true;
          typeTimer = window.setTimeout(tick, 2800);
          return;
        }
        const ch = phrase.charAt(charIndex - 1);
        const pause = ch === "." || ch === "!" || ch === "?" ? 260 : (ch === "," ? 130 : 34 + Math.random() * 36);
        typeTimer = window.setTimeout(tick, pause);
      } else {
        charIndex -= 1;
        el.textContent = phrase.slice(0, Math.max(0, charIndex));
        if (charIndex <= 0) {
          deleting = false;
          phraseIndex = (phraseIndex + 1) % phrases.length;
          typeTimer = window.setTimeout(tick, 480);
          return;
        }
        typeTimer = window.setTimeout(tick, 16);
      }
    }

    typeTimer = window.setTimeout(tick, 320);
  }

  /* ---------------- intro ---------------- */

  function clearIntroTimers() {
    while (introTimers.length) window.clearTimeout(introTimers.pop());
  }

  function flyToBrand(image, target, duration) {
    if (!image || !target) return;
    const from = image.getBoundingClientRect();
    const to = target.getBoundingClientRect();
    if (!from.width || !to.width) return;
    const dx = (to.left + to.width / 2) - (from.left + from.width / 2);
    const dy = (to.top + to.height / 2) - (from.top + from.height / 2);
    const scale = target.offsetWidth / from.width;
    image.style.transformOrigin = "center center";
    image.style.willChange = "transform";
    image.style.transition = "transform " + duration + "ms cubic-bezier(.7,0,.18,1), border-radius " + duration + "ms cubic-bezier(.7,0,.18,1)";
    image.style.borderRadius = "11px";
    image.style.transform = "translate(" + dx + "px," + dy + "px) scale(" + scale + ")";
  }

  function finishIntro(skipped) {
    if (introDone) return;
    introDone = true;
    clearIntroTimers();

    const preloader = $("#preloader");
    const introImage = $("#introLogo img");
    if (introImage) {
      introImage.style.transition = "opacity .28s ease";
      introImage.style.opacity = "0";
    }
    if (preloader) {
      preloader.classList.add("is-leaving");
      window.setTimeout(function () { preloader.style.display = "none"; }, 900);
    }

    document.body.classList.remove("is-intro");
    document.body.classList.add("is-ready");
    initObservers();
    startHeroRotation();
    window.setTimeout(startTypewriter, skipped ? 120 : 280);
  }

  function startIntro() {
    const preloader = $("#preloader");
    if (!preloader) { finishIntro(true); return; }

    const params = new URLSearchParams(window.location.search);
    if (reduced.matches || params.has("skipintro")) { finishIntro(true); return; }

    const first = window.setTimeout(function () {
      preloader.classList.add("is-clearing");
      flyToBrand($("#introLogo img"), $("#brandLogo"), 900);
      const second = window.setTimeout(function () { finishIntro(false); }, 780);
      introTimers.push(second);
    }, 1850);
    introTimers.push(first);

    function skip(event) {
      if (event) event.stopPropagation();
      finishIntro(true);
    }

    const skipButton = $("#introSkip");
    if (skipButton) skipButton.addEventListener("click", skip, { once: true });
    preloader.addEventListener("click", skip, { once: true });
  }

  /* ---------------- reveal / counters ---------------- */

  function prepareCounters() {
    $$("[data-count]").forEach(function (el) {
      if (el.dataset.done) return;
      el.textContent = "0" + (el.getAttribute("data-suffix") || "");
    });
  }

  function animateCount(el) {
    if (!el || el.dataset.done === "1") return;
    el.dataset.done = "1";
    const target = Number(el.getAttribute("data-count")) || 0;
    const suffix = el.getAttribute("data-suffix") || "";
    const start = performance.now();
    const duration = 1500;

    function frame(now) {
      const progress = Math.min((now - start) / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      el.textContent = Math.round(target * eased) + suffix;
      if (progress < 1) window.requestAnimationFrame(frame);
    }
    window.requestAnimationFrame(frame);
  }

  function initObservers() {
    if (observersReady) return;
    observersReady = true;
    prepareCounters();

    const counters = $$("[data-count]");
    const reveals = $$("[data-reveal]");

    if (reduced.matches || !("IntersectionObserver" in window)) {
      reveals.forEach(function (el) { el.classList.add("is-inview"); });
      counters.forEach(function (el) {
        el.textContent = (el.getAttribute("data-count") || "0") + (el.getAttribute("data-suffix") || "");
        el.dataset.done = "1";
      });
      return;
    }

    const revealObserver = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-inview");
        revealObserver.unobserve(entry.target);
      });
    }, { threshold: 0.1, rootMargin: "0px 0px -6% 0px" });

    reveals.forEach(function (el) { revealObserver.observe(el); });

    const countObserver = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        countObserver.unobserve(entry.target);
        animateCount(entry.target);
      });
    }, { threshold: 0.45 });

    counters.forEach(function (el) { countObserver.observe(el); });
  }

  /* ---------------- scroll / rail ---------------- */

  function setupScrollUI() {
    const progress = $("#progress");
    const header = $("#siteHeader");
    let pending = false;

    function update() {
      pending = false;
      const doc = document.documentElement;
      const max = doc.scrollHeight - window.innerHeight;
      const value = max > 0 ? Math.min(Math.max(window.scrollY / max, 0), 1) : 0;
      if (progress) progress.style.setProperty("--p", value.toFixed(4));
      if (header) header.classList.toggle("is-scrolled", window.scrollY > 10);
    }

    function onScroll() {
      if (pending) return;
      pending = true;
      window.requestAnimationFrame(update);
    }

    window.addEventListener("scroll", onScroll, { passive: true });
    update();
  }

  function setupRail() {
    const links = $$(".rail a");
    if (!links.length) return;

    const byId = {};
    links.forEach(function (link) {
      const id = (link.getAttribute("href") || "").replace("#", "");
      if (id) byId[id] = link;
    });
    if (byId.top) byId.top.classList.add("is-active");

    if (!("IntersectionObserver" in window)) return;

    const ids = ["top", "why", "features", "screens", "design", "install", "faq"];
    const observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        links.forEach(function (link) { link.classList.remove("is-active"); });
        const active = byId[entry.target.id];
        if (active) active.classList.add("is-active");
      });
    }, { rootMargin: "-48% 0px -47% 0px", threshold: 0 });

    ids.forEach(function (id) {
      const section = document.getElementById(id);
      if (section) observer.observe(section);
    });
  }

  /* ---------------- boot ---------------- */

  function init() {
    prepareCounters();
    applyLanguage(detectLang(), { silent: true });

    setupLanguage();
    setupMenu();
    setupScreens();
    setupFaq();
    setupCopy();

    initCursor();
    initDust();
    initTilt();
    initMagnetic();

    setupScrollUI();
    setupRail();

    let resizeTimer = 0;
    window.addEventListener("resize", function () {
      window.clearTimeout(resizeTimer);
      resizeTimer = window.setTimeout(function () {
        refreshIndicator();
        syncScreenPill();
      }, 150);
    });

    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(function () {
        refreshIndicator();
        syncScreenPill();
      }).catch(function () {});
    }

    startIntro();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init, { once: true });
  } else {
    init();
  }
})();
