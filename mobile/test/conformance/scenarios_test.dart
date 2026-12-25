import 'dart:convert';
import 'dart:io';

import 'package:disaster_mesh/mesh/models/delivery_state.dart';
import 'package:disaster_mesh/mesh/protocol/bytes.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/protocol/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/forge.dart';
import '../support/test_mesh.dart';

/// Runs `protocol/test-vectors/conformance-scenarios.json` against the real
/// mesh engine. The simulator runs the same file, so both implementations
/// are held to the same routing outcomes.
void main() {
  final file = File('../protocol/test-vectors/conformance-scenarios.json');
  final doc = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

  const sosNames = {
    SosStatus.active: 'ACTIVE',
    SosStatus.assistanceOffered: 'ASSISTANCE_OFFERED',
    SosStatus.assistanceReported: 'ASSISTANCE_REPORTED',
    SosStatus.resolvedBySender: 'RESOLVED_BY_SENDER',
    SosStatus.cancelled: 'CANCELLED',
    SosStatus.expired: 'EXPIRED',
  };

  for (final scenario in (doc['scenarios'] as List).cast<Map<String, dynamic>>()) {
    test(scenario['name'] as String, () async {
      final mesh = TestMesh();
      addTearDown(mesh.dispose);
      final names = (scenario['nodes'] as List).cast<String>();
      for (final n in names) {
        await mesh.add(n);
      }
      // "Every node knows every other node's identity card."
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          await mesh.introduce(names[i], names[j]);
        }
      }
      final ids = <String, String>{};
      final kinds = <String, String>{};
      final authors = <String, String>{};
      final configured = <(String, String)>{};
      final failed = <String>{};

      var index = 0;
      for (final step in (scenario['steps'] as List).cast<Map<String, dynamic>>()) {
        final where = '${scenario['name']} step ${index++}: ${jsonEncode(step)}';
        final ttl = step['ttlMs'] == null ? null : Duration(milliseconds: step['ttlMs'] as int);
        final maxHops = step['maxHops'] as int?;
        switch (step['op'] as String) {
          case 'link':
            final pair = (step['a'] as String, step['b'] as String);
            configured.add(pair);
            mesh.link(pair.$1, pair.$2);
          case 'unlink':
            final a = step['a'] as String, b = step['b'] as String;
            configured.removeWhere((p) => (p.$1 == a && p.$2 == b) || (p.$1 == b && p.$2 == a));
            mesh.unlink(a, b);
          case 'fail':
            failed.add(step['node'] as String);
            mesh[step['node'] as String].transport.fail();
          case 'recover':
            final node = step['node'] as String;
            failed.remove(node);
            mesh[node].transport.recover();
            for (final p in configured) {
              if ((p.$1 == node || p.$2 == node) &&
                  !failed.contains(p.$1) &&
                  !failed.contains(p.$2)) {
                mesh.link(p.$1, p.$2);
              }
            }
          case 'send_dm':
            final from = step['from'] as String;
            ids[step['id'] as String] = await mesh[from].engine.sendDirectMessage(
                  mesh[step['to'] as String].id,
                  step['text'] as String,
                  ttl: ttl,
                  maxHops: maxHops,
                );
            kinds[step['id'] as String] = 'dm';
            authors[step['id'] as String] = from;
          case 'send_sos':
            final from = step['from'] as String;
            ids[step['id'] as String] = await mesh[from].engine.sendSos(
                  category: SosCategory.other,
                  ttl: ttl,
                  maxHops: maxHops,
                );
            kinds[step['id'] as String] = 'sos';
            authors[step['id'] as String] = from;
          case 'cancel_sos':
            ids[step['id'] as String] =
                await mesh[step['from'] as String].engine.cancelSos(ids[step['sos']]!);
            kinds[step['id'] as String] = 'other';
          case 'forge_cancel_sos':
            // The forger signs with its own key and hands the envelope to
            // every neighbour, exactly as a modified client could.
            final from = step['from'] as String;
            final env = await forgeEnvelope(
              mesh.crypto,
              mesh[from].identity,
              type: MessageType.sosCancel,
              payload: SosCancelPayload(
                emergencyId: hexDecode(ids[step['sos']]!),
                reason: 'forged',
              ).encode(),
              createdAt: mesh.now,
            );
            ids[step['id'] as String] = env.idHex;
            kinds[step['id'] as String] = 'other';
            for (final other in names) {
              if (other != from && mesh.medium.linked(from, other)) {
                mesh[other].transport.injectPayload(from, frameOf(env));
              }
            }
          case 'advance':
            mesh.advance(Duration(milliseconds: step['ms'] as int));
            await mesh.maintain();
          case 'expect_received':
            final label = step['id'] as String;
            final node = mesh[step['node'] as String];
            final id = ids[label]!;
            final bool received;
            if (kinds[label] == 'dm') {
              received = (await node.messages()).where((m) => m.id == id && !m.outgoing).length == 1;
            } else if (kinds[label] == 'sos') {
              received = await node.store.emergency(id) != null && authors[label] != node.name;
            } else {
              received = await node.hasSeen(id);
            }
            expect(received, step['value'], reason: where);
          case 'expect_state':
            final label = step['id'] as String;
            final message = await mesh[authors[label]!].message(ids[label]!);
            expect(DeliveryState.values[message!.state].scenarioName, step['state'], reason: where);
          case 'expect_holds':
            expect(
              await mesh[step['node'] as String].holdsBody(ids[step['id']]!),
              step['value'],
              reason: where,
            );
          case 'expect_sos_status':
            final alert = await mesh[step['node'] as String].store.emergency(ids[step['sos']]!);
            final status =
                alert == null ? 'UNKNOWN' : sosNames[SosStatus.fromCode(alert.status)!];
            expect(status, step['status'], reason: where);
          default:
            fail('unknown op in $where');
        }
        await mesh.settle();
      }
    });
  }
}
