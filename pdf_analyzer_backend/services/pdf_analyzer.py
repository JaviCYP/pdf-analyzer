import pdfplumber
import fitz  # PyMuPDF
from langdetect import detect, DetectorFactory
from typing import Dict, Any
import logging
import asyncio

# Configurar el detector de idioma para resultados consistentes
DetectorFactory.seed = 0

# Configurar logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class PDFAnalyzer:
    """Clase para analizar archivos PDF y extraer información específica"""
    
    def __init__(self):
        self.german_keywords = [
            'und', 'der', 'die', 'das', 'ist', 'mit', 'auf', 'für', 'von', 'zu',
            'ein', 'eine', 'einen', 'einem', 'einer', 'ich', 'du', 'er', 'sie', 'es',
            'wir', 'ihr', 'haben', 'sein', 'werden', 'können', 'müssen', 'sollen',
            'aber', 'oder', 'wenn', 'dann', 'auch', 'nur', 'noch', 'schon', 'mehr',
            'alle', 'andere', 'erste', 'neue', 'große', 'kleine', 'gute', 'alte'
        ]
    
    async def analyze_pdf(self, file_path: str, filename: str) -> Dict[str, Any]:
        """
        Analiza un archivo PDF y devuelve los resultados del análisis.
        
        Args:
            file_path: Ruta del archivo PDF
            filename: Nombre del archivo
            
        Returns:
            Diccionario con los resultados del análisis
        """
        try:
            logger.info(f"Iniciando análisis de {filename}")
            
            # Ejecutar análisis en paralelo para mejorar rendimiento
            celdas_vacias_task = asyncio.create_task(self._check_empty_cells(file_path))
            idioma_task = asyncio.create_task(self._detect_language(file_path))
            dibujos_task = asyncio.create_task(self._detect_images_and_drawings(file_path))
            
            # Esperar a que todas las tareas terminen
            celdas_vacias = await celdas_vacias_task
            idioma = await idioma_task
            dibujos = await dibujos_task
            
            result = {
                "fileName": filename,
                "celdasVacias": celdas_vacias,
                "idioma": idioma,
                "dibujos": dibujos
            }
            
            logger.info(f"Análisis completado para {filename}: {result}")
            return result
            
        except Exception as e:
            logger.error(f"Error al analizar {filename}: {str(e)}")
            raise Exception(f"Error al analizar el PDF: {str(e)}")
    
    async def _check_empty_cells(self, file_path: str) -> bool:
        """
        Verifica si hay celdas vacías en las tablas del PDF.
        
        Args:
            file_path: Ruta del archivo PDF
            
        Returns:
            True si hay al menos una celda vacía, False en caso contrario
        """
        try:
            with pdfplumber.open(file_path) as pdf:
                for page_num, page in enumerate(pdf.pages, 1):
                    # Extraer tablas de la página
                    tables = page.extract_tables()
                    
                    for table_num, table in enumerate(tables):
                        if table:  # Si la tabla no está vacía
                            for row_num, row in enumerate(table):
                                if row:  # Si la fila no está vacía
                                    for cell_num, cell in enumerate(row):
                                        # Verificar si la celda está vacía o solo contiene espacios
                                        if cell is None or (isinstance(cell, str) and cell.strip() == ""):
                                            logger.info(f"Celda vacía encontrada en página {page_num}, tabla {table_num + 1}, fila {row_num + 1}, celda {cell_num + 1}")
                                            return True
            
            return False
            
        except Exception as e:
            logger.error(f"Error al verificar celdas vacías: {str(e)}")
            return False
    
    async def _detect_language(self, file_path: str) -> str:
        """
        Detecta el idioma predominante del PDF.
        
        Args:
            file_path: Ruta del archivo PDF
            
        Returns:
            "de" si es alemán, "otro" en caso contrario
        """
        try:
            full_text = ""
            
            with pdfplumber.open(file_path) as pdf:
                for page in pdf.pages:
                    text = page.extract_text()
                    if text:
                        full_text += text + " "
            
            # Limpiar el texto
            full_text = full_text.strip()
            
            if not full_text:
                logger.warning("No se pudo extraer texto del PDF")
                return "otro"
            
            # Método 1: Usar langdetect
            try:
                detected_lang = detect(full_text)
                if detected_lang == "de":
                    logger.info("Idioma detectado como alemán por langdetect")
                    return "de"
            except Exception as e:
                logger.warning(f"Error en langdetect: {str(e)}")
            
            # Método 2: Verificación adicional con palabras clave alemanas
            words = full_text.lower().split()
            german_word_count = 0
            total_words = len(words)
            
            if total_words == 0:
                return "otro"
            
            for word in words:
                # Limpiar signos de puntuación básicos
                clean_word = word.strip('.,!?;:"()[]{}')
                if clean_word in self.german_keywords:
                    german_word_count += 1
            
            # Si más del 15% de las palabras son alemanas comunes, considerarlo alemán
            german_ratio = german_word_count / total_words
            logger.info(f"Ratio de palabras alemanas: {german_ratio:.2%}")
            
            if german_ratio > 0.15:
                logger.info("Idioma detectado como alemán por análisis de palabras clave")
                return "de"
            
            return "otro"
            
        except Exception as e:
            logger.error(f"Error al detectar idioma: {str(e)}")
            return "otro"
    
    async def _detect_images_and_drawings(self, file_path: str) -> bool:
        """
        Detecta si hay imágenes incrustadas o dibujos vectoriales en el PDF.
        
        Args:
            file_path: Ruta del archivo PDF
            
        Returns:
            True si hay imágenes o dibujos, False en caso contrario
        """
        try:
            # Abrir el PDF con PyMuPDF
            pdf_document = fitz.open(file_path)
            
            for page_num in range(len(pdf_document)):
                page = pdf_document.load_page(page_num)
                
                # Verificar imágenes incrustadas
                image_list = page.get_images(full=True)
                if image_list:
                    logger.info(f"Imágenes encontradas en página {page_num + 1}: {len(image_list)} imágenes")
                    pdf_document.close()
                    return True
                
                # Verificar dibujos vectoriales (paths)
                # Los dibujos vectoriales se representan como paths en el PDF
                drawings = page.get_drawings()
                if drawings:
                    logger.info(f"Dibujos vectoriales encontrados en página {page_num + 1}: {len(drawings)} elementos")
                    pdf_document.close()
                    return True
                
                # Verificar contenido gráfico adicional mediante análisis de contenido
                # Buscar operadores de dibujo en el contenido de la página
                page_content = page.get_text("dict")
                if page_content and "blocks" in page_content:
                    for block in page_content["blocks"]:
                        # Verificar si hay bloques que no son texto (pueden ser gráficos)
                        if "type" in block and block["type"] == 1:  # Tipo 1 = imagen/gráfico
                            logger.info(f"Contenido gráfico encontrado en página {page_num + 1}")
                            pdf_document.close()
                            return True
            
            pdf_document.close()
            return False
            
        except Exception as e:
            logger.error(f"Error al detectar imágenes/dibujos: {str(e)}")
            return False
