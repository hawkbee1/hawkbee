import 'dart:convert';

/// The data of a row, as Appwrite tables hold it: lists and maps are JSON
/// text columns.
typedef RowData = Map<String, Object?>;

T _as<T>(RowData data, String key) {
  final value = data[key];
  return value is T
      ? value
      : throw FormatException('not a row: $key is not a $T');
}

Object? _json(RowData data, String key) => jsonDecode(_as<String>(data, key));

List<String> _texts(RowData data, String key) => switch (_json(data, key)) {
  final List<Object?> list when list.every((item) => item is String) =>
    List.unmodifiable(list.cast<String>()),
  _ => throw FormatException('not a row: $key is not a list of texts'),
};

Map<String, T> _map<T>(Object? value, String key) => switch (value) {
  final Map<String, Object?> map when map.values.every((item) => item is T) =>
    Map.unmodifiable(map.cast<String, T>()),
  _ => throw FormatException('not a row: $key is not a map of $T'),
};

/// The battle settings a row's [text] holds (the overrides of `battle.yaml`,
/// decision 238); none for a row that has none.
Map<String, Object?> _settings(String? text) =>
    switch (text == null ? null : jsonDecode(text)) {
      null => const {},
      final Map<String, Object?> map => Map.unmodifiable(map),
      _ => throw const FormatException('not a row: settings is not a map'),
    };

/// {@template war_row}
/// A war (SOC-16, SOC-17): its money floor, its battles planned in order,
/// the one running, each player's section, and whether it has ended.
/// {@endtemplate}
final class WarRow {
  /// {@macro war_row}
  const new({
    required this.id,
    required this.minStartingMoney,
    this.planned = const [],
    this.current,
    this.sections = const {},
    this.over = false,
  });

  /// The war [data] holds, with its row ID [id].
  ///
  /// Throws a [FormatException] for data that is not a war's.
  factory fromData(String id, RowData data) => WarRow(
    id: id,
    minStartingMoney: _as<int>(data, 'min_starting_money'),
    planned: _texts(data, 'planned'),
    current: _as<String?>(data, 'current'),
    sections: _map<String>(_json(data, 'sections'), 'sections'),
    over: _as<bool>(data, 'over'),
  );

  /// The war.
  final String id;

  /// The money floor of its sections (SOC-10).
  final int minStartingMoney;

  /// Its battles planned, in order.
  final List<String> planned;

  /// The battle running; null between battles.
  final String? current;

  /// Each player's section, by account.
  final Map<String, String> sections;

  /// Whether it has ended.
  final bool over;

  /// The row's data.
  RowData toData() => {
    'min_starting_money': minStartingMoney,
    'planned': jsonEncode(planned),
    'current': current,
    'sections': jsonEncode(sections),
    'over': over,
  };
}

/// What a battle is at.
enum BattleStatus {
  /// Planned by an admin.
  planned,

  /// Set up and running on a host.
  running,

  /// Ended by its host, with its result.
  ended,

  /// Its sections carried over to the next battle.
  closed,
}

/// {@template battle_row}
/// A battle of a war: its map, its own settings, its status, its teams once
/// it starts (team ID to section IDs), the host that runs it (its
/// placement), and its winner once it ends.
///
/// Every signed-in account reads these rows, so its seed is not here but in
/// a [SeedRow], and its result, which holds every section's units, is in a
/// [ResultRow].
/// {@endtemplate}
final class BattleRow {
  /// {@macro battle_row}
  const new({
    required this.id,
    required this.warId,
    required this.mapId,
    this.settings = const {},
    this.status = BattleStatus.planned,
    this.teams = const {},
    this.host,
    this.winner,
    this.statsDone = false,
  });

  /// The battle [data] holds, with its row ID [id]. A row written before
  /// the seeds and the results moved out still holds a `seed` and a
  /// `result`: they are not read.
  ///
  /// Throws a [FormatException] for data that is not a battle's.
  factory fromData(String id, RowData data) {
    final teams = _map<Object?>(_json(data, 'teams'), 'teams');
    return BattleRow(
      id: id,
      warId: _as<String>(data, 'war_id'),
      mapId: _as<String>(data, 'map_id'),
      settings: _settings(_as<String?>(data, 'settings')),
      status:
          BattleStatus.values.asNameMap()[_as<String>(data, 'status')] ??
          (throw const FormatException('not a row: status is unknown')),
      teams: {
        for (final MapEntry(:key, :value) in teams.entries)
          key: switch (value) {
            final List<Object?> list when list.every((id) => id is String) =>
              List<String>.unmodifiable(list.cast<String>()),
            _ => throw const FormatException('not a row: teams'),
          },
      },
      host: _as<String?>(data, 'host'),
      winner: _as<String?>(data, 'winner'),
      statsDone: _as<bool>(data, 'stats_done'),
    );
  }

  /// The battle.
  final String id;

  /// Its war.
  final String warId;

  /// Its map.
  final String mapId;

  /// The settings this battle overrides, in the shape of `battle.yaml`
  /// (decisions 172, 238): `{'ap': {'recovery_delay_s': 1}}`. Empty for a
  /// battle that plays with the file's.
  final Map<String, Object?> settings;

  /// What it is at.
  final BattleStatus status;

  /// Its teams once it runs: the section IDs of each team.
  final Map<String, List<String>> teams;

  /// The simulation host that runs it, once one claimed it: where it is
  /// placed (stack decision 1, hosting).
  final String? host;

  /// The team that won, once it ended.
  final String? winner;

  /// Whether its statistics are final: computed after its end.
  final bool statsDone;

  /// This battle with the values given; [host] gives its new host, null
  /// for none.
  BattleRow copyWith({
    BattleStatus? status,
    Map<String, List<String>>? teams,
    String? Function()? host,
    String? winner,
    bool? statsDone,
  }) => BattleRow(
    id: id,
    warId: warId,
    mapId: mapId,
    settings: settings,
    status: status ?? this.status,
    teams: teams ?? this.teams,
    host: host == null ? this.host : host(),
    winner: winner ?? this.winner,
    statsDone: statsDone ?? this.statsDone,
  );

  /// The row's data.
  RowData toData() => {
    'war_id': warId,
    'map_id': mapId,
    'settings': settings.isEmpty ? null : jsonEncode(settings),
    'status': status.name,
    'teams': jsonEncode(teams),
    'host': host,
    'winner': winner,
    'stats_done': statsDone,
  };
}

/// {@template kept_unit}
/// A unit a section keeps from battle to battle (UNIT-30): its type, its
/// XP earned and unspent, its tree steps by stat and its weapon.
/// {@endtemplate}
final class KeptUnit {
  /// {@macro kept_unit}
  const new({
    required this.id,
    required this.type,
    this.xpEarned = 0,
    this.xpUnspent = 0,
    this.tree = const {},
    this.weapon,
  });

  /// The unit [json] holds.
  ///
  /// Throws a [FormatException] for anything else.
  factory fromJson(Map<String, Object?> json) => KeptUnit(
    id: _as<String>(json, 'id'),
    type: _as<String>(json, 'type'),
    xpEarned: _as<num>(json, 'xp_earned').toDouble(),
    xpUnspent: _as<num>(json, 'xp_unspent').toDouble(),
    tree: _map<int>(json['tree'], 'tree'),
    weapon: _as<String?>(json, 'weapon'),
  );

  /// The unit.
  final String id;

  /// Its unit type.
  final String type;

  /// The XP it earned.
  final double xpEarned;

  /// The XP it has left to spend.
  final double xpUnspent;

  /// Its tree: the steps bought, by stat.
  final Map<String, int> tree;

  /// Its weapon; null for its type's default.
  final String? weapon;

  /// This unit as JSON values.
  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'xp_earned': xpEarned,
    'xp_unspent': xpUnspent,
    'tree': tree,
    'weapon': weapon,
  };
}

/// {@template kept_section}
/// What a section keeps from battle to battle (UNIT-30): its money, its
/// section XP, its spare weapons and its units.
/// {@endtemplate}
final class KeptSection {
  /// {@macro kept_section}
  const new({
    required this.money,
    required this.xp,
    this.weapons = const [],
    this.units = const [],
  });

  /// The section [json] holds.
  ///
  /// Throws a [FormatException] for anything else.
  factory fromJson(Map<String, Object?> json) => KeptSection(
    money: _as<int>(json, 'money'),
    xp: _as<num>(json, 'xp').toDouble(),
    weapons: switch (json['weapons']) {
      final List<Object?> list when list.every((item) => item is String) =>
        List.unmodifiable(list.cast<String>()),
      _ => throw const FormatException('not a section: weapons'),
    },
    units: switch (json['units']) {
      final List<Object?> list => List.unmodifiable([
        for (final unit in list) KeptUnit.fromJson(_map<Object?>(unit, 'unit')),
      ]),
      _ => throw const FormatException('not a section: units'),
    },
  );

  /// Its money, in whole w€.
  final int money;

  /// Its section XP.
  final double xp;

  /// Its spare weapons.
  final List<String> weapons;

  /// Its units, the commander included.
  final List<KeptUnit> units;

  /// This section as JSON values.
  Map<String, Object?> toJson() => {
    'money': money,
    'xp': xp,
    'weapons': weapons,
    'units': [for (final unit in units) unit.toJson()],
  };
}

/// {@template battle_result}
/// What the host reports when a battle ends: the winning team, what each
/// section keeps, and the XP its units earned in the battle, by section
/// ID; a guild earns what its sections earned (SOC-47).
/// {@endtemplate}
final class BattleResult {
  /// {@macro battle_result}
  const new({
    required this.winner,
    required this.sections,
    this.earned = const {},
  });

  /// The result [json] holds.
  ///
  /// Throws a [FormatException] for anything else.
  factory fromJson(Map<String, Object?> json) => BattleResult(
    winner: _as<String>(json, 'winner'),
    sections: {
      for (final MapEntry(:key, :value) in _map<Object?>(
        json['sections'],
        'sections',
      ).entries)
        key: KeptSection.fromJson(_map<Object?>(value, 'sections.$key')),
    },
    earned: {
      for (final MapEntry(:key, :value) in _map<num>(
        json['earned'],
        'earned',
      ).entries)
        key: value.toDouble(),
    },
  );

  /// The team that won.
  final String winner;

  /// What each section keeps, by section ID.
  final Map<String, KeptSection> sections;

  /// The XP each section's units earned in the battle, by section ID.
  final Map<String, double> earned;

  /// This result as JSON values.
  Map<String, Object?> toJson() => {
    'winner': winner,
    'sections': {
      for (final MapEntry(:key, :value) in sections.entries)
        key: value.toJson(),
    },
    'earned': earned,
  };
}

/// {@template section_row}
/// A section of a war: its player, its guild (SOC-18), and the names its
/// player gave it and its units, which every player sees (decisions 260,
/// 261).
///
/// Every signed-in account reads these rows, so what the section keeps from
/// battle to battle is not here but in a [KeptRow]: other sections' units
/// are hidden (decision 232).
/// {@endtemplate}
final class SectionRow {
  /// {@macro section_row}
  const new({
    required this.id,
    required this.warId,
    required this.accountId,
    this.guildId,
    this.name,
    this.unitNames = const {},
  });

  /// The section [data] holds, with its row ID [id]. A row written before
  /// the names has neither column: no name given. A row written before
  /// what it keeps moved out still holds a `kept`: it is not read.
  ///
  /// Throws a [FormatException] for data that is not a section's.
  factory fromData(String id, RowData data) {
    final unitNames = _as<String?>(data, 'unit_names');
    return SectionRow(
      id: id,
      warId: _as<String>(data, 'war_id'),
      accountId: _as<String>(data, 'account_id'),
      guildId: _as<String?>(data, 'guild_id'),
      name: _as<String?>(data, 'name'),
      unitNames: unitNames == null
          ? const {}
          : _map<String>(jsonDecode(unitNames), 'unit_names'),
    );
  }

  /// The section.
  final String id;

  /// Its war.
  final String warId;

  /// Its player's account.
  final String accountId;

  /// Its guild, if any.
  final String? guildId;

  /// The name its player gave it; null for the drawn one.
  final String? name;

  /// The names its player gave its units, by unit ID; a unit not listed
  /// has its drawn name.
  final Map<String, String> unitNames;

  /// This section with the values given; [guildId] and [name] give the new
  /// value, null for none.
  SectionRow copyWith({
    String? Function()? guildId,
    String? Function()? name,
    Map<String, String>? unitNames,
  }) => SectionRow(
    id: id,
    warId: warId,
    accountId: accountId,
    guildId: guildId == null ? this.guildId : guildId(),
    name: name == null ? this.name : name(),
    unitNames: unitNames ?? this.unitNames,
  );

  /// The row's data.
  RowData toData() => {
    'war_id': warId,
    'account_id': accountId,
    'guild_id': guildId,
    'name': name,
    'unit_names': unitNames.isEmpty ? null : jsonEncode(unitNames),
  };
}

/// {@template kept_row}
/// What a section keeps from battle to battle (UNIT-30), by section ID:
/// its money, section XP, spare weapons and units with their types, XP,
/// trees and weapons. Other sections' units are hidden (decision 232), so
/// its table grants no client any permission: only the hosts that set up
/// the section's battles and the functions that make it, form the teams,
/// carry it over and run its guild requests read or write it.
/// {@endtemplate}
final class KeptRow {
  /// {@macro kept_row}
  const new({required this.kept});

  /// What the section [data] holds keeps.
  ///
  /// Throws a [FormatException] for data that is not a section's keep.
  factory fromData(RowData data) => KeptRow(
    kept: KeptSection.fromJson(_map<Object?>(_json(data, 'kept'), 'kept')),
  );

  /// What the section keeps.
  final KeptSection kept;

  /// The row's data.
  RowData toData() => {'kept': jsonEncode(kept.toJson())};
}

/// {@template guild_row}
/// A guild of a war (SOC-46 to SOC-50): each section's role (`chief`,
/// `member`, `trainee`), its XP, and whether it is on the newcomer list.
/// {@endtemplate}
final class GuildRow {
  /// {@macro guild_row}
  const new({
    required this.id,
    required this.warId,
    required this.roles,
    this.xp = 0,
    this.optedIn = false,
  });

  /// The guild [data] holds, with its row ID [id].
  ///
  /// Throws a [FormatException] for data that is not a guild's.
  factory fromData(String id, RowData data) => GuildRow(
    id: id,
    warId: _as<String>(data, 'war_id'),
    roles: _map<String>(_json(data, 'roles'), 'roles'),
    xp: _as<num>(data, 'xp').toDouble(),
    optedIn: _as<bool>(data, 'opted_in'),
  );

  /// The guild.
  final String id;

  /// Its war.
  final String warId;

  /// Each section's role, by section ID.
  final Map<String, String> roles;

  /// Its XP.
  final double xp;

  /// Whether it is on the newcomer list.
  final bool optedIn;

  /// The row's data.
  RowData toData() => {
    'war_id': warId,
    'roles': jsonEncode(roles),
    'xp': xp,
    'opted_in': optedIn,
  };
}

/// {@template api_key_row}
/// The API key of an account (AI-04, decisions 158, 161): stored only as
/// its hash; revoked keys stay, refused.
/// {@endtemplate}
final class ApiKeyRow {
  /// {@macro api_key_row}
  const new({
    required this.accountId,
    required this.hash,
    this.revoked = false,
  });

  /// The key [data] holds.
  ///
  /// Throws a [FormatException] for data that is not a key's.
  factory fromData(RowData data) => ApiKeyRow(
    accountId: _as<String>(data, 'account_id'),
    hash: _as<String>(data, 'hash'),
    revoked: _as<bool>(data, 'revoked'),
  );

  /// Its account.
  final String accountId;

  /// The SHA-256 of the key, in hexadecimal.
  final String hash;

  /// Whether it was revoked.
  final bool revoked;

  /// The row's data.
  RowData toData() => {
    'account_id': accountId,
    'hash': hash,
    'revoked': revoked,
  };
}

/// {@template host_row}
/// A simulation host (stack decision 1, hosting), by its host ID, the
/// `host` of the battles it runs: the public [address] its players and AI
/// agents reach it at, and when it was last [seenAt]. A host writes its row
/// at each look at its battles; one not seen for a lease has stopped, and
/// another host of its map may take its battles over.
/// {@endtemplate}
final class HostRow {
  /// {@macro host_row}
  const new({required this.address, required this.seenAt});

  /// The host [data] holds.
  ///
  /// Throws a [FormatException] for data that is not a host's.
  factory fromData(RowData data) => HostRow(
    address: _as<String>(data, 'address'),
    seenAt:
        DateTime.tryParse(_as<String>(data, 'seen_at'))?.toUtc() ??
        (throw const FormatException('not a row: seen_at is not a time')),
  );

  /// Its public address: the base URL of its endpoints, `https://…` live
  /// behind the reverse proxy, `http://…` on the local stack.
  final String address;

  /// When it last wrote its row, in UTC.
  final DateTime seenAt;

  /// Whether it was seen within [lease] before [now].
  bool aliveAt(DateTime now, Duration lease) => now.difference(seenAt) < lease;

  /// The row's data.
  RowData toData() => {
    'address': address,
    'seen_at': seenAt.toUtc().toIso8601String(),
  };
}

/// {@template seed_row}
/// The seed of a battle's random, by battle ID: every random draw of the
/// battle comes from it (stack decision 1), so with it and the order of the
/// log a player could foresee the draws. Its table grants no client any
/// permission: only the host that runs the battle and the functions that
/// plan it and seat its newcomers (decision 211) read it.
/// {@endtemplate}
final class SeedRow {
  /// {@macro seed_row}
  const new({required this.seed});

  /// The seed [data] holds.
  ///
  /// Throws a [FormatException] for data that is not a seed's.
  factory fromData(RowData data) => SeedRow(seed: _as<int>(data, 'seed'));

  /// The seed.
  final int seed;

  /// The row's data.
  RowData toData() => {'seed': seed};
}

/// {@template result_row}
/// The result of an ended battle, by battle ID: what each of its sections
/// keeps, its units included, and the XP they earned (UNIT-30, SOC-47).
/// Other sections' units are hidden (decision 232), during the next battle
/// too, so its table grants no client any permission: only the host that
/// ends the battle writes it, and only `end_battle` reads it. The host
/// writes it before the battle's row, whose update starts `end_battle`.
/// {@endtemplate}
final class ResultRow {
  /// {@macro result_row}
  const new({required this.result});

  /// The result [data] holds.
  ///
  /// Throws a [FormatException] for data that is not a battle's result.
  factory fromData(RowData data) => ResultRow(
    result: BattleResult.fromJson(
      _map<Object?>(_json(data, 'result'), 'result'),
    ),
  );

  /// The result.
  final BattleResult result;

  /// The row's data.
  RowData toData() => {'result': jsonEncode(result.toJson())};
}
