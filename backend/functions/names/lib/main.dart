import 'dart:io';

import 'package:battle_backend/battle_backend.dart';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Answers [execution] with [names]: the caller names his section
/// `sectionId`, or its unit `unitId` when given, `name`; an empty `name`
/// gives back the drawn one. Gives the section's names after it.
Future<Json> respond(Execution execution, Names names) async {
  final Execution(:caller, :body) = execution;
  final section = await names.rename(
    caller: caller,
    sectionId: textOf(body, 'sectionId'),
    name: textOf(body, 'name'),
    unitId: body is Map<String, Object?> ? body['unitId'] as String? : null,
  );
  return {'name': section.name, 'unitNames': section.unitNames};
}

/// The names on the tables of the project of [client].
Names appwriteNames(Client client) =>
    Names(rows: AppwriteRows(TablesDB(client)));

/// Appwrite Function entry point (UNIT-45, UNIT-46).
Future<dynamic> main(dynamic context) => serve(
  context,
  Platform.environment,
  (execution) => respond(execution, appwriteNames(execution.client)),
);
