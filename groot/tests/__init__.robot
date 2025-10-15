*** Settings ***
Documentation       Archivo init encargado de configurar
...               KW Cerrar El Navegadordor al finalizar el flujo.

Resource            ../src/resources/Recursos_Comunes.resource

Suite Teardown      KW Cerrar El Navegador
