*** Comments ***
# robocop: disable=I0328


*** Settings ***
Documentation       Archivo encargado de la conexión y gestión a la base de datos

Library             Collections
Library             OperatingSystem
Library             DatabaseLibrary
Library             JSONLibrary


*** Variables ***
${DB_HOST}                  172.25.161.51
${DB_PORT}                  1433
${DB_NAME}                  previred_groot
${DB_USER}                  app_groot
${DB_PASSWORD}              calidad

${JSON_FILE}                ${EXECDIR}\\src\\data\\data.json
${SECCION_AFP_REG}          afp_regularizadora
${SECCION_AFP_REL}          afp_relacionada
${SECCION_ID_RECLAMO}       reclamo
${SECCION_DATOS_RCLM}       datos_reclamo
${SECCION_DATOS_DTMN1}      datos_dictamen_1
${SECCION_DATOS_DTMN2}      datos_dictamen_2
${SECCION_DATOS_DTMN3}      datos_dictamen_3


*** Keywords ***
Conectar A SQL Server
    Connect To Database
    ...    pyodbc
    ...    dbName=${DB_NAME}
    ...    dbUsername=${DB_USER}
    ...    dbPassword=${DB_PASSWORD}
    ...    dbHost=${DB_HOST}
    ...    dbPort=${DB_PORT}

Desconectar De SQL Server
    Disconnect From Database

Guardar En JSON
    [Arguments]    ${dictionary}
    ${json_string}=    Evaluate    __import__('json').dumps(${dictionary}, indent=4)
    Create File    ${JSON_FILE}    ${json_string}

Actualizar JSON
    [Arguments]    ${dictionary}    ${seccion}
    ${json_content}=    OperatingSystem.Get File    ${JSON_FILE}
    ${json_dict}=    Evaluate    json.loads('''${json_content}''')    json
    Set To Dictionary    ${json_dict}    ${seccion}    ${dictionary}
    ${updated_json}=    Evaluate    json.dumps($json_dict, indent=4)    json
    Create File    ${JSON_FILE}    ${updated_json}

Obtener Datos JSON
    ${data}=    Load JSON From File    ${JSON_FILE}
    RETURN    ${data}

Preparar JSON
    ${datos_afp_regularizadora}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    codigo=${EMPTY}
    ...    rut=${EMPTY}
    ...    dv=${EMPTY}

    ${datos_afp_relacionada}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    codigo=${EMPTY}
    ...    rut=${EMPTY}
    ...    dv=${EMPTY}

    ${datos_reclamo}=    Create Dictionary
    ...    id_reclamo=${EMPTY}

    ${data_reclamo}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    ruta=${EMPTY}

    ${data_dictamen_1}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    ruta=${EMPTY}
    ...    nombre_evidencia=${EMPTY}
    ...    ruta_evidencia=${EMPTY}

    ${data_dictamen_2}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    ruta=${EMPTY}
    ...    nombre_evidencia=${EMPTY}
    ...    ruta_evidencia=${EMPTY}

    ${data_dictamen_3}=    Create Dictionary
    ...    nombre=${EMPTY}
    ...    ruta=${EMPTY}

    ${json_vacio}=    Create Dictionary
    ...    afp_regularizadora=${datos_afp_regularizadora}
    ...    afp_relacionada=${datos_afp_relacionada}
    ...    reclamo=${datos_reclamo}
    ...    datos_reclamo=${data_reclamo}
    ...    datos_dictamen_1=${data_dictamen_1}
    ...    datos_dictamen_2=${data_dictamen_2}
    ...    datos_dictamen_3=${data_dictamen_3}

    ${json_string}=    Evaluate    json.dumps($json_vacio, indent=4)    json
    Create File    ${JSON_FILE}    ${json_string}

Obtener Datos AFP
    [Arguments]    ${AFP}
    ${resultado}=    Query
    ...    SELECT e.ent_nombre, e.ent_codigo, e.ent_rut, e.ent_dv FROM entidades e WHERE ent_nombre LIKE '%${AFP}%'

    IF    ${resultado} == []    Fail    No results found for AFP: ${AFP}

    ${afp_datos}=    Create Dictionary
    ...    nombre=${resultado[0][0]}
    ...    codigo=${resultado[0][1]}
    ...    rut=${resultado[0][2]}
    ...    dv=${resultado[0][3]}

    RETURN    ${afp_datos}

Obtener Siguiente ID Reclamo
    [Arguments]    ${afp}
    ${query}=    Set Variable
    ...    SELECT TOP 1 LEFT(i.ing_id_afp, 2) + CAST(CAST(SUBSTRING(i.ing_id_afp, 3, LEN(i.ing_id_afp)) AS INT) + 1 AS VARCHAR(10)) AS next_ing_id_afp FROM entidades e JOIN ingresos i ON i.ent_id = e.ent_id WHERE ent_nombre LIKE '%${afp}%' ORDER BY CAST(SUBSTRING(i.ing_id_afp, 3, LEN(i.ing_id_afp)) AS INT) DESC
    ${result}=    Query    ${query}
    RETURN    ${result[0][0]}

Obtener Data AFP Reg Y AFP Rel
    [Arguments]    ${AFP_REG}    ${AFP_REL}
    ${afp_regularizadora}=    Obtener Datos AFP    ${AFP_REG}
    ${afp_relacionada}=    Obtener Datos AFP    ${AFP_REL}
    ${id_reclamo}=    Obtener Siguiente ID Reclamo    ${AFP_REG}

    ${reclamo}=    Create Dictionary
    ...    id_reclamo=${id_reclamo}

    Actualizar JSON    ${afp_regularizadora}    ${SECCION_AFP_REG}
    Actualizar JSON    ${afp_relacionada}    ${SECCION_AFP_REL}
    Actualizar JSON    ${reclamo}    ${SECCION_ID_RECLAMO}
