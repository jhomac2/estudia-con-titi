(function () {
  const cfg = window.TITI_CONFIG;

  function buildWhatsAppUrl(message) {
    const num = (cfg.contact.whatsappNumber || "").replace(/\D/g, "");
    return `https://wa.me/${num}?text=${encodeURIComponent(message)}`;
  }

  function initStaticBindings() {
    document.getElementById("brand-name").textContent = cfg.brand.name;
    document.getElementById("hero-eyebrow").textContent = `${cfg.brand.countryLabel} · 8.º EGB a 3.º BGU`;
    document.getElementById("nav-whatsapp").href = buildWhatsAppUrl(
      `Hola, vengo de la web de ${cfg.brand.name} y quiero información sobre clases y la app ${cfg.brand.appName}.`
    );

    const dlAndroid = document.getElementById("dl-android");
    const dlWindows = document.getElementById("dl-windows");
    dlAndroid.href = cfg.downloads.androidApkUrl;
    dlWindows.href = cfg.downloads.windowsExeUrl;
    document.getElementById("dl-notes").textContent =
      `Versión ${cfg.downloads.version} · ${cfg.downloads.notes}`;

    document.getElementById("footer-brand").textContent = cfg.brand.name;
    document.getElementById("footer-designed-by").textContent = cfg.footer.designedByText;
    document.getElementById("footer-tiktok-handle").textContent = cfg.footer.tiktokHandle;
    document.getElementById("footer-designer-link").href = cfg.footer.tiktokUrl;
  }

  function renderTeachers() {
    const container = document.getElementById("teachers-grid");
    container.innerHTML = cfg.teachers
      .map(
        (t) => `
        <article class="card">
          <span class="badge">${t.badge}</span>
          <h3>${t.area}</h3>
          <div class="teacher-role">${t.name} · ${t.role}</div>
          <p style="color: var(--ink-muted); margin-bottom: 0;">${t.description}</p>
          <ul class="check-list">
            ${t.highlights.map((h) => `<li>${h}</li>`).join("")}
          </ul>
        </article>
      `
      )
      .join("");
  }

  function renderPlans() {
    const container = document.getElementById("plans-grid");
    container.innerHTML = cfg.plans
      .map((plan) => {
        const msg = `Hola, me interesa el plan "${plan.name}" (${cfg.currency}${plan.price} ${plan.period}) de ${cfg.brand.name}.`;
        return `
          <article class="card plan-card ${plan.featured ? "featured" : ""}">
            <div>
              ${plan.badge ? `<span class="badge badge-accent">${plan.badge}</span>` : ""}
              <h3>${plan.name}</h3>
              <div class="plan-price">${cfg.currency}${plan.price} <span>${plan.period}</span></div>
              <p style="color: var(--ink-muted); font-size: 0.94rem;">${plan.description}</p>
              <ul class="check-list">
                ${plan.features.map((f) => `<li>${f}</li>`).join("")}
              </ul>
            </div>
            <a class="btn ${plan.featured ? "btn-primary" : "btn-secondary"}" style="margin-top: 22px; width: 100%;" href="${buildWhatsAppUrl(msg)}" target="_blank" rel="noopener">
              ${plan.ctaLabel}
            </a>
          </article>
        `;
      })
      .join("");
  }

  const QUIZ_BANK = {
    basica: [
      {
        subject: "Lenguaje",
        question: 'Elige la opción correcta: "___ cuaderno está sobre la mesa, pero ___ no vino."',
        options: ["El / el", "Él / el", "El / él", "Él / él"],
        answer: 2,
        explanation:
          'El primer "El" acompaña a "cuaderno" (guardaespaldas, sin tilde). El segundo "él" reemplaza a una persona (con tilde).'
      },
      {
        subject: "Lenguaje",
        question: 'En "En el patio jugó el perro", ¿cuál es el sujeto?',
        options: ["En el patio", "Jugó", "El perro", "Patio"],
        answer: 2,
        explanation:
          'Pregunta al verbo "¿Quién jugó?": "El perro". El sujeto puede estar al final.'
      },
      {
        subject: "Lenguaje",
        question: '¿Qué opción completa bien: "Llegué tarde ___ hubo tráfico"?',
        options: ["por qué", "porque", "porqué", "por que"],
        answer: 1,
        explanation:
          '"Porque" junto y sin tilde se usa para dar una respuesta o explicación.'
      },
      {
        subject: "Matemáticas",
        question: "Calcula (-4) × (-5) usando la regla de Amigos (+) y Enemigos (-):",
        options: ["-20", "+20", "-9", "+9"],
        answer: 1,
        explanation:
          "El enemigo (-) de mi enemigo (-) se vuelve mi amigo (+). Por eso (-4) × (-5) = +20."
      },
      {
        subject: "Matemáticas",
        question: "Si 2x + 4 = 14, ¿cuánto vale x?",
        options: ["x = 9", "x = 5", "x = 10", "x = 7"],
        answer: 1,
        explanation:
          "El +4 cruza el puente restando (2x = 10) y el 2 pasa dividiendo (x = 5)."
      },
      {
        subject: "Matemáticas",
        question: "¿Cuánto es 1/2 + 1/3?",
        options: ["2/5", "5/6", "2/6", "1/5"],
        answer: 1,
        explanation:
          "Carita feliz: denominador 2×3 = 6; arriba (1×3 + 2×1) = 5. Resultado: 5/6."
      }
    ],
    bachillerato: [
      {
        subject: "Lenguaje",
        question: 'Identifica la figura literaria: "Tus palabras son cuchillos."',
        options: ["Símil", "Metáfora", "Hipérbaton", "Onomatopeya"],
        answer: 1,
        explanation:
          'Dice directamente que una cosa ES otra, sin usar la palabra "como": es una metáfora.'
      },
      {
        subject: "Lenguaje",
        question: "¿Qué conector sirve para contrastar dos ideas en un ensayo?",
        options: ["Asimismo", "Sin embargo", "En conclusión", "Por añadidura"],
        answer: 1,
        explanation:
          '"Sin embargo" funciona como giro o contraste de argumentos.'
      },
      {
        subject: "Lenguaje",
        question: '¿En cuál oración está bien usado "el porqué"?',
        options: [
          "¿El porqué no viniste?",
          "No entiendo el porqué de tu decisión.",
          "Estudio el porqué quiero pasar.",
          "Dime el porqué llegaste."
        ],
        answer: 1,
        explanation:
          '"El porqué" equivale a "el motivo" o "la razón" y va junto con tilde.'
      },
      {
        subject: "Matemáticas",
        question: "¿Cuál es el desarrollo correcto de (x + 3)²?",
        options: ["x² + 9", "x² + 3x + 9", "x² + 6x + 9", "2x + 6"],
        answer: 2,
        explanation:
          "Además de x² y 9, están los dos rectángulos del medio: 2 · x · 3 = 6x."
      },
      {
        subject: "Matemáticas",
        question: "Si 4 pintores tardan 6 horas, ¿cuánto tardarán 8 pintores al mismo ritmo?",
        options: ["12 horas", "3 horas", "4 horas", "2 horas"],
        answer: 1,
        explanation:
          "Más pintores = menos horas (regla de tres inversa): (4 × 6) / 8 = 3 horas."
      },
      {
        subject: "Matemáticas",
        question: "Resuelve la ecuación: 3(x - 2) = 15",
        options: ["x = 7", "x = 5", "x = 3", "x = 9"],
        answer: 0,
        explanation:
          "3x - 6 = 15 → 3x = 21 → x = 7."
      }
    ]
  };

  let currentLevel = "basica";
  let currentIndex = 0;
  let answered = false;
  let scores = { Lenguaje: 0, Matemáticas: 0 };

  function renderQuiz() {
    const stage = document.getElementById("quiz-stage");
    const questions = QUIZ_BANK[currentLevel];

    if (currentIndex >= questions.length) {
      const total = scores.Lenguaje + scores.Matemáticas;
      const levelLabel = currentLevel === "basica" ? "8.º a 10.º EGB" : "1.º a 3.º Bachillerato";
      const recommendation =
        total <= 3
          ? "Te recomendamos arrancar con nuestro paquete de Nivelación desde cero + App TITI."
          : total <= 5
            ? "Tienes buena base, pero hay detalles clave por reforzar con práctica guiada en TITI."
            : "¡Excelente base! Con el simulador de TITI puedes asegurar nota máxima en pruebas e ingreso.";

      const waMsg = `Hola ${cfg.brand.name}, hice el test diagnóstico (${levelLabel}) y saqué ${total}/6 (Lenguaje: ${scores.Lenguaje}/3, Matemáticas: ${scores.Matemáticas}/3). Quiero info de clases y la app TITI.`;

      stage.innerHTML = `
        <div class="quiz-summary">
          <h3>Resultado de tu diagnóstico (${levelLabel})</h3>
          <div class="score-grid">
            <div class="score-tile"><strong>${total} / 6</strong><span>Puntaje total</span></div>
            <div class="score-tile"><strong>${scores.Lenguaje} / 3</strong><span>Lenguaje</span></div>
            <div class="score-tile"><strong>${scores.Matemáticas} / 3</strong><span>Matemáticas</span></div>
          </div>
          <p style="margin: 0; color: var(--ink-muted);">${recommendation}</p>
          <div class="hero-actions" style="margin-bottom: 0;">
            <a class="btn btn-primary" href="${buildWhatsAppUrl(waMsg)}" target="_blank" rel="noopener">
              Enviar resultado por WhatsApp y pedir asesoría
            </a>
            <a class="btn btn-secondary" href="#app-titi">Descargar App TITI</a>
          </div>
        </div>
      `;
      return;
    }

    const q = questions[currentIndex];
    stage.innerHTML = `
      <div class="quiz-question-card">
        <div class="quiz-progress">Pregunta ${currentIndex + 1} de ${questions.length} · Área: ${q.subject}</div>
        <h3 style="margin-bottom: 6px;">${q.question}</h3>
        <div class="quiz-options">
          ${q.options
            .map(
              (opt, idx) =>
                `<button class="quiz-option" type="button" data-idx="${idx}">${opt}</button>`
            )
            .join("")}
        </div>
        <div id="quiz-feedback-slot"></div>
      </div>
    `;

    answered = false;
    stage.querySelectorAll(".quiz-option").forEach((btn) => {
      btn.addEventListener("click", () => {
        if (answered) return;
        answered = true;
        const chosen = Number(btn.getAttribute("data-idx"));
        const buttons = stage.querySelectorAll(".quiz-option");
        buttons.forEach((b) => (b.disabled = true));

        if (chosen === q.answer) {
          btn.classList.add("correct");
          scores[q.subject] += 1;
        } else {
          btn.classList.add("wrong");
          buttons[q.answer].classList.add("correct");
        }

        const slot = document.getElementById("quiz-feedback-slot");
        slot.innerHTML = `
          <div class="quiz-feedback">
            <strong>${chosen === q.answer ? "¡Correcto!" : "Ojo con este detalle:"}</strong>
            ${q.explanation}
            <div style="margin-top: 12px;">
              <button id="quiz-next" class="btn btn-dark btn-sm" type="button">
                ${currentIndex + 1 < questions.length ? "Siguiente pregunta" : "Ver mi resultado"}
              </button>
            </div>
          </div>
        `;
        document.getElementById("quiz-next").addEventListener("click", () => {
          currentIndex += 1;
          renderQuiz();
        });
      });
    });
  }

  function initQuizEvents() {
    document.querySelectorAll(".pill-tab").forEach((tab) => {
      tab.addEventListener("click", () => {
        document.querySelectorAll(".pill-tab").forEach((t) => t.classList.remove("active"));
        tab.classList.add("active");
        currentLevel = tab.getAttribute("data-level") || "basica";
        currentIndex = 0;
        scores = { Lenguaje: 0, Matemáticas: 0 };
        renderQuiz();
      });
    });

    document.getElementById("quiz-restart").addEventListener("click", () => {
      currentIndex = 0;
      scores = { Lenguaje: 0, Matemáticas: 0 };
      renderQuiz();
    });
  }

  initStaticBindings();
  renderTeachers();
  renderPlans();
  initQuizEvents();
  renderQuiz();
})();
