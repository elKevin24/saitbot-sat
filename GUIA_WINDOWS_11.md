# satBOT en Windows 11 — guía de instalación y uso

Esta guía te permite ejecutar satBOT en Windows 11 **sin WSL**, usando PowerShell nativo.

## Requisitos previos

- **Python 3.12 o más nuevo**: [https://python.org](https://python.org) (marca "Add Python to PATH" al instalar)
- **Internet**: para instalar dependencias, bajar modelos y datos de la SAT
- **Espacio en disco**: ~3 GB para el entorno y modelos; +2.2 GB si descargas PDFs opcionales
- **pdftotext (poppler-utils)**: solo necesario si usas `--Pdf`. En Windows puedes instalarlo desde [https://github.com/oschwartz10612/poppler-windows](https://github.com/oschwartz10612/poppler-windows) y agregar `pdftotext.exe` al PATH. Es opcional.

## Paso 1: Obtener el repositorio

```powershell
git clone https://github.com/eltipgt/satbot-sat.git satbot-sat
cd satbot-sat
```

Si ya tienes la copia, salta al paso 2.

## Paso 2: Instalar

Desde PowerShell, dentro de la carpeta `satbot-sat`:

```powershell
.\deploy\instalar.ps1
```

Esto hará:
1. Crea el entorno virtual `.venv`
2. Instala las dependencias de `requirements.txt` (torch CPU, sentence-transformers, faster-whisper, etc.)
3. Crea `.env` a partir de `.env.ejemplo`
4. Descarga los modelos locales (búsqueda por significado + voz)
5. Rehace los datos públicos de la SAT (corpus, base SQLite, vectores)

Opciones disponibles:

| Opción | Qué hace |
|---|---|
| `-SinDatos` | No descarga datos de la SAT (solo entorno y modelos) |
| `-SinVoz` | No descarga el modelo de voz (faster-whisper) |
| `-Pdf` | Además descarga y convierte los ~1,250 PDF enlazados (~2.2 GB, tarda horas) |

Ejemplo sin datos ni voz (instalación rápida para probar código):

```powershell
.\deploy\instalar.ps1 -SinDatos -SinVoz
```

## Paso 3: Iniciar el servidor

```powershell
.\deploy\iniciar.ps1
```

El servidor quedará en: `http://127.0.0.1:8840/`

Para detenerlo: presiona `Ctrl+C` en la consola.

## Paso 4: Probar (en otra consola de PowerShell)

Activa el entorno y ejecuta las pruebas:

```powershell
.venv\Scripts\Activate.ps1
python pruebas\probar_siglas.py
python pruebas\probar_temas_todos.py
python pruebas\probar_faq_todas.py
```

## Archivos creados en esta adaptación

| Archivo | Reemplaza a | Descripción |
|---|---|---|
| `deploy\instalar.ps1` | `deploy\instalar.sh` | Instalación en PowerShell |
| `deploy\iniciar.ps1` | `deploy\iniciar.sh` | Levantar servidor en PowerShell |
| `herramientas\rehacer_datos.ps1` | `herramientas\rehacer_datos.sh` | Rehacer datos en PowerShell |
| `GUIA_WINDOWS_11.md` | — | Esta guía |

## Qué NO aplica en Windows

- **systemd**: no existe en Windows. El servidor se ejecuta directamente con `uvicorn` desde `iniciar.ps1`.
- **nginx**: no es necesario para pruebas locales. Si quieres ponerlo detrás de nginx en Windows, instala [nginx para Windows](https://nginx.org/en/docs/windows.html) y adapta `deploy/nginx-satbot.conf.ejemplo`.
- **pdftotext**: solo opcional para procesar PDFs. El buscador funciona sin PDFs.

## Notas importantes

- Los registros de dudas van en `datos\dudas.sqlite` (creado automáticamente). No se suben al repositorio.
- El banco de 20 preguntas de la SAT (`evaluacion\banco_depurado.json`) **no viene en el repositorio**. Sin él, dos pruebas (`evaluar.py`, `probar_variantes.py`) no corren, pero el servidor funciona igual.
- El tapado de datos sensibles (NIT, DPI, teléfonos, correos) funciona igual en Windows. Los nombres de personas no se tapan automáticamente.

## Solución de problemas

| Problema | Solución |
|---|---|
| `No se encontró python` | Instala Python 3.12+ y marca "Add Python to PATH" |
| Error al instalar `requirements.txt` | Ejecuta PowerShell como administrador, o actualiza pip: `python -m pip install --upgrade pip` |
| `No se encontró .venv\Scripts\python.exe` | Ejecuta primero `.\deploy\instalar.ps1` |
| Error de ejecución de scripts | Ejecuta `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` como administrador una vez |
