import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;
import 'package:contador_engine/services/contract_flow_service.dart';
import 'package:contador_engine/services/credit_service.dart';
import 'package:contador_engine/services/local_database_service.dart';

import 'panama_contract_fixture.dart';

final demoImage = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAQSURBVBhXY2BgYPgPxRAAABf6Af/EanvKAAAAAElFTkSuQmCC');

Future<void> addDemoIdentity(String id,
    {LocalDatabaseService? database}) async {
  final contracts = ContractFlowService(database: database);
  await contracts.saveIdentity(id, 'front', demoImage);
  await contracts.saveIdentity(id, 'back', demoImage);
}

Future<void> confirmDemoContract(
    String id, LocalDatabaseService db, CreditService credit) async {
  final contracts = ContractFlowService(database: db);
  await contracts.saveDraft(id, testPanamaContract);
  await contracts.sendToClient(id);
  await db.signIn('cliente@contador.local', 'ContadorLocal2026!');
  await contracts.sign(id, demoImage, accepted: true);
  await db.signIn('admin@contador.local', 'ContadorLocal2026!');
  await contracts.reviewSignature(id, 'confirm', 'Revisión visual de prueba');
  final pdf = pw.Document()
    ..addPage(pw.Page(build: (_) => pw.Text('Contrato ficticio de prueba')));
  final bytes = Uint8List.fromList(await pdf.save());
  await contracts.storeFinalPdf(id, bytes, {
    'signedDocument': testPanamaContract['signedDocument'],
    'copyDelivery': testPanamaContract['copyDelivery'],
  });
}
