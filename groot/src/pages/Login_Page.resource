*** Settings ***
Documentation       Archivo para emular las funcionalidades de la pantalla
...                 de login.

Library             SeleniumLibrary
Resource            ../resources/Selectores.resource
Resource            ../resources/Asserts.robot
Resource            ../pages/Bandeja_Entrada_Page.resource


*** Keywords ***
KW Login
    [Documentation]    Inicia sesión con las credenciales proporcionadas.
    ${AFP}    ${USER}    ${PASS}=    KW Obtener Credenciales

    KW Abrir El Navegador
    KW Ingresar Usuario    ${USER}
    KW Ingresar Contrasena    ${PASS}
    KW Click    ${ENTER_BTN}
    ASRT Pagina Deberia Contener    ${BANDEJA_ENTRADA_SLT}    ${BANDEJA_ENTRADA_TITULO}
    KW Tomar Captura De Pantalla    login_existoso_${AFP}

KW Login Fallido
    [Documentation]    Intenta iniciar sesión con credenciales incorrectas y verifica el mensaje de error.
    KW Abrir El Navegador
    KW Ingresar Usuario    ${INCORRECT_USER}
    KW Ingresar Contrasena    ${INCORRECT_PASS}
    KW Click    ${ENTER_BTN}
    ASRT Pagina Deberia Contener    ${LOGIN_INCORRECTO_SLT}    ${ERROR_LOGIN}
    KW Tomar Captura De Pantalla    login_fallido
    Close Browser
