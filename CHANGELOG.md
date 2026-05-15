---

# 2. CHANGELOG.md

```markdown
# Historial de Cambios (Changelog)

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato se basa en [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) y este proyecto se adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-01-15

### Reescritura Mayor - Edición llama.cpp

Esta es una reescritura completa de Portable AI USB, reemplazando todo el stack tecnológico manteniendo la visión central de una IA portátil y privada.

### Añadido

- **Integración con llama.cpp**
  - Se reemplazó Ollama por llama.cpp como motor de inferencia.
  - Incluye binarios precompilados para Linux, macOS y Windows.
  - Soporte para backends de CPU, CUDA y Metal (Apple Silicon).
  - Detección y configuración automática de GPU.

- **Interfaz Web Personalizada**
  - Construida desde cero con JavaScript puro (vanilla JS).
  - Interfaz de chat limpia, estilo Claude.
  - Respuestas en streaming en tiempo real.
  - Historial de conversaciones con almacenamiento SQLite.
  - Parámetros ajustables (temperatura, tokens máximos, top p, penalización de repetición).
  - Exportación de conversaciones a Markdown/JSON.

- **Scripts de Lanzamiento Multiplataforma**
  - `start.sh`: Lanzador para Linux.
  - `start.bat`: Lanzador para Windows.
  - `start.command`: Lanzador para macOS (ejecutable con doble clic).

### Cambiado

- **Eliminación de Ollama**: Ya no requiere instalación ni servicios en segundo plano.
- **Eliminación de AnythingLLM**: Reemplazado por una interfaz web propia más ligera.
- **Tiempo de Inicio**: Reducido de ~30s a ~10s.
- **Portabilidad**: Ahora es verdaderamente portátil sin necesidad de instalación.

## [1.0.0] - Original (techjarves/Portable-AI-USB)

### Características
- Integración con Ollama para inferencia.
- AnythingLLM para interfaz web.
- Soporte para Windows y macOS.
- Almacenamiento portátil de conversaciones.

---

## Guía de Migración (1.x → 2.0)

1. **Copia de seguridad**: Resguarda tus chats de `anythingllm_data/`.
2. **Descarga**: Obtén la nueva versión de Portable AI USB.
3. **Instalación**: Ejecuta `install.sh` o `install.bat`.
4. **Modelos**: Coloca tus modelos GGUF en la nueva carpeta.