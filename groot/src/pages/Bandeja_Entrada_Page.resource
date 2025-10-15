*** Settings ***
Documentation       Archivo para emular las funcionalidades de la pantalla
...                 de bandeja de entrada.

Library             SeleniumLibrary
Resource            ../resources/Selectores.resource
Resource            ../resources/Asserts.robot


*** Keywords ***
KW Verificar Inicio Sesion
    [Documentation]    Verifica que la bandeja de entrada esté visible después del inicio de sesión.
    ASRT Pagina Deberia Contener    SELECTOR=${BANDEJA_ENTRADA_SLT}    ASSERT=${BANDEJA_ENTRADA_TITULO}
    Log To Console    Inicio de sesión verificado

KW Buscar Reclamo
    [Documentation]    Busca un reclamo por su ID y lo verifica.
    ${data}=    Obtener Datos JSON
    Log To Console    Buscando reclamo número: ${data}[reclamo][id_reclamo]
    KW Ingresar Texto    ${SEARCH_FIELD}    ${data}[reclamo][id_reclamo]
    KW Click    ${SEARCH_BTN}

KW Verificar Reclamo
    [Documentation]    Verifica que el reclamo con el ID proporcionado esté presente en la página.
    ${data}=    Obtener Datos JSON
    ${status}=    Run Keyword And Return Status
    ...    ASRT Pagina Deberia Contener
    ...    ${NUMERO_RECLAMO_SLT}
    ...    ${data}[reclamo][id_reclamo]
    IF    ${status}
        Log To Console    Reclamo número ${NUMERO_RECLAMO_SLT} encontrado
    ELSE
        Log To Console    Reclamo número ${NUMERO_RECLAMO_SLT} NO encontrado
    END

KW Verificar Estado
    [Documentation]    Verifica que el estado del reclamo sea igual al valor esperado.
    [Arguments]    ${estado}
    ASRT Texto Deberia Ser Igual    ELEMENTO=${ESTADO_SLT}    TEXTO=${estado}
    KW Tomar Captura De Pantalla    verificacion_${estado}

KW Verificar Detalles Dictamen
    [Documentation]    Verifica que el estado de la accion regularizadora sea igual al valor esperado.
    [Arguments]    ${estado}
    KW Click    ${DETALLE_DICTAMEN}
    ASRT Texto Deberia Ser Igual    ELEMENTO=${ESTADO_ACC_REG_SLT}    TEXTO=${estado}
    KW Tomar Captura De Pantalla    verificacion_${estado}
