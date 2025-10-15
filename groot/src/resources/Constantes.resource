*** Settings ***
Documentation       Almacenamiento de variables utilizadas en los distintos flujos
# robocop: off=no-global-variable-W0929,replace-set-variable-with-var-I0327


*** Variables ***
# NAVEGADOR
${IS_BROWSER_CLOSED}            'TRUE'

# USUARIOS AFP
${CUPRUM_USER}                  cuprum_user@previred.com
${PROVIDA_USER}                 provida_user@previred.com
${HABITAT_USER}                 habitat_user@previred.com
${CAPITAL_USER}                 capital_user@previred.com
${PLAN_VITAL_USER}              planvital_user@previred.com
${UNO_USER}                     uno_user@previred.com
${MODELO_USER}                  modelo_user@previred.com
${SP_USER}                      sp_user@previred.com
${PREVIRED_USER}                previred_user@previred.com

# CONTRASENA AFP
${CUPRUM_PASS}                  GrootCuprum1
${PROVIDA_PASS}                 GrootProvida1
${HABITAT_PASS}                 GrootHabitat1
${CAPITAL_PASS}                 GrootCapital1
${PLAN_VITAL_PASS}              GrootPlanvital1
${UNO_PASS}                     GrootUno1
${MODELO_PASS}                  GrootModelo1
${SP_PASS}                      GrootSp1
${PREVIRED_PASS}                GrootPrevired1

# CREDENCIALES INCORRECTAS
${INCORRECT_USER}               14943424-0
${INCORRECT_PASS}               Grut2024

# CREDENCIALIES SFTP
${GROOT_SFTP_IP}                172.25.165.91
${GROOT_SFTP_PORT}              22
${GROOT_SFTP_USER}              groot_user
${GROOT_SFTP_PASS}              calidad

# AFP's
${CUPRUM}                       AFP CUPRUM S.A
${PROVIDA}                      AFP PROVIDA S.A
${HABITAT}                      AFP HABITAT S.A
${CAPITAL}                      AFP CAPITAL S.A
${PLAN_VITAL}                   AFP PLAN VITAL S.A
${UNO}                          AFP UNO S.A
${MODELO}                       AFP MODELO S.A

# TIPOS DE ARCHIVO XML
${RECLAMO}                      RECLAMO
${CONSULTA}                     CONSULTA
${DICTAMEN_1}                   DICTAMEN TIPO 1
${DICTAMEN_2}                   DICTAMEN TIPO 2
${DICTAMEN_3}                   DICTAMEN TIPO 3

# CARPETA INBOX - RUTAS CASILLAS CARPETA INTERNA GROOT
${INBOX_RECLAMO}                /previred_1/GROOT_OCP/XML/RECLAMO/INBOX
${INBOX_CONSULTA}               /previred_1/GROOT_OCP/XML/CONSULTA/INBOX
${INBOX_RESPUESTA}              /previred_1/GROOT_OCP/XML/RESPUESTA/INBOX
${INBOX_DICTAMEN}               /previred_1/GROOT_OCP/XML/DICTAMEN/INBOX

# CARPETA DONE - RUTAS CASILLAS CARPETA INTERNA GROOT
${DONE_RECLAMO}                 /previred_1/GROOT_OCP/XML/RECLAMO/DONE
${DONE_CONSULTA}                /previred_1/GROOT_OCP/XML/CONSULTA/DONE
${DONE_RESPUESTA}               /previred_1/GROOT_OCP/XML/RESPUESTA/DONE
${DONE_DICTAMEN}                /previred_1/GROOT_OCP/XML/DICTAMEN/DONE

# CARPETA DOCUMENTOS ADJUTNOS - RUTA CASILLA CARPETA INTERNA GROOT
${ADJUNTOS_TEMP}                /previred_1/GROOT_OCP/XML/ADJUNTOS_TEMP

# ESTADOS
${PENDIENTE_DICTAMINACION}      PENDIENTE DICTAMINACION
${DICTAMINADO_SOL_PARCIAL}      DICTAMINADO CON SOLUCION PARCIAL
${FINALIZADO}                   FINALIZADO
${ACC_RES_PEND_RES}             Accion respondida pendiente de resolucion
${AC_RES_ACEPTADA}              Accion respuesta aceptada
