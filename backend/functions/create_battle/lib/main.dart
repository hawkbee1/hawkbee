import 'dart:io';
import 'dart:math';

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

/// The wars on the tables of the project of [client].
Wars appwriteWars(Client client) => Wars(
  rows: AppwriteRows(TablesDB(client)),
  admins: AppwriteAdmins(Users(client)),
  data: planData,
);

/// The seeds drawn for battles planned without one: from 0 to 2^31 - 1.
const int seedRange = 1 << 31;

/// Answers [execution] with [wars], for an admin: plans a battle (`plan`,
/// with `warId`, `battleId`, `mapId`, `seed` and the `settings` it overrides,
/// if any) or starts the next one (`start`, `battleId`). The answer is the
/// battle's row, without its seed, which only the seeds table holds.
///
/// A battle planned without a seed gets one drawn by [Random.secure], so
/// that no two share a seed a player could guess.
Future<Json> respond(Execution execution, Wars wars) async {
  final Execution(:caller, :body) = execution;
  final battle = switch (textOf(body, 'action')) {
    'plan' => await wars.plan(
      caller: caller,
      warId: textOf(body, 'warId'),
      battleId: textOf(body, 'battleId'),
      mapId: textOf(body, 'mapId'),
      seed: integerOf(body, 'seed') ?? Random.secure().nextInt(seedRange),
      settings: objectOf(body, 'settings'),
    ),
    'start' => await wars.start(
      caller: caller,
      battleId: textOf(body, 'battleId'),
    ),
    _ => throw const Refused('unknown_action', status: 400),
  };
  return battle.toData();
}

/// Appwrite Function entry point (SOC-16, SOC-20).
Future<dynamic> main(dynamic context) => serve(
  context,
  Platform.environment,
  (execution) => respond(execution, appwriteWars(execution.client)),
);
