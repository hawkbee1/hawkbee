import 'dart:convert';

import 'package:battle_backend/battle_backend.dart';
import 'package:create_battle/main.dart' as function;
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
  Future<bool> isAdmin(String accountId) async => accountId == 'admin';
}

Execution _as(String caller, Object? body) =>
    Execution(caller: caller, body: body, client: Client());

void main() {
  group('create_battle function', () {
    test('SOC-16 SOC-20 an admin plans a battle and starts it', () async {
      final wars = Wars(
        rows: MemoryRows(),
        admins: _Admins(),
        data: function.planData,
      );
      await wars.create(caller: 'admin', warId: 'w-1');

      final planned = await function.respond(
        _as('admin', {
          'action': 'plan',
          'warId': 'w-1',
          'battleId': 'b-1',
          'mapId': 'valley',
          'seed': 3,
        }),
        wars,
      );
      final started = await function.respond(
        _as('admin', {'action': 'start', 'battleId': 'b-1'}),
        wars,
      );

      expect(planned['status'], 'planned');
      expect(started['status'], 'running');
      // The seed only in the seeds table, which no client reads.
      expect(planned, isNot(contains('seed')));
      expect(started, isNot(contains('seed')));
      expect(
        SeedRow.fromData(
          (await wars.rows.get(AppwriteIds.battleSeedsTableId, 'b-1'))!,
        ).seed,
        3,
      );
    });

    test('a battle planned without a seed gets one drawn at random, so two '
        'such battles do not share it', () async {
      final wars = Wars(
        rows: MemoryRows(),
        admins: _Admins(),
        data: function.planData,
      );
      await wars.create(caller: 'admin', warId: 'w-1');
      Future<int> plannedWithoutSeed(String battleId) async {
        await function.respond(
          _as('admin', {
            'action': 'plan',
            'warId': 'w-1',
            'battleId': battleId,
            'mapId': 'valley',
          }),
          wars,
        );
        return SeedRow.fromData(
          (await wars.rows.get(AppwriteIds.battleSeedsTableId, battleId))!,
        ).seed;
      }

      final first = await plannedWithoutSeed('b-1');
      final second = await plannedWithoutSeed('b-2');

      expect(first, isNot(second));
      for (final seed in [first, second]) {
        expect(seed, inInclusiveRange(0, function.seedRange - 1));
      }
    });

    test('COMBAT-02 UNIT-44 a testing battle carries its settings', () async {
      final wars = Wars(
        rows: MemoryRows(),
        admins: _Admins(),
        data: function.planData,
      );
      await wars.create(caller: 'admin', warId: 'w-1');

      final planned = await function.respond(
        _as('admin', {
          'action': 'plan',
          'warId': 'w-1',
          'battleId': 'b-1',
          'mapId': 'valley',
          'seed': 3,
          'settings': {
            'ap': {'recovery_delay_s': 1},
            'test_units': true,
          },
        }),
        wars,
      );

      expect(
        planned['settings'],
        '{"ap":{"recovery_delay_s":1},"test_units":true}',
      );
      expect((await wars.battle('b-1')).settings['test_units'], isTrue);
    });

    test('answers 400 to an unknown action', () async {
      final unknown = _Context({'action': 'win'}, caller: 'admin');
      await function.main(unknown);
      expect(unknown.res.status, 400);
    });

    test('runs on the tables of its project', () {
      expect(function.appwriteWars(Client()).rows, isA<AppwriteRows>());
    });
  });
}
