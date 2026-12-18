/**
 * CONFIGURACIÓN CENTRAL DE "ESTUDIA CON TITI"
 * Edita este único archivo para actualizar en segundos nombres, WhatsApp,
 * moneda, precios, enlaces de descarga de TITI y redes sociales.
 */
window.TITI_CONFIG = {
  brand: {
    name: "Estudia con TITI",
    appName: "TITI",
    tagline: "De 8.º de Básica a 3.º de Bachillerato, explicado con la vida real.",
    countryLabel: "Ecuador · Clases Online y App Nativa"
  },

  contact: {
    // Escribe el número con código de país, sin "+" ni espacios (ej. 593991234567)
    whatsappNumber: "593999999999",
    whatsappDisplay: "+593 99 999 9999",
    email: "hola@estudiacontiti.com",
    tiktokAcademyUrl: "https://www.tiktok.com/@cabascango.cyber",
    tiktokAcademyHandle: "@cabascango.cyber"
  },

  teachers: [
    {
      area: "Lenguaje y Literatura",
      badge: "Docente Titulada · UTN",
      name: "Lic. [Nombre de tu Esposa]",
      role: "Licenciada en Educación Básica",
      description:
        "Especialista en ortografía práctica, análisis sintáctico, figuras literarias, comprensión lectora y redacción de ensayos para colegio y exámenes de ingreso.",
      highlights: [
        "Tilde diacrítica y ortografía sin memorizar listas eternas",
        "Comprensión lectora y redacción crítica para Bachillerato",
        "Paciencia, claridad y metodología pedagógica real"
      ]
    },
    {
      area: "Matemáticas y Álgebra",
      badge: "Formación Universitaria",
      name: "Profe [Tu Nombre]",
      role: "Área de Matemáticas y Álgebra desde cero",
      description:
        "Matemáticas conectadas con la vida cotidiana: signos con amigos y enemigos, ecuaciones con la regla del puente, fracciones visuales y álgebra paso a paso.",
      highlights: [
        "Nivelación desde cero sin saltar pasos",
        "Álgebra, ecuaciones, fracciones y regla de tres aplicada",
        "Preparación ágil para pruebas parciales y supletorios"
      ]
    }
  ],

  downloads: {
    version: "v1.2.0",
    // Reemplaza por el link directo a tu GitHub Release cuando publiques una versión
    androidApkUrl: "https://github.com/jhomac2/estudia-con-titi/releases/latest/download/TITI-Android.apk",
    windowsExeUrl: "https://github.com/jhomac2/estudia-con-titi/releases/latest/download/TITI-Windows.zip",
    notes: "Instalación directa y segura. Incluye 1 lección gratuita de prueba en cada materia."
  },

  currency: "$",

  plans: [
    {
      id: "app-mensual",
      name: "App TITI · Acceso Mensual",
      price: "10",
      period: "/ mes (30 días)",
      featured: false,
      description: "Ideal para estudiar por tu cuenta sin internet en Android o Windows.",
      features: [
        "36 módulos completos de Matemáticas, Álgebra y Lenguaje (8.º a 3.º BGU)",
        "Esquemas visuales, flashcards interactivas y pizarrón paso a paso",
        "Arcade con Relámpago 60s, Cazador de Errores y Laboratorio de Gráficas",
        "Actualizaciones automáticas conservando tu licencia y progreso"
      ],
      ctaLabel: "Pedir licencia mensual"
    },
    {
      id: "nivelacion-completa",
      name: "Nivelación en Vivo + App TITI",
      price: "35",
      period: "/ mes",
      featured: true,
      badge: "Más elegido",
      description: "Acompañamiento personalizado con clases en vivo más acceso completo a TITI.",
      features: [
        "Clases de Lenguaje o Matemáticas adaptadas a tu colegio",
        "Resolución de tareas y preparación para exámenes/supletorios",
        "Incluye licencia de la App TITI por 30 días sin costo extra",
        "Seguimiento directo para padres de familia por WhatsApp"
      ],
      ctaLabel: "Reservar nivelación"
    },
    {
      id: "app-trimestral",
      name: "App TITI · Pack Trimestral",
      price: "25",
      period: "/ 90 días",
      featured: false,
      description: "Cubre todo el trimestre escolar ahorrando frente al plan mensual.",
      features: [
        "Acceso total durante 90 días a las 36 unidades y juegos Arcade",
        "Funciona 100% offline en celular Android o PC Windows",
        "Ideal para repaso continuo, pruebas de bloque y supletorios",
        "Soporte prioritario y actualizaciones directas"
      ],
      ctaLabel: "Pedir pack 90 días"
    }
  ],

  footer: {
    designedByText: "Diseñado por",
    tiktokHandle: "@cabascango.cyber",
    tiktokUrl: "https://www.tiktok.com/@cabascango.cyber"
  }
};
