import 'dart:convert';

import 'package:hawkbee_schema/hawkbee_schema.dart';
import 'package:test/test.dart';

void main() {
  const unit = KeptUnit(
    id: 'cmd-1',
    type: 'commander',
    xpEarned: 12.5,
    xpUnspent: 2,
    tree: {'hp': 2},
    weapon: 'rifle',
  );
  const kept = KeptSection(
    money: 900,
    xp: 40.5,
    weapons: ['mortar'],
    units: [
      unit,
      KeptUnit(id: 'sol-1', type: 'soldier'),
    ],
  );

  /// The data of [data] once written to a table and read back as JSON.
  RowData stored(RowData data) =>
      jsonDecode(jsonEncode(data)) as Map<String, Object?>;

  group('row models', () {
    test('a war reads back what it writes', () {
      const war = WarRow(
        id: 'w-1',
        minStartingMoney: 1000,
        planned: ['b-2'],
        current: 'b-1',
        sections: {'acc-1': 's-1'},
      );
      final again = WarRow.fromData('w-1', stored(war.toData()));

      expect(again.toData(), war.toData());
      expect(again.id, 'w-1');
    });

    test('a battle reads back what it writes', () {
      const battle = BattleRow(
        id: 'b-1',
        warId: 'w-1',
        mapId: 'valley',
        status: BattleStatus.ended,
        teams: {
          'team-1': ['s-1'],
          'team-2': [],
        },
        host: 'host-1',
        winner: 'team-1',
      );
      final again = BattleRow.fromData('b-1', stored(battle.toData()));

      expect(again.toData(), battle.toData());
      expect(again.winner, 'team-1');
      expect(
        again.copyWith(teams: const {'team-1': []}).toData()['status'],
        'ended',
      );
      expect(
        again.copyWith(status: BattleStatus.closed, statsDone: true).toData(),
        {...battle.toData(), 'status': 'closed', 'stats_done': true},
      );
      expect(again.copyWith(host: () => 'host-2', winner: 'team-2').toData(), {
        ...battle.toData(),
        'host': 'host-2',
        'winner': 'team-2',
      });
      expect(again.copyWith(host: () => null).toData()['host'], isNull);
    });

    test('decision 232 a battle writes no result, and reads a row written '
        'before the results moved out', () {
      const battle = BattleRow(
        id: 'b-1',
        warId: 'w-1',
        mapId: 'valley',
        status: BattleStatus.ended,
        winner: 'team-1',
      );
      final data = stored(battle.toData());

      expect(data, isNot(contains('result')));
      expect(
        BattleRow.fromData('b-1', {
          ...data,
          'result': '{"winner":"team-1","sections":{},"earned":{}}',
        }).toData(),
        battle.toData(),
      );
    });

    test("UNIT-30 SOC-47 a battle's result reads back what it writes", () {
      const row = ResultRow(
        result: BattleResult(
          winner: 'team-1',
          sections: {'s-1': kept},
          earned: {'s-1': 4.5},
        ),
      );
      final again = ResultRow.fromData(stored(row.toData()));

      expect(again.toData(), row.toData());
      expect(again.result.winner, 'team-1');
      expect(again.result.sections['s-1']!.units.first.tree, {'hp': 2});
      expect(again.result.earned, {'s-1': 4.5});
      expect(
        const ResultRow(
          result: BattleResult(winner: 'team-2', sections: {}),
        ).toData(),
        {'result': '{"winner":"team-2","sections":{},"earned":{}}'},
      );
    });

    test('a battle keeps the settings it overrides (decision 238)', () {
      const battle = BattleRow(
        id: 'b-1',
        warId: 'w-1',
        mapId: 'valley',
        settings: {
          'ap': {'recovery_delay_s': 1},
          'test_units': true,
        },
      );
      final again = BattleRow.fromData('b-1', stored(battle.toData()));

      expect(again.settings, battle.settings);
      expect(again.toData(), battle.toData());
      expect(
        again.copyWith(status: BattleStatus.running).settings,
        battle.settings,
      );
    });

    test('a battle with no settings writes none and reads a row without '
        'the column', () {
      const battle = BattleRow(id: 'b-1', warId: 'w-1', mapId: 'valley');
      final data = stored(battle.toData());

      expect(data['settings'], isNull);
      expect(BattleRow.fromData('b-1', data).settings, isEmpty);
      expect(
        BattleRow.fromData('b-1', {...data}..remove('settings')).settings,
        isEmpty,
      );
    });

    test('a battle writes no seed, and reads a row written before the seeds '
        'moved out', () {
      const battle = BattleRow(id: 'b-1', warId: 'w-1', mapId: 'valley');
      final data = stored(battle.toData());

      expect(data, isNot(contains('seed')));
      expect(
        BattleRow.fromData('b-1', {...data, 'seed': 7}).toData(),
        battle.toData(),
      );
    });

    test('a seed reads back what it writes', () {
      const seed = SeedRow(seed: 1234567);

      expect(SeedRow.fromData(stored(seed.toData())).seed, 1234567);
      expect(() => SeedRow.fromData(const {}), throwsFormatException);
      expect(
        () => SeedRow.fromData(const {'seed': '7'}),
        throwsFormatException,
      );
    });

    test('a battle row whose settings are not a map is refused', () {
      const battle = BattleRow(id: 'b-1', warId: 'w-1', mapId: 'valley');

      expect(
        () => BattleRow.fromData('b-1', {
          ...stored(battle.toData()),
          'settings': '[1]',
        }),
        throwsFormatException,
      );
    });

    test('a section, a guild and an API key read back what they write', () {
      const section = SectionRow(
        id: 's-1',
        warId: 'w-1',
        accountId: 'acc-1',
        guildId: 'g-1',
      );
      const guild = GuildRow(
        id: 'g-1',
        warId: 'w-1',
        roles: {'s-1': 'chief'},
        xp: 3,
        optedIn: true,
      );
      const key = ApiKeyRow(accountId: 'acc-1', hash: 'ab', revoked: true);

      expect(
        SectionRow.fromData('s-1', stored(section.toData())).toData(),
        section.toData(),
      );
      expect(
        section.copyWith(guildId: () => null).toData()['guild_id'],
        isNull,
      );
      expect(
        GuildRow.fromData('g-1', stored(guild.toData())).toData(),
        guild.toData(),
      );
      expect(ApiKeyRow.fromData(stored(key.toData())).toData(), key.toData());
    });

    test('UNIT-45, UNIT-46: a section reads back its names', () {
      const section = SectionRow(
        id: 's-1',
        warId: 'w-1',
        accountId: 'acc-1',
        name: 'Blue One',
        unitNames: {'cmd-1': 'Big Joe'},
      );
      final again = SectionRow.fromData('s-1', stored(section.toData()));

      expect(again.toData(), equals(section.toData()));
      expect(again.name, equals('Blue One'));
      expect(again.unitNames, equals({'cmd-1': 'Big Joe'}));
    });

    test('UNIT-45, UNIT-46: a section with no name given writes none', () {
      const section = SectionRow(id: 's-1', warId: 'w-1', accountId: 'acc-1');

      expect(section.toData()['name'], isNull);
      expect(section.toData()['unit_names'], isNull);
    });

    test('a section row written before the names reads', () {
      final old = stored(
        const SectionRow(id: 's-1', warId: 'w-1', accountId: 'acc-1').toData(),
      )..removeWhere((key, _) => key == 'name' || key == 'unit_names');
      final section = SectionRow.fromData('s-1', old);

      expect(section.name, isNull);
      expect(section.unitNames, isEmpty);
    });

    test('decision 232 a section writes nothing of what it keeps, and reads '
        'a row written before that moved out', () {
      const section = SectionRow(
        id: 's-1',
        warId: 'w-1',
        accountId: 'acc-1',
        guildId: 'g-1',
        name: 'Blue One',
      );
      final data = stored(section.toData());

      expect(data, isNot(contains('kept')));
      expect(
        SectionRow.fromData('s-1', {
          ...data,
          'kept': jsonEncode(kept.toJson()),
        }).toData(),
        section.toData(),
      );
    });

    test('UNIT-30 what a section keeps reads back what it writes', () {
      const row = KeptRow(kept: kept);
      final again = KeptRow.fromData(stored(row.toData()));

      expect(again.toData(), row.toData());
      expect(again.kept.units.first.tree, {'hp': 2});
      expect(again.kept.weapons, ['mortar']);
    });

    test('a section changes its names and keeps them', () {
      const section = SectionRow(
        id: 's-1',
        warId: 'w-1',
        accountId: 'acc-1',
        name: 'Blue One',
        unitNames: {'cmd-1': 'Big Joe'},
      );

      expect(section.copyWith(guildId: () => 'g-1').name, equals('Blue One'));
      expect(
        section.copyWith(guildId: () => 'g-1').unitNames,
        equals({'cmd-1': 'Big Joe'}),
      );
      expect(section.copyWith(name: () => null).name, isNull);
      expect(
        section.copyWith(unitNames: const {}).toData()['unit_names'],
        isNull,
      );
    });

    test('a host reads back what it writes, in UTC', () {
      final host = HostRow(
        address: 'http://host-saint-lo:8080',
        seenAt: DateTime.utc(2026, 11, 8, 10),
      );
      // Appwrite answers a datetime column with its offset.
      final again = HostRow.fromData({
        ...host.toData(),
        'seen_at': '2026-11-08T11:00:00.000+01:00',
      });

      expect(HostRow.fromData(stored(host.toData())).toData(), host.toData());
      expect(again.seenAt, host.seenAt);
      expect(again.seenAt.isUtc, isTrue);
      expect(
        host.aliveAt(
          DateTime.utc(2026, 11, 8, 10, 0, 59),
          const Duration(minutes: 1),
        ),
        isTrue,
      );
      expect(
        host.aliveAt(
          DateTime.utc(2026, 11, 8, 10, 1),
          const Duration(minutes: 1),
        ),
        isFalse,
      );
      expect(
        () => HostRow.fromData({...host.toData(), 'seen_at': 'yesterday'}),
        throwsFormatException,
      );
    });

    test('refuse data that is not a row of theirs', () {
      final war = stored(const WarRow(id: 'w', minStartingMoney: 1).toData());
      final battle = stored(
        const BattleRow(id: 'b', warId: 'w', mapId: 'm').toData(),
      );
      final section = stored(
        const SectionRow(id: 's', warId: 'w', accountId: 'a').toData(),
      );

      for (final damaged in <void Function()>[
        () => WarRow.fromData('w', {...war, 'over': 'no'}),
        () => WarRow.fromData('w', {...war, 'planned': '[1]'}),
        () => WarRow.fromData('w', {...war, 'sections': '{"a": 1}'}),
        () => BattleRow.fromData('b', {...battle, 'status': 'lost'}),
        () => BattleRow.fromData('b', {...battle, 'teams': '{"t": [1]}'}),
        () => SectionRow.fromData('s', {...section, 'name': 3}),
        () => SectionRow.fromData('s', {...section, 'unit_names': '{"u": 1}'}),
        () => KeptRow.fromData(const {}),
        () => KeptRow.fromData(const {'kept': '[]'}),
        () => KeptRow.fromData(const {
          'kept': '{"money": 1, "xp": 0, "weapons": [2], "units": []}',
        }),
        () => KeptRow.fromData(const {
          'kept': '{"money": 1, "xp": 0, "weapons": [], "units": 3}',
        }),
        () => ResultRow.fromData(const {}),
        () => ResultRow.fromData(const {'result': '[]'}),
        () => ResultRow.fromData(const {
          'result': '{"winner": 1, "sections": {}, "earned": {}}',
        }),
        () => ResultRow.fromData(const {
          'result': '{"winner": "t", "sections": {"s": 1}, "earned": {}}',
        }),
      ]) {
        expect(damaged, throwsFormatException);
      }
    });
  });
}
