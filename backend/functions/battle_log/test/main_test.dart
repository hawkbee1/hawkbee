import 'dart:convert';

import 'package:battle_backend/battle_backend.dart';
import 'package:battle_log/main.dart' as function;
import 'package:battle_stats/battle_stats.dart';
import 'package:dart_appwrite/dart_appwrite.dart';
import 'package:hawkbee_schema/hawkbee_schema.dart';
import 'package:test/test.dart';

class _Request {
  new(Object? body, this.headers)
    : bodyText = body == null ? '' : jsonEncode(body);

  final String bodyText;
  final Map<String, String> headers;
}

class _Response {
  int? status;
  Object? body;

  Object json(Object data, int status) {
    this.status = status;
    return body = data;
  }
}

class _Context {
  new(Object? body, {String? caller})
    : req = _Request(body, {'x-appwrite-user-id': ?caller});

  final _Request req;
  final res = _Response();

  void log(String message) {}
}

final class _Admins implements Admins {
  @override
  Future<bool> isAdmin(String accountId) async => false;
}

final class _Files implements BattleLogFiles {
  final files = <String, String>{};

  @override
  Future<String?> read(String fileId) async => files[fileId];
}

final class _Names implements PlayerNames {
  @override
  Future<String?> nameOf(String accountId) async =>
      accountId == 'a-red' ? 'Camille' : null;
}

void main() {
  group('battle_log function', () {
    test('decision 249 a player reads the whole log, named; a stranger is '
        'refused', () async {
      final wars = Wars(
        rows: MemoryRows(),
        admins: _Admins(),
        data: function.planData,
      );
      final red = sectionIdOf('w-1', 'a-red');
      final blue = sectionIdOf('w-1', 'a-blue');
      await wars.rows.put(
        AppwriteIds.battlesTableId,
        'b-1',
        BattleRow(
          id: 'b-1',
          warId: 'w-1',
          mapId: 'valley',
          seed: 1,
          status: BattleStatus.ended,
          teams: {
            'red': [red],
            'blue': [blue],
          },
        ).toData(),
      );
      final files = _Files()
        ..files[battleLogFileId('b-1')] = encodeLogLines([
          LogLine(
            at: const Duration(seconds: 2),
            sectionId: red,
            player: 'a-red',
          ),
        ]);
      final logs = BattleLogs(wars: wars, files: files, names: _Names());
      Execution as(Object? body) =>
          Execution(caller: 'a-red', body: body, client: Client());

      final answer = await logs.respond(as(const {'battle': 'b-1'}));

      expect(answer['section'], red);
      expect(answer['lines'], [
        {
          'at': 2000,
          'section': red,
          'player': 'Camille',
          'results': <Object?>[],
        },
      ]);
      expect(
        () => logs.respond(
          Execution(
            caller: 'a-green',
            body: const {'battle': 'b-1'},
            client: Client(),
          ),
        ),
        throwsA(isA<Refused>()),
      );
    });

    test('answers 401 to an execution of nobody, 400 to one with no '
        'battle', () async {
      final nobody = _Context(const {'battle': 'b-1'});
      await function.main(nobody);
      expect(nobody.res.status, 401);

      final noBattle = _Context(const {}, caller: 'a-red');
      await function.main(noBattle);
      expect(noBattle.res.status, 400);
    });

    test('runs on the tables, bucket and users of its project', () {
      final logs = function.appwriteBattleLogs(Client());
      expect(logs.wars.rows, isA<AppwriteRows>());
      expect(logs.files, isA<AppwriteBattleLogFiles>());
      expect(logs.names, isA<AppwritePlayerNames>());
    });
  });
}
