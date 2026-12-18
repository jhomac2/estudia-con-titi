# Estudia con TITI — Ecosistema Completo

Proyecto completo para la academia **Estudia con TITI** (8.º EGB a 3.º de Bachillerato en Lenguaje y Matemáticas desde cero) y su aplicación nativa **TITI** para Android (`.apk`) y Windows (`.exe`).

## Estructura del proyecto

- **`app_titi/`**: Aplicación nativa en Flutter (Android y Windows), 100% offline, con vista previa gratuita, módulos progresivos de Lenguaje y Matemáticas, simulador de examen con cronómetro y sistema de licencias Ed25519 vinculadas al dispositivo y fecha de vencimiento.
- **`admin_licencias/`**: Generador gráfico local (`Abrir_Generador_TITI.bat` / `generador_titi_gui.py`) para emitir códigos de licencia por días o fecha exacta y llevar registro de estudiantes.
  - **IMPORTANTE:** La carpeta `admin_licencias/claves/` contiene tu llave privada y está excluida en `.gitignore` para que **nunca** se suba a GitHub.
- **`web/`**: Página web de **Estudia con TITI** con mini-test diagnóstico interactivo, planes, descarga de la app, archivo editable `web/config.js` y pie de página con "Diseñado por" + TikTok `@cabascango.cyber`.
- **`guiones/`**: Paquete inicial de 10 guiones en `.txt` listos para grabar con pizarrón pequeño (`5` en `guiones/matematicas/` y `5` en `guiones/lenguaje/`).
- **`.github/workflows/build-titi.yml`**: Compilación gratuita en la nube con GitHub Actions para generar `TITI-Android.apk` y `TITI-Windows.zip`.

---

## Cómo usar cada parte

### 1. Generar licencias para tus estudiantes (en tu PC)
1. Haz doble clic en `admin_licencias/Abrir_Generador_TITI.bat` (o ejecuta `python admin_licencias/generador_titi_gui.py`).
2. Pide al estudiante que abra la app **TITI** y te envíe su **ID de Dispositivo** (ej. `TITI-4F8A-9C21`) por WhatsApp.
3. Ingresa su nombre, su ID de Dispositivo y los días (o fecha exacta de corte), y presiona **Generar y Copiar Licencia**.
4. Si llega el día de vencimiento y no renueva, la app **TITI** bloquea los módulos completos automáticamente (incluso sin internet y con protección contra retroceso del reloj).

### 2. Editar datos de la página web
Abre `web/config.js` y cambia en un minuto:
- Número de WhatsApp (`whatsappNumber` con código de país).
- Nombres de los docentes y precios.
- Enlaces de descarga cuando subas tu primer Release en GitHub.

### 3. Compilar gratis el `.apk` de Android y `.exe` de Windows en GitHub
1. Crea un repositorio en GitHub y sube este proyecto (el `.gitignore` protege tus llaves privadas).
2. En GitHub, entra a la pestaña **Actions → Compilar App TITI (Android y Windows) → Run workflow** (o crea un tag como `v1.0.0` para publicar un Release automático).
3. Descarga `TITI-Android.apk` y `TITI-Windows.zip` desde los artefactos o Releases.
