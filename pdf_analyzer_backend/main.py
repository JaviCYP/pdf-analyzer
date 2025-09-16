from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from typing import List
import os
import shutil
from services.pdf_analyzer import PDFAnalyzer

# Inicializar la aplicación FastAPI
app = FastAPI(
    title="PDF Analyzer API",
    description="API para analizar PDFs y detectar celdas vacías, idioma y dibujos",
    version="1.0.0"
)

# Configurar CORS para permitir conexiones desde el frontend Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En producción, especificar dominios específicos
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Crear directorio de uploads si no existe
UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

# Instanciar el analizador de PDFs
pdf_analyzer = PDFAnalyzer()

@app.get("/")
async def root():
    """Endpoint de bienvenida"""
    return {"message": "PDF Analyzer API - Ready to analyze your PDFs!"}

@app.post("/analyze-pdf")
async def analyze_pdf(files: List[UploadFile] = File(...)):
    """
    Analiza uno o varios archivos PDF y devuelve los resultados del análisis.
    
    Args:
        files: Lista de archivos PDF a analizar
        
    Returns:
        Lista con los resultados del análisis para cada PDF
    """
    if not files:
        raise HTTPException(status_code=400, detail="No se proporcionaron archivos")
    
    results = []
    
    for file in files:
        # Validar que el archivo sea un PDF
        if not file.filename.lower().endswith('.pdf'):
            raise HTTPException(
                status_code=400, 
                detail=f"El archivo {file.filename} no es un PDF válido"
            )
        
        # Guardar el archivo temporalmente
        temp_file_path = os.path.join(UPLOAD_DIR, file.filename)
        
        try:
            # Escribir el archivo en disco
            with open(temp_file_path, "wb") as buffer:
                shutil.copyfileobj(file.file, buffer)
            
            # Analizar el PDF
            analysis_result = await pdf_analyzer.analyze_pdf(temp_file_path, file.filename)
            results.append(analysis_result)
            
        except Exception as e:
            raise HTTPException(
                status_code=500, 
                detail=f"Error al procesar {file.filename}: {str(e)}"
            )
        
        finally:
            # Limpiar archivo temporal
            if os.path.exists(temp_file_path):
                os.remove(temp_file_path)
    
    return results

@app.get("/health")
async def health_check():
    """Endpoint de verificación de salud de la API"""
    return {"status": "healthy", "service": "pdf-analyzer-api"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)