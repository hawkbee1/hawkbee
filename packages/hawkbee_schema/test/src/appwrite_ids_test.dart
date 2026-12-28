import 'dart:convert';
import 'dart:io';

import 'package:hawkbee_schema/hawkbee_schema.dart';
import 'package:test/test.dart';

void main() {
  group(AppwriteIds, () {
    late Map<String, dynamic> config;

    setUpAll(() {
      final file = File('../../backend/appwrite.config.json');
      config = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    });

    List<String> idsOf(String key) => [
      for (final resource in config[key] as List<dynamic>)
        (resource as Map<String, dynamic>)[r'$id'] as String,
    ];

    test('databaseId is declared in appwrite.config.json', () {
      expect(idsOf('tablesDB'), contains(AppwriteIds.databaseId));
    });

    test('pingFunctionId is declared in appwrite.config.json', () {
      expect(idsOf('functions'), contains(AppwriteIds.pingFunctionId));
    });

    test('the statistics IDs are declared in appwrite.config.json', () {
      expect(idsOf('functions'), contains(AppwriteIds.dailyStatsFunctionId));
      expect(
        idsOf('buckets'),
        containsAll([
          AppwriteIds.battleLogsBucketId,
          AppwriteIds.battleSnapshotsBucketId,
        ]),
      );
      expect(
        idsOf('tables'),
        containsAll([
          AppwriteIds.statsTableId,
          AppwriteIds.medalsTableId,
          AppwriteIds.hitRateFlagsTableId,
        ]),
      );
    });

    test('the battle IDs are declared in appwrite.config.json', () {
      expect(
        idsOf('tables'),
        containsAll([
          AppwriteIds.warsTableId,
          AppwriteIds.battlesTableId,
          AppwriteIds.sectionsTableId,
          AppwriteIds.guildsTableId,
          AppwriteIds.purchasesTableId,
          AppwriteIds.apiKeysTableId,
          AppwriteIds.hostsTableId,
          AppwriteIds.battleSeedsTableId,
          AppwriteIds.sectionKeptTableId,
          AppwriteIds.battleResultsTableId,
        ]),
      );
      expect(
        idsOf('functions'),
        containsAll([
          AppwriteIds.createWarFunctionId,
          AppwriteIds.createBattleFunctionId,
          AppwriteIds.endBattleFunctionId,
          AppwriteIds.guildRequestsFunctionId,
          AppwriteIds.apiKeysFunctionId,
          AppwriteIds.battleHostFunctionId,
          AppwriteIds.namesFunctionId,
        ]),
      );
    });

    Map<String, dynamic> table(String id) => (config['tables'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .firstWhere((table) => table[r'$id'] == id);

    List<String> columnsOf(Map<String, dynamic> table) => [
      for (final column in table['columns'] as List<dynamic>)
        (column as Map<String, dynamic>)['key'] as String,
    ];

    test('no client reads a battle seed: the battles every account reads '
        'have none, and the seeds table grants nothing', () {
      final battles = table(AppwriteIds.battlesTableId);
      final seeds = table(AppwriteIds.battleSeedsTableId);

      expect(battles[r'$permissions'], contains('read("users")'));
      expect(columnsOf(battles), isNot(contains('seed')));
      expect(seeds[r'$permissions'], isEmpty);
      expect(seeds['rowSecurity'], isFalse);
      expect(columnsOf(seeds), ['seed']);
    });

    test('decision 232 no client reads what a section keeps: the sections '
        'every account reads have none, and its table grants nothing', () {
      final sections = table(AppwriteIds.sectionsTableId);
      final kept = table(AppwriteIds.sectionKeptTableId);

      expect(sections[r'$permissions'], contains('read("users")'));
      expect(columnsOf(sections), isNot(contains('kept')));
      expect(kept[r'$permissions'], isEmpty);
      expect(kept['rowSecurity'], isFalse);
      expect(columnsOf(kept), ['kept']);
    });

    test("decision 232 no client reads a battle's result, with every "
        "section's units: the battles every account reads have none, and "
        'the results table grants nothing', () {
      final battles = table(AppwriteIds.battlesTableId);
      final results = table(AppwriteIds.battleResultsTableId);

      expect(battles[r'$permissions'], contains('read("users")'));
      expect(columnsOf(battles), isNot(contains('result')));
      expect(columnsOf(battles), contains('winner'));
      expect(results[r'$permissions'], isEmpty);
      expect(results['rowSecurity'], isFalse);
      expect(columnsOf(results), ['result']);
    });

    test('decisions 260, 261 every player still reads the names of the '
        'sections and of their units', () {
      final sections = table(AppwriteIds.sectionsTableId);

      expect(sections[r'$permissions'], contains('read("users")'));
      expect(columnsOf(sections), containsAll(['name', 'unit_names']));
    });
  });
}
