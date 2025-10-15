*** Comments ***
Esta suite de pruebas automatizadas verifica el flujo completo de manejo de reclamos en el sistema.
Incluye las siguientes etapas:
1. Preparación del entorno:
    - Configuración inicial, incluyendo limpieza de datos y obtención de información relevante desde la base de datos.
2. Creación y carga de reclamos:
    - Generación de un XML para un nuevo reclamo y su transferencia a una carpeta de SFTP específica.
3. Validación de inicio de sesión:
    - Verificación de credenciales y acceso exitoso al sistema.
4. Búsqueda y validación del reclamo:
    - Confirmación de que el reclamo creado es accesible y tiene el estado esperado en el sistema.

Dependencias:
- `Login_Page.robot`: Contiene palabras clave relacionadas con el inicio de sesión.
- `Sftp.robot`: Contiene palabras clave para la gestión de archivos en SFTP.

El flujo incluye integraciones con un servidor SQL para obtener datos de prueba y
asegura que el entorno esté correctamente preparado antes de la ejecución de las pruebas.


*** Settings ***
Documentation       Esta suite de pruebas se encarga de verificar el funcionamiento
...                 del sistema de gestión de reclamos. Incluye pruebas para
...                 crear, buscar y verificar reclamos, asegurando que todas
...                 las funcionalidades estén operativas.

Resource            ../src/pages/Login_Page.resource
Resource            ../src/sftp/Sftp.robot

Suite Setup         Preparar El Entorno    ${HABITAT}    ${CAPITAL}
Suite Teardown      KW Cerrar El Navegador


*** Test Cases ***
TC_Crear Nuevo Reclamo
    [Documentation]    Verifica la creación de un nuevo reclamo para la AFP especificada.
    KW Generar XML    ${RECLAMO}

TC_Cargar Reclamo A Carpeta Interna Groot
    [Documentation]    Verifica que un reclamo se cargue correctamente en la carpeta interna de SFTP GROOT.
    KW Cargar XML En SFTP Interno    ${RECLAMO}    ${INBOX_RECLAMO}    ${DONE_RECLAMO}

TC_Iniciar Sesion Exitoso
    [Documentation]    Verifica que el usuario puede iniciar sesión con credenciales válidas.
    KW Login

TC_Buscar Y Verificar Reclamo
    [Documentation]    Busca un reclamo específico y verifica su estado.
    KW Buscar Reclamo
    KW Verificar Reclamo
    KW Verificar Estado    ${PENDIENTE_DICTAMINACION}


*** Keywords ***
Preparar El Entorno
    [Documentation]    Crea o prepara el archivo JSON para la obtención de la data utilizada en el flujo
    [Arguments]    ${REG}    ${REL}
    Preparar JSON
    Obtener Datos Necesarios    ${REG}    ${REL}

Obtener Datos Necesarios
    [Documentation]    Obtiene los datos de las AFP Regularizadora y AFP Relacionada desde la base de datos
    [Arguments]    ${REG}    ${REL}
    Conectar A SQL Server
    Log    Obteniendo datos necesarios para el flujo completo
    Obtener Data AFP Reg Y AFP Rel    AFP_REG=${REG}    AFP_REL=${REL}
    Desconectar De SQL Server
