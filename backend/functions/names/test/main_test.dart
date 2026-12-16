import 'dart:convert';

import 'package:battle_backend/battle_backend.dart';
import 'package:dart_appwrite/dart_appwrite.dart';
import 'package:hawkbee_schema/hawkbee_schema.dart';
import 'package:names/main.dart' as function;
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

Execution _as(String caller, Object? body) =>
    Execution(caller: caller, body: body, client: Client());

void main() {
  group('respond', () {
    late MemoryRows rows;
    late Names names;

    setUp(() async {
      rows = MemoryRows();
      names = Names(rows: rows);
      await rows.put(
        AppwriteIds.sectionsTableId,
        's-1',
        const SectionRow(
          id: 's-1',
          warId: 'w-1',
          accountId: 'p-1',
          kept: KeptSection(money: 500, xp: 0),
        ).toData(),
      );
    });

    test('UNIT-46 names the section', () async {
      final answer = await function.respond(
        _as('p-1', {'sectionId': 's-1', 'name': 'Blue One'}),
        names,
      );

      expect(
        answer,
        equals({'name': 'Blue One', 'unitNames': <String, String>{}}),
      );
    });

    test('UNIT-45 names a unit, then gives back its drawn name', () async {
      final named = await function.respond(
        _as('p-1', {'sectionId': 's-1', 'unitId': 'unit-3', 'name': 'Joe'}),
        names,
      );
      final cleared = await function.respond(
        _as('p-1', {'sectionId': 's-1', 'unitId': 'unit-3', 'name': ''}),
        names,
      );

      expect(named['unitNames'], equals({'unit-3': 'Joe'}));
      expect(cleared['unitNames'], isEmpty);
    });

    test('refuses a body with no section', () {
      expect(
        () => function.respond(_as('p-1', {'name': 'Joe'}), names),
        throwsA(isA<Refused>().having((r) => r.code, 'code', 'no_sectionId')),
      );
    });
  });

  group('main', () {
    test('answers 400 to a body with no section', () async {
      final context = _Context({'name': 'Joe'}, caller: 'p-1');

      await function.main(context);

      expect(context.res.status, equals(400));
      expect(context.res.body, equals({'error': 'no_sectionId'}));
    });

    test('answers 400 to a unit ID that is not a text', () async {
      final context = _Context({
        'sectionId': 's-1',
        'unitId': 3,
        'name': 'Joe',
      }, caller: 'p-1');

      await function.main(context);

      expect(context.res.status, equals(400));
      expect(context.res.body, equals({'error': 'bad_unitId'}));
    });

    test('answers 401 to nobody', () async {
      final context = _Context({'sectionId': 's-1', 'name': 'Joe'});

      await function.main(context);

      expect(context.res.status, equals(401));
    });
  });

  group('appwriteNames', () {
    test('runs on the tables of its project', () {
      expect(function.appwriteNames(Client()).rows, isA<AppwriteRows>());
    });
  });
}
