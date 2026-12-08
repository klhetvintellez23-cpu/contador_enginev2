# Guía de capturas y procedencia

Las imágenes de `Capturas_de_Pantalla/` provienen de interfaces reales de ContadorEngine. Se usaron datos ficticios para la demostración. La captura de acceso se tomó de la aplicación web en Edge; las capturas restantes son renders de widgets Flutter ejecutados con fixtures de prueba, por lo que no representan una sesión operativa en dispositivo móvil.

| Archivo | Pantalla / operación | Procedencia y alcance |
|---|---|---|
| `01-acceso.png` | Inicio de sesión | Edge con la app web; no muestra credenciales reales. |
| `02-inicio-gerencia.png` | Inicio de gerencia | Render de widget Flutter con datos ficticios. |
| `03-cartera-clientes.png` | Cartera y clientes | Render de widget Flutter con datos ficticios. |
| `04-simulador-cuotas.png` | Simulador francés/alemán | Render de widget Flutter; sirve para explicar cuota y condiciones. |
| `05-solicitud-revision.png` | Revisión de solicitud | Render de widget Flutter con expediente sintético. |
| `06-expediente-DTI.png` | Expediente y capacidad de pago | Render de widget Flutter; cifras demostrativas. |
| `07-formalizacion.png` | Formalización | Render de widget Flutter; no es un contrato real. |
| `08-desembolso-confirmacion.png` | Confirmación de registro de desembolso | Render de widget Flutter; no acredita transferencia de fondos. |
| `09-comprobantes.png` | Comprobantes | Render de estado vacío; no muestra un cobro. |
| `10-informes.png` | Informes | Render de widget Flutter con cifras ficticias. |
| `11-ajustes.png` | Ajustes | Render de widget Flutter con configuración local. |
| `12-solicitud-enviada.png` | Confirmación de envío | Render de widget Flutter con datos sintéticos. |
| `13-bandeja-solicitudes.png` | Bandeja | Render de widget Flutter con solicitudes de prueba. |
| `14-inicio-gerencia-solicitud.png` | Gerencia con solicitud pendiente | Render de widget Flutter; evidencia de navegación por rol. |
| `15-nuevo-prestamo.png` | Nuevo préstamo | Render de widget Flutter; no se registró un préstamo real. |
| `16-expediente-movil.png` | Expediente en ancho móvil | Render de widget Flutter a tamaño móvil, no captura de un teléfono físico. |

## Evidencia visual pendiente

- Errores de validación en formularios y credenciales incorrectas.
- Registro exitoso de pago, anulación y devolución.
- Restauración de un respaldo y rechazo de un archivo alterado.
- Pantallas nativas de biometría, permisos y notificaciones en un dispositivo objetivo.
- Registro de cuenta nueva; el manual deja constancia de que no se obtuvo una captura de ese formulario.

Los procedimientos sin captura real se describen con su resultado esperado y no se ilustran con pantallas fabricadas. Las pruebas automatizadas que verifican estos comportamientos se enumeran en `../06_Pruebas_y_Validacion.docx`.
