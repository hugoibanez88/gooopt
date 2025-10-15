*** Settings ***
Documentation       Este archivo contiene las definiciones de los selectores
...                 utilizados en los scripts de automatización. Su propósito es centralizar y organizar todos
...                 los identificadores de elementos de la interfaz de usuario, facilitando el mantenimiento
...                 y reutilización en los casos de prueba.


*** Variables ***
# Campos
${USERNAME_FIELD}           id:mat-input-0
${PASSWORD_FIELD}           id:mat-input-1
${SEARCH_FIELD}             //*[@id="mat-input-2"]

# Botones
${ENTER_BTN}
...                         xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/mat-sidenav-content/main/
...                         app-log-in/div/mat-card/div[3]/div/form/button
${SEARCH_BTN}               css:button.btn-morado.mat-stroked-button
${DETALLE_DICTAMEN}
...                         xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/mat-sidenav-content/main/
...                         app-bandeja-entrada/div[3]/table/tbody/tr/td[9]/div/span/i

# Localizadores para asserts
${BANDEJA_ENTRADA_SLT}
...                         xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/mat-sidenav-content/main/
...                         app-bandeja-entrada/mat-card-title/span
${LOGIN_INCORRECTO_SLT}     xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/
...                         mat-sidenav-content/main/app-alert/div
${NUMERO_RECLAMO_SLT}
...                         xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/mat-sidenav-content/main/
...                         app-bandeja-entrada/div[3]/table/tbody/tr[1]/td[1]
${ESTADO_SLT}
...                         xpath=/html/body/app-root/app-layout/div/div/mat-sidenav-container/mat-sidenav-content/main/
...                         app-bandeja-entrada/div[3]/table/tbody/tr/td[6]/mat-chip-list/div/div/mat-chip
${ESTADO_ACC_REG_SLT}       //*[@id="mat-dialog-0"]/app-detalle-dictamen/div/div[4]/div/table/tbody/tr[1]/td[3]
