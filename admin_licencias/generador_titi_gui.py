"""Desktop Admin GUI for generating and tracking offline TITI student licenses."""

from __future__ import annotations

from datetime import date, datetime
import tkinter as tk
from tkinter import messagebox, ttk

from license_core import (
    append_registry_entry,
    build_license_token,
    compute_expiry_from_days,
    ensure_keypair,
    load_registry,
    verify_license_token,
)

BG_IVORY = "#FAF6EE"
BG_CARD = "#FFFFFF"
NAVY = "#14213D"
CORAL = "#D95D39"
MUTED = "#5A657D"


class TitiAdminApp(tk.Tk):
    def __init__(self) -> None:
        super().__init__()
        self.title("Estudia con TITI — Generador Admin de Licencias")
        self.geometry("980x680")
        self.minsize(860, 600)
        self.configure(bg=BG_IVORY)

        self.keypair = ensure_keypair()
        self._build_ui()
        self._refresh_table()

    def _build_ui(self) -> None:
        header = tk.Frame(self, bg=NAVY, padx=20, pady=14)
        header.pack(fill="x")

        tk.Label(
            header,
            text="Estudia con TITI · Administrador de Licencias Offline",
            font=("Segoe UI", 14, "bold"),
            fg="#FAF6EE",
            bg=NAVY,
        ).pack(side="left")

        tk.Label(
            header,
            text=f"Llave pública: {self.keypair.public_key_hex[:16]}...",
            font=("Consolas", 9),
            fg="#F3B562",
            bg=NAVY,
        ).pack(side="right")

        body = tk.Frame(self, bg=BG_IVORY, padx=18, pady=14)
        body.pack(fill="both", expand=True)

        # Left panel: Form
        form_card = tk.LabelFrame(
            body,
            text=" Emitir nueva licencia ",
            font=("Segoe UI", 10, "bold"),
            bg=BG_CARD,
            fg=NAVY,
            padx=16,
            pady=14,
            relief="groove",
            bd=1,
        )
        form_card.pack(side="left", fill="y", padx=(0, 14))

        self.student_var = tk.StringVar()
        self.device_var = tk.StringVar()
        self.plan_var = tk.StringVar(value="Mensual 30 días")
        self.mode_var = tk.StringVar(value="days")
        self.days_var = tk.StringVar(value="30")
        self.exact_date_var = tk.StringVar(value=compute_expiry_from_days(30).isoformat())

        self._labeled_entry(form_card, "Nombre del estudiante:", self.student_var)
        self._labeled_entry(
            form_card,
            "ID de Dispositivo (enviado por WhatsApp):",
            self.device_var,
            hint="Ej: TITI-4F8A-9C21",
        )
        self._labeled_entry(form_card, "Plan / Nota:", self.plan_var)

        tk.Label(
            form_card,
            text="Duración de la licencia:",
            font=("Segoe UI", 9, "bold"),
            bg=BG_CARD,
            fg=NAVY,
        ).pack(anchor="w", pady=(8, 4))

        mode_frame = tk.Frame(form_card, bg=BG_CARD)
        mode_frame.pack(fill="x")
        tk.Radiobutton(
            mode_frame,
            text="Por días",
            variable=self.mode_var,
            value="days",
            bg=BG_CARD,
            command=self._toggle_duration_mode,
        ).pack(side="left")
        tk.Radiobutton(
            mode_frame,
            text="Fecha exacta (YYYY-MM-DD)",
            variable=self.mode_var,
            value="date",
            bg=BG_CARD,
            command=self._toggle_duration_mode,
        ).pack(side="left", padx=(10, 0))

        self.days_frame = tk.Frame(form_card, bg=BG_CARD)
        self.days_frame.pack(fill="x", pady=(6, 0))
        self.days_entry = tk.Entry(self.days_frame, textvariable=self.days_var, font=("Segoe UI", 10), width=10)
        self.days_entry.pack(side="left")

        for label, d in [("7d", "7"), ("30d", "30"), ("90d", "90"), ("180d", "180")]:
            tk.Button(
                self.days_frame,
                text=label,
                font=("Segoe UI", 8, "bold"),
                bg="#F2EADC",
                fg=NAVY,
                relief="flat",
                padx=7,
                command=lambda val=d: self._set_quick_days(val),
            ).pack(side="left", padx=3)

        self.date_frame = tk.Frame(form_card, bg=BG_CARD)
        self.date_entry = tk.Entry(self.date_frame, textvariable=self.exact_date_var, font=("Segoe UI", 10))
        self.date_entry.pack(fill="x", pady=(6, 0))

        tk.Button(
            form_card,
            text="Generar y Copiar Licencia",
            font=("Segoe UI", 10, "bold"),
            bg=CORAL,
            fg="white",
            activebackground="#BF4B29",
            activeforeground="white",
            relief="flat",
            pady=9,
            cursor="hand2",
            command=self._on_generate,
        ).pack(fill="x", pady=(14, 10))

        tk.Label(
            form_card,
            text="Código generado:",
            font=("Segoe UI", 9, "bold"),
            bg=BG_CARD,
            fg=NAVY,
        ).pack(anchor="w")

        self.output_text = tk.Text(form_card, height=5, width=38, font=("Consolas", 9), wrap="char")
        self.output_text.pack(fill="x", pady=(4, 8))

        btn_row = tk.Frame(form_card, bg=BG_CARD)
        btn_row.pack(fill="x")
        tk.Button(
            btn_row,
            text="Copiar mensaje WhatsApp",
            font=("Segoe UI", 9, "bold"),
            bg=NAVY,
            fg="white",
            relief="flat",
            pady=6,
            command=self._copy_whatsapp_message,
        ).pack(side="left", fill="x", expand=True, padx=(0, 4))
        tk.Button(
            btn_row,
            text="Verificar código",
            font=("Segoe UI", 9),
            bg="#F2EADC",
            fg=NAVY,
            relief="flat",
            pady=6,
            command=self._verify_current,
        ).pack(side="left", fill="x", expand=True)

        # Right panel: Registry table
        table_card = tk.LabelFrame(
            body,
            text=" Historial de licencias emitidas ",
            font=("Segoe UI", 10, "bold"),
            bg=BG_CARD,
            fg=NAVY,
            padx=12,
            pady=12,
            relief="groove",
            bd=1,
        )
        table_card.pack(side="left", fill="both", expand=True)

        cols = ("alumno", "device_id", "plan", "vence", "estado")
        self.tree = ttk.Treeview(table_card, columns=cols, show="headings", height=18)
        self.tree.heading("alumno", text="Estudiante")
        self.tree.heading("device_id", text="ID Dispositivo")
        self.tree.heading("plan", text="Plan")
        self.tree.heading("vence", text="Vence")
        self.tree.heading("estado", text="Estado")
        self.tree.column("alumno", width=140)
        self.tree.column("device_id", width=130)
        self.tree.column("plan", width=110)
        self.tree.column("vence", width=95)
        self.tree.column("estado", width=110)
        self.tree.pack(fill="both", expand=True)

        bottom_actions = tk.Frame(table_card, bg=BG_CARD)
        bottom_actions.pack(fill="x", pady=(10, 0))
        tk.Button(
            bottom_actions,
            text="Copiar licencia seleccionada",
            font=("Segoe UI", 9, "bold"),
            bg=NAVY,
            fg="white",
            relief="flat",
            padx=10,
            pady=6,
            command=self._copy_selected,
        ).pack(side="left")
        tk.Button(
            bottom_actions,
            text="Actualizar lista",
            font=("Segoe UI", 9),
            bg="#F2EADC",
            fg=NAVY,
            relief="flat",
            padx=10,
            pady=6,
            command=self._refresh_table,
        ).pack(side="right")

        self._last_generated_meta: dict | None = None

    def _labeled_entry(self, parent: tk.Widget, label: str, var: tk.StringVar, hint: str = "") -> None:
        tk.Label(parent, text=label, font=("Segoe UI", 9, "bold"), bg=BG_CARD, fg=NAVY).pack(
            anchor="w", pady=(6, 2)
        )
        tk.Entry(parent, textvariable=var, font=("Segoe UI", 10)).pack(fill="x")
        if hint:
            tk.Label(parent, text=hint, font=("Segoe UI", 8), bg=BG_CARD, fg=MUTED).pack(anchor="w")

    def _toggle_duration_mode(self) -> None:
        if self.mode_var.get() == "days":
            self.date_frame.pack_forget()
            self.days_frame.pack(fill="x", pady=(6, 0))
        else:
            self.days_frame.pack_forget()
            self.date_frame.pack(fill="x", pady=(6, 0))

    def _set_quick_days(self, value: str) -> None:
        self.days_var.set(value)
        self.plan_var.set(f"Plan {value} días")

    def _on_generate(self) -> None:
        student = self.student_var.get().strip()
        if not student:
            messagebox.showwarning("Falta nombre", "Escribe el nombre del estudiante.")
            return

        device_id = self.device_var.get().strip()
        if not device_id:
            messagebox.showwarning("Falta ID", "Pega el ID de Dispositivo que te envió el estudiante.")
            return

        try:
            if self.mode_var.get() == "days":
                days = int(self.days_var.get().strip())
                expiry = compute_expiry_from_days(days)
            else:
                expiry = date.fromisoformat(self.exact_date_var.get().strip())

            today = date.today()
            token = build_license_token(
                seed_hex=self.keypair.seed_hex,
                device_id=device_id,
                expiry_date=expiry,
                issued_date=today,
                plan_label=self.plan_var.get().strip(),
            )
        except Exception as exc:
            messagebox.showerror("Error al generar", str(exc))
            return

        self.output_text.delete("1.0", tk.END)
        self.output_text.insert("1.0", token)
        self._copy_to_clipboard(token)

        entry = {
            "alumno": student,
            "device_id": device_id.strip().upper(),
            "plan": self.plan_var.get().strip(),
            "emitida": today.isoformat(),
            "vence": expiry.isoformat(),
            "token": token,
            "creada_en": datetime.now().isoformat(timespec="seconds"),
        }
        append_registry_entry(entry)
        self._last_generated_meta = entry
        self._refresh_table()
        messagebox.showinfo(
            "Licencia lista",
            f"Licencia generada para {student} (vence {expiry.isoformat()}) y copiada al portapapeles.",
        )

    def _copy_to_clipboard(self, text: str) -> None:
        self.clipboard_clear()
        self.clipboard_append(text)
        self.update()

    def _copy_whatsapp_message(self) -> None:
        token = self.output_text.get("1.0", tk.END).strip()
        if not token:
            messagebox.showinfo("Sin código", "Primero genera o selecciona una licencia.")
            return
        meta = self._last_generated_meta or {}
        alumno = meta.get("alumno", self.student_var.get().strip() or "estudiante")
        vence = meta.get("vence", "la fecha indicada")
        msg = (
            f"¡Hola {alumno}! Aquí tienes tu licencia de activación para la app TITI "
            f"(válida hasta el {vence}):\n\n{token}\n\n"
            "Ábrela en TITI → Activar Licencia → pega este código completo."
        )
        self._copy_to_clipboard(msg)
        messagebox.showinfo("Copiado", "Mensaje listo para pegar en WhatsApp.")

    def _verify_current(self) -> None:
        token = self.output_text.get("1.0", tk.END).strip()
        device_id = self.device_var.get().strip()
        ok, msg, _ = verify_license_token(
            token=token,
            public_key_hex=self.keypair.public_key_hex,
            expected_device_id=device_id,
        )
        if ok:
            messagebox.showinfo("Verificación correcta", msg)
        else:
            messagebox.showwarning("Licencia no válida", msg)

    def _refresh_table(self) -> None:
        for item in self.tree.get_children():
            self.tree.delete(item)
        today = date.today()
        self._records = load_registry()
        for idx, rec in enumerate(self._records):
            vence_str = rec.get("vence", "")
            estado = "Desconocido"
            try:
                exp = date.fromisoformat(vence_str)
                diff = (exp - today).days
                if diff < 0:
                    estado = "Vencida"
                elif diff <= 5:
                    estado = f"Por vencer ({diff}d)"
                else:
                    estado = f"Activa ({diff}d)"
            except Exception:
                pass
            self.tree.insert(
                "",
                "end",
                iid=str(idx),
                values=(
                    rec.get("alumno", ""),
                    rec.get("device_id", ""),
                    rec.get("plan", ""),
                    vence_str,
                    estado,
                ),
            )

    def _copy_selected(self) -> None:
        sel = self.tree.selection()
        if not sel:
            messagebox.showinfo("Selecciona un registro", "Haz clic en una fila del historial primero.")
            return
        rec = self._records[int(sel[0])]
        self.student_var.set(rec.get("alumno", ""))
        self.device_var.set(rec.get("device_id", ""))
        self.plan_var.set(rec.get("plan", ""))
        self.output_text.delete("1.0", tk.END)
        self.output_text.insert("1.0", rec.get("token", ""))
        self._last_generated_meta = rec
        self._copy_to_clipboard(rec.get("token", ""))
        messagebox.showinfo("Copiada", f"Licencia de {rec.get('alumno')} copiada al portapapeles.")


if __name__ == "__main__":
    app = TitiAdminApp()
    app.mainloop()
