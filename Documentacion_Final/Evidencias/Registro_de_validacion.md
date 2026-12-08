# Registro de validación final

**Proyecto:** ContadorEngine  
**Fecha de la revisión final:** 8 de diciembre de 2026  
**Versiones registradas:** Flutter 3.47.7 / Dart 3.13.5

## Proyecto

| Verificación | Resultado | Evidencia / observación |
|---|---|---|
| `flutter analyze --no-pub` | Aprobado | 8-dic-2026: `No issues found!`. |
| `flutter test --no-pub --reporter expanded` | Aprobado: 102/102 | 8-dic-2026: `All tests passed!`; incluye autenticación, permisos, DTI, cartera, pagos, liquidación, respaldo, exportación y UI adaptable. |
| `flutter build web --no-pub` | Aprobado | 8-dic-2026: compilación JavaScript finalizó y creó `build/web`. Flutter mostró avisos para un objetivo Wasm opcional en `share_plus` y `permission_handler_html`; no impidieron el build JavaScript. |
| `flutter build windows --release --no-pub` | Aprobado | 8-dic-2026: creó `build/windows/x64/runner/Release/mi_app_flutter.exe`. Apareció el aviso de NuGet no encontrado; la compilación terminó correctamente usando el recurso disponible. |
| Inicio real de Windows | Aprobado | 8-dic-2026: después del build final el proceso inició y permaneció activo 5 segundos; luego se cerró el proceso de prueba. |
| Uso de dependencias | Conforme | No se añadió ninguna dependencia al proyecto. |

### Ajuste de prueba realizado

La primera ejecución completa del 8-dic presentó un fallo en la prueba que comprueba el saldo histórico antes de liquidar (`test/panama_credit_test.dart`). La prueba compara dos llamadas consecutivas a `DateTime.now()`; en Windows pueden caer en el mismo intervalo de resolución del reloj. Aislada pasó. Se cambió la marca de consulta a un segundo antes del cierre para que el escenario histórico sea inequívoco. La suite completa posterior pasó 102/102. No se modificó el cálculo de liquidación del producto.

## Documentos y presentación

| Verificación | Resultado | Evidencia |
|---|---|---|
| Apertura de DOCX en Word | Aprobado | Informe: 358 párrafos / 9 imágenes; manual: 292 / 18; guion: 60; preguntas: 88; pruebas: 274. |
| Índice del informe | Aprobado | Campo TOC editable en `01_Informe_Tecnico.docx`; índice con enlaces en el PDF. |
| Integridad de estructura DOCX | Aprobado | ZIP/OOXML íntegros y XML analizables en los cinco documentos. |
| Apertura de PDF | Aprobado | Informe: 16 páginas; manual: 22; presentación: 15. |
| Presentación PowerPoint | Aprobado | PPTX creado y exportado con 15 diapositivas en formato 16:9; PDF con 15 páginas. |
| Revisión visual | Aprobado | Se revisaron renders de las 16 páginas del informe, 22 del manual, 15 diapositivas y seis diagramas. No se observaron desbordamientos, páginas duplicadas ni imágenes superpuestas. |

Las previsualizaciones de revisión están en `Previsualizaciones/`. Los PDF y las diapositivas se exportaron de nuevo después de corregir el tamaño de página de PowerPoint y el interlineado del índice.

## Capturas del sistema

- Hay 16 capturas reales de pantallas Flutter con datos ficticios en `../Capturas_de_Pantalla/`.
- `01-acceso.png` corresponde a la pantalla de acceso capturada en Edge. Las demás son renders de widgets Flutter obtenidos con fixtures de prueba; se identifican como tales en `Guia_de_capturas.md`.
- No se inventaron pantallas para los estados sin evidencia. Los mensajes de validación, el registro de pagos/anulación, la restauración y las funciones nativas requieren capturas adicionales si el equipo desea mostrar evidencia visual de esos recorridos.

## Correcciones y límites

- Correcciones de producto ya presentes en esta revisión: se añadió el contexto `Material` necesario para `ExpansionTile` y se espera el guardado de archivos en las exportaciones.
- Corrección documental: la presentación se ajustó a 16:9 y los textos de operación ahora usan saltos de línea visibles.
- El 40% de `maxDti` es estimado, editable y versionado. Los PDF docentes recibidos no definen ese umbral.
- No se probaron en hardware real biometría, notificaciones o permisos de plataforma; tampoco hubo prueba de carga ni estudio de usabilidad.
- El código actual persiste localmente con Hive. No se encontró una implementación de Supabase. Los materiales docentes proporcionados no permiten concluir que esa integración sea obligatoria; debe confirmarse con el docente si aparece en una especificación aparte.
- La operación es una demostración académica: no hay consulta a buró, transferencia de dinero, evaluación legal de contratos ni cifrado integral de datos comerciales en reposo.
