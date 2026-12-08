import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../services/contract_flow_service.dart';
import '../services/local_database_service.dart';
import '../utils/app_theme.dart';

class IdentityDocumentSection extends StatelessWidget {
  const IdentityDocumentSection({
    super.key,
    required this.documents,
    required this.role,
    required this.applicationStatus,
    required this.onSave,
    required this.onDelete,
    required this.onReview,
  });

  final Map<String, dynamic> documents;
  final UserRole role;
  final String applicationStatus;
  final Future<void> Function(String side, Uint8List bytes) onSave;
  final Future<void> Function(String side) onDelete;
  final Future<void> Function(String side, String decision, String note)
      onReview;

  Future<void> _pick(
      BuildContext context, String side, ImageSource source) async {
    try {
      final file = await ImagePicker()
          .pickImage(source: source, maxWidth: 1200, imageQuality: 75);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > ContractFlowService.maxImageBytes) {
        throw ArgumentError('La foto debe pesar menos de 2 MB.');
      }
      await onSave(side, bytes);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _pickFile(BuildContext context, String side) async {
    try {
      final result =
          await FilePicker.pickFiles(type: FileType.image, withData: true);
      if (result == null) return;
      final file = result.files.single;
      final bytes = file.bytes ??
          (file.path == null ? null : await XFile(file.path!).readAsBytes());
      if (bytes == null) throw StateError('No se pudo leer la imagen.');
      await onSave(side, bytes);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _note(BuildContext context, String side, String decision) async {
    final controller = TextEditingController();
    final note = await showDialog<String>(
        context: context,
        builder: (dialog) => AlertDialog(
              title: Text(decision == 'retake'
                  ? 'Solicitar otra foto'
                  : 'Agregar observación'),
              content: TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Explica qué debe corregirse'),
              ),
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
    if (note != null && note.trim().length >= 3) {
      await onReview(side, decision, note);
    }
  }

  void _zoom(BuildContext context, Uint8List bytes) => showDialog<void>(
      context: context,
      builder: (_) => Dialog(
          child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Image.memory(bytes, fit: BoxFit.contain))));

  @override
  Widget build(BuildContext context) {
    final mobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final reviewer = role == UserRole.compliance || role == UserRole.manager;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Documento de identidad',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          const Text('Usa fotografías ficticias para esta demostración.',
              style: TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 12),
          for (final side in const ['front', 'back']) ...[
            Builder(builder: (context) {
              final document = documents[side] as Map?;
              final bytes = document?['bytes'] is String
                  ? base64Decode(document!['bytes'] as String)
                  : null;
              final canEdit = role == UserRole.client &&
                  (['draft', 'returned'].contains(applicationStatus) ||
                      document == null ||
                      document['review'] == 'retake');
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        side == 'front'
                            ? 'Frente de la cédula'
                            : 'Reverso de la cédula',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (bytes != null) ...[
                      const SizedBox(height: 8),
                      Semantics(
                          button: true,
                          label: 'Ampliar fotografía',
                          child: InkWell(
                              onTap: () => _zoom(context, bytes),
                              child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxHeight: 160),
                                  child: Image.memory(bytes,
                                      fit: BoxFit.contain)))),
                      if (document?['review'] == 'retake')
                        const Text('Se necesita otra foto.'),
                      if ((document?['note'] as String?)?.isNotEmpty == true)
                        Text(document!['note'] as String),
                    ] else
                      const Text('Aún no hay foto.',
                          style: TextStyle(color: AppTheme.muted)),
                    if (canEdit)
                      Wrap(spacing: 8, children: [
                        OutlinedButton(
                            onPressed: () => mobile
                                ? _pick(context, side, ImageSource.gallery)
                                : _pickFile(context, side),
                            child: Text(bytes == null
                                ? 'Subir foto'
                                : 'Reemplazar foto')),
                        if (mobile)
                          OutlinedButton(
                              onPressed: () =>
                                  _pick(context, side, ImageSource.camera),
                              child: const Text('Tomar foto')),
                        if (bytes != null &&
                            ['draft', 'returned'].contains(applicationStatus))
                          TextButton(
                              onPressed: () => onDelete(side),
                              child: const Text('Eliminar')),
                      ]),
                    if (reviewer && bytes != null)
                      Wrap(spacing: 8, children: [
                        TextButton(
                            onPressed: () => onReview(side, 'correct', ''),
                            child: const Text('Documento correcto')),
                        TextButton(
                            onPressed: () => _note(context, side, 'retake'),
                            child: const Text('Solicitar otra foto')),
                        TextButton(
                            onPressed: () => _note(context, side, 'observe'),
                            child: const Text('Agregar observación')),
                      ]),
                    const Divider(height: 24),
                  ]);
            }),
          ],
        ]),
      ),
    );
  }
}
