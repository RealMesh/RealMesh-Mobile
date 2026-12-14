import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/models/private_channel.dart';

void main() {
  test('a channel message from the node keeps its channel', () {
    final m = MeshMessage.fromNotification(
        {'id': 1, 'from': 'ceca@zemun', 'message': 'zdravo', 'channel': '#porodica'}, 'ana@bg');
    expect(m.channel, 'porodica');
    expect(m.to, '#porodica');
    expect(m.isPublic, isFalse);
    expect(m.isDirect, isFalse);
    final again = MeshMessage.fromJson(m.toJson());
    expect(again.channel, 'porodica');
  });

  test('svet and direct messages have no channel', () {
    final svet = MeshMessage.fromNotification({'id': 1, 'from': 'x@y', 'message': 'a', 'channel': 'svet'}, 'ana@bg');
    final direct = MeshMessage.fromNotification({'id': 2, 'from': 'x@y', 'message': 'b', 'channel': 'direct'}, 'ana@bg');
    expect(svet.channel, isNull);
    expect(direct.channel, isNull);
    expect(direct.isDirect, isTrue);
  });

  test('channel list, names and keys', () {
    final list = PrivateChannel.listFromJson({
      'channels': [
        {'name': 'porodica', 'key': 'AQgPFh0kKzI5QEdOVVxjag'},
      ],
    });
    expect(list.single.address, '#porodica');
    expect(PrivateChannel.isValidName('porodica'), isTrue);
    expect(PrivateChannel.isValidName('Porodica'), isFalse);
    expect(PrivateChannel.isValidName('x'), isFalse);
    expect(PrivateChannel.isValidKey('AQgPFh0kKzI5QEdOVVxjag'), isTrue);
    expect(PrivateChannel.isValidKey('kratko'), isFalse);
  });
}
