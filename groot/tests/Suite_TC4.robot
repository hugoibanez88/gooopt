*** Comments ***
Esta suite de pruebas automatizadas tiene como objetivo validar el manejo de dictámenes tipo 3 en el sistema.

Etapas del flujo:
1. **Generación del dictamen tipo 3:**
    - Crea un dictamen tipo 3 con los datos necesarios para la evaluación.
2. **Carga del dictamen al servidor SFTP (GROOT):**
    - Verifica la transferencia correcta del dictamen a la carpeta interna específica en el servidor.
3. **Inicio de sesión:**
    - Garantiza el acceso al sistema con credenciales válidas.
4. **Búsqueda y verificación de reclamos:**
    - Valida que el reclamo sea accesible en el sistema y que su estado coincida con el esperado
    tras los procesos realizados, incluyendo la validación de detalles del dictamen.

### Dependencias de los recursos:
- **`Login_Page.robot`:** Proporciona las palabras clave necesarias para gestionar las operaciones de inicio de sesión.
- **`Sftp.robot`:** Contiene las palabras clave para realizar la transferencia de dictámenes al servidor interno.


*** Settings ***
Documentation       Suite de pruebas encargada de
...                 la creacion y carga del dictamen tipo 3,
...                 ademas de la validacion del cambio de
...                 estado del reclamo y su finalizacion.

Resource            ../src/pages/Login_Page.resource
Resource            ../src/sftp/Sftp.robot

Suite Teardown      KW Cerrar El Navegador


*** Test Cases ***
TC_Crear Nuevo Dictamen
    [Documentation]    Verifica la creación de un dictamen tipo 3
    KW Generar XML    ${DICTAMEN_3}

TC_Cargar Dictamen 3 A Carpeta Interna Groot
    [Documentation]    Verifica que el dictamen tipo 2 se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar XML En SFTP Interno    ${DICTAMEN_3}    ${INBOX_DICTAMEN}    ${DONE_DICTAMEN}

TC_Iniciar Sesion Exitoso
    [Documentation]    Verifica que el usuario puede iniciar sesión con credenciales válidas.
    KW Login

TC_Buscar Y Verificar Reclamo
    [Documentation]    Busca un reclamo específico y verifica su estado.
    KW Buscar Reclamo
    KW Verificar Reclamo
    KW Verificar Estado    ${FINALIZADO}
    KW Verificar Detalles Dictamen    ${AC_RES_ACEPTADA}
