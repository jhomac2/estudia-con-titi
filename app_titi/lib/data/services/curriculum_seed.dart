import '../../domain/models/curriculum_models.dart';

/// Offline progressive curriculum seed for TITI (8.º EGB to 3.º Bachillerato).
const List<StudyModule> titiCurriculumSeed = [
  // ===========================================================================
  // MATEMÁTICAS Y ÁLGEBRA (8.º EGB -> 3.º BACHILLERATO)
  // ===========================================================================
  StudyModule(
    id: 'mat-01-signos',
    order: 1,
    subject: SubjectArea.matematicas,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '8.º EGB · Bases desde cero',
    title: 'Ley de los Signos: Amigos y Enemigos',
    subtitle: 'Domina multiplicación y división con enteros sin confundir signos.',
    analogyTitle: 'La regla de Amigos (+) y Enemigos (-)',
    analogyBody:
        'Imagina que (+) es tu AMIGO y (-) es tu ENEMIGO.\n'
        '• El amigo (+) de mi amigo (+) es mi AMIGO (+).\n'
        '• El enemigo (-) de mi enemigo (-) se vuelve mi AMIGO (+), porque comparten rival.\n'
        '• El amigo (+) de mi enemigo (-) es mi ENEMIGO (-).\n'
        '• El enemigo (-) de mi amigo (+) también es mi ENEMIGO (-).\n\n'
        'Ojo: esta ley aplica al MULTIPLICAR o DIVIDIR. Para sumar y restar, piensa en dinero que tienes (+) y deudas (-).',
    keyRule: 'Signos IGUALES dan (+). Signos DIFERENTES dan (-).',
    isFreePreview: true,
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '(-4) × (-3) = ?',
        explanation: 'Primero mira solo los signos: (-) por (-). Enemigo de mi enemigo = AMIGO (+).',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: '4 × 3 = 12  →  +12',
        explanation: 'Luego multiplica los números normal y coloca el signo (+).',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: '(+18) ÷ (-6) = -3',
        explanation: 'Signos distintos (+) y (-) al dividir dan negativo (-).',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'mat-01-q1',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ley de los signos',
        prompt: 'Calcula el resultado de (-5) × (-4):',
        options: ['-20', '+20', '-9', '+9'],
        correctIndex: 1,
        stepByStepSolution:
            'Signos iguales: (-) × (-) = (+) (enemigo de enemigo es amigo). Luego 5 × 4 = 20. Respuesta: +20.',
      ),
      PracticeQuestion(
        id: 'mat-01-q2',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ley de los signos',
        prompt: '¿Cuál es el resultado de (-24) ÷ (+6)?',
        options: ['+4', '-4', '-18', '+18'],
        correctIndex: 1,
        stepByStepSolution:
            'Al dividir signos distintos (-) ÷ (+), el resultado es negativo (-). 24 ÷ 6 = 4, por tanto es -4.',
      ),
      PracticeQuestion(
        id: 'mat-01-q3',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ley de los signos',
        prompt: 'En la vida real, si debes \$8 (-8) y pagas \$5 (+5), ¿cómo queda tu saldo?',
        options: ['+\$3', '-\$3', '-\$13', '+\$40'],
        correctIndex: 1,
        stepByStepSolution:
            'Aquí estás sumando/restando (no multiplicando). Debes 8 y abonas 5: todavía debes 3 (-3).',
      ),
    ],
  ),

  StudyModule(
    id: 'mat-02-ecuaciones',
    order: 2,
    subject: SubjectArea.matematicas,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '8.º - 9.º EGB · Álgebra inicial',
    title: 'Despejar la X: El Puente y el Peaje',
    subtitle: 'Resuelve ecuaciones de primer grado paso a paso sin memorizar trucos raros.',
    analogyTitle: 'Cruzar el puente "=" pagando el peaje contrario',
    analogyBody:
        'Despejar "x" significa dejarla sola en su casa (a un lado del signo "=").\n'
        'Piensa que el signo "=" es un puente con peaje: cada número que cruza el puente hacia el otro lado debe transformarse en su operación CONTRARIA:\n'
        '• Si estaba SUMANDO (+), cruza RESTANDO (-).\n'
        '• Si estaba MULTIPLICANDO (×), cruza DIVIDIENDO (÷).',
    keyRule: 'Primero mueve lo que suma o resta; al final lo que multiplica o divide a la x.',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '2x + 4 = 14',
        explanation: 'Queremos dejar sola a la x. El +4 está sumando fuera del término con x.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: '2x = 14 - 4  →  2x = 10',
        explanation: 'El +4 cruza el puente "=" con su operación contraria (-4).',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: 'x = 10 ÷ 2  →  x = 5',
        explanation: 'El 2 que multiplicaba a x cruza dividiendo. Comprobación: 2(5) + 4 = 14.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'mat-02-q1',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ecuaciones de 1.º grado',
        prompt: 'Resuelve: 3x - 5 = 16',
        options: ['x = 11/3', 'x = 7', 'x = 21', 'x = 5'],
        correctIndex: 1,
        stepByStepSolution:
            'El -5 cruza sumando: 3x = 16 + 5 → 3x = 21. Luego el 3 pasa dividiendo: x = 21 ÷ 3 = 7.',
      ),
      PracticeQuestion(
        id: 'mat-02-q2',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ecuaciones de 1.º grado',
        prompt: 'Si 4x + 2 = 18, ¿cuánto vale x?',
        options: ['x = 5', 'x = 4', 'x = 16', 'x = 3'],
        correctIndex: 1,
        stepByStepSolution:
            '4x = 18 - 2 → 4x = 16 → x = 16 ÷ 4 = 4.',
      ),
      PracticeQuestion(
        id: 'mat-02-q3',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Ecuaciones de 1.º grado',
        prompt: 'Resuelve: x/2 + 3 = 8',
        options: ['x = 2.5', 'x = 10', 'x = 11', 'x = 22'],
        correctIndex: 1,
        stepByStepSolution:
            'Primero cruza el +3 restando: x/2 = 8 - 3 = 5. Luego el 2 que divide pasa multiplicando: x = 5 × 2 = 10.',
      ),
    ],
  ),

  StudyModule(
    id: 'mat-03-fracciones',
    order: 3,
    subject: SubjectArea.matematicas,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '8.º - 10.º EGB · Aritmética clave',
    title: 'Fracciones Sin Miedo (Monedas y Carita Feliz)',
    subtitle: 'Entiende por qué no se suma directo y domina suma, resta y simplificación.',
    analogyTitle: 'No sumes dólares con euros sin cambiar de moneda',
    analogyBody:
        'En una fracción, el número de abajo (denominador) dice el TAMAÑO de la porción o la moneda.\n'
        'No puedes sumar 1/2 + 1/3 diciendo 2/5, porque sería como sumar 1 billete de dólar + 1 moneda de euro y decir "2 dólares".\n'
        'Con el método rápido de la Carita Feliz conviertes ambas fracciones al mismo tamaño en segundos.',
    keyRule: 'Sonrisa abajo (multiplicas denominadores) y aspa arriba (multiplicas en cruz).',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '1/2 + 1/3',
        explanation: 'Denominadores distintos (2 y 3). No podemos sumar directo.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: 'Denominador común: 2 × 3 = 6',
        explanation: 'Multiplicamos los de abajo ("la sonrisa") para tener sextos.',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: '(1×3 + 2×1) / 6 = (3 + 2) / 6 = 5/6',
        explanation: 'Multiplicamos en cruz arriba y sumamos.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'mat-03-q1',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Fracciones',
        prompt: '¿Cuánto es 1/3 + 1/4?',
        options: ['2/7', '7/12', '1/12', '5/7'],
        correctIndex: 1,
        stepByStepSolution:
            'Denominador: 3×4 = 12. Cruz arriba: (1×4 + 3×1) = 4 + 3 = 7. Resultado: 7/12.',
      ),
      PracticeQuestion(
        id: 'mat-03-q2',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Fracciones',
        prompt: 'Calcula 3/4 - 1/2:',
        options: ['2/2', '1/4', '2/4', '1/8'],
        correctIndex: 1,
        stepByStepSolution:
            '1/2 equivale a 2/4. Entonces 3/4 - 2/4 = 1/4 (o por carita feliz: (6-4)/8 = 2/8 = 1/4).',
      ),
      PracticeQuestion(
        id: 'mat-03-q3',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Fracciones',
        prompt: '¿Cuál es el resultado de (2/3) × (3/5) simplificado?',
        options: ['6/15', '2/5', '5/8', '10/9'],
        correctIndex: 1,
        stepByStepSolution:
            'Para multiplicar fracciones se multiplica recto: 6/15. Dividiendo arriba y abajo entre 3 queda 2/5.',
      ),
    ],
  ),

  StudyModule(
    id: 'mat-04-regla-tres',
    order: 4,
    subject: SubjectArea.matematicas,
    gradeBand: GradeBand.bachillerato,
    gradeLabel: '10.º EGB - 1.º BGU · Aplicaciones',
    title: 'Regla de Tres: Directa vs. Inversa con Sentido Común',
    subtitle: 'Identifica al instante cuándo multiplicar en cruz y cuándo de frente.',
    analogyTitle: 'Compras en la tienda vs. obreros pintando una casa',
    analogyBody:
        'Antes de operar como robot, pregúntate: ¿suben juntos o uno sube y el otro baja?\n'
        '• Si compro MÁS panes, pago MÁS dinero → suben juntos = DIRECTA (se multiplica en CRUZ).\n'
        '• Si contrato MÁS pintores, tardan MENOS horas → uno sube y otro baja = INVERSA (se multiplica DE FRENTE).',
    keyRule: 'Directa = en cruz. Inversa = en línea recta (de frente).',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '2 pintores → 6 horas  |  4 pintores → x',
        explanation: 'Analizamos: más pintores trabajando juntos terminan en menos horas (Inversa).',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: '2 × 6 = 4 × x',
        explanation: 'Como es inversa, multiplicamos de frente en cada fila.',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: 'x = 12 ÷ 4 = 3 horas',
        explanation: 'El doble de trabajadores reduce el tiempo a la mitad: 3 horas.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'mat-04-q1',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Regla de tres',
        prompt: 'Si 4 cuadernos cuestan \$6, ¿cuánto costarán 10 cuadernos iguales?',
        options: ['\$12', '\$15', '\$24', '\$10'],
        correctIndex: 1,
        stepByStepSolution:
            'Más cuadernos = más dinero (Directa). x = (10 × 6) ÷ 4 = 60 ÷ 4 = \$15.',
      ),
      PracticeQuestion(
        id: 'mat-04-q2',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Regla de tres',
        prompt: 'Un auto a 60 km/h tarda 4 horas en llegar. Si va a 80 km/h, ¿cuánto tardará?',
        options: ['5.3 horas', '3 horas', '2 horas', '6 horas'],
        correctIndex: 1,
        stepByStepSolution:
            'Más velocidad = menos tiempo (Inversa). Multiplicas de frente: (60 × 4) ÷ 80 = 240 ÷ 80 = 3 horas.',
      ),
      PracticeQuestion(
        id: 'mat-04-q3',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Regla de tres',
        prompt: '¿Qué porcentaje representa 15 de un total de 60?',
        options: ['15%', '25%', '30%', '40%'],
        correctIndex: 1,
        stepByStepSolution:
            '60 → 100%, 15 → x%. Regla directa: (15 × 100) ÷ 60 = 1500 ÷ 60 = 25%.',
      ),
    ],
  ),

  StudyModule(
    id: 'mat-05-productos-notables',
    order: 5,
    subject: SubjectArea.matematicas,
    gradeBand: GradeBand.bachillerato,
    gradeLabel: '1.º - 3.º BGU · Álgebra superior',
    title: 'Productos Notables y Factorización (El Terreno)',
    subtitle: 'Evita el error clásico de (a + b)² = a² + b² y domina ecuaciones cuadráticas.',
    analogyTitle: 'Ampliar un terreno cuadrado por dos lados',
    analogyBody:
        'Imagina un terreno cuadrado de lado "x". Si lo amplías 3 metros de ancho y 3 metros de largo, el nuevo terreno mide (x + 3)².\n'
        'No solo tienes el cuadrado viejo (x²) y la esquinita nueva (3² = 9): ¡también ganaste DOS rectángulos laterales de área 3x cada uno!\n'
        'Por eso siempre aparece el término del medio: 2 · x · 3 = 6x.',
    keyRule: '(a + b)² = a² + 2ab + b²   |   a² - b² = (a + b)(a - b)',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '(x + 3)²',
        explanation: 'Primero al cuadrado (x²) + doble del primero por el segundo (2·x·3) + segundo al cuadrado (3²).',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: 'x² + 6x + 9',
        explanation: 'Nunca olvides el término central 6x.',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: 'Factorizar: x² - 25 = (x + 5)(x - 5)',
        explanation: 'Diferencia de cuadrados: raíz del primero más/menos raíz del segundo.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'mat-05-q1',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Productos notables',
        prompt: 'Desarrolla correctamente (x + 4)²:',
        options: ['x² + 16', 'x² + 4x + 16', 'x² + 8x + 16', '2x + 8'],
        correctIndex: 2,
        stepByStepSolution:
            'x² + 2(x)(4) + 4² = x² + 8x + 16.',
      ),
      PracticeQuestion(
        id: 'mat-05-q2',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Factorización',
        prompt: 'Factoriza la expresión x² - 49:',
        options: ['(x - 7)²', '(x + 7)(x - 7)', '(x + 49)(x - 1)', 'x(x - 49)'],
        correctIndex: 1,
        stepByStepSolution:
            'Es una diferencia de cuadrados (√x² = x y √49 = 7): (x + 7)(x - 7).',
      ),
      PracticeQuestion(
        id: 'mat-05-q3',
        subject: SubjectArea.matematicas,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Ecuación cuadrática',
        prompt: 'Si (x - 2)(x + 5) = 0, ¿cuáles son las dos soluciones de x?',
        options: ['x = -2 y x = 5', 'x = 2 y x = -5', 'x = 2 y x = 5', 'x = 0 y x = 5'],
        correctIndex: 1,
        stepByStepSolution:
            'Para que un producto dé 0, uno de los factores es 0: x - 2 = 0 → x = 2; o x + 5 = 0 → x = -5.',
      ),
    ],
  ),

  // ===========================================================================
  // LENGUAJE Y LITERATURA (8.º EGB -> 3.º BACHILLERATO)
  // ===========================================================================
  StudyModule(
    id: 'len-01-diacritica',
    order: 1,
    subject: SubjectArea.lenguaje,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '8.º EGB · Ortografía esencial',
    title: 'Tilde Diacrítica: El Truco del Guardaespaldas',
    subtitle: 'Distingue al instante el/él, tu/tú, mi/mí y te/té en cualquier texto.',
    analogyTitle: 'Guardaespaldas vs. Persona independiente',
    analogyBody:
        'En palabras cortas como "el" o "tu":\n'
        '• SIN tilde funcionan como GUARDAESPALDAS: siempre van acompañando y cuidando a un sustantivo al lado ("el cuaderno", "tu mochila").\n'
        '• CON tilde son la PERSONA misma: andan solas, reemplazan a alguien ("él llegó", "tú estudiaste").',
    keyRule: 'Si acompaña a una cosa → SIN tilde. Si reemplaza a la persona → CON tilde.',
    isFreePreview: true,
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: 'El carro de mi amigo es rápido.',
        explanation: '"El" acompaña a carro y "mi" a amigo → van de guardaespaldas, sin tilde.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: 'Él confía en mí y tú lo sabes.',
        explanation: '"Él", "mí" y "tú" nombran a personas sin acompañar ningún objeto → llevan tilde.',
      ),
      WorkedStep(
        stepNumber: 3,
        boardLine: 'Te invito a tomar un té.',
        explanation: '"Te" (pronombre: a ti) va sin tilde; "té" (la bebida) sí lleva tilde.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'len-01-q1',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Tilde diacrítica',
        prompt: 'Completa: "___ libro está sobre la mesa, pero ___ aún no llega."',
        options: ['Él / el', 'El / él', 'El / el', 'Él / él'],
        correctIndex: 1,
        stepByStepSolution:
            '"El libro" va acompañando a libro (sin tilde). "él aún no llega" se refiere a una persona (con tilde).',
      ),
      PracticeQuestion(
        id: 'len-01-q2',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Tilde diacrítica',
        prompt: '¿Qué oración está escrita CORRECTAMENTE?',
        options: [
          'Tu eres mi mejor amigo.',
          'Ese regalo es para mi.',
          'Tú trajiste tu cuaderno completo.',
          'El te verde me gusta mucho.',
        ],
        correctIndex: 2,
        stepByStepSolution:
            '"Tú" (persona) lleva tilde y "tu cuaderno" (posesivo que acompaña a cuaderno) no lleva tilde.',
      ),
      PracticeQuestion(
        id: 'len-01-q3',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Tilde diacrítica',
        prompt: 'Selecciona la frase donde "más" lleva tilde correctamente:',
        options: [
          'Quise ir, más no pude.',
          'Necesito más práctica en álgebra.',
          'Llegó tarde, más explicó todo.',
          'Corrió mucho, más perdió.',
        ],
        correctIndex: 1,
        stepByStepSolution:
            '"Más" de cantidad lleva tilde ("más práctica"). Cuando equivale a "pero" ("mas no pude") no lleva tilde.',
      ),
    ],
  ),

  StudyModule(
    id: 'len-02-porques',
    order: 2,
    subject: SubjectArea.lenguaje,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '8.º - 10.º EGB · Redacción práctica',
    title: 'Los 4 "Por qué" en Situaciones Reales',
    subtitle: 'Aprende a diferenciar por qué, porque, porqué y por que sin dudar.',
    analogyTitle: 'La escena del interrogatorio cuando llegas tarde',
    analogyBody:
        '1. "¿Por qué?" (separado y con tilde) = LA PREGUNTA: "¿Por qué llegaste tarde?".\n'
        '2. "Porque" (junto y sin tilde) = LA EXCUSA o respuesta: "Porque hubo tráfico".\n'
        '3. "El porqué" (junto y con tilde) = EL MOTIVO (lleva "el/un" antes): "No entiendo el porqué de tu enojo".\n'
        '4. "Por que" (separado y sin tilde) = POR EL CUAL / POR LA CUAL: "La razón por que estudio".',
    keyRule: 'Pregunta = ¿Por qué? | Respuesta = porque | El motivo = el porqué.',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '¿Por qué faltaste? → Porque estuve enfermo.',
        explanation: 'Pregunta directa separada con tilde; explicación junta y sin tilde.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: 'Dime el porqué (el motivo) de tu llamada.',
        explanation: 'Si puedes cambiarlo por "el motivo", va junto y con tilde.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'len-02-q1',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Uso de los por qué',
        prompt: 'Completa: "No sé ___ te preocupas tanto si estudiaste bien."',
        options: ['porque', 'por qué', 'porqué', 'por que'],
        correctIndex: 1,
        stepByStepSolution:
            'Es una pregunta indirecta ("¿por qué te preocupas?"): va separado y con tilde (por qué).',
      ),
      PracticeQuestion(
        id: 'len-02-q2',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Uso de los por qué',
        prompt: 'Completa: "Aprobé el examen ___ practiqué todos los días."',
        options: ['por qué', 'porqué', 'porque', 'por que'],
        correctIndex: 2,
        stepByStepSolution:
            'Introduce la causa o respuesta: va junto y sin tilde (porque).',
      ),
      PracticeQuestion(
        id: 'len-02-q3',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Uso de los por qué',
        prompt: 'Completa: "Nunca descubrimos el ___ de su silencio."',
        options: ['porque', 'por qué', 'porqué', 'por que'],
        correctIndex: 2,
        stepByStepSolution:
            'Equivale a "el motivo" y lleva artículo "el" delante: va junto y con tilde (porqué).',
      ),
    ],
  ),

  StudyModule(
    id: 'len-03-sintaxis',
    order: 3,
    subject: SubjectArea.lenguaje,
    gradeBand: GradeBand.basicaSuperior,
    gradeLabel: '9.º - 10.º EGB · Gramática',
    title: 'Sujeto y Predicado: Método del Detective',
    subtitle: 'Encuentra el sujeto real aunque esté escondido al final o sea tácito.',
    analogyTitle: 'Primero busca qué pasó en la escena, no quién llegó primero',
    analogyBody:
        'Muchos estudiantes creen que el sujeto es la primera palabra de la oración. ¡Error típico de examen!\n'
        'Un detective primero busca la ACCIÓN (el verbo) y luego le pregunta "¿Quién?" o "¿Qué?" al verbo.\n'
        'Si el sujeto no está escrito pero se sobreentiende por el verbo ("Estudiamos mucho" → Nosotros), se llama Sujeto Tácito.',
    keyRule: 'Paso 1: ubica el verbo. Paso 2: pregúntale ¿QUIÉN realiza esa acción?',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '"Ayer en el patio ladró el perro negro."',
        explanation: '¿Cuál es la acción (verbo)? "ladró".',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: '¿Quién ladró? → El perro negro (Sujeto)',
        explanation: 'Aunque esté al final de la frase, quien realiza la acción es "el perro negro".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'len-03-q1',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Sujeto y predicado',
        prompt: 'En "Por la mañana llegaron los estudiantes del décimo", ¿cuál es el sujeto?',
        options: [
          'Por la mañana',
          'llegaron',
          'los estudiantes del décimo',
          'Sujeto tácito',
        ],
        correctIndex: 2,
        stepByStepSolution:
            'El verbo es "llegaron". ¿Quiénes llegaron? "los estudiantes del décimo".',
      ),
      PracticeQuestion(
        id: 'len-03-q2',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Sujeto y predicado',
        prompt: '¿Qué tipo de sujeto tiene la oración "Terminamos la maqueta a tiempo"?',
        options: ['Sujeto expreso compuesto', 'Sujeto tácito (Nosotros)', 'Sin predicado', 'Sujeto al final'],
        correctIndex: 1,
        stepByStepSolution:
            'No aparece escrito "Nosotros", pero la terminación de "terminamos" lo indica: es sujeto tácito.',
      ),
      PracticeQuestion(
        id: 'len-03-q3',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.basicaSuperior,
        topicTitle: 'Sujeto y predicado',
        prompt: '¿Cuál es el núcleo del predicado en "Mi hermana resolvió la ecuación"?',
        options: ['Mi hermana', 'hermana', 'resolvió', 'ecuación'],
        correctIndex: 2,
        stepByStepSolution:
            'El núcleo del predicado verbal siempre es el verbo conjugado: "resolvió".',
      ),
    ],
  ),

  StudyModule(
    id: 'len-04-figuras',
    order: 4,
    subject: SubjectArea.lenguaje,
    gradeBand: GradeBand.bachillerato,
    gradeLabel: '1.º - 2.º BGU · Literatura',
    title: 'Figuras Literarias: Metáfora, Símil e Hipérbole',
    subtitle: 'Identifica recursos literarios al instante en poemas y pruebas de ingreso.',
    analogyTitle: 'Comparar con puente vs. decir que ES directamente',
    analogyBody:
        '• Símil: compara usando un puente ("como", "parece", "cual"): "Corre COMO un rayo".\n'
        '• Metáfora: quita el puente y afirma que una cosa ES otra: "Es un rayo en la cancha".\n'
        '• Hipérbole: exagera a propósito para dar fuerza: "Te llamé mil veces".\n'
        '• Personificación: da acciones humanas a objetos: "El viento susurraba".',
    keyRule: 'Tiene "como/parece" → Símil. Dice que ES directamente → Metáfora.',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: '"Sus ojos brillan como dos luceros." → Símil',
        explanation: 'Aparece la palabra puente "como" comparando ojos con luceros.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: '"Sus ojos son dos luceros." → Metáfora',
        explanation: 'Se identifica directamente sin usar "como".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'len-04-q1',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Figuras literarias',
        prompt: 'Identifica la figura en: "Lloré un río entero tras el examen."',
        options: ['Símil', 'Hipérbole', 'Metáfora', 'Anáfora'],
        correctIndex: 1,
        stepByStepSolution:
            'Nadie puede llorar literalmente un río entero: es una exageración intencional (Hipérbole).',
      ),
      PracticeQuestion(
        id: 'len-04-q2',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Figuras literarias',
        prompt: 'En "La ciudad dormía bajo la niebla", ¿qué recurso se usa?',
        options: ['Personificación', 'Símil', 'Onomatopeya', 'Hipérbaton'],
        correctIndex: 0,
        stepByStepSolution:
            'Se atribuye la acción humana de dormir a un lugar inanimado ("la ciudad"): Personificación.',
      ),
      PracticeQuestion(
        id: 'len-04-q3',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Figuras literarias',
        prompt: '¿Cuál de estas frases es una METÁFORA (y no símil)?',
        options: [
          'Es tan fuerte como un roble.',
          'El tiempo es oro.',
          'Parece un ángel cuando canta.',
          'Sus manos estaban heladas cual nieve.',
        ],
        correctIndex: 1,
        stepByStepSolution:
            '"El tiempo es oro" iguala directamente dos conceptos sin nexo comparativo ("como/parece/cual").',
      ),
    ],
  ),

  StudyModule(
    id: 'len-05-argumentacion',
    order: 5,
    subject: SubjectArea.lenguaje,
    gradeBand: GradeBand.bachillerato,
    gradeLabel: '2.º - 3.º BGU · Lectura crítica y ensayo',
    title: 'Ensayos, Tesis y Conectores de Alto Nivel',
    subtitle: 'Identifica la tesis de un texto y conecta ideas con precisión académica.',
    analogyTitle: 'Los conectores son las señales de tránsito de tu ensayo',
    analogyBody:
        'Si manejas sin señales nadie sabe si vas a seguir recto, girar o frenar. En un ensayo pasa igual:\n'
        '• Señal de SUMA (seguir avanzando): "Asimismo", "Además".\n'
        '• Señal de GIRO o CONTRASTE (en lugar de repetir "pero"): "Sin embargo", "No obstante".\n'
        '• Señal de META o CIERRE: "En conclusión", "Por consiguiente".\n'
        'Y recuerda: la TESIS es la postura central que el autor defiende con argumentos.',
    keyRule: 'Tesis = postura que se defiende. Conectores = señales que guían al lector.',
    workedSteps: [
      WorkedStep(
        stepNumber: 1,
        boardLine: 'Básico: "Pero..."  →  Pro: "Sin embargo..."',
        explanation: 'Eleva el tono académico manteniendo claridad en el contraste.',
      ),
      WorkedStep(
        stepNumber: 2,
        boardLine: 'Estructura: Introducción (Tesis) → Argumentos → Conclusión',
        explanation: 'Todo ensayo sólido sostiene una tesis clara con evidencias.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'len-05-q1',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Conectores lógicos',
        prompt: 'Completa con el conector adecuado: "Estudió toda la semana; ___, repasó con simuladores."',
        options: ['sin embargo', 'asimismo', 'en contraste', 'a pesar de'],
        correctIndex: 1,
        stepByStepSolution:
            'La segunda idea suma una acción positiva coherente con la primera: corresponde un conector aditivo ("asimismo").',
      ),
      PracticeQuestion(
        id: 'len-05-q2',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Lectura crítica',
        prompt: '¿Qué es la TESIS en un texto argumentativo?',
        options: [
          'El título decorativo del texto.',
          'La idea o postura central que el autor defiende con razones.',
          'Una lista de fuentes bibliográficas.',
          'Un ejemplo secundario sin importancia.',
        ],
        correctIndex: 1,
        stepByStepSolution:
            'La tesis es la afirmación o punto de vista principal que el autor busca demostrar o sustentar.',
      ),
      PracticeQuestion(
        id: 'len-05-q3',
        subject: SubjectArea.lenguaje,
        gradeBand: GradeBand.bachillerato,
        topicTitle: 'Conectores lógicos',
        prompt: '¿Qué conector expresa consecuencia lógica para cerrar una idea?',
        options: ['No obstante', 'Por consiguiente', 'Aunque', 'Mientras tanto'],
        correctIndex: 1,
        stepByStepSolution:
            '"Por consiguiente" introduce un resultado o conclusión derivada de lo anterior.',
      ),
    ],
  ),
];
