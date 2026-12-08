# Documentos y contratos locales

Este flujo es una demostración universitaria en un solo dispositivo. Usa fotos y
datos ficticios. No envía información a servidores ni verifica identidades con
servicios externos.

## Recorrido

1. El solicitante puede añadir el frente y el reverso de la cédula al crear la
   solicitud o desde su expediente. La app muestra una vista previa y permite
   reemplazar o quitar las fotos antes del envío.
2. Cumplimiento o Gerencia puede marcar cada foto como correcta, pedir otra foto
   con una explicación o añadir una observación. El solicitante puede reemplazar
   una foto solicitada desde su cuenta.
3. Tras aprobar la solicitud, Gerencia crea un borrador de contrato con las
   condiciones ya aprobadas y completa los datos que faltan. El envío al cliente
   cambia solo el estado local en Hive.
4. El solicitante ve el contrato, dibuja una firma y confirma que leyó las
   condiciones. La firma queda ligada a la huella SHA-256 de esa versión.
5. Gerencia compara visualmente la foto y la firma. Puede confirmar la revisión,
   pedir otra firma o rechazar el contrato. Las firmas y revisiones anteriores se
   conservan en el expediente.
6. Gerencia registra la evidencia del prestamista y de la entrega de copia. La
   app guarda el PDF definitivo y su huella SHA-256. Solo entonces permite la
   formalización. Registrar la entrega real del dinero sigue siendo un paso
   separado, con las validaciones de capital anteriores.

## Datos y límites

- Las fotos, firmas y PDF se guardan en la base Hive local de la aplicación y
  viajan en el respaldo completo. La vista de analista no incluye fotos ni firmas;
  Cumplimiento puede ver las fotos y Gerencia puede ver ambas.
- Las fotografías se limitan a 2 MB por lado y las firmas PNG a 1 MB. La bitácora
  conserva huellas y operaciones, pero omite los bytes de imágenes y PDF.
- Los archivos del negocio no están cifrados en reposo. Usa únicamente datos
  ficticios en esta demostración; una implementación para datos reales necesitaría
  protección adicional del dispositivo y una revisión de seguridad y legal.
- La firma dibujada se identifica como firma electrónica simple demostrativa. La
  comparación es manual y no acredita una identidad biométrica.
- El PDF muestra la huella del **contenido aceptado**. La huella SHA-256 del PDF
  final se guarda junto a sus bytes en Hive y se muestra en la pantalla del
  contrato. Un archivo no puede incluir su propia huella final exacta dentro de
  sus bytes, porque escribirla cambia el archivo y su huella.
- Las solicitudes aprobadas antes de este flujo conservan su formalización
  anterior. La originación directa de Gerencia conserva su ruta existente.

## Verificación

`test/contract_flow_test.dart` comprueba roles, reemplazo de fotos, firma por
versión, revisión, PDF, respaldo y rechazo de datos alterados. Las pruebas
existentes comprueban la activación y la caja. Windows compila; Android requiere
un SDK que no está instalado en este equipo.
