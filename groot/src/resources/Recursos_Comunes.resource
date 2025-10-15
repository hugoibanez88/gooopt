*** Settings ***
Documentation       Este archivo define configuraciones, variables y keywords para automatizar
...                 el acceso a la plataforma WQAGroot, gestionando el navegador, ingreso de credenciales,
...                 interacción con la UI, verificación de archivos locales, y conexión SFTP.

Library             DateTime
Library             OperatingSystem
Library             String
Library             SSHLibrary
Library             SeleniumLibrary
Library             ../libraries/Genera_XML.py
Resource            ../resources/Selectores.resource
Resource            ../resources/Constantes.resource
Resource            ../resources/Database.robot


*** Variables ***
${URL}                  https://wqagroot.portalafp.cl/#/login
${CHROME}               chrome
${FIREFOX}              firefox
${EDGE}                 edge
${HEADLESS_CHROME}      headlesschrome
${HEADLESS_FIREFOX}     headlessfirefox
${TIMEOUT}              10
${CONTADOR}             0
&{AFP_CREDENTIALS}      AFP CAPITAL S.A=${CAPITAL},${CAPITAL_USER},${CAPITAL_PASS}
...                     AFP HABITAT S.A=${HABITAT},${HABITAT_USER},${HABITAT_PASS}
...                     AFP PROVIDA S.A=${PROVIDA},${PROVIDA_USER},${PROVIDA_PASS}
...                     AFP CUPRUM S.A=${CUPRUM},${CUPRUM_USER},${CUPRUM_PASS}
...                     AFP MODELO S.A=${MODELO},${MODELO_USER},${MODELO_PASS}
...                     AFP PLAN VITAL S.A=${PLAN_VITAL},${PLAN_VITAL_USER},${PLAN_VITAL_PASS}
...                     AFP UNO S.A=${UNO},${UNO_USER},${UNO_PASS}


*** Keywords ***
KW Abrir El Navegador
    [Documentation]    Abre el navegador en la URL especificada, maximiza la ventana
    ...    y establece un tiempo de espera predeterminado para las acciones
    Open Browser    ${URL}    ${FIREFOX}
    Maximize Browser Window
    Set Selenium Timeout    ${TIMEOUT}

KW Cerrar El Navegador
    [Documentation]    Espera 2 segundos y cierra el navegador
    Sleep    2s
    Close Browser

KW Ingresar Usuario
    [Documentation]    Permite ingresar el nombre de usuario en el campo correspondiente.
    ...    Espera hasta que el campo sea visible antes de introducir el texto proporcionado como argumento.
    [Arguments]    ${USER}
    Wait Until Element Is Visible    ${USERNAME_FIELD}    timeout=10s
    Input Text    ${USERNAME_FIELD}    ${USER}

KW Ingresar Contrasena
    [Documentation]    Permite ingresar la contraseña en el campo correspondiente.
    ...    Espera hasta que el campo sea visible antes de introducir el texto proporcionado como argumento.
    [Arguments]    ${PASS}
    Wait Until Element Is Visible    ${PASSWORD_FIELD}    timeout=10s
    Input Text    ${PASSWORD_FIELD}    ${PASS}

KW Ingresar Texto
    [Documentation]    Ingresa el texto especificado en el campo indicado.
    ...    Registra en consola la acción realizada, espera a que el campo sea visible
    ...    y luego introduce el texto.
    [Arguments]    ${CAMPO}    ${TEXTO}
    Log To Console    Escribiendo ${TEXTO} en ${CAMPO}
    Wait Until Element Is Visible    ${CAMPO}    timeout=10s
    Input Text    ${CAMPO}    ${TEXTO}

KW Click
    [Documentation]    Realiza un clic en el elemento especificado.
    ...    Espera a que el elemento sea visible antes de ejecutar la acción.
    [Arguments]    ${SELECTOR}
    Wait Until Element Is Visible    ${SELECTOR}    timeout=10s
    Click Element    ${SELECTOR}

KW Verificar Archivo En Local
    [Documentation]    Verifica si un archivo existe en la ruta local especificada.
    ...    Devuelve un valor booleano indicando si el archivo está presente (True) o no (False).
    [Arguments]    ${path}
    ${existe}=    Evaluate    os.path.exists('${path}')    modules=os
    RETURN    ${existe}

KW Tomar Captura De Pantalla
    [Documentation]    Captura una captura de pantalla de la página actual y la guarda
    ...    con un nombre basado en el título proporcionado y la fecha/hora actual.
    [Arguments]    ${titulo}
    ${contador}=    Set Variable If    '${CONTADOR}' == ''    0    ${CONTADOR}
    ${contador}=    Evaluate    ${contador} + 1
    Set Global Variable    ${CONTADOR}    ${contador}
    ${ahora}=    Get Current Date    result_format=%Y-%m-%d_%H-%M-%S
    ${nombre_archivo}=    Set Variable    ${CONTADOR}.${titulo}_${ahora}.png
    Capture Page Screenshot    ${nombre_archivo}

KW Obtener Credenciales
    [Documentation]    Obtiene las credenciales de acceso desde un archivo JSON y un diccionario,
    ...    devolviendo el nombre de la AFP, el usuario y la contraseña asociados.
    ${datos}=    Obtener Datos JSON
    ${nombre_afp_reg}=    Set Variable    ${datos}[afp_regularizadora][nombre]
    ${credenciales}=    Get From Dictionary    dictionary=&{AFP_CREDENTIALS}    key=${nombre_afp_reg}
    @{credenciales_list}=    Split String    ${credenciales}    ,
    ${afp_nombre}=    Set Variable    ${credenciales_list}[0]
    ${usuario}=    Set Variable    ${credenciales_list}[1]
    ${password}=    Set Variable    ${credenciales_list}[2]
    RETURN    ${afp_nombre}    ${usuario}    ${password}

KW Conectar SFTP
    [Documentation]    Establece una conexión SFTP utilizando la IP, puerto,
    ...    usuario y contraseña especificados, y luego realiza el login en el servidor SFTP.
    Open Connection    ${GROOT_SFTP_IP}    ${GROOT_SFTP_PORT}
    Login    ${GROOT_SFTP_USER}    ${GROOT_SFTP_PASS}

KW Cerrar SFTP
    [Documentation]    Cierra la conexión SFTP establecida previamente.
    Close Connection
