import 'dart:io';

import 'package:battle_backend/battle_backend.dart';
import 'package:battle_rules/battle_rules.dart';
import 'package:dart_appwrite/dart_appwrite.dart';
import 'package:plan_data/plan_data.dart';

/// The plan's data, vendored.
final planData = GameData.parse(
  units: unitsYaml,
  combat: combatYaml,
  terrain: terrainYaml,
  battle: battleYaml,
  economy: economyYaml,
  medals: medalsYaml,
);

/// The battle logs of the project of [client]: its tables, the
/// `bt_battle_logs` bucket and its users' names.
BattleLogs appwriteBattleLogs(Client client) => BattleLogs(
  wars: Wars(
    rows: AppwriteRows(TablesDB(client)),
    admins: AppwriteAdmins(Users(client)),
    data: planData,
  ),
  files: AppwriteBattleLogFiles(Storage(client)),
  names: AppwritePlayerNames(Users(client)),
);

/// Appwrite Function entry point: the whole log of the ended battle `battle`,
/// for a player who had a section in it (decision 249). Players have no
/// access to the bucket.
Future<dynamic> main(dynamic context) => serve(
  context,
  Platform.environment,
  (execution) => appwriteBattleLogs(execution.client).respond(execution),
);
