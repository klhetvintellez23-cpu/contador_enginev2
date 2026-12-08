import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

import '../models/panama_credit.dart';
import '../models/credit_engine.dart';
import 'local_database_service.dart';

/// Local, demonstrative document and contract workflow. Binary data lives in
/// the private Hive business record so complete backups include the evidence.
class ContractFlowService {
  ContractFlowService({LocalDatabaseService? database})
      : db = database ?? LocalDatabaseService();

  final LocalDatabaseService db;
  static const maxImageBytes = 2 * 1024 * 1024;
  static const maxSignatureBytes = 1024 * 1024;

  static String digest(List<int> bytes) => sha256.convert(bytes).toString();
  static String statusLabel(String? status) => switch (status) {
        'toCreate' => 'Por crear',
        'draft' => 'Borrador',
        'pendingSignature' => 'Pendiente de firma',
        'signatureReview' => 'Firma por revisar',
        'newSignature' => 'Nueva firma solicitada',
        'confirmed' => 'Contrato confirmado',
        'rejected' => 'Contrato rechazado',
        _ => 'Sin contrato',
      };
  static bool _isPng(List<int> bytes) =>
      bytes.length > 8 &&
      const [137, 80, 78, 71, 13, 10, 26, 10]
          .asMap()
          .entries
          .every((entry) => bytes[entry.key] == entry.value);
  static bool _isJpeg(List<int> bytes) =>
      bytes.length > 3 &&
      bytes[0] == 0xff &&
      bytes[1] == 0xd8 &&
      bytes[bytes.length - 2] == 0xff &&
      bytes.last == 0xd9;
  static bool _isPdf(List<int> bytes) =>
      bytes.length > 8 &&
      utf8.decode(bytes.take(5).toList(), allowMalformed: true) == '%PDF-';

  static Map<String, dynamic> _app(Map<String, dynamic> state, String id) {
    final apps = LocalDatabaseService.rowsOf(state, 'applications');
    final app = apps.where((row) => row['id'] == id).firstOrNull;
    if (app == null) throw StateError('Solicitud inexistente.');
    state['applications'] = apps;
    return app;
  }

  static Map<String, dynamic> _flow(Map<String, dynamic> app) {
    final flow = app['contractFlow'];
    if (flow is! Map) {
      throw StateError('Este expediente no tiene contrato nuevo.');
    }
    final result = Map<String, dynamic>.from(flow);
    app['contractFlow'] = result;
    return result;
  }

  static Map<String, dynamic> _current(Map<String, dynamic> flow) {
    final versions = (flow['versions'] as List?) ?? [];
    if (versions.isEmpty) throw StateError('Crea primero el contrato.');
    final current = Map<String, dynamic>.from(versions.last as Map);
    versions[versions.length - 1] = current;
    flow['versions'] = versions;
    return current;
  }

  static String contractHash(
      Map<String, dynamic> app, Map<String, dynamic> version) {
    final body = {
      'applicationId': app['id'],
      'contractId': version['id'],
      'number': version['number'],
      'terms': app['terms'],
      'fields': version['fields'],
      'purpose': app['purpose'],
    };
    return digest(utf8.encode(jsonEncode(body)));
  }

  Future<void> saveIdentity(String id, String side, Uint8List image) =>
      db.transaction('identidad:guardar:$id:$side', (state) {
        if (!['front', 'back'].contains(side) ||
            image.isEmpty ||
            image.length > maxImageBytes ||
            !(_isPng(image) || _isJpeg(image))) {
          throw ArgumentError('Selecciona una imagen de hasta 2 MB.');
        }
        final app = _app(state, id);
        if (app['ownerId'] != db.currentUser!.id) {
          throw StateError('Solo puedes cambiar tu propia cédula.');
        }
        final docs =
            Map<String, dynamic>.from(app['identityDocs'] as Map? ?? {});
        final previous = docs[side] as Map?;
        if (previous != null &&
            !['draft', 'returned'].contains(app['status']) &&
            previous['review'] != 'retake') {
          throw StateError('Solicita una nueva foto antes de reemplazarla.');
        }
        docs[side] = {
          'bytes': base64Encode(image),
          'sha256': digest(image),
          'review': 'pending',
          'note': '',
          'updatedAt': DateTime.now().toIso8601String(),
        };
        app['identityDocs'] = docs;
      }, roles: {UserRole.client});

  Future<void> deleteIdentity(String id, String side) =>
      db.transaction('identidad:eliminar:$id:$side', (state) {
        final app = _app(state, id);
        if (app['ownerId'] != db.currentUser!.id ||
            !['draft', 'returned'].contains(app['status'])) {
          throw StateError('Solo puedes quitar fotos antes de enviarlas.');
        }
        final docs =
            Map<String, dynamic>.from(app['identityDocs'] as Map? ?? {});
        docs.remove(side);
        app['identityDocs'] = docs;
      }, roles: {UserRole.client});

  Future<void> reviewIdentity(
          String id, String side, String decision, String note) =>
      db.transaction('identidad:revisar:$id:$side:$decision', (state) {
        if (!['correct', 'retake', 'observe'].contains(decision) ||
            !['front', 'back'].contains(side)) {
          throw ArgumentError('Revisión inválida.');
        }
        if (decision != 'correct' && note.trim().length < 3) {
          throw ArgumentError('Explica qué debe corregirse.');
        }
        final app = _app(state, id);
        final docs =
            Map<String, dynamic>.from(app['identityDocs'] as Map? ?? {});
        final doc = Map<String, dynamic>.from(docs[side] as Map? ?? {});
        if (doc['bytes'] is! String) throw StateError('Falta esa fotografía.');
        doc['review'] = decision == 'observe' ? 'pending' : decision;
        doc['note'] = note.trim();
        doc['reviewedBy'] = db.currentUser!.id;
        doc['reviewedAt'] = DateTime.now().toIso8601String();
        docs[side] = doc;
        app['identityDocs'] = docs;
      }, roles: {UserRole.compliance, UserRole.manager});

  Future<void> saveDraft(String id, Map<String, dynamic> fields) =>
      db.transaction('contrato:borrador:$id', (state) {
        final app = _app(state, id);
        if (app['status'] != 'approved') {
          throw StateError('Aprueba la solicitud antes de crear el contrato.');
        }
        final flow = _flow(app);
        if (!['toCreate', 'draft'].contains(flow['status'])) {
          throw StateError('Un contrato enviado no se puede modificar.');
        }
        final versions = (flow['versions'] as List?) ?? [];
        final version = versions.isEmpty
            ? <String, dynamic>{
                'id': const Uuid().v4(),
                'number': 1,
                'createdAt': DateTime.now().toIso8601String(),
                'reviews': <dynamic>[],
              }
            : Map<String, dynamic>.from(versions.last as Map);
        version['fields'] = Map<String, dynamic>.from(fields);
        if (versions.isEmpty) {
          versions.add(version);
        } else {
          versions[versions.length - 1] = version;
        }
        flow['versions'] = versions;
        flow['status'] = 'draft';
      }, roles: {UserRole.manager});

  Future<void> sendToClient(String id) =>
      db.transaction('contrato:enviar:$id', (state) {
        final app = _app(state, id);
        final flow = _flow(app);
        if (flow['status'] != 'draft') {
          throw StateError('Guarda primero el borrador.');
        }
        final version = _current(flow);
        final fields = Map<String, dynamic>.from(version['fields'] as Map);
        for (final key in PanamaContract.fields.keys
            .where((key) => key != 'signedDocument' && key != 'copyDelivery')) {
          if ((fields[key] as String?)?.trim().isEmpty ?? true) {
            throw ArgumentError('Completa los datos del contrato.');
          }
        }
        if (!['financiera', 'particular', 'banco']
            .contains(fields['lenderType'])) {
          throw ArgumentError('Selecciona el tipo de prestamista.');
        }
        version['contractHash'] = contractHash(app, version);
        version['sentAt'] = DateTime.now().toIso8601String();
        flow['status'] = 'pendingSignature';
      }, roles: {UserRole.manager});

  Future<void> startNewVersion(String id) =>
      db.transaction('contrato:nueva_version:$id', (state) {
        final app = _app(state, id);
        final flow = _flow(app);
        if (app['creditLifecycle'] != 'awaitingFormalization' ||
            ![
              'pendingSignature',
              'newSignature',
              'signatureReview',
              'confirmed',
              'rejected'
            ].contains(flow['status'])) {
          throw StateError('No puedes crear otra versión en esta etapa.');
        }
        final versions = flow['versions'] as List;
        final previous = Map<String, dynamic>.from(versions.last as Map);
        versions.add({
          'id': const Uuid().v4(),
          'number': (previous['number'] as int) + 1,
          'createdAt': DateTime.now().toIso8601String(),
          'fields': Map<String, dynamic>.from(previous['fields'] as Map),
          'reviews': <dynamic>[],
        });
        flow['versions'] = versions;
        flow['status'] = 'draft';
      }, roles: {UserRole.manager});

  Future<void> sign(String id, Uint8List signature, {required bool accepted}) =>
      db.transaction('contrato:firmar:$id', (state) {
        final app = _app(state, id);
        if (app['ownerId'] != db.currentUser!.id) {
          throw StateError('Solo puedes firmar tu contrato.');
        }
        final flow = _flow(app);
        if (!['pendingSignature', 'newSignature'].contains(flow['status'])) {
          throw StateError('No hay un contrato pendiente de firma.');
        }
        if (!accepted ||
            signature.isEmpty ||
            signature.length > maxSignatureBytes ||
            !_isPng(signature)) {
          throw ArgumentError('Lee el contrato y dibuja tu firma.');
        }
        final version = _current(flow);
        if (version['contractHash'] != contractHash(app, version)) {
          throw StateError('El contrato cambió. Solicita una nueva versión.');
        }
        final attempts = (version['signatures'] as List?) ?? [];
        attempts.add({
          'bytes': base64Encode(signature),
          'sha256': digest(signature),
          'contractHash': version['contractHash'],
          'acceptedAt': DateTime.now().toIso8601String(),
          'ownerId': db.currentUser!.id,
        });
        version['signatures'] = attempts;
        flow['status'] = 'signatureReview';
      }, roles: {UserRole.client});

  Future<void> reviewSignature(String id, String decision, String note) =>
      db.transaction('contrato:revisar:$id:$decision', (state) {
        final app = _app(state, id);
        final flow = _flow(app);
        if (flow['status'] != 'signatureReview' ||
            !['confirm', 'retry', 'reject'].contains(decision)) {
          throw StateError('No hay una firma pendiente de revisión.');
        }
        if (decision != 'confirm' && note.trim().length < 3) {
          throw ArgumentError('Explica el motivo al cliente.');
        }
        final version = _current(flow);
        final attempts = version['signatures'] as List? ?? [];
        if (attempts.isEmpty) throw StateError('Falta la firma.');
        final reviews = version['reviews'] as List? ?? [];
        reviews.add({
          'decision': decision,
          'note': note.trim(),
          'signatureHash': (attempts.last as Map)['sha256'],
          'reviewedBy': db.currentUser!.id,
          'reviewedAt': DateTime.now().toIso8601String(),
        });
        version['reviews'] = reviews;
        flow['status'] = switch (decision) {
          'confirm' => 'confirmed',
          'retry' => 'newSignature',
          _ => 'rejected',
        };
      }, roles: {UserRole.manager});

  Future<void> storeFinalPdf(
          String id, Uint8List pdf, Map<String, dynamic> finalEvidence) =>
      db.transaction('contrato:pdf:$id', (state) {
        final app = _app(state, id);
        final flow = _flow(app);
        if (flow['status'] != 'confirmed' || !_isPdf(pdf)) {
          throw StateError('Revisa la firma antes de generar el PDF.');
        }
        final version = _current(flow);
        if (version['finalPdf'] != null) {
          throw StateError('El contrato definitivo ya fue guardado.');
        }
        final fields = {
          ...Map<String, dynamic>.from(version['fields'] as Map),
          ...finalEvidence,
          'accepted': true,
          'identityVerified': true,
          'product': 'personalMonthlyVoluntary',
        };
        PanamaContract.validate(
            fields,
            CreditTerms.fromMap(
                Map<String, dynamic>.from(app['terms'] as Map)));
        version['finalEvidence'] = Map<String, dynamic>.from(finalEvidence);
        version['finalPdf'] = base64Encode(pdf);
        version['finalPdfSha256'] = digest(pdf);
      }, roles: {UserRole.manager});

  static void validateEvidence(Map<String, dynamic> app) {
    final flow = app['contractFlow'];
    if (flow is! Map) return; // Historical approvals retain their old path.
    if (flow['status'] != 'confirmed') {
      throw StateError('Confirma el contrato y la firma antes de formalizar.');
    }
    final versions = flow['versions'] as List? ?? [];
    if (versions.isEmpty) throw StateError('Falta el contrato.');
    final version = Map<String, dynamic>.from(versions.last as Map);
    if (version['contractHash'] != contractHash(app, version) ||
        version['finalPdf'] is! String ||
        !_isPdf(base64Decode(version['finalPdf'] as String)) ||
        version['finalPdfSha256'] !=
            digest(base64Decode(version['finalPdf'] as String))) {
      throw StateError('El contrato o su PDF fue alterado.');
    }
    final signatures = version['signatures'] as List? ?? [];
    if (signatures.isEmpty) throw StateError('Falta la firma del cliente.');
    final signature = signatures.last as Map;
    if (signature['contractHash'] != version['contractHash'] ||
        !_isPng(base64Decode(signature['bytes'] as String)) ||
        signature['sha256'] !=
            digest(base64Decode(signature['bytes'] as String))) {
      throw StateError('La firma no corresponde al contrato.');
    }
  }

  static void validateStoredApplication(Map<String, dynamic> app) {
    final docs = app['identityDocs'] as Map? ?? {};
    for (final side in const ['front', 'back']) {
      final document = docs[side];
      if (document == null) continue;
      if (document is! Map || document['bytes'] is! String) {
        throw ArgumentError('Documento de identidad inválido.');
      }
      final bytes = base64Decode(document['bytes'] as String);
      if (bytes.isEmpty ||
          bytes.length > maxImageBytes ||
          !(_isPng(bytes) || _isJpeg(bytes)) ||
          document['sha256'] != digest(bytes)) {
        throw ArgumentError('Documento de identidad alterado.');
      }
    }
    final flow = app['contractFlow'];
    if (flow == null) return;
    if (flow is! Map ||
        app['status'] != 'approved' ||
        !const {
          'toCreate',
          'draft',
          'pendingSignature',
          'signatureReview',
          'newSignature',
          'confirmed',
          'rejected'
        }.contains(flow['status'])) {
      throw ArgumentError('Estado contractual inválido.');
    }
    final versions = flow['versions'];
    if (versions is! List) throw ArgumentError('Versiones inválidas.');
    final ids = <String>{};
    for (final raw in versions) {
      if (raw is! Map ||
          raw['id'] is! String ||
          !ids.add(raw['id'] as String)) {
        throw ArgumentError('Versión contractual duplicada.');
      }
      final version = Map<String, dynamic>.from(raw);
      if (version['contractHash'] != null &&
          version['contractHash'] != contractHash(app, version)) {
        throw ArgumentError('Contenido contractual alterado.');
      }
      for (final rawSignature in version['signatures'] as List? ?? []) {
        if (rawSignature is! Map || rawSignature['bytes'] is! String) {
          throw ArgumentError('Firma inválida.');
        }
        final bytes = base64Decode(rawSignature['bytes'] as String);
        if (bytes.isEmpty ||
            bytes.length > maxSignatureBytes ||
            !_isPng(bytes) ||
            rawSignature['sha256'] != digest(bytes) ||
            rawSignature['contractHash'] != version['contractHash']) {
          throw ArgumentError('Firma alterada.');
        }
      }
      if (version['finalPdf'] != null) {
        final bytes = base64Decode(version['finalPdf'] as String);
        if (!_isPdf(bytes) || version['finalPdfSha256'] != digest(bytes)) {
          throw ArgumentError('PDF contractual alterado.');
        }
      }
    }
    if (flow['status'] == 'confirmed' &&
        versions.isNotEmpty &&
        (versions.last as Map)['finalPdf'] != null) {
      validateEvidence(app);
    }
  }
}
