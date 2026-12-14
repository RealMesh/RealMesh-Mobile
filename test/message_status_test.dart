import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';

void main() {
  test('relayed is an in-between step', () {
    expect(MeshMessage.afterDeliveryReport(MessageStatus.queued, 'relayed'), MessageStatus.relayed);
    expect(MeshMessage.afterDeliveryReport(MessageStatus.relayed, 'delivered'), MessageStatus.delivered);
    expect(MeshMessage.afterDeliveryReport(MessageStatus.relayed, 'failed'), MessageStatus.failed);
    // A late "relayed" never hides the final answer
    expect(MeshMessage.afterDeliveryReport(MessageStatus.delivered, 'relayed'), MessageStatus.delivered);
    expect(MeshMessage.afterDeliveryReport(MessageStatus.failed, 'relayed'), MessageStatus.failed);
  });

  test('an unfinished message reads as failed after a restart, and can be sent again', () {
    final m = MeshMessage(
      id: 5, from: 'ana@bg', to: 'ceca@zemun', text: 'x',
      isPublic: false, isOutgoing: true, timestamp: DateTime(2026), status: MessageStatus.relayed);
    final loaded = MeshMessage.fromJson(m.toJson());
    expect(loaded.status, MessageStatus.failed);
    expect(loaded.canRetry, isTrue);
  });

  test('public messages are not offered for sending again', () {
    final m = MeshMessage(
      id: 5, from: 'ana@bg', to: 'svet', text: 'x',
      isPublic: true, isOutgoing: true, timestamp: DateTime(2026), status: MessageStatus.failed);
    expect(m.canRetry, isFalse);
  });
}
