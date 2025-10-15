*** Settings ***
Documentation       Archivo para realizar la carga y verificacion
...                 de archivox XML en la casilla SFTP    de GROOT.

Library             OperatingSystem
Library             SSHLibrary
Library             ../libraries/Genera_XML.py
Resource            ../resources/Database.robot
Resource            ../resources/Asserts.robot


*** Keywords ***
KW Generar XML
    [Documentation]    Genera un archivo XML basado en el tipo proporcionado y
    ...    verifica la existencia del archivo XML en la ruta especificada.
    [Arguments]    ${TIPO_XML}
    ${ruta_archivo}=    Crear Archivo XML    ${TIPO_XML}
    Log To Console    El archivo se ha generado en la ruta ${ruta_archivo}
    ASRT XML Deberia Existir En Local    ${ruta_archivo}
    Sleep    2s

KW Cargar Evidencia
    [Documentation]    Carga un archivo de evidencia a SFTP GROOT interno y verifica la existencia del archivo.
    [Arguments]    ${TIPO_XML}
    ${ruta_evidencia}    ${nombre_evidencia}=    Obtener Datos Evidencia    ${TIPO_XML}
    KW Conectar SFTP
    ASRT XML Deberia Existir En Local    ${ruta_evidencia}
    Put File    ${ruta_evidencia}    ${ADJUNTOS_TEMP}
    ASRT XML Deberia Existir En Remoto    ${ADJUNTOS_TEMP}    ${nombre_evidencia}
    KW Cerrar SFTP

KW Cargar XML En SFTP Interno
    [Documentation]    Carga un archivo XML a SFTP GROOT interno y verifica la existencia del archivo.
    [Arguments]    ${TIPO_XML}    ${CASILLA_INBOX}    ${CASILLA_DONE}
    ${ruta_archivo}    ${nombre_archivo}=    Obtener Datos Archivo    ${TIPO_XML}
    Log To Console    ${ruta_archivo}
    KW Conectar SFTP
    ASRT XML Deberia Existir En Local    ${ruta_archivo}
    Put File    ${ruta_archivo}    ${CASILLA_INBOX}
    ASRT XML Deberia Existir En Remoto    ${CASILLA_INBOX}    ${nombre_archivo}
    ASRT XML Deberia Existir En Remoto    ${CASILLA_DONE}    ${nombre_archivo}
    KW Cerrar SFTP
