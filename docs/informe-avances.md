# Informe de avances del proyecto ContadorEngine

**Asignatura:** ____________________  
**Profesora:** ____________________  
**Integrantes:** ____________________  
**Fecha del informe:** 7 de diciembre de 2026  
**Versión declarada en el proyecto:** 1.0.5+6

## 1. Objetivo del proyecto

Desarrollar una aplicación para organizar la gestión de clientes, solicitudes de crédito, préstamos, cobros y capital de un pequeño negocio. El sistema busca facilitar el seguimiento de las operaciones y conservar información que permita consultar saldos, revisar decisiones y generar reportes.

## 2. Resumen del avance

Hasta esta etapa contamos con un prototipo local desarrollado en Flutter y Dart, con almacenamiento en Hive. El proyecto integra pantallas de acceso, navegación por roles, gestión de cartera, evaluación de solicitudes, cálculo de cuotas y registro de pagos. También incorpora exportación de documentos, respaldos y una bitácora de operaciones.

El avance ya abarca el recorrido desde la creación de una solicitud hasta la aprobación, formalización, registro del desembolso y seguimiento del crédito. La aprobación y la formalización se manejan como etapas separadas del desembolso, para distinguir una decisión administrativa de una entrega real de dinero.

## 3. Avances implementados

| Área | Avance del proyecto | Utilidad |
| --- | --- | --- |
| Interfaz y navegación | Diseño en tonos morados y superficies claras, pantallas adaptables y navegación según el rol. | Organizar las tareas y facilitar el uso en diferentes tamaños de pantalla. |
| Acceso y usuarios | Inicio de sesión, registro de solicitantes, cambio de contraseña, verificación local del prototipo y TOTP opcional. | Identificar al usuario y limitar el acceso a sus funciones. |
| Roles | Perfiles de solicitante, analista, cumplimiento y gerencia con permisos diferenciados. | Distribuir las responsabilidades de solicitud, evaluación y aprobación. |
| Clientes y cartera | Registro y consulta de clientes, préstamos asociados, saldos e historial. | Centralizar la información del negocio. |
| Solicitudes | Formulario por pasos, borradores, envío, evaluación, devolución y decisiones con motivo. | Dar seguimiento al expediente y a cada etapa de revisión. |
| Evaluación financiera | Cálculo de relación deuda/ingreso (DTI), ingreso disponible y puntaje explicativo, con umbral configurable. | Apoyar la revisión de la capacidad de pago. |
| Simulación de cuotas | Comparación de los métodos Francés y Alemán, monto, tasa, plazo y desglose de cuotas. | Mostrar las condiciones antes de registrar un préstamo. |
| Formalización y activación | Evidencia contractual, vínculo con el cliente y registro de entrega con fecha y referencia; validación de capital disponible. | Activar el crédito después de documentar el acuerdo y la entrega. |
| Cobros | Pagos con referencia única, consulta de saldo, comprobantes y anulación con motivo. | Mantener el seguimiento de los abonos y sus correcciones. |
| Capital e informes | Disponible, historial de capital, cobros del día, cierre diario, indicadores y gráficos. | Consultar el estado de la cartera y los movimientos del negocio. |
| Documentos y recuperación | Exportación PDF/JSON de expedientes, reportes CSV/PDF y respaldo completo v3 con restauración validada. | Preparar documentos y recuperar la información del negocio. |
| Trazabilidad | Bitácora con actor, rol, fecha y cambios, guardada junto con las operaciones. | Revisar quién realizó una acción y conservar su historial. |

La evaluación financiera es orientativa: no realiza una consulta externa de historial crediticio. La verificación visible en el acceso es una función del prototipo; no representa el envío de un código por correo o SMS.

## 4. Evidencias visuales

Se anexan once capturas de las pantallas del proyecto, generadas el 15 de octubre de 2026. La pantalla de acceso se capturó en Edge sobre la compilación web. Las demás proceden de widgets Flutter ejecutados por las pruebas de interfaz con bases temporales y datos ficticios. Son evidencias de la interfaz y de escenarios de demostración; no representan operaciones reales del negocio ni pruebas en un teléfono físico.

### Figura 1. Pantalla de acceso

![Pantalla de acceso](capturas/01-acceso.png)

**Pie de figura:** La aplicación presenta campos de correo y contraseña y acceso al registro de solicitantes.

**Origen:** Navegador Edge; aplicación web compilada.

### Figura 2. Inicio de gerencia

![Inicio de gerencia](capturas/02-inicio-gerencia.png)

**Pie de figura:** El panel administrativo reúne el resumen del negocio y los accesos a solicitudes, cartera y perfil.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 3. Cartera y búsqueda de clientes

![Cartera y búsqueda de clientes](capturas/03-cartera-clientes.png)

**Pie de figura:** La cartera permite buscar clientes por nombre o cédula; el ejemplo muestra un filtro aplicado a Carlos Pérez.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 4. Simulación de cuotas

![Simulación de cuotas](capturas/04-simulador.png)

**Pie de figura:** Se muestra una simulación francesa de USD 1,000 a una tasa nominal anual del 12 % y plazo de 12 meses, con primera cuota de USD 88.85.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 5. Revisión de la solicitud

![Revisión de la solicitud](capturas/05-solicitud.png)

**Pie de figura:** El formulario por pasos muestra las condiciones antes del envío de la solicitud.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 6. Evaluación y seguimiento del expediente

![Evaluación y seguimiento del expediente](capturas/06-expediente.png)

**Pie de figura:** El expediente en revisión de gerencia muestra las etapas, las condiciones financieras y una evaluación de prueba con DTI de 9.44 % y puntaje de 82.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 7. Formalización del crédito

![Formalización del crédito](capturas/07-formalizacion.png)

**Pie de figura:** La formalización dispone de campos para vincular al cliente y documentar el acuerdo antes de registrar la entrega del dinero.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 8. Registro del desembolso

![Registro del desembolso](capturas/08-desembolso.png)

**Pie de figura:** El registro de entrega se maneja como una etapa separada de la aprobación y la formalización.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 9. Consulta de comprobantes

![Consulta de comprobantes](capturas/09-cobros.png)

**Pie de figura:** La sección Cobros organiza la consulta de comprobantes por cliente. En este conjunto de prueba todavía no hay comprobantes, por lo que esta imagen no acredita el registro de un pago.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 10. Informes de cartera

![Informes de cartera](capturas/10-informes.png)

**Pie de figura:** La pantalla de informes presenta indicadores de la cartera para consultar el estado de las operaciones.

**Origen:** Widgets Flutter; datos ficticios.

### Figura 11. Ajustes del negocio

![Ajustes del negocio](capturas/11-ajustes.png)

**Pie de figura:** Los ajustes agrupan opciones de configuración del negocio y el acceso a Respaldo. La imagen muestra la interfaz, sin ejecutar una restauración.

**Origen:** Widgets Flutter; datos ficticios.

## 5. Pruebas y verificación

El repositorio contiene pruebas automatizadas de cálculo financiero, autenticación, permisos, aprobación, activación de créditos, pagos, persistencia, restauración y navegación adaptable.

La validación del 7 de diciembre de 2026 se realizó con Flutter 3.47.7 y Dart 3.13.5:

- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub --reporter expanded`: **102 pruebas aprobadas**.
- Las dos pruebas de interfaz que fallaban por el efecto táctil del desglose del préstamo pasan tras colocar el `ExpansionTile` sobre una superficie `Material`.
- `flutter build web --no-pub --no-web-resources-cdn`: compilación JavaScript correcta. Edge abrió la pantalla de acceso con los recursos locales.

La compilación Release de Windows se completó correctamente después de habilitar el Modo de desarrollador y corregir una ruta de instalación guardada en la caché de CMake. El paquete incluye el ejecutable, la carpeta de datos y las DLL de los plugins. El proceso se inició y permaneció activo durante cinco segundos en una prueba de arranque en segundo plano; esta comprobación no valida la interacción visual ni las funciones nativas.

Flutter también informó incompatibilidades WebAssembly en `share_plus` y `permission_handler_html` durante la comprobación opcional. La salida JavaScript solicitada se generó correctamente; WebAssembly no forma parte de la compilación validada.

Las capturas anexas proceden de la aplicación web y de widgets Flutter con datos ficticios. No representan operaciones reales ni una prueba en un teléfono físico.

## 6. Trabajo pendiente y límites actuales

- Validar la interacción visual de la versión Windows y probar en el dispositivo elegido las funciones nativas de biometría, notificaciones y compartir documentos.
- Validar en el dispositivo elegido las funciones nativas de biometría, notificaciones y compartir documentos.
- La presentación menciona Supabase; la versión actual usa Hive local y no sincroniza entre dispositivos. Confirmar con la profesora si Supabase es una condición técnica obligatoria.
- El umbral de evaluación financiera es estimado porque los requisitos disponibles no fijan uno. Se usa como referencia del prototipo, no como regla crediticia oficial.

El prototipo registra operaciones confirmadas por el usuario; no ejecuta transferencias bancarias ni consultas crediticias externas. Los datos del negocio no están cifrados en reposo. El respaldo no incluye contraseñas ni secretos TOTP y requiere que las cuentas propietarias existan con los mismos identificadores.

## 7. Resultado de esta etapa

ContadorEngine cubre y prueba el flujo académico local desde la solicitud hasta los pagos, los informes y la bitácora. La suite completa, el análisis estático, las compilaciones web y Windows y las pruebas de arranque pasan. La validación visual de Windows y las integraciones nativas requieren pruebas adicionales en el dispositivo de exposición. La diferencia entre Supabase en la presentación y Hive local debe confirmarse con la profesora si la tecnología original es obligatoria.

## 8. Referencias del proyecto

- `README.md`: alcance actual, ejecución y recorrido de demostración.
- `docs/integracion-local-creditos.md`: navegación, activación, caja y almacenamiento local.
- `docs/verificacion-prototipo.md`: acceso del prototipo y validación anterior documentada.
- `docs/credito-panama.md`: condiciones financieras y alcance de la adaptación.
- `lib/` y `test/`: implementación y pruebas automatizadas.
