import os
import re
from datetime import datetime
from enum import Enum
from xml.dom import minidom
from xml.etree.ElementTree import tostring
from robot.libraries.BuiltIn import BuiltIn
from robot.api.deco import keyword

class TipoXML(Enum):
    RECLAMO = 'reclamo'
    CONSULTA = 'consulta'
    DICTAMEN = 'dictamen'

class TipoArchivo(Enum):
    PDF = 'pdf'
    ZIP = 'zip'

class TipoCarga(Enum):
    CARGA_TIPO_1 = 'carga tipo 1'
    CARGA_TIPO_2 = 'carga tipo 2'


def obtener_archivo_json():
    ruta_proyecto = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../"))
    ruta_json = os.path.join(ruta_proyecto, "src", "data", "data.json")

    if not os.path.exists(ruta_json):
        print(f"Advertencia: El archivo JSON no existe en la ruta especificada: {ruta_json}")
        with open(ruta_json, 'w') as json_file:
            json_file.write("{}")
        print("Archivo JSON creado.")
    else:
        print(f"Archivo JSON encontrado: {ruta_json}")
    
    return ruta_json

def obtener_nombre(tipo_xml, afpCod):
    fecha_hora = obtener_fecha_hora()
    if tipo_xml == TipoXML.RECLAMO.value:
        return f'reclamo_{afpCod}_{fecha_hora}.xml'
    elif tipo_xml == TipoXML.CONSULTA.value:
        return f'consulta_{afpCod}_{fecha_hora}.xml'
    elif tipo_xml == TipoXML.DICTAMEN.value:
        return f'dictamen_{afpCod}_{fecha_hora}.xml'

def obtener_periodo():
    now = datetime.now()
    return now.strftime("%Y-%m")

def obtener_fecha():
    now = datetime.now()
    return now.strftime("%Y-%m-%d")

def obtener_fecha_hora():
    now = datetime.now()
    return now.strftime("%Y%m%d%H%M%S")

def procesar_nombre_afp(afpNombre, eliminar_primera=False, eliminar_ultima=True):
    partes = afpNombre.split()
    if eliminar_primera and len(partes) > 1:
        partes = partes[1:]
    if eliminar_ultima and len(partes) > 1:
        partes = partes[:-1]
    resultado = ' '.join(partes)
    return resultado.upper()

def obtener_directorio(tipo_xml):
    ruta_proyecto = os.path.dirname(os.path.abspath(__file__))
    ruta_padre = os.path.dirname(os.path.dirname(ruta_proyecto))

    ruta_test = os.path.join(ruta_padre, "tests")
    ruta_xml = os.path.join(ruta_test, "xml")

    rutas_tipo_xml = {
        "reclamo": "reclamos",
        "consulta": "consultas",
        "dictamen": "dictamenes"
    }
    subdirectorio = rutas_tipo_xml.get(tipo_xml)
    if subdirectorio:
        return os.path.join(ruta_xml, subdirectorio)
    raise ValueError(f"Tipo XML '{tipo_xml}' no es válido.")

def prettify(elem):
    rough_string = tostring(elem, 'utf-8')
    reparsed = minidom.parseString(rough_string)
    return reparsed.toprettyxml(indent="    ")

def obtener_archivo_evidencia(tipoCarga, tipoArchivo, idReclamo):
    try:
        ruta_proyecto = os.path.dirname(os.path.abspath(__file__))
        ruta_padre = os.path.dirname(os.path.dirname(ruta_proyecto))
        ruta_test = os.path.join(ruta_padre, "tests")
        ruta_archivo_evidencia = os.path.join(ruta_test, "archivos_evidencias")
        evidencia_folder_format = str(ruta_archivo_evidencia).replace("\\", "/")
        print(f'La ruta de evidencia es: {evidencia_folder_format}')

        regex = (r'^[A-Z]{2}[0-9]{8}\.' + ('zip$' if tipoArchivo == TipoArchivo.ZIP.value else 'pdf$') 
                    if tipoCarga == TipoCarga.CARGA_TIPO_1.value 
                    else r'^Evidencia_[A-Z]{2}[A-Z0-9]{8}\.' + ('zip$' if tipoArchivo == TipoArchivo.ZIP.value else 'pdf$'))
        print(f'El regex es: {regex}')
        regex_compilado = re.compile(regex)

        nombre_nuevo = None

        archivos = os.listdir(ruta_archivo_evidencia)
        print(f'Archivos encontrados en la ruta: {archivos}')

        for archivo in archivos:
            print(f'Comprobando el archivo: {archivo}')
            if regex_compilado.match(archivo):
                print(f'Match encontrado: {archivo}')
                archivo_encontrado = os.path.join(ruta_archivo_evidencia, archivo)
                print(f'Archivo encontrado: {archivo_encontrado}')

                nombre_nuevo = renombrar_archivo(tipoCarga, tipoArchivo, str(idReclamo))
                nueva_ruta = os.path.join(ruta_archivo_evidencia, nombre_nuevo)
                print(f'El nuevo nombre es: {nombre_nuevo}')

                if archivo_encontrado != nueva_ruta:
                    os.rename(archivo_encontrado, nueva_ruta)
                    print(f'Archivo renombrado a: {nueva_ruta}')

                break

        if nombre_nuevo is None:
            print("No se encontró ningún archivo que coincida con el patrón.")
        return nombre_nuevo, nueva_ruta

    except FileNotFoundError:
        print("La ruta de archivos de evidencia no existe.")
        return None
    except Exception as e:
        print(f"Ocurrió un error: {e}")
        return None

def renombrar_archivo(tipoCarga, tipoArchivo, idReclamo):
    sigla = idReclamo[:2]
    numero = idReclamo[2:]
    numero_relleno = numero.zfill(8)

    if tipoCarga == TipoCarga.CARGA_TIPO_1.value:
        return f"{sigla}{numero_relleno}.{tipoArchivo.lower()}"
    elif tipoCarga == TipoCarga.CARGA_TIPO_2.value:
        return f"Evidencia_{sigla}{numero_relleno}.{tipoArchivo.lower()}"
    else:
        raise ValueError("El tipo de archivo debe ser 'zip' o 'pdf'.")


@keyword('Es Web Driver Activo')
def es_webdriver_activo():
    try:
        selenium_library = BuiltIn().get_library_instance('SeleniumLibrary')
        browser = selenium_library.get_current_browser()
        # Verificación adicional del estado del navegador
        return browser.session_id is not None
    except RuntimeError as e:
        if "No browser is open" in str(e):
            return False
        raise
    except Exception as e:
        print(f"Error al verificar el estado del WebDriver: {str(e)}")
        return False


if __name__ == "__main__":
    pass

