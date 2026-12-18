# Generador de Licencias Admin — Estudia con TITI

Herramienta 100% local y gratuita para emitir licencias con fecha de vencimiento vinculadas al dispositivo del alumno (sin Supabase ni servidores).

## 1. Abrir el generador gráfico
Haz doble clic en **`Abrir_Generador_TITI.bat`** o ejecuta en terminal:
```powershell
python generador_titi_gui.py
```
- La llave privada se guarda automáticamente en `claves/titi_keys.json` (excluida por `.gitignore` para que **nunca** se suba a GitHub).
- El historial de licencias emitidas se guarda localmente en `registro_licencias.json` (también excluido por `.gitignore`).

## 2. Cómo activar a un alumno que pagó
1. Pide al estudiante que abra **TITI**, entre a **Activar Licencia** y te envíe su **ID de Dispositivo** (`TITI-XXXX-XXXX`) por WhatsApp.
2. En el generador ingresa:
   - Nombre del estudiante
   - ID de Dispositivo
   - Plan / Nota
   - Duración en **días** (`7d`, `30d`, `90d`, `180d`) o una **fecha exacta** (`YYYY-MM-DD`).
3. Haz clic en **Generar y Copiar Licencia** (o **Copiar mensaje WhatsApp**).
4. Envíale el código `TITI1....` al alumno. Al llegar la fecha de vencimiento sin renovación, la app **TITI** bloqueará automáticamente los módulos completos (con protección contra retroceso del reloj).
