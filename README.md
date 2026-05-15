# IA Portátil USB - Edición llama.cpp

Un asistente de IA 100% offline y totalmente portátil que se ejecuta íntegramente desde una unidad USB. Impulsado por llama.cpp con una interfaz web personalizada.

## Descripción General

Esta es una reescritura completa del proyecto original [Portable-AI-USB](https://github.com/techjarves/Portable-AI-USB), reemplazando Ollama y AnythingLLM por:

- **llama.cpp**: Motor de inferencia ligero y portátil.
- **Interfaz Web Personalizada**: UI limpia y responsiva construida con JS puro (vanilla).
- **Cero Dependencias**: Sin Docker, sin necesidad de instalación.

## Características

| Característica | Descripción |
| :--- | :--- |
| **100% Portátil** | Se ejecuta desde el USB, sin instalación en el equipo anfitrión. |
| **100% Offline** | No requiere internet tras la configuración inicial. |
| **100% Privado** | Todos los datos permanecen en la unidad USB. |
| **Multiplataforma** | Soporte para Windows, macOS y Linux. |
| **Aceleración GPU** | Detección automática de CUDA/Metal. |
| **Agnóstico al Modelo** | Compatible con cualquier modelo GGUF. |
| **Inicio Rápido** | Listo en menos de 10 segundos. |
| **Ligero** | Menos de 500MB sin modelos. |

## Inicio Rápido

### Windows

```batch
# Doble clic para ejecutar
install.bat    # Solo la primera vez
start.bat      # Iniciar la aplicación


### macOS

chmod +x install.sh start.command
./install.sh    # Solo la primera vez
./start.command # Iniciar la aplicación

### Linux

chmod +x install.sh start.sh
./install.sh    # Solo la primera vez
./start.sh      # Iniciar la aplicación

Luego, abre http://localhost:7777 en tu navegador.

## Estructura del Proyecto

USB-IA/
├── llamacpp/
│   ├── bin/
│   │   ├── linux/      # Binarios para Linux
│   │   ├── macos/      # Binarios para macOS
│   │   └── windows/    # Binarios para Windows
│   ├── models/         # Los modelos GGUF van aquí
│   └── logs/           # Registros de ejecución
├── interface/
│   ├── backend/
│   │   └── server.js   # Backend en Node.js
│   ├── frontend/
│   │   └── index.html  # Interfaz web
│   └── data/           # Base de datos SQLite (conversaciones)
├── start.sh            # Lanzador para Linux/macOS
├── start.bat           # Lanzador para Windows
├── start.command       # Lanzador para macOS (doble clic)
├── install.sh          # Instalador para Linux/macOS
├── install.bat         # Instalador para Windows
├── index.html          # Portada del proyecto
├── INSTALLATION.md     # Guía detallada de instalación
├── README.md           # Este archivo
└── CHANGELOG.md        # Historial de versiones

## Arquitectura

┌─────────────────────────────────────────┐
│          Navegador Web (Usuario)        │
└─────────────────┬───────────────────────┘
                  │ HTTP
┌─────────────────▼───────────────────────┐
│        Servidor Backend Node.js         │
│         (interface/backend/)            │
└─────────────────┬───────────────────────┘
                  │ HTTP
┌─────────────────▼───────────────────────┐
│         Servidor llama.cpp              │
│         (llamacpp/bin/)                 │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│              Modelo GGUF                │
│         (llamacpp/models/)              │
└─────────────────────────────────────────┘


## Compatibilidad API

El backend proporciona una API compatible con OpenAI:

curl http://localhost:7777/api/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "model.gguf",
    "messages": [{"role": "user", "content": "¡Hola!"}],
    "temperature": 0.7
  }'
  
## Seguridad y Privacidad

 - Sin telemetría ni recolección de datos.

 - No requiere conexión a internet.

 - Todas las conversaciones se guardan localmente en el USB.

 - Sin entradas en el registro ni modificaciones en el sistema anfitrión.

 - Sin dependencias de la nube.

## Comparación con el Original

Característica,                 Original (Ollama),        Esta Versión (llama.cpp)

Tiempo de inicio,               ~30 segundos,             ~10 segundos
Espacio en disco,               ~2 GB,                    <500 MB
Instalación,                    Requerida,                Portátil
Requiere Docker,                Sí,                       No
Servicios en segundo plano,     Sí,                       No
Portabilidad,                   Limitada,                 Total
