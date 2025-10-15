*** Comments ***
Esta suite de pruebas automatizadas tiene como objetivo validar el manejo de dictámenes tipo 2 en el sistema.

Etapas del flujo:
1. **Generación de dictámenes y evidencia:**
    - Se genera un dictamen tipo 2 y se asocia la evidencia correspondiente.
2. **Carga de dictámenes y evidencia en SFTP interno:**
    - Verifica que los archivos generados se transfieran correctamente a las carpetas
    específicas del servidor interno (GROOT).
3. **Inicio de sesión:**
    - Garantiza que el sistema permita acceder a los usuarios con credenciales válidas.
4. **Búsqueda y verificación de reclamos:**
    - Valida que el reclamo sea accesible en el sistema y que su estado coincida con
    el esperado tras los procesos realizados, incluyendo la validación de detalles del dictamen.

Dependencias de los recursos:
- `Login_Page.robot`: Contiene las palabras clave necesarias para gestionar el acceso al sistema.
- `Sftp.robot`: Proporciona las palabras clave para realizar la transferencia de archivos hacia el servidor SFTP.


*** Settings ***
Documentation       Suite de pruebas para validar la
...                 creacion y carga del dictamen tipo 2,
...                 con su respectivo documento de evidencia,
...                 ademas de validar el cambvio de estado
...                 del reclamo.

Resource            ../src/pages/Login_Page.resource
Resource            ../src/sftp/Sftp.robot

Suite Teardown      KW Cerrar El Navegador


*** Test Cases ***
TC_Crear Nuevo Dictamen
    [Documentation]    Verifica la creación de un dictamen tipo 2
    KW Generar XML    ${DICTAMEN_2}

TC_Cargar Evidencia
    [Documentation]    Verifica que el archivo de evidencia se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar Evidencia    ${DICTAMEN_2}

TC_Cargar Dictamen 2 A Carpeta Interna Groot
    [Documentation]    Verifica que el dictamen tipo 2 se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar XML En SFTP Interno    ${DICTAMEN_2}    ${INBOX_DICTAMEN}    ${DONE_DICTAMEN}

TC_Iniciar Sesion Exitoso
    [Documentation]    Verifica que el usuario puede iniciar sesión con credenciales válidas.
    KW Login

TC_Buscar Y Verificar Reclamo
    [Documentation]    Busca un reclamo específico y verifica su estado.
    KW Buscar Reclamo
    KW Verificar Reclamo
    KW Verificar Estado    ${DICTAMINADO_SOL_PARCIAL}
    KW Verificar Detalles Dictamen    ${ACC_RES_PEND_RES}
