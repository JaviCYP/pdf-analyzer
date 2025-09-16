# PDF Analyzer Backend

Backend API desarrollado con FastAPI para analizar archivos PDF y detectar:

- Celdas vacías en tablas
- Idioma del contenido (alemán vs otros)
- Presencia de imágenes y dibujos vectoriales

## 🚀 Instalación y Ejecución

### 1. Instalar dependencias

```bash
pip install -r requirements.txt
```

### 2. Ejecutar el servidor

```bash
uvicorn main:app --reload
```

El servidor estará disponible en: `http://localhost:8000`

## 📡 API Endpoints

### POST /analyze-pdf

Analiza uno o varios archivos PDF.

**Request:**

- Content-Type: `multipart/form-data`
- Body: Archivo(s) PDF

**Response:**

```json
[
  {
    "fileName": "ejemplo1.pdf",
    "celdasVacias": true,
    "idioma": "de",
    "dibujos": false
  },
  {
    "fileName": "ejemplo2.pdf",
    "celdasVacias": false,
    "idioma": "otro",
    "dibujos": true
  }
]
```

### GET /

Endpoint de bienvenida.

### GET /health

Verificación de salud de la API.

## 🔧 Funcionalidades

### Detección de Celdas Vacías

- Utiliza `pdfplumber` para extraer tablas
- Verifica celda por celda buscando valores nulos o cadenas vacías
- Retorna `true` si encuentra al menos una celda vacía

### Detección de Idioma

- Utiliza `langdetect` como método principal
- Implementa análisis adicional con palabras clave alemanas comunes
- Retorna `"de"` para alemán, `"otro"` para cualquier otro idioma

### Detección de Imágenes y Dibujos

- Utiliza `PyMuPDF` para detectar imágenes incrustadas
- Detecta dibujos vectoriales y elementos gráficos
- Útil para identificar planos técnicos y documentos con contenido visual

## 🏗️ Estructura del Proyecto

```
pdf_analyzer_backend/
│
├── main.py                 # API principal con FastAPI
├── requirements.txt        # Dependencias del proyecto
├── README.md              # Este archivo
├── services/
│   └── pdf_analyzer.py    # Lógica de análisis de PDFs
└── uploads/               # Directorio temporal para archivos
```

## 🛠️ Tecnologías Utilizadas

- **FastAPI**: Framework web moderno y rápido
- **Uvicorn**: Servidor ASGI de alto rendimiento
- **pdfplumber**: Extracción de texto y tablas de PDFs
- **PyMuPDF (fitz)**: Manipulación avanzada de PDFs
- **langdetect**: Detección automática de idiomas
- **python-multipart**: Manejo de archivos multipart

## 🔒 Características de Seguridad

- Validación de tipos de archivo (solo PDFs)
- Limpieza automática de archivos temporales
- Manejo robusto de errores
- Logging detallado para debugging

## 🌐 CORS

La API está configurada para permitir CORS desde cualquier origen (`*`).
En un entorno de producción, se recomienda especificar dominios específicos.

## 📝 Notas de Desarrollo

- Los archivos se procesan de forma temporal y se eliminan automáticamente
- El análisis se ejecuta de forma asíncrona para mejor rendimiento
- Incluye logging detallado para facilitar el debugging
- Compatible con Flutter y otras aplicaciones frontend

## 🧪 Testing

Para probar la API, puedes usar herramientas como:

- Postman
- curl
- La documentación interactiva en `http://localhost:8000/docs`

### Ejemplo con curl:

```bash
curl -X POST "http://localhost:8000/analyze-pdf" \
     -H "accept: application/json" \
     -H "Content-Type: multipart/form-data" \
     -F "files=@ejemplo.pdf"
```
