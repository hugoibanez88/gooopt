# Suite de Pruebas Automatizadas para el Manejo del Flujo de Reclamos

## Descripción del Proyecto

Esta suite de pruebas automatizadas verifica el flujo completo de manejo de reclamos y dictámenes en el sistema. Cada conjunto de pruebas asegura la trazabilidad y la integridad de los datos procesados en el sistema, cubriendo desde la creación hasta la validación final de los elementos.

## Requisitos Previos

### Entorno de Desarrollo
- Acceso a la VPN
- Python instalado (versión recomendada: 3.8 o superior)

### Entorno de Desarrollo Recomendado: RobotCode
RobotCode es un plugin de Visual Studio Code que proporciona soporte para Robot Framework y mejora significativamente la experiencia de desarrollo.

#### Requisitos para RobotCode
- Python 3.8 o superior
- Robot Framework 4.1 o superior
- Visual Studio Code 1.86 o superior

#### Instalación de RobotCode
1. Abrir Visual Studio Code
2. Ir a la sección de extensiones
3. Buscar "RobotCode - Robot Framework Support"
4. Hacer clic en "Instalar"


## Instalación

1. Clonar el repositorio:
```bash
git clone [URL_DEL_REPOSITORIO]
cd [NOMBRE_DEL_REPOSITORIO]
```

2. Crear un entorno virtual (opcional pero recomendado):
```bash
python -m venv venv
En Windows: venv\Scripts\activate
```

3. Instalar dependencias:
```bash
pip install -r requirements.txt
```

## Ejecución de Pruebas

### Ejecución de una Suite Específica

Para ejecutar una suite de pruebas específica:

```bash
robot --outputdir results --suite "Suite_TC1" tests
```

### Ejecución de Múltiples Suites

Para ejecutar múltiples suites de pruebas:

```bash
robot --outputdir results --suite "Suite_TC1" --suite "Suite_TC2" --suite "Suite_TC3" --suite "Suite_TC4" tests
```

## Estructura del Proyecto

```
project_root/
│
├── results/
│   ├── webdriver.log
│   ├── log.html
│   ├── output.xml
│   ├── report.html
│   └── evidencias.jpg
│
├── src/
│   ├── data/
│   │   └── data.json
│   ├── libraries/
│   │   ├── __init__.py
│   │   ├── Genera_XML.py
│   │   └── Utils.py
│   ├── pages/
│   │   ├── Bandeja_Entrada_Page.robot
│   │   └── Login_Page.robot
│   ├── resources/
│   │   ├── Asserts.robot
│   │   ├── Constantes.resource
│   │   ├── Database.robot
│   │   ├── Recursos_Comunes.robot
│   │   └── Selectores.robot
│   └── sftp/
│       └── sftp.robot
│
├── tests/
│   ├── archivos_evidencias/
│   │   ├── Evidencia_XX12345678.pdf
│   │   ├── Evidencia_XX12345678.zip
│   │   ├── XX12345678.pdf
│   │   └── XX12345678.zip
│   ├── xml/
│   │   ├── dictamenes
│   │   │   ├── dictamen_1234_AAAAMMDDhhmmss.xml
│   │   │   └── ...
│   │   └── reclamos
│   │       ├── reclamo_1234_AAAAMMDDhhmmss.xml
│   │       └── ...
│   ├── __init__.robot
│   ├── Suite_TC1.robot
│   ├── Suite_TC2.robot
│   ├── Suite_TC3.robot
│   └── Suite_TC4.robot
│
├── venv/
│   └── ...
│
├── README.md
└── requirements.txt
```

## Configuración Adicional

- Asegúrate de tener configurada la VPN antes de ejecutar las pruebas
- Verifica las credenciales de acceso al sistema

## Resolución de Problemas

- Si encuentras errores de dependencias, actualiza pip: `pip install --upgrade pip`
- Verifica que todos los requerimientos estén correctamente instalados
- Comprueba la conectividad de red y acceso a la VPN