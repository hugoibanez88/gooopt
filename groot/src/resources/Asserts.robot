*** Settings ***
Library     SeleniumLibrary
Library     SSHLibrary
Resource    ../resources/Recursos_Comunes.resource


*** Variables ***
${BANDEJA_ENTRADA_TITULO}       Bandeja de Entrada AFP REGULARIZADORA
${ERROR_LOGIN}                  Error inesperado consulte con el operador del sistema


*** Keywords ***
ASRT Pagina Deberia Contener
    [Documentation]    Verifica que la página contiene un texto esperado tras la visibilidad de un elemento específico
    [Arguments]    ${SELECTOR}    ${ASSERT}
    Wait Until Element Is Visible    ${SELECTOR}    timeout=10s
    Sleep    1s
    Page Should Contain    ${ASSERT}

ASRT Texto Deberia Ser Igual
    [Documentation]    Valida que el texto visible de un elemento sea exactamente igual al texto esperado
    [Arguments]    ${ELEMENTO}    ${TEXTO}
    Wait Until Element Is Visible    ${ELEMENTO}
    ${text}=    Get Text    ${ELEMENTO}
    ${SELECTOR}=    Formatear String    ${text}
    ${COMPARADOR}=    Formatear String    ${TEXTO}
    Should Be Equal    ${SELECTOR}    ${COMPARADOR}

ASRT XML Deberia Existir En Local
    [Documentation]    Verifica si el archivo XML correspondiente al reclamo existe.
    [Arguments]    ${ruta_reclamo}
    ${existe_archivo}=    KW Verificar Archivo En Local    path=${ruta_reclamo}
    Log    Ruta del archivo: ${ruta_reclamo}

    IF    ${existe_archivo}
        Log    El archivo XML existe localmente.
    ELSE
        Fail    El archivo XML no existe en la ruta local especificada.
    END
    RETURN    ${ruta_reclamo}

ASRT XML Deberia Existir En Remoto
    [Documentation]    Verifica la existencia de un archivo en el directorio remoto con un timeout.
    [Arguments]    ${RUTA_REMOTA}    ${archivo}    ${timeout}=60    ${interval}=5
    ${start_time}=    Get Time    epoch
    FOR    ${i}    IN RANGE    ${timeout}
        Sleep    ${interval}
        Log To Console    La ruta del archivo es: ${RUTA_REMOTA}
        ${lista}=    Execute Command    ls -l ${RUTA_REMOTA}    return_stdout=True
        TRY
            Should Contain    ${lista}    ${archivo}
            Log To Console    Archivo ${archivo} encontrado en ${RUTA_REMOTA}
            RETURN
        EXCEPT
            Log To Console    Archivo no encontrado, continuando búsqueda...
        END
        ${current_time}=    Get Time    epoch
        ${elapsed}=    Evaluate    ${current_time} - ${start_time}
        IF    ${elapsed} >= ${timeout}    BREAK
    END
    Log To Console    El archivo no fue encontrado en el tiempo especificado.
    Fail
    ...    El archivo ${archivo} no fue encontrado en ${RUTA_REMOTA} dentro del tiempo de espera de ${timeout} segundos.

