*** Comments ***
Esta suite de pruebas automatizadas tiene como objetivo validar el manejo de dictámenes tipo 1 en el sistema.

Etapas del flujo:
1. Creación de dictámenes y evidencia:
    - Se generan los archivos XML correspondientes a dictámenes tipo 1 y sus evidencias asociadas.
2. Carga en SFTP interno:
    - Verifica que los archivos (dictámenes y evidencias) se transfieran correctamente
    a las carpetas específicas del servidor SFTP interno (GROOT).
3. Inicio de sesión:
    - Valida el acceso exitoso al sistema utilizando credenciales válidas.
4. Búsqueda y verificación del estado del reclamo:
    - Valida que el reclamo sea accesible en el sistema y
    que su estado coincida con el esperado tras los procesos realizados.

Dependencias:
- `Login_Page.robot`: Contiene las palabras clave necesarias para manejar el flujo de inicio de sesión.
- `Sftp.robot`: Incluye las palabras clave para la carga de archivos en el servidor SFTP.


*** Settings ***
Documentation       Esta Suite de Pruebas se encarga de crear
...                 un dictamen tipo 1, cargarlo en casilla sftp,
...                 verificar su carga y cambio de estado del reclamo.

Resource            ../src/pages/Login_Page.resource
Resource            ../src/sftp/Sftp.robot

Suite Teardown      KW Cerrar El Navegador


*** Test Cases ***
TC_Crear Nuevo Dictamen
    [Documentation]    Verifica la creación de un dictamen tipo 1
    KW Generar XML    ${DICTAMEN_1}

TC_Cargar Evidencia
    [Documentation]    Verifica que el archivo de evidencia se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar Evidencia    ${DICTAMEN_1}

TC_Cargar Dictamen 1 A Carpeta Interna Groot
    [Documentation]    Verifica que el dictamen tipo 1 se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar XML En SFTP Interno    ${DICTAMEN_1}    ${INBOX_DICTAMEN}    ${DONE_DICTAMEN}

TC_Iniciar Sesion Exitoso
    [Documentation]    Verifica que el usuario puede iniciar sesión con credenciales válidas.
    KW Login

TC_Buscar Y Verificar Reclamo
    [Documentation]    Busca un reclamo específico y verifica su estado.
    KW Buscar Reclamo
    KW Verificar Reclamo
    KW Verificar Estado    ${DICTAMINADO_SOL_PARCIAL}
