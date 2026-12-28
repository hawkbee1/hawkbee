import 'dart:convert';

import 'package:battle_backend/battle_backend.dart';
import 'package:dart_appwrite/dart_appwrite.dart';
import 'package:end_battle/main.dart' as function;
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
  Future<bool> isAdmin(String accountId) async => accountId == 'admin';
}

Execution _as(String caller, Object? body) =>
    Execution(caller: caller, body: body, client: Client());

void main() {
  group('end_battle function', () {
    test('UNIT-30 carries over the battle whose row was updated', () async {
      final wars = Wars(
        rows: MemoryRows(),
        admins: _Admins(),
        data: function.planData,
      );
      await wars.create(caller: 'admin', warId: 'w-1');
      await wars.plan(
        caller: 'admin',
        warId: 'w-1',
        battleId: 'b-1',
        mapId: 'valley',
        seed: 1,
      );

      expect(await function.respond(_as('', {r'$id': 'b-1'}), wars), {
        'carried': false,
      });
    });

    test('UNIT-30 decision 232 carries over an ended battle with the result '
        'its host wrote in the table no client reads', () async {
      final rows = MemoryRows();
      final wars = Wars(rows: rows, admins: _Admins(), data: function.planData);
      await wars.create(caller: 'admin', warId: 'w-1');
      final section = await wars.join(caller: 'p-1', warId: 'w-1');
      await wars.plan(
        caller: 'admin',
        warId: 'w-1',
        battleId: 'b-1',
        mapId: 'valley',
        seed: 1,
      );
      await wars.start(caller: 'admin', battleId: 'b-1');
      // As the host ends it: the result first, then the update of its row
      // that starts this function.
      await rows.put(
        AppwriteIds.battleResultsTableId,
        'b-1',
        ResultRow(
          result: BattleResult(
            winner: 'team-1',
            sections: {section.id: const KeptSection(money: 777, xp: 12)},
          ),
        ).toData(),
      );
      await rows.update(AppwriteIds.battlesTableId, 'b-1', {
        'status': BattleStatus.ended.name,
        'winner': 'team-1',
      });

      expect(await function.respond(_as('', {r'$id': 'b-1'}), wars), {
        'carried': true,
      });
      expect((await wars.kept(section.id)).money, 777);
      expect((await wars.battle('b-1')).status, BattleStatus.closed);
    });

    test('answers 400 to an update that names no battle', () async {
      final event = _Context(const {'status': 'ended'});
      await function.main(event);
      expect(event.res.status, 400);
    });

    test('runs on the tables of its project', () {
      expect(function.appwriteWars(Client()).rows, isA<AppwriteRows>());
    });
  });
}
