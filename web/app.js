(function () {
  const cfg = window.TITI_CONFIG;

  function waUrl(message) {
    const cleanNum = (cfg.contact.whatsappNumber || "").replace(/\D/g, "");
    return `https://wa.me/${cleanNum}?text=${encodeURIComponent(message)}`;
  }

  // Hydrate brand, contact, downloads & footer
  document.getElementById("brand-name").textContent = cfg.brand.name;
  document.getElementById("footer-brand").textContent = cfg.brand.name;
  document.getElementById("nav-whatsapp").href = waUrl(
    `Hola, quiero información sobre ${cfg.brand.name} y la app TITI.`
  );
  document.getElementById("dl-android").href = cfg.downloads.androidApkUrl;
  document.getElementById("dl-windows").href = cfg.downloads.windowsExeUrl;
  document.getElementById("dl-notes").textContent =
    `${cfg.downloads.version} · ${cfg.downloads.notes}`;
  document.getElementById("version-badge").textContent =
    `Versión ${cfg.downloads.version} · 100% offline`;

  document.getElementById("footer-designed-by").textContent =
    cfg.footer.designedByText;
  document.getElementById("footer-tiktok-handle").textContent =
    cfg.footer.tiktokHandle;
  document.getElementById("footer-designer-link").href = cfg.footer.tiktokUrl;

  // Auto-fetch latest GitHub release version silently so landing stays current
  fetch("https://api.github.com/repos/jhomac2/estudia-con-titi/releases/latest")
    .then((r) => (r.ok ? r.json() : null))
    .then((data) => {
      if (!data || !data.tag_name) return;
      document.getElementById("version-badge").textContent =
        `Última versión ${data.tag_name} · 100% offline`;
      document.getElementById("dl-notes").textContent =
        `${data.tag_name} · ${cfg.downloads.notes}`;
    })
    .catch(() => {});

  // Full 36-module curriculum lists
  const mathTopics = [
    "8.º EGB · Ley de los Signos (Amigos y Enemigos)",
    "8.º EGB · Suma y Resta de Enteros (Billetera y Deudas)",
    "8.º EGB · Jerarquía de Operaciones (PEMDAS)",
    "8.º EGB · MCM y MCD (Coincidir vs. Repartir)",
    "8.º-9.º EGB · Fracciones sin Miedo (Pizzas y Carita Feliz)",
    "9.º EGB · Decimales y Notación Científica",
    "9.º EGB · Potenciación y Radicación",
    "8.º-9.º EGB · Despejar la X (El Puente y el Peaje)",
    "9.º-10.º EGB · Regla de Tres y Porcentajes",
    "9.º-10.º EGB · Polinomios (Manzanas con Manzanas)",
    "10.º EGB-1.º BGU · Productos Notables y Factorización",
    "9.º-10.º EGB · Geometría Plana (Perímetros, Áreas y Ángulos)",
    "1.º BGU · Inecuaciones e Intervalos (El Giro del Signo)",
    "1.º-2.º BGU · Sistemas 2×2 y Función Lineal",
    "2.º-3.º BGU · Ecuación Cuadrática, Pitágoras y SOH-CAH-TOA",
    "2.º-3.º BGU · Exponenciales y Logaritmos",
    "3.º BGU · Estadística, Probabilidad y Límites Básicos",
    "3.º BGU · Matrices 2×2 y Derivadas Básicas",
  ];
  const langTopics = [
    "8.º EGB · Tilde Diacrítica (Guardaespaldas vs. Persona)",
    "8.º EGB · Acentuación SEGA (Edificio de Sílabas)",
    "8.º EGB · Sílabas, Diptongo, Triptongo e Hiato",
    "8.º-9.º EGB · Ortografía sin Dudas: B/V, C/S/Z y H",
    "8.º-9.º EGB · Sinónimos, Antónimos, Homófonos y Parónimos",
    "8.º-10.º EGB · Los 4 'Porqués' sin Confusión",
    "8.º-10.º EGB · La Coma y el Punto y Coma",
    "9.º EGB · Categorías Gramaticales",
    "9.º-10.º EGB · Sujeto, Predicado y Oraciones Compuestas",
    "10.º EGB · Verbos: Indicativo, Subjuntivo e Imperativo",
    "10.º EGB-1.º BGU · Cohesión, Coherencia y Conectores",
    "1.º BGU · Vicios del Lenguaje (Dequeísmo, Pleonasmo y Más)",
    "1.º-2.º BGU · Comprensión Lectora e Inferencia",
    "1.º-2.º BGU · Figuras Literarias (Símil, Metáfora, Hipérbole)",
    "2.º BGU · Tipologías Textuales",
    "2.º-3.º BGU · Ensayo Argumentativo, Tesis y Falacias",
    "3.º BGU · Lectura Crítica Avanzada y Normas APA 7",
    "3.º BGU · Corrientes Literarias y Redacción Formal",
  ];

  const mathList = document.getElementById("math-curriculum-list");
  mathTopics.forEach((t) => {
    const li = document.createElement("li");
    li.textContent = t;
    mathList.appendChild(li);
  });
  const langList = document.getElementById("lang-curriculum-list");
  langTopics.forEach((t) => {
    const li = document.createElement("li");
    li.textContent = t;
    langList.appendChild(li);
  });

  // Teachers
  const teachersGrid = document.getElementById("teachers-grid");
  cfg.teachers.forEach((t) => {
    const el = document.createElement("article");
    el.className = "card";
    el.innerHTML = `
      <span class="card-badge">${t.badge}</span>
      <h3>${t.area}</h3>
      <div style="font-weight:800; color:var(--coral); margin-bottom:4px;">${t.name}</div>
      <div style="font-size:0.86rem; color:var(--ink-muted); margin-bottom:10px;">${t.role}</div>
      <p style="font-size:0.93rem; margin:0;">${t.description}</p>
      <ul class="feature-list">${t.highlights.map((h) => `<li>${h}</li>`).join("")}</ul>
    `;
    teachersGrid.appendChild(el);
  });

  // Plans
  const plansGrid = document.getElementById("plans-grid");
  cfg.plans.forEach((p) => {
    const el = document.createElement("article");
    el.className = p.featured ? "card card-featured" : "card";
    el.innerHTML = `
      ${p.badge ? `<span class="card-badge">${p.badge}</span>` : ""}
      <h3>${p.name}</h3>
      <div class="price">${cfg.currency}${p.price} <span>${p.period}</span></div>
      <p style="font-size:0.92rem; color:var(--ink-muted); margin:0;">${p.description}</p>
      <ul class="feature-list">${p.features.map((f) => `<li>${f}</li>`).join("")}</ul>
      <a class="btn ${p.featured ? "btn-primary" : "btn-dark"}" style="width:100%;" target="_blank" rel="noopener"
         href="${waUrl(`Hola, quiero adquirir el plan "${p.name}" (${cfg.currency}${p.price} ${p.period}).`)}">
         ${p.ctaLabel}
      </a>
    `;
    plansGrid.appendChild(el);
  });

  // Interactive Arcade 30s + Diagnostic Quiz
  const questionPool = [
    { topic: "Signos", prompt: "¿Cuánto es (-5) × (-4)?", options: ["-20", "+20", "-9", "+9"], answer: 1, explain: "Menos por menos = más (amigo de mi enemigo)." },
    { topic: "Enteros", prompt: "¿Cuánto es -6 - 4?", options: ["+10", "-2", "-10", "+2"], answer: 2, explain: "Debes 6 y debes 4 → en total debes 10 (-10)." },
    { topic: "Tilde diacrítica", prompt: "Completa: '___ libro está sobre la mesa.'", options: ["Tú", "Tu", "Tü", "Tù"], answer: 1, explain: "Acompaña a un sustantivo ('libro') → sin tilde." },
    { topic: "PEMDAS", prompt: "¿Cuánto es 3 + 4 × 2?", options: ["14", "11", "10", "24"], answer: 1, explain: "Primero 4×2 = 8, luego 3+8 = 11." },
    { topic: "Acentuación", prompt: "¿Qué palabra lleva tilde siempre?", options: ["Esdrújula", "Aguda", "Grave", "Ninguna"], answer: 0, explain: "Todas las esdrújulas llevan tilde siempre." },
    { topic: "Ecuaciones", prompt: "Si 2x + 6 = 14, ¿cuánto vale x?", options: ["10", "4", "7", "8"], answer: 1, explain: "2x = 14 - 6 = 8 → x = 4." },
    { topic: "Porqués", prompt: "'No fui ___ estaba lloviendo.'", options: ["por qué", "porque", "porqué", "por que"], answer: 1, explain: "Explica la causa → junto y sin tilde (porque)." },
    { topic: "Derivadas", prompt: "¿Cuál es la derivada de x³?", options: ["3x²", "x²", "3x³", "2x³"], answer: 0, explain: "Bajas el 3 y restas 1 arriba: 3x²." },
    { topic: "Diptongo e hiato", prompt: "¿Cuál palabra tiene HIATO?", options: ["Cielo", "Fuego", "Poeta", "Ciudad"], answer: 2, explain: "En 'po-e-ta' hay dos vocales fuertes juntas." },
    { topic: "Logaritmos", prompt: "¿Cuánto vale log₂(8)?", options: ["2", "3", "4", "16"], answer: 1, explain: "Porque 2³ = 8." },
  ];

  const stage = document.getElementById("interactive-stage");
  const restartBtn = document.getElementById("game-restart");
  const modeTabs = document.querySelectorAll(".pill-tab");
  let mode = "arcade";
  let timerId = null;
  let secs = 30;
  let idx = 0;
  let score = 0;
  let streak = 0;
  let answered = false;

  function stopTimer() {
    if (timerId) {
      clearInterval(timerId);
      timerId = null;
    }
  }

  function renderArcadeStart() {
    stopTimer();
    stage.innerHTML = `
      <div class="result-panel">
        <div class="q-topic">Desafío rápido</div>
        <div class="q-prompt">¿Cuántos puntos haces en 30 segundos?</div>
        <p style="color:var(--ink-muted); font-size:0.92rem; margin:0 0 18px;">
          3 aciertos seguidos activan <strong>Combo ×2</strong>. ¡Sin descargar nada todavía!
        </p>
        <button id="arcade-start-btn" class="btn btn-primary" type="button">⚡ Empezar Relámpago 30s</button>
      </div>
    `;
    document.getElementById("arcade-start-btn").onclick = startArcade;
  }

  function startArcade() {
    stopTimer();
    secs = 30;
    idx = 0;
    score = 0;
    streak = 0;
    renderArcadeQuestion();
    timerId = setInterval(() => {
      secs -= 1;
      const t = document.getElementById("arcade-time");
      if (t) t.textContent = `⏱ ${secs}s`;
      if (secs <= 0) {
        stopTimer();
        renderArcadeEnd();
      }
    }, 1000);
  }

  function renderArcadeQuestion() {
    const q = questionPool[idx % questionPool.length];
    const mult = streak >= 3 ? 2 : 1;
    stage.innerHTML = `
      <div class="hud-row">
        <span id="arcade-time" class="hud-badge hud-timer">⏱ ${secs}s</span>
        <span class="hud-badge hud-score">⭐ ${score} pts</span>
        ${mult > 1 ? `<span class="hud-badge" style="color:var(--coral);">🔥 Combo ×${mult}</span>` : ""}
      </div>
      <div class="q-topic">${q.topic}</div>
      <div class="q-prompt">${q.prompt}</div>
      <div class="options-grid">
        ${q.options.map((o, i) => `<button class="option-btn" data-i="${i}" type="button">${o}</button>`).join("")}
      </div>
    `;
    stage.querySelectorAll(".option-btn").forEach((btn) => {
      btn.onclick = () => {
        const pick = Number(btn.dataset.i);
        if (pick === q.answer) {
          streak += 1;
          score += streak >= 3 ? 2 : 1;
        } else {
          streak = 0;
        }
        idx += 1;
        renderArcadeQuestion();
      };
    });
  }

  function renderArcadeEnd() {
    stage.innerHTML = `
      <div class="result-panel">
        <div class="q-topic">¡Tiempo cumplido!</div>
        <div class="result-score">${score} pts</div>
        <p style="color:var(--ink-muted); margin:0 0 16px;">
          ¡Imagina jugar los retos completos de <strong>60s</strong>, el <strong>Cazador de Errores</strong> y las <strong>36 lecciones</strong> offline en tu celular o PC!
        </p>
        <div class="hero-actions" style="justify-content:center;">
          <button id="arcade-retry" class="btn btn-primary" type="button">Jugar otra vez</button>
          <a href="#app-titi" class="btn btn-dark">Descargar TITI</a>
        </div>
      </div>
    `;
    document.getElementById("arcade-retry").onclick = startArcade;
  }

  function renderDiagnostico() {
    stopTimer();
    const list = questionPool.slice(0, 6);
    if (idx >= list.length) {
      stage.innerHTML = `
        <div class="result-panel">
          <div class="q-topic">Resultado diagnóstico</div>
          <div class="result-score">${score} / ${list.length}</div>
          <p style="color:var(--ink-muted); margin:0 0 16px;">
            ${score >= 5 ? "¡Excelente base! TITI te lleva directo a temas de Bachillerato y preuniversitario." : "Refuerza las bases paso a paso con esquemas visuales y flashcards dentro de TITI."}
          </p>
          <a href="#planes" class="btn btn-primary">Ver planes y descargar</a>
        </div>
      `;
      return;
    }
    const q = list[idx];
    answered = false;
    stage.innerHTML = `
      <div class="hud-row">
        <span class="hud-badge">Pregunta ${idx + 1} / ${list.length}</span>
        <span class="hud-badge hud-score">Aciertos: ${score}</span>
      </div>
      <div class="q-topic">${q.topic}</div>
      <div class="q-prompt">${q.prompt}</div>
      <div class="options-grid">
        ${q.options.map((o, i) => `<button class="option-btn" data-i="${i}" type="button">${o}</button>`).join("")}
      </div>
      <div id="diag-feedback"></div>
    `;
    stage.querySelectorAll(".option-btn").forEach((btn) => {
      btn.onclick = () => {
        if (answered) return;
        answered = true;
        const pick = Number(btn.dataset.i);
        const ok = pick === q.answer;
        if (ok) score += 1;
        stage.querySelectorAll(".option-btn").forEach((b, bi) => {
          b.disabled = true;
          if (bi === q.answer) b.classList.add("correct");
          else if (bi === pick) b.classList.add("wrong");
        });
        document.getElementById("diag-feedback").innerHTML = `
          <div class="feedback-box">
            <strong>${ok ? "¡Correcto!" : "Explicación:"}</strong> ${q.explain}
            <div style="margin-top:10px; text-align:right;">
              <button id="diag-next" class="btn btn-primary btn-sm" type="button">Siguiente →</button>
            </div>
          </div>
        `;
        document.getElementById("diag-next").onclick = () => {
          idx += 1;
          renderDiagnostico();
        };
      };
    });
  }

  modeTabs.forEach((tab) => {
    tab.onclick = () => {
      modeTabs.forEach((t) => t.classList.remove("active"));
      tab.classList.add("active");
      mode = tab.dataset.mode;
      idx = 0;
      score = 0;
      streak = 0;
      if (mode === "arcade") renderArcadeStart();
      else renderDiagnostico();
    };
  });

  restartBtn.onclick = () => {
    idx = 0;
    score = 0;
    streak = 0;
    if (mode === "arcade") renderArcadeStart();
    else renderDiagnostico();
  };

  renderArcadeStart();
})();
