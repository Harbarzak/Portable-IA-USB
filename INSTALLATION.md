# IA Portátil USB - Guía de Instalación

Un asistente de IA 100% offline y totalmente portátil que se ejecuta desde una unidad USB usando llama.cpp.

---

## Tabla de Contenidos

1. [Requisitos del Sistema](#requisitos-del-sistema)
2. [Preparación de la Unidad USB](#preparación-de-la-unidad-usb)
3. [Instalación en Windows](#instalación-en-windows)
4. [Instalación en macOS](#instalación-en-macos)
5. [Configuración](#configuración)
6. [Solución de Problemas](#solución-de-problemas)

---

## Requisitos del Sistema

### Hardware

| Componente | Mínimo | Recomendado |
| :--- | :--- | :--- |
| **CPU** | x86_64 o ARM64 | 4+ núcleos |
| **RAM** | 8 GB | 16 GB+ |
| **Almacenamiento** | USB de 16 GB | USB 3.0+ de 32 GB+ |

### Requisitos de Modelos

| Tamaño del Modelo | RAM Requerida | VRAM Recomendada |
| :--- | :--- | :--- |
| 3B parámetros | 6 GB | 4 GB |
| 7B parámetros | 8 GB | 6 GB |
| 8B parámetros | 10 GB | 8 GB |

---

## Preparación de la Unidad USB

1. **Formato**: Se recomienda **exFAT** para compatibilidad universal entre Windows, Mac y Linux.
2. **Velocidad**: Usa un puerto USB 3.0 o superior para evitar lentitud al cargar el modelo.

---

## Instalación en Windows

1. Conecta el USB y entra en la carpeta del proyecto.
2. Haz doble clic en `install.bat`.
3. Selecciona los modelos que deseas descargar de la lista.
4. Para iniciar, usa siempre `start.bat`.

---

## Solución de Problemas

### "No se encuentra el binario llama-server"
**Solución**: Ejecuta el script de instalación (`install.bat` o `install.sh`) para descargar los binarios necesarios para tu sistema.

### "No se encontraron modelos GGUF"
**Solución**: 
1. Ve a [HuggingFace](https://huggingface.co/models?search=gguf).
2. Descarga un archivo con extensión `.gguf`.
3. Colócalo en la carpeta `llamacpp/models/`.

### Rendimiento lento
**Solución**: 
- Asegúrate de estar usando una versión "cuantizada" del modelo (ej. Q4_K_M).
- Si tienes GPU NVIDIA, verifica que los drivers estén actualizados para activar CUDA.