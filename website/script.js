(() => {
  "use strict";

  const STAGES = [
    {
      kicker: "Bab 1 · Pengenalan Usada",
      title: "Dukuh Wates · Perbatasan Girah",
      desc: "Wabah kabut mulai menjalar di perbatasan desa. Bersama tutorial interaktif, Tabib Wira belajar mendiagnosis Mbok Sari, membaca Lontar Usada, meracik ramuan di Kuali, dan bekerja sama dengan Mpu Bahula untuk menjaga pasokan herbal.",
      image: "assets/screen_stage1.jpg",
      alt: "Suasana Dukuh Wates · Perbatasan Girah pada Bab 1",
      highlights: [
        "Tutorial interaktif berbasis tindakan langsung (Wabah Meter dijeda)",
        "Zona aman desa berhadapan dengan hutan bambu di perbatasan",
        "Penyembuhan perdana warga dengan validasi kombinasi herbal"
      ]
    },
    {
      kicker: "Bab 2 · Posko Pengungsian",
      title: "Hutan Bambu & Sendang Hulu",
      desc: "Di tepian sendang yang dijadikan posko darurat, arus pengungsi terus berdatangan. Tabib Wira menjaga kestabilan warga di pendapa sementara Mpu Bahula menembus hutan lebat menghadapi Murid Teluh dan Penjaga Rimbun.",
      image: "assets/screen_stage2.jpg",
      alt: "Posko Sendang Hulu dan hutan bambu pada Bab 2",
      highlights: [
        "Meja alkimia posko dan tenda pengungsian di sekitar sendang",
        "Musuh baru di hutan: Murid Teluh & Penjaga Rimbun",
        "Kombinasi gejala yang lebih beragam dan menuntut ketelitian"
      ]
    },
    {
      kicker: "Bab 3 · Jantung Wabah",
      title: "Desa Girah & Pedepokan",
      desc: "Menapaki desa yang diselimuti senja kelam, Wira dan Bahula bertemu Ratna Manggali. Di antara kamboja gugur dan batu segel lipyakara, kebenaran di balik amarah Calon Arang mulai terungkap.",
      image: "assets/screen_stage3.jpg",
      alt: "Desa Girah dan mulut gua di Bab 3",
      highlights: [
        "Pertemuan naratif dengan Ratna Manggali bergaya dialog cel-shaded",
        "Ancaman Roh Lipyakara menjaga jalur menuju mulut gua",
        "Atmosfer senja vulkanik dan batu segel kuno"
      ]
    },
    {
      kicker: "Bab 4 · Puncak Konfrontasi",
      title: "Gua Altar Durga · Setra Gandamayu",
      desc: "Di pelataran altar berbatu gelap yang dikelilingi kabut ungu, persiapan akhir dilakukan sebelum menantang Calon Arang dalam pertarungan tiga fase dengan eskalasi musik orkestra yang memuncak.",
      image: "assets/screen_stage4.jpg",
      alt: "Pelataran batu gelap dan kabut ungu di Gua Altar Durga pada Bab 4",
      highlights: [
        "Arena kuil berbatu gelap berbatasan langsung dengan kabut ungu",
        "Pertarungan bos Calon Arang tiga fase dengan BGM eskalasi penuh",
        "Cutscene pembuka Bab 4 dan penutup cerita (Ending)"
      ]
    }
  ];

  // Mobile navigation toggle
  const navToggle = document.getElementById("nav-toggle");
  const primaryNav = document.getElementById("primary-nav");

  if (navToggle && primaryNav) {
    navToggle.addEventListener("click", () => {
      const expanded = navToggle.getAttribute("aria-expanded") === "true";
      navToggle.setAttribute("aria-expanded", String(!expanded));
      primaryNav.classList.toggle("open", !expanded);
    });

    primaryNav.querySelectorAll("a").forEach((link) => {
      link.addEventListener("click", () => {
        navToggle.setAttribute("aria-expanded", "false");
        primaryNav.classList.remove("open");
      });
    });
  }

  // Stage tabs switcher
  const stageTabs = Array.from(document.querySelectorAll(".stage-tab"));
  const stageImg = document.getElementById("stage-image");
  const stageKicker = document.getElementById("stage-kicker");
  const stageTitle = document.getElementById("stage-title");
  const stageDesc = document.getElementById("stage-desc");
  const stageHighlights = document.getElementById("stage-highlights");

  function setStage(index) {
    const data = STAGES[index];
    if (!data || !stageImg || !stageKicker || !stageTitle || !stageDesc || !stageHighlights) {
      return;
    }

    stageTabs.forEach((tab, i) => {
      const active = i === index;
      tab.classList.toggle("active", active);
      tab.setAttribute("aria-selected", String(active));
    });

    stageImg.style.opacity = "0.25";
    window.setTimeout(() => {
      stageImg.src = data.image;
      stageImg.alt = data.alt;
      stageImg.style.opacity = "1";
    }, 90);

    stageKicker.textContent = data.kicker;
    stageTitle.textContent = data.title;
    stageDesc.textContent = data.desc;

    stageHighlights.replaceChildren();
    data.highlights.forEach((text) => {
      const li = document.createElement("li");
      li.textContent = text;
      stageHighlights.appendChild(li);
    });
  }

  stageTabs.forEach((tab) => {
    tab.addEventListener("click", () => {
      const idx = Number(tab.dataset.stage);
      if (!Number.isNaN(idx)) {
        setStage(idx);
      }
    });
  });

  // Gallery lightbox
  const galleryItems = Array.from(document.querySelectorAll(".gallery-item"));
  const lightbox = document.getElementById("lightbox");
  const lightboxImg = document.getElementById("lightbox-img");
  const lightboxCaption = document.getElementById("lightbox-caption");
  const btnClose = document.getElementById("lightbox-close");
  const btnPrev = document.getElementById("lightbox-prev");
  const btnNext = document.getElementById("lightbox-next");
  let activeGalleryIndex = -1;
  let lastTrigger = null;

  function showLightbox(index) {
    if (!lightbox || !lightboxImg || !lightboxCaption || galleryItems.length === 0) {
      return;
    }
    const wrapped = (index + galleryItems.length) % galleryItems.length;
    const item = galleryItems[wrapped];
    activeGalleryIndex = wrapped;

    lightboxImg.src = item.dataset.full || "";
    const innerImg = item.querySelector("img");
    lightboxImg.alt = innerImg ? innerImg.alt : "";
    lightboxCaption.textContent = item.dataset.caption || "";

    lightbox.hidden = false;
    lightbox.setAttribute("aria-hidden", "false");
    document.body.style.overflow = "hidden";
    if (btnClose) {
      btnClose.focus();
    }
  }

  function closeLightbox() {
    if (!lightbox || lightbox.hidden) {
      return;
    }
    lightbox.hidden = true;
    lightbox.setAttribute("aria-hidden", "true");
    document.body.style.overflow = "";
    if (lastTrigger && typeof lastTrigger.focus === "function") {
      lastTrigger.focus();
    }
  }

  galleryItems.forEach((item, index) => {
    item.addEventListener("click", () => {
      lastTrigger = item;
      showLightbox(index);
    });
  });

  if (btnClose) {
    btnClose.addEventListener("click", closeLightbox);
  }
  if (btnPrev) {
    btnPrev.addEventListener("click", () => showLightbox(activeGalleryIndex - 1));
  }
  if (btnNext) {
    btnNext.addEventListener("click", () => showLightbox(activeGalleryIndex + 1));
  }

  if (lightbox) {
    lightbox.addEventListener("click", (event) => {
      if (event.target === lightbox) {
        closeLightbox();
      }
    });
  }

  document.addEventListener("keydown", (event) => {
    if (!lightbox || lightbox.hidden) {
      return;
    }
    if (event.key === "Escape") {
      closeLightbox();
    } else if (event.key === "ArrowLeft") {
      showLightbox(activeGalleryIndex - 1);
    } else if (event.key === "ArrowRight") {
      showLightbox(activeGalleryIndex + 1);
    }
  });

  // Firefly particles canvas in hero
  const canvas = document.getElementById("firefly-canvas");
  const prefersReducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  if (canvas && !prefersReducedMotion) {
    const ctx = canvas.getContext("2d");
    let width = 0;
    let height = 0;
    let rafId = 0;
    const count = 24;
    const particles = [];

    function resize() {
      const rect = canvas.getBoundingClientRect();
      width = rect.width;
      height = rect.height;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      canvas.width = Math.max(1, Math.floor(width * dpr));
      canvas.height = Math.max(1, Math.floor(height * dpr));
      if (ctx) {
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      }
    }

    function initParticles() {
      particles.length = 0;
      for (let i = 0; i < count; i += 1) {
        const isGold = i % 3 === 0;
        particles.push({
          x: Math.random() * width,
          y: Math.random() * height,
          vx: (Math.random() - 0.5) * 0.35 + 0.12,
          vy: -(0.18 + Math.random() * 0.38),
          r: 1.2 + Math.random() * 1.9,
          phase: Math.random() * Math.PI * 2,
          speed: 0.015 + Math.random() * 0.02,
          gold: isGold
        });
      }
    }

    function draw() {
      if (!ctx || document.hidden) {
        rafId = 0;
        return;
      }
      ctx.clearRect(0, 0, width, height);

      for (const p of particles) {
        p.phase += p.speed;
        p.x += p.vx + Math.sin(p.phase) * 0.22;
        p.y += p.vy;

        if (p.y < -12) {
          p.y = height + 12;
          p.x = Math.random() * width;
        }
        if (p.x > width + 12) {
          p.x = -12;
        } else if (p.x < -12) {
          p.x = width + 12;
        }

        const alpha = 0.28 + 0.55 * (0.5 + 0.5 * Math.sin(p.phase * 1.6));
        const glowColor = p.gold
          ? `rgba(237, 203, 136, ${alpha * 0.24})`
          : `rgba(77, 226, 130, ${alpha * 0.22})`;
        const coreColor = p.gold
          ? `rgba(245, 225, 173, ${alpha})`
          : `rgba(170, 255, 185, ${alpha})`;

        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r * 2.8, 0, Math.PI * 2);
        ctx.fillStyle = glowColor;
        ctx.fill();

        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
        ctx.fillStyle = coreColor;
        ctx.fill();
      }

      rafId = window.requestAnimationFrame(draw);
    }

    function start() {
      if (!rafId && !document.hidden) {
        rafId = window.requestAnimationFrame(draw);
      }
    }

    resize();
    initParticles();
    start();

    window.addEventListener("resize", () => {
      resize();
    });

    document.addEventListener("visibilitychange", () => {
      if (document.hidden && rafId) {
        window.cancelAnimationFrame(rafId);
        rafId = 0;
      } else {
        start();
      }
    });
  }

  // Optional live release tag refresh with safe v1.0.0 fallback
  fetch("https://api.github.com/repos/Remaxon/husada-girah/releases/latest", {
    headers: { Accept: "application/vnd.github+json" }
  })
    .then((res) => (res.ok ? res.json() : null))
    .then((data) => {
      if (data && typeof data.tag_name === "string" && data.tag_name.trim().length > 0) {
        document.querySelectorAll("[data-release-tag]").forEach((el) => {
          el.textContent = data.tag_name.trim();
        });
      }
    })
    .catch(() => {
      // Keep default v1.0.0 fallback silently when offline or rate-limited.
    });
})();
