import 'package:battle_rules/src/data/data_reader.dart';

/// The name of the economy data file in messages.
const economyFile = 'economy.yaml';

/// {@template economy_data}
/// The `economy.yaml` game data file: currency, prices, earnings and
/// transfer fees (decision 112).
/// {@endtemplate}
final class EconomyData {
  /// {@macro economy_data}
  const new({
    required this.version,
    required this.currency,
    required this.minStartingMoney,
    required this.defaultPrice,
    required this.prices,
    required this.earnings,
    required this.transferFeeInsideGuild,
    required this.transferFeeOutsideGuild,
    required this.sharing,
    required this.xpPurchasable,
    required this.buildDestroyFarmingLimit,
  });

  /// Parses the text of `economy.yaml`.
  factory parse(String text) {
    final reader = DataReader.parse(economyFile, text);
    final prices = reader.map('prices');
    final earnings = reader.map('earnings');
    final fees = reader.map('transfer_fees');
    final sharing = reader.map('sharing');
    return EconomyData(
      version: reader.integer('version'),
      currency: reader.string('currency'),
      minStartingMoney: reader
          .map('war_defaults')
          .integer('min_starting_money'),
      defaultPrice: prices.integer('default'),
      prices: Map.unmodifiable({
        for (final key in prices.keys)
          if (key != 'default') key: prices.integer(key),
      }),
      earnings: Earnings(
        hit: earnings.integer('hit'),
        kill: earnings.integer('kill'),
        construction: earnings.integer('construction'),
        heal: earnings.integer('heal'),
        hqHit: earnings.integer('hq_hit'),
        hqDestruction: earnings.integer('hq_destruction'),
      ),
      transferFeeInsideGuild: fees.number('inside_guild'),
      transferFeeOutsideGuild: fees.number('outside_guild'),
      sharing: Sharing(
        radiusM: sharing.number('radius_m'),
        unitFeePerLevel: sharing.integer('unit_fee_per_level'),
      ),
      xpPurchasable: reader.boolean('xp_purchasable'),
      buildDestroyFarmingLimit: reader.string('build_destroy_farming_limit'),
    );
  }

  /// The file's `version`.
  final int version;

  /// The currency.
  final String currency;

  /// Least money of a section; also a new section's money (decision 102).
  /// Amounts are whole w€ (decision 200).
  final int minStartingMoney;

  /// Price of anything not listed in [prices].
  final int defaultPrice;

  /// Listed prices, by item.
  final Map<String, int> prices;

  /// Money earned by the acting unit's section.
  final Earnings earnings;

  /// Fee on a transfer inside a guild.
  final double transferFeeInsideGuild;

  /// Fee on a transfer outside a guild.
  final double transferFeeOutsideGuild;

  /// How commanders share money and units (`sharing`, decision 270).
  final Sharing sharing;

  /// Whether XP can be bought.
  final bool xpPurchasable;

  /// Limit on build-and-destroy farming, for example `none`.
  final String buildDestroyFarmingLimit;

  /// The price of [item]: its listed price, else [defaultPrice].
  int priceOf(String item) => prices[item] ?? defaultPrice;
}

/// {@template sharing}
/// How commanders share money and units (`sharing`, ECO-08, ECO-23,
/// ECO-24, decision 270).
/// {@endtemplate}
final class Sharing {
  /// {@macro sharing}
  const new({required this.radiusM, required this.unitFeePerLevel});

  /// How far apart, at most, the two commanders stand, in metres.
  final double radiusM;

  /// What the sender pays per level of a unit he sends, in whole w€.
  final int unitFeePerLevel;
}

/// {@template earnings}
/// Money earned by the acting unit's section (`earnings`).
/// {@endtemplate}
final class Earnings {
  /// {@macro earnings}
  const new({
    required this.hit,
    required this.kill,
    required this.construction,
    required this.heal,
    required this.hqHit,
    required this.hqDestruction,
  });

  /// Per hit.
  final int hit;

  /// Per kill.
  final int kill;

  /// Per construction.
  final int construction;

  /// Per heal.
  final int heal;

  /// Per hit on an HQ.
  final int hqHit;

  /// Per HQ destroyed.
  final int hqDestruction;
}
