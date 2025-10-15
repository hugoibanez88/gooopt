import os
from xml.etree.ElementTree import Element, SubElement
from robot.api.deco import keyword
import json
import Utils
from Utils import *
import unicodedata

XMLNS_XSD = 'http://www.w3.org/2001/XMLSchema'
XMLNS_XSI = 'http://www.w3.org/2001/XMLSchema-instance'

archivo_json = Utils.obtener_archivo_json()

afp_reg = None
afp_rel = None
reclamo_id = None
datos = None

def obtener_data_json():
    """ Trae la data del json"""
    with open(archivo_json, 'r') as file:
        datos = json.load(file)
    print('Obteniendo datos del archivo JSON')
    return datos

def actualizar_variables_globales():
    global afp_reg, afp_rel, reclamo_id, datos
    datos = obtener_data_json()
    afp_reg = datos['afp_regularizadora']
    afp_rel = datos['afp_relacionada']
    reclamo_id = datos['reclamo']


### METODOS AUXILIARES ###
def generar_encabezado(root,tipo_xml, afpRut = None, afpDv = None, afpCodigo = None):
    """Metodo para generar el encabezado del XML segun tipo de carga"""
    fecha = Utils.obtener_fecha()
    encabezado = SubElement(root, 'Encabezado')
    if tipo_xml == TipoXML.RECLAMO.value:
        rut_afp = SubElement(encabezado, 'RutAfp')
        SubElement(rut_afp, 'numero').text = str(afpRut)
        SubElement(rut_afp, 'dv').text = str(afpDv)
        SubElement(encabezado, 'Periodo').text = Utils.obtener_periodo()
        SubElement(encabezado, 'TotalReclamos').text = '1'
    elif tipo_xml == TipoXML.CONSULTA.value:
        SubElement(encabezado, 'CodigoAFP').text = str(afpCodigo)
        SubElement(encabezado, 'TipoProceso').text = '1'
        SubElement(encabezado, 'FechaArchivo').text = fecha
        SubElement(encabezado, 'TotalConsultas').text = '1'
    elif tipo_xml == TipoXML.DICTAMEN.value:
        SubElement(encabezado, 'CodigoAFP').text = str(afpCodigo)
        SubElement(encabezado, 'FechaArchivo').text = fecha
        SubElement(encabezado, 'TotalDictamenes').text = '1'
    return encabezado

def generar_root(tipo_xml):
    """ Metodo para generar el root del XML según tipo de carga"""
    tipos_informe = {
        "reclamo": "InformeReclamos",
        "consulta": "InformeConsultas",
        "dictamen": "InformeDictamenes"
    }
    root = Element(tipos_informe.get(tipo_xml))
    if tipo_xml == TipoXML.RECLAMO.value or tipo_xml == TipoXML.DICTAMEN.value:
        root.set('xmlns:xsd', XMLNS_XSD)
        root.set('xmlns:xsi', XMLNS_XSI)
    return root


def actualizar_json(dictionary, seccion):
    """ Metodo para actualizar la data del JSON por seccion"""
    with open(archivo_json, 'r') as file:
        json_dict = json.load(file)
    
    json_dict[seccion] = dictionary
    
    with open(archivo_json, 'w') as file:
        json.dump(json_dict, file, indent=4)

def formatear_ruta(ruta):
    """ Metodo para formatear las rutas utilizando slash regular"""
    return str(ruta).replace("\\", "/")

@keyword("Formatear String")
def normalizar_texto(input):
    """Normaliza una cadena eliminando acentos, espacios extra y convirtiendo todo a minúsculas."""
    resultado = "".join(
        c for c in unicodedata.normalize("NFD", input.strip().lower())
        if unicodedata.category(c) != "Mn"
    )
    return resultado

@keyword("Obtener Datos Evidencia")
def obtener_datos_evidencia(tipo_archivo):
    actualizar_variables_globales()
    try:
        tipo_archivo = tipo_archivo.strip().upper()
        acciones = {
            "DICTAMEN TIPO 1": (datos['datos_dictamen_1']['ruta_evidencia'], datos['datos_dictamen_1']['nombre_evidencia']),
            "DICTAMEN TIPO 2": (datos['datos_dictamen_2']['ruta_evidencia'], datos['datos_dictamen_2']['nombre_evidencia']),
        }
        if tipo_archivo in acciones:
            ruta, nombre = acciones[tipo_archivo]
            return ruta, nombre
        else:
            raise ValueError(f"El tipo de archivo '{tipo_archivo}' no es válido.")
    except KeyError as e:
        print(f"Error: Falta una clave en los datos. Detalles: {e}")
    except ValueError as e:
        print(f"Error: {e}")
    except Exception as e:
        print(f"Error inesperado: {e}")

@keyword("Obtener Datos Archivo")
def obtener_datos_archivo(tipo_archivo):
    actualizar_variables_globales()
    try:
        acciones = {
            "RECLAMO": (datos['datos_reclamo']['ruta'], datos['datos_reclamo']['nombre']),
            "DICTAMEN TIPO 1": (datos['datos_dictamen_1']['ruta'], datos['datos_dictamen_1']['nombre']),
            "DICTAMEN TIPO 2": (datos['datos_dictamen_2']['ruta'], datos['datos_dictamen_2']['nombre']),
            "DICTAMEN TIPO 3": (datos['datos_dictamen_3']['ruta'], datos['datos_dictamen_3']['nombre'])
        }
        if tipo_archivo in acciones:
            ruta, nombre = acciones[tipo_archivo]
            return ruta, nombre
        else:
            raise ValueError(f"El tipo de archivo '{tipo_archivo}' no es válido.")
    except KeyError as e:
        print(f"Error: Falta una clave en los datos. Detalles: {e}")
    except ValueError as e:
        print(f"Error: {e}")
    except Exception as e:
        print(f"Error inesperado: {e}")


### METODOS PRINCIPALES DE CREACION DE XML ###
@keyword("Crear Archivo XML")
def crear_archivo_xml(tipo_archivo):
    actualizar_variables_globales()
    """Crea un archivo XML basado en el tipo especificado y devuelve la ruta del archivo creado."""
    try:
        tipo_archivo = tipo_archivo.strip().upper()
        acciones = {
            "RECLAMO": crear_reclamo_xml,
            "DICTAMEN TIPO 1": crear_dictamen_T1,
            "DICTAMEN TIPO 2": crear_dictamen_T2,
            "DICTAMEN TIPO 3": crear_dictamen_T3
        }

        if tipo_archivo in acciones:
            metodo = acciones[tipo_archivo]
            ruta = metodo()
            return ruta
        else:
            raise ValueError(f"El tipo de archivo '{tipo_archivo}' no es válido.")
    
    except ValueError as e:
        print(f"Error: {e}")
    except Exception as e:
        print(f"Error inesperado: {e}")

def crear_reclamo_xml():
    "Metodo para generar un XML  de Reclamo"
    ruta_reclamo = Utils.obtener_directorio(TipoXML.RECLAMO.value)
    nombre_reclamo = Utils.obtener_nombre(TipoXML.RECLAMO.value, afp_reg['codigo'])
    idReclamo = reclamo_id['id_reclamo']
    root = generar_root(TipoXML.RECLAMO.value)
    generar_encabezado(root, TipoXML.RECLAMO.value, afp_reg['rut'], afp_reg['dv'])

    reclamos = SubElement(root, 'Reclamos')
    reclamo = SubElement(reclamos, 'Reclamo')
    reclamo.set('identificadorreclamo', idReclamo)

    SubElement(reclamo, 'MedioPresentacionReclamo').text = 'AFP'
    SubElement(reclamo, 'FechaComprobanteRecepcion').text = Utils.obtener_fecha()
    SubElement(reclamo, 'NumeroReclamoOriginal').text = idReclamo
    SubElement(reclamo, 'OficinaReceptora').text = 'Agencia'

    nombre_reclamante = SubElement(reclamo, 'NombreReclamante')
    persona_juridica = SubElement(nombre_reclamante, 'PersonaJuridica')
    SubElement(persona_juridica, 'razonSocial').text = Utils.procesar_nombre_afp(afp_reg['nombre'], True, True)
    SubElement(persona_juridica, 'nombreFantasia').text = Utils.procesar_nombre_afp(afp_reg['nombre'], False, True)

    rut_reclamante = SubElement(reclamo, 'RutReclamante')
    SubElement(rut_reclamante, 'numero').text = str(afp_reg['rut'])
    SubElement(rut_reclamante, 'dv').text = str(afp_reg['dv'])

    SubElement(reclamo, 'TipoReclamante').text = 'No Afiliado Pensiones'
    SubElement(reclamo, 'OrigenReclamo').text = 'Autosuscripcion'
    SubElement(reclamo, 'MateriaReclamada').text = 'ID'

    nomina = SubElement(reclamo, 'NominaInvolucrados')
    nombre_involucrado_elem = SubElement(nomina, 'NombreInvolucrado')
    SubElement(nombre_involucrado_elem, 'nombres').text = 'Juan'
    SubElement(nombre_involucrado_elem, 'apPaterno').text = 'Perez'
    SubElement(nombre_involucrado_elem, 'apMaterno').text = 'Perez'

    rut_involucrado = SubElement(nomina, 'RutInvolucrado')
    SubElement(rut_involucrado, 'numero').text = str('12312348')
    SubElement(rut_involucrado, 'dv').text = str('4')

    SubElement(nomina, 'TipoInvolucrado').text = 'Activo'
    SubElement(reclamo, 'EstadoReclamo').text = 'Pendiente Dictaminacion'

    reclamo_xml = Utils.prettify(root)

    os.makedirs(ruta_reclamo, exist_ok=True)

    ruta_archivo = os.path.join(ruta_reclamo, nombre_reclamo)

    with open(ruta_archivo, "w", encoding="utf-8",) as file:
        file.write(reclamo_xml)
    
    data_reclamo = {
        "nombre": nombre_reclamo,
        "ruta":  formatear_ruta(ruta_archivo)
    }
    actualizar_json(data_reclamo, "datos_reclamo")
    return data_reclamo["ruta"]


def crear_dictamen_T1():
    """Metodo para generar un XML de Dictamen Tipo 1"""
    ruta = Utils.obtener_directorio(TipoXML.DICTAMEN.value)
    nombre_dictamen1 = Utils.obtener_nombre(TipoXML.DICTAMEN.value, afp_reg['codigo'])
    evidencia, ruta_evidencia = Utils.obtener_archivo_evidencia(TipoCarga.CARGA_TIPO_1.value, TipoArchivo.PDF.value, reclamo_id['id_reclamo'])
    root = generar_root(TipoXML.DICTAMEN.value)
    generar_encabezado(root, TipoXML.DICTAMEN.value, None, None, afp_reg['codigo'])

    dictamenes = SubElement(root, "Dictamenes")

    dictamen = SubElement(dictamenes, "Dictamen")
    SubElement(dictamen, "NumeroReclamoOriginal").text = reclamo_id['id_reclamo']
    SubElement(dictamen, "FechaEmision").text = Utils.obtener_fecha()

    nomina_involucrados = SubElement(dictamen, "NominaInvolucrados")
    involucrado = SubElement(nomina_involucrados, "Involucrado")

    nombre_involucrado = SubElement(involucrado, "NombreInvolucrado")
    SubElement(nombre_involucrado, "nombres").text = "Juan"
    SubElement(nombre_involucrado, "apPaterno").text = "Perez"
    SubElement(nombre_involucrado, "apMaterno").text = "Perez"

    rut_involucrado = SubElement(involucrado, "RutInvolucrado")
    SubElement(rut_involucrado, "numero").text = "12312348"
    SubElement(rut_involucrado, "dv").text = "4"

    SubElement(involucrado, "TipoInvolucrado").text = "Activo"

    SubElement(dictamen, "Estado").text = "DICDSP"

    documentos = SubElement(dictamen, "Documentos")
    documento = SubElement(documentos, "Documento")
    SubElement(documento, "nombre").text = str(evidencia)

    SubElement(dictamen, "TipoCarga").text = "01"

    acciones_regularizadoras = SubElement(dictamen, "AccionesRegularizadoras")
    emision_accion = SubElement(acciones_regularizadoras, "EmisionAccion")
    SubElement(emision_accion, "Codigo").text = "TRASAL"
    SubElement(emision_accion, "CodigoInterno").text = "1"

    entidades_relacionadas = SubElement(emision_accion, "EntidadesRelacionadas")
    SubElement(entidades_relacionadas, "CodigoAFPRelacionada").text = afp_rel['codigo']

    involucrados_accion = SubElement(emision_accion, "Involucrados")
    involucrado_accion = SubElement(involucrados_accion, "Involucrado")
    SubElement(involucrado_accion, "numero").text = "12312348"
    SubElement(involucrado_accion, "dv").text = "4"

    xml_dictamen_1 = Utils.prettify(root)
    os.makedirs(ruta, exist_ok=True)
    ruta_archivo = os.path.join(ruta, nombre_dictamen1)
    print(ruta_archivo)
    with open(ruta_archivo, "w", encoding="utf-8") as f:
        f.write(xml_dictamen_1)

    data_dictamen1 = {
        "nombre": nombre_dictamen1,
        "ruta":  formatear_ruta(ruta_archivo),
        "nombre_evidencia": evidencia,
        "ruta_evidencia": formatear_ruta(ruta_evidencia)
    }
    actualizar_json(data_dictamen1, "datos_dictamen_1")
    return data_dictamen1["ruta"]


def crear_dictamen_T2():
    directorio = Utils.obtener_directorio(TipoXML.DICTAMEN.value)
    nombre_archivo = Utils.obtener_nombre(TipoXML.DICTAMEN.value, afp_reg['codigo'])
    evidencia2, ruta_evidencia2 = Utils.obtener_archivo_evidencia(TipoCarga.CARGA_TIPO_2.value, TipoArchivo.PDF.value, reclamo_id['id_reclamo'])
    root = generar_root(TipoXML.DICTAMEN.value)
    generar_encabezado(root, TipoXML.DICTAMEN.value, None, None, afp_rel['codigo'])

    dictamenes = SubElement(root, "Dictamenes")

    dictamen = SubElement(dictamenes, "Dictamen")
    SubElement(dictamen, "NumeroReclamoOriginal").text = reclamo_id['id_reclamo']
    SubElement(dictamen, "FechaEmision").text = Utils.obtener_fecha()

    nomina_involucrados = SubElement(dictamen, "NominaInvolucrados")
    involucrado = SubElement(nomina_involucrados, "Involucrado")

    nombre_involucrado = SubElement(involucrado, "NombreInvolucrado")
    SubElement(nombre_involucrado, "nombres").text = "Juan"
    SubElement(nombre_involucrado, "apPaterno").text = "Perez"
    SubElement(nombre_involucrado, "apMaterno").text = "Perez"

    rut_involucrado = SubElement(involucrado, "RutInvolucrado")
    SubElement(rut_involucrado, "numero").text = "12312348"
    SubElement(rut_involucrado, "dv").text = "4"

    SubElement(involucrado, "TipoInvolucrado").text = "Activo"

    SubElement(dictamen, "Estado").text = "DICDSP"

    documentos = SubElement(dictamen, "Documentos")
    documento = SubElement(documentos, "Documento")
    SubElement(documento, "nombre").text = datos['datos_dictamen_1']['nombre_evidencia']

    SubElement(dictamen, "TipoCarga").text = "02"

    acciones_regularizadoras = SubElement(dictamen, "AccionesRegularizadoras")
    respuesta_accion = SubElement(acciones_regularizadoras, "RespuestaAccion")
    SubElement(respuesta_accion, "Codigo").text = "TRASAL"
    SubElement(respuesta_accion, "CodigoInterno").text = "1"
    SubElement(respuesta_accion, "Descripcion").text = "Prueba de automatización"

    involucrados = SubElement(respuesta_accion, "Involucrados")
    involucrado = SubElement(involucrados, "Involucrado")
    SubElement(involucrado, "numero").text = "12312348"
    SubElement(involucrado, "dv").text = "4"

    SubElement(respuesta_accion, "FechaEjecucion").text = Utils.obtener_fecha()
    SubElement(respuesta_accion, "EstadoRespuesta").text = "ACRPRE"

    documentos2 = SubElement(respuesta_accion, "Documentos")
    documento = SubElement(documentos2, "Documento")
    SubElement(documento, "nombre").text = str(evidencia2)

    xml_dictamen_1 = Utils.prettify(root)
    os.makedirs(directorio, exist_ok=True)
    ruta_archivo = os.path.join(directorio, nombre_archivo)

    with open(ruta_archivo, "w", encoding="utf-8") as f:
        f.write(xml_dictamen_1)

    data_dictamen2 = {
        "nombre": nombre_archivo,
        "ruta": formatear_ruta(ruta_archivo),
        "nombre_evidencia": evidencia2,
        "ruta_evidencia": formatear_ruta(ruta_evidencia2)
    }
    actualizar_json(data_dictamen2, "datos_dictamen_2")
    return data_dictamen2["ruta"]


def crear_dictamen_T3():
    directorio = Utils.obtener_directorio(TipoXML.DICTAMEN.value)
    nombre_archivo = Utils.obtener_nombre(TipoXML.DICTAMEN.value, afp_reg['codigo'])
    root = generar_root(TipoXML.DICTAMEN.value)
    generar_encabezado(root, TipoXML.DICTAMEN.value, None, None, afp_reg['codigo'])

    dictamenes = SubElement(root, "Dictamenes")

    dictamen = SubElement(dictamenes, "Dictamen")
    SubElement(dictamen, "NumeroReclamoOriginal").text = reclamo_id['id_reclamo']
    SubElement(dictamen, "FechaEmision").text = Utils.obtener_fecha()

    nomina_involucrados = SubElement(dictamen, "NominaInvolucrados")
    involucrado = SubElement(nomina_involucrados, "Involucrado")

    nombre_involucrado = SubElement(involucrado, "NombreInvolucrado")
    SubElement(nombre_involucrado, "nombres").text = "Juan"
    SubElement(nombre_involucrado, "apPaterno").text = "Perez"
    SubElement(nombre_involucrado, "apMaterno").text = "Perez"

    rut_involucrado = SubElement(involucrado, "RutInvolucrado")
    SubElement(rut_involucrado, "numero").text = "12312348"
    SubElement(rut_involucrado, "dv").text = "4"

    SubElement(involucrado, "TipoInvolucrado").text = "Activo"

    SubElement(dictamen, "Estado").text = "DICDST"

    documentos = SubElement(dictamen, "Documentos")
    documento = SubElement(documentos, "Documento")
    SubElement(documento, "nombre").text = datos['datos_dictamen_1']['nombre_evidencia']

    SubElement(dictamen, "TipoCarga").text = "03"

    acciones_regularizadoras = SubElement(dictamen, "AccionesRegularizadoras")
    resolucion_accion = SubElement(acciones_regularizadoras, "ResolucionAccion")
    SubElement(resolucion_accion, "Codigo").text = "TRASAL"
    entidades_relacionadas_resolucion = SubElement(resolucion_accion, "EntidadesRelacionadasResolucion")
    entidad_relacionada_resolucion = SubElement(entidades_relacionadas_resolucion, "EntidadRelacionadaResolucion")
    SubElement(entidad_relacionada_resolucion, "CodigoAFPRelacionada").text = afp_rel['codigo']
    SubElement(entidad_relacionada_resolucion, "EstadoAccionResolucion").text = "ACRACP"

    xml_dictamen_1 = Utils.prettify(root)
    os.makedirs(directorio, exist_ok=True)
    ruta_archivo = os.path.join(directorio, nombre_archivo)

    with open(ruta_archivo, "w", encoding="utf-8") as f:
        f.write(xml_dictamen_1)

    data_dictamen3 = {
        "nombre": nombre_archivo,
        "ruta": formatear_ruta(ruta_archivo),
    }
    actualizar_json(data_dictamen3, "datos_dictamen_3")
    return data_dictamen3["ruta"]


if __name__ == "__main__":
    pass