import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../services/contract_flow_service.dart';
import '../services/credit_service.dart';
import '../services/local_database_service.dart';
import '../utils/app_theme.dart';
import '../utils/credit_documents.dart';
import '../utils/document_files.dart';
import '../widgets/app_ui.dart';
import '../widgets/panama_contract_fields.dart';

class ContractFlowScreen extends StatefulWidget {
  const ContractFlowScreen({super.key, required this.applicationId});
  final String applicationId;

  @override
  State<ContractFlowScreen> createState() => _ContractFlowScreenState();
}

class _ContractFlowScreenState extends State<ContractFlowScreen> {
  final credit = CreditService();
  final contracts = ContractFlowService();
  final form = GlobalKey<FormState>();
  final signature = GlobalKey<_SignaturePadState>();
  final signedDocument = TextEditingController();
  final copyDelivery = TextEditingController();
  Map<String, dynamic> fields = {};
  bool accepted = false;
  bool busy = false;

  Map<String, dynamic> get app => credit.applications
      .firstWhere((item) => item['id'] == widget.applicationId);
  Map<String, dynamic> get flow =>
      Map<String, dynamic>.from(app['contractFlow'] as Map);
  Map<String, dynamic>? get version {
    final versions = flow['versions'] as List? ?? [];
    return versions.isEmpty
        ? null
        : Map<String, dynamic>.from(versions.last as Map);
  }

  @override
  void initState() {
    super.initState();
    final existing = credit.applications
        .firstWhere((item) => item['id'] == widget.applicationId);
    final versions = (existing['contractFlow'] as Map?)?['versions'] as List?;
    if (versions != null && versions.isNotEmpty) {
      fields =
          Map<String, dynamic>.from((versions.last as Map)['fields'] as Map);
    }
  }

  @override
  void dispose() {
    signedDocument.dispose();
    copyDelivery.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action, {String? message}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
      if (mounted) {
        setState(() {});
        if (message != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> viewContract() async {
    final current = version;
    final path = await CreditDocuments.exportContractDraft(
        app,
        current == null ? fields : current['fields'] as Map<String, dynamic>,
        app['applicant'] as String);
    if (path != null && !path.startsWith('download:')) {
      await OpenFilex.open(path);
    }
  }

  Future<void> openFinal({bool share = false}) async {
    final current = version!;
    final stored = base64Decode(current['finalPdf'] as String);
    if (ContractFlowService.digest(stored) != current['finalPdfSha256']) {
      throw StateError('El PDF no coincide con su huella guardada.');
    }
    final path =
        await DocumentFiles.save('Contrato_${current['id']}.pdf', stored);
    if (path == null || path.startsWith('download:')) return;
    if (share) {
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
    } else {
      await OpenFilex.open(path);
    }
  }

  Future<String?> askNote(String title) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
        context: context,
        builder: (dialog) => AlertDialog(
              title: Text(title),
              content: TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: 'Motivo claro'),
                  maxLines: 3),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, controller.text),
                    child: const Text('Guardar')),
              ],
            ));
    controller.dispose();
    return result;
  }

  Widget draft() => Form(
        key: form,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Completa los datos disponibles y guarda el borrador.'),
          const SizedBox(height: 16),
          PanamaContractFields(
              key: ValueKey(version?['id'] ?? 'new'),
              draftMode: true,
              initialData: fields,
              onChanged: (value) => fields = value),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: busy
                  ? null
                  : () => run(
                      () => contracts.saveDraft(widget.applicationId,
                          {...fields, 'product': 'personalMonthlyVoluntary'}),
                      message: 'Borrador guardado.'),
              child: const Text('Guardar borrador')),
          if (version != null) ...[
            OutlinedButton(
                onPressed: busy ? null : () => run(viewContract),
                child: const Text('Ver contrato')),
            OutlinedButton(
                onPressed: busy
                    ? null
                    : () {
                        if (!form.currentState!.validate()) return;
                        run(() async {
                          await contracts.saveDraft(widget.applicationId, {
                            ...fields,
                            'product': 'personalMonthlyVoluntary'
                          });
                          await contracts.sendToClient(widget.applicationId);
                        }, message: 'Contrato enviado al cliente en esta app.');
                      },
                child: const Text('Enviar al cliente')),
          ],
        ]),
      );

  Widget sign() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(flow['status'] == 'newSignature'
            ? 'Gerencia solicitó una nueva firma. Revisa el contrato y firma otra vez.'
            : 'Tienes un contrato pendiente de firma.'),
        if (flow['status'] == 'newSignature' &&
            (version?['reviews'] as List?)?.isNotEmpty == true)
          Text(((version!['reviews'] as List).last as Map)['note'] as String),
        const SizedBox(height: 12),
        OutlinedButton(
            onPressed: busy ? null : () => run(viewContract),
            child: const Text('Ver contrato completo')),
        const SizedBox(height: 12),
        Text('Firma con el dedo o el mouse',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SignaturePad(key: signature),
        TextButton(
            onPressed: busy ? null : () => signature.currentState?.clear(),
            child: const Text('Borrar firma')),
        CheckboxListTile(
          value: accepted,
          onChanged: busy
              ? null
              : (value) => setState(() => accepted = value ?? false),
          title: const Text('Leí el contrato y acepto estas condiciones.'),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        FilledButton(
            onPressed: busy
                ? null
                : () => run(() async {
                      final bytes = await signature.currentState?.pngBytes();
                      if (bytes == null) {
                        throw ArgumentError(
                            'Dibuja tu firma antes de enviarla.');
                      }
                      await contracts.sign(widget.applicationId, bytes,
                          accepted: accepted);
                    },
                        message:
                            'Tu contrato fue firmado. Estamos revisando tu firma.'),
            child: const Text('Firmar y enviar')),
        const Text('Firma electrónica simple para demostración universitaria.',
            style: TextStyle(color: AppTheme.muted, fontSize: 12)),
      ]);

  Widget review() {
    final current = version!;
    final front = (app['identityDocs'] as Map?)?['front'] as Map?;
    final attempts = current['signatures'] as List? ?? [];
    final last = attempts.isEmpty ? null : attempts.last as Map;
    Widget picture(String title, String? data) => Column(children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (data == null)
            const Text('No disponible')
          else
            InkWell(
                onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                        child: InteractiveViewer(
                            minScale: 1,
                            maxScale: 5,
                            child: Image.memory(base64Decode(data))))),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 180),
                    child:
                        Image.memory(base64Decode(data), fit: BoxFit.contain))),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text(
          'Compara las imágenes de forma visual. Esto no es una verificación biométrica.'),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, size) {
        final photos = [
          picture('Cédula', front?['bytes'] as String?),
          picture('Firma', last?['bytes'] as String?),
        ];
        return size.maxWidth < 480
            ? Column(children: [
                photos.first,
                const SizedBox(height: 16),
                photos.last,
              ])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: photos.first),
                const SizedBox(width: 12),
                Expanded(child: photos.last),
              ]);
      }),
      const SizedBox(height: 16),
      FilledButton(
          onPressed: front == null || busy
              ? null
              : () => run(
                  () => contracts.reviewSignature(
                      widget.applicationId, 'confirm', ''),
                  message: 'Revisión confirmada.'),
          child: const Text('Confirmar revisión')),
      OutlinedButton(
          onPressed: busy
              ? null
              : () async {
                  final note = await askNote('Solicitar nueva firma');
                  if (note != null) {
                    await run(() => contracts.reviewSignature(
                        widget.applicationId, 'retry', note));
                  }
                },
          child: const Text('Solicitar nueva firma')),
      TextButton(
          onPressed: busy
              ? null
              : () async {
                  final note = await askNote('Rechazar contrato');
                  if (note != null) {
                    await run(() => contracts.reviewSignature(
                        widget.applicationId, 'reject', note));
                  }
                },
          child: const Text('Rechazar contrato')),
    ]);
  }

  Widget confirmed() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
              'Firma revisada. Completa la evidencia del prestamista para crear el PDF definitivo.'),
          if (version?['finalPdf'] == null) ...[
            TextField(
                controller: signedDocument,
                decoration: const InputDecoration(
                    labelText: 'Firma o referencia del prestamista')),
            TextField(
                controller: copyDelivery,
                decoration: const InputDecoration(
                    labelText: 'Constancia de entrega de copia')),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: busy
                    ? null
                    : () => run(() async {
                          final evidence = {
                            'signedDocument': signedDocument.text.trim(),
                            'copyDelivery': copyDelivery.text.trim(),
                          };
                          final bytes =
                              await CreditDocuments.finalContractPdfBytes(
                                  app, version!, evidence);
                          await contracts.storeFinalPdf(widget.applicationId,
                              Uint8List.fromList(bytes), evidence);
                        }, message: 'Contrato definitivo guardado.'),
                child: const Text('Crear contrato definitivo')),
          ] else ...[
            OutlinedButton(
                onPressed: busy ? null : () => run(openFinal),
                child: const Text('Ver contrato')),
            OutlinedButton(
                onPressed:
                    busy ? null : () => run(() => openFinal(share: true)),
                child: const Text('Compartir contrato')),
            SelectableText('SHA-256 del PDF: ${version!['finalPdfSha256']}',
                style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    final role = credit.db.currentUser!.role;
    final status = flow['status'] as String;
    final label = ContractFlowService.statusLabel(status);
    return Scaffold(
        appBar: AppBar(title: const Text('Contrato')),
        body: PageFrame(
          maxWidth: 720,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text(label, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            if (role == UserRole.manager &&
                ['toCreate', 'draft'].contains(status))
              draft()
            else if (role == UserRole.client &&
                ['pendingSignature', 'newSignature'].contains(status))
              sign()
            else if (role == UserRole.manager && status == 'signatureReview')
              review()
            else if (role == UserRole.manager && status == 'confirmed')
              confirmed()
            else if (role == UserRole.client &&
                status == 'confirmed' &&
                version?['finalPdf'] != null)
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('Tu contrato está confirmado.'),
                OutlinedButton(
                    onPressed: busy ? null : () => run(openFinal),
                    child: const Text('Ver contrato')),
                OutlinedButton(
                    onPressed:
                        busy ? null : () => run(() => openFinal(share: true)),
                    child: const Text('Compartir contrato')),
              ])
            else if (role == UserRole.client && status == 'signatureReview')
              const Text('Tu contrato fue firmado. Estamos revisando tu firma.')
            else if (status == 'rejected')
              Text('El contrato fue rechazado. '
                  '${((version?['reviews'] as List?)?.last as Map?)?['note'] ?? ''}')
            else
              const Text('Por ahora no necesitas hacer nada.'),
            if (role == UserRole.manager &&
                [
                  'pendingSignature',
                  'newSignature',
                  'signatureReview',
                  'confirmed',
                  'rejected'
                ].contains(status) &&
                app['creditLifecycle'] == 'awaitingFormalization') ...[
              const SizedBox(height: 20),
              TextButton(
                  onPressed: busy
                      ? null
                      : () => run(() async {
                            await contracts
                                .startNewVersion(widget.applicationId);
                            fields = Map<String, dynamic>.from(
                                version!['fields'] as Map);
                          }),
                  child: const Text('Crear nueva versión')),
            ],
            if (version != null &&
                (version!['reviews'] as List? ?? []).isNotEmpty) ...[
              const SizedBox(height: 20),
              ExpansionTile(
                title: const Text('Historial de revisiones'),
                children: [
                  for (final item in version!['reviews'] as List)
                    ListTile(
                        title: Text('${(item as Map)['decision']}'),
                        subtitle:
                            Text('${item['note']} · ${item['reviewedAt']}')),
                ],
              ),
            ],
            if ((flow['versions'] as List? ?? []).length > 1) ...[
              const SizedBox(height: 12),
              ExpansionTile(
                title: const Text('Versiones anteriores'),
                children: [
                  for (final raw in (flow['versions'] as List)
                      .take((flow['versions'] as List).length - 1))
                    ListTile(
                      title: Text('Versión ${(raw as Map)['number']}'),
                      subtitle: Text(
                          '${(raw['signatures'] as List? ?? []).length} firma(s) · '
                          '${(raw['reviews'] as List? ?? []).length} revisión(es)'),
                    ),
                ],
              ),
            ],
          ]),
        ));
  }
}

class SignaturePad extends StatefulWidget {
  const SignaturePad({super.key});
  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  final boundary = GlobalKey();
  final points = <Offset?>[];

  void clear() => setState(points.clear);

  Future<Uint8List?> pngBytes() async {
    if (points.whereType<Offset>().length < 2) return null;
    final render =
        boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      key: boundary,
      child: Container(
          height: 180,
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppTheme.muted),
              borderRadius: BorderRadius.circular(12)),
          child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (event) =>
                  setState(() => points.add(event.localPosition)),
              onPanUpdate: (event) =>
                  setState(() => points.add(event.localPosition)),
              onPanEnd: (_) => setState(() => points.add(null)),
              child: CustomPaint(
                  painter: _SignaturePainter(points), size: Size.infinite))));
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.points);
  final List<Offset?> points;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.ink
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < points.length; i++) {
      if (points[i - 1] != null && points[i] != null) {
        canvas.drawLine(points[i - 1]!, points[i]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
