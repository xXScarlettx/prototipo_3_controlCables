# Control de cables · Prototipo 3 (Renta Electric)

Plataforma de préstamo de equipos con 6 cables y etiquetas QR, ahora con dos roles:

- **Encargado:** ve y controla todo (panel, registro, perfiles, avanzado, políticas). Asigna bodegueros en Perfiles.
- **Bodeguero:** presta, recibe la devolución, revisa y da el OK; crea equipos y los da de baja; ve el registro.

El cliente ya no usa la página: no hay código de préstamo ni pantalla de devolución para el cliente.
Los mensajes al cliente (correo y WhatsApp) quedan para próximas mejoras.

## Flujo del bodeguero

1. **Escanear** → escribe o escanea el código de la máquina (ej. M004).
2. Equipo disponible → **Prestar** → fotos de salida → queda **En uso**.
3. Al volver → **Escanear** → **Recibir devolución** → escanea cada cable → **Ingresar estado**.
4. **Revisar y dar OK** → el equipo vuelve a **Disponible**.

## Base de datos

Usa la misma base de Supabase que los prototipos 1 y 2.
`supabase/bodeguero.sql` agrega el rol bodeguero sin cambiar lo existente.

Respaldo: prototipo 2 en https://xxscarlettx.github.io/prototipo_2_controlCables/
