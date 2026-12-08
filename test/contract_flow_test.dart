import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:contador_engine/models/credit_engine.dart';
import 'package:contador_engine/screens/contract_flow_screen.dart';
import 'package:contador_engine/services/contract_flow_service.dart';
import 'package:contador_engine/services/credit_service.dart';
import 'package:contador_engine/services/local_database_service.dart';
import 'package:contador_engine/utils/credit_documents.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'support/contract_flow_fixture.dart';
import 'support/panama_contract_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = LocalDatabaseService();
  final credit = CreditService(database: db);
  final contracts = ContractFlowService(database: db);
  late Directory directory;
  Future<void> login(String role) =>
      db.signIn('$role@contador.local', 'ContadorLocal2026!');

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('contract_flow');
    Hive.init(directory.path);
    await db.init();
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('fotos privadas, nueva foto solicitada y respaldo íntegro', () async {
    await login('cliente');
    final id = await credit.create(
        'Equipo de prueba',
        const CreditTerms(principal: 1000, annualRate: 12, months: 12),
        const FinancialProfile(income: 2000, expenses: 500, debtPayments: 100));
    await addDemoIdentity(id, database: db);
    await credit.submit(id);
    await login('analista');
    expect(credit.applications.single.containsKey('identityDocs'), false);
    await expectLater(
        contracts.reviewIdentity(id, 'front', 'correct', ''), throwsStateError);
    await credit.evaluate(id);
    await credit.decide(id, 'advance', 'Evaluación favorable');
    await login('cumplimiento');
    expect(credit.applications.single['identityDocs'], isA<Map>());
    await contracts.reviewIdentity(
        id, 'front', 'retake', 'La foto está borrosa');
    await login('cliente');
    expect(() => credit.applications.single['identityDocs'], returnsNormally);
    await contracts.saveIdentity(id, 'front', demoImage);
    await login('cumplimiento');
    await contracts.reviewIdentity(id, 'front', 'correct', '');
    await contracts.reviewIdentity(id, 'back', 'correct', '');
    await credit.decide(id, 'advance', 'Documentos revisados');
    await login('admin');
    await credit.decide(id, 'advance', 'Solicitud aprobada');
    expect(jsonEncode(db.auditLog()), isNot(contains(base64Encode(demoImage))));
    final cash = db.readPortfolio()['settings'];
    await confirmDemoContract(id, db, credit);
    expect((credit.applications.single['contractFlow'] as Map)['status'],
        'confirmed');
    expect(db.readPortfolio()['settings'], cash);
    final backup = jsonDecode(jsonEncode(db.exportBusinessBackup()))
        as Map<String, dynamic>;
    await db.restoreBusinessBackup(backup);
    final broken = jsonDecode(jsonEncode(backup)) as Map<String, dynamic>;
    final application =
        (broken['business']['applications'] as List).single as Map;
    ((application['identityDocs'] as Map)['front'] as Map)['sha256'] =
        'alterado';
    await expectLater(db.restoreBusinessBackup(broken), throwsArgumentError);
  });

  test('firma ligada a versión y revisión manual con historial', () async {
    await login('cliente');
    final id = await credit.create(
        'Equipo de prueba',
        const CreditTerms(principal: 1000, annualRate: 12, months: 12),
        const FinancialProfile(income: 2000, expenses: 500, debtPayments: 100));
    await addDemoIdentity(id, database: db);
    await credit.submit(id);
    await login('analista');
    await credit.evaluate(id);
    await credit.decide(id, 'advance', 'Evaluación favorable');
    await login('cumplimiento');
    await credit.decide(id, 'advance', 'Documentos revisados');
    await login('admin');
    await credit.decide(id, 'advance', 'Solicitud aprobada');
    await expectLater(
        credit.formalize(id, 'x', 'Referencia inicial',
            contract: testPanamaContract),
        throwsStateError);
    await contracts.saveDraft(id, testPanamaContract);
    await contracts.sendToClient(id);
    await login('cliente');
    await expectLater(
        contracts.sign(id, demoImage, accepted: false), throwsArgumentError);
    await contracts.sign(id, demoImage, accepted: true);
    await login('admin');
    await contracts.reviewSignature(id, 'retry', 'Firma poco clara');
    await login('cliente');
    await contracts.sign(id, demoImage, accepted: true);
    await login('admin');
    await contracts.reviewSignature(id, 'confirm', 'Revisión visual');
    final version = ((credit.applications.single['contractFlow']
            as Map)['versions'] as List)
        .last as Map;
    expect(version['signatures'], hasLength(2));
    expect(version['reviews'], hasLength(2));
    final evidence = {
      'signedDocument': testPanamaContract['signedDocument'],
      'copyDelivery': testPanamaContract['copyDelivery'],
    };
    final pdfBytes = Uint8List.fromList(
        await CreditDocuments.finalContractPdfBytes(credit.applications.single,
            Map<String, dynamic>.from(version), evidence));
    expect(ascii.decode(pdfBytes.take(5).toList()), '%PDF-');
    await contracts.storeFinalPdf(id, pdfBytes, evidence);
    await expectLater(contracts.storeFinalPdf(id, pdfBytes, testPanamaContract),
        throwsStateError);
    await contracts.startNewVersion(id);
    final updated = credit.applications.single['contractFlow'] as Map;
    expect(updated['status'], 'draft');
    expect(updated['versions'], hasLength(2));
    await expectLater(
        credit.formalize(id, 'x', 'Referencia nueva',
            contract: testPanamaContract),
        throwsStateError);
  });

  testWidgets('el cliente ve su contrato y dibuja una firma antes de enviarla',
      (tester) async {
    late String id;
    await tester.runAsync(() async {
      await login('cliente');
      id = await credit.create(
          'Equipo de prueba',
          const CreditTerms(principal: 1000, annualRate: 12, months: 12),
          const FinancialProfile(
              income: 2000, expenses: 500, debtPayments: 100));
      await addDemoIdentity(id, database: db);
      await credit.submit(id);
      await login('analista');
      await credit.evaluate(id);
      await credit.decide(id, 'advance', 'Evaluación favorable');
      await login('cumplimiento');
      await credit.decide(id, 'advance', 'Documentos revisados');
      await login('admin');
      await credit.decide(id, 'advance', 'Solicitud aprobada');
      await contracts.saveDraft(id, testPanamaContract);
      await contracts.sendToClient(id);
      await login('cliente');
    });
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester
        .pumpWidget(MaterialApp(home: ContractFlowScreen(applicationId: id)));
    await tester.pumpAndSettle();
    expect(find.text('Tienes un contrato pendiente de firma.'), findsOneWidget);
    expect(find.byType(SignaturePad), findsOneWidget);
    expect(find.text('Firmar y enviar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
