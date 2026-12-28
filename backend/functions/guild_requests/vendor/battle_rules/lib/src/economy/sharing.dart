import 'package:battle_rules/src/data/economy_data.dart';
import 'package:battle_rules/src/data/units_data.dart';

/// Why a unit is not sent to another section (ECO-23 to ECO-25,
/// decision 270).
enum SendRefusal {
  /// The commander, the HQ, the guild camp, a prisoner, a carried unit and
  /// a transport carrying units are not sent (Q-ECO-07).
  notSendable,

  /// The two commanders do not stand on the field within `sharing.radius_m`
  /// of each other (decision 270).
  tooFar,

  /// The unit type's buy level is above the receiver's level (UNIT-47,
  /// decision 268).
  levelTooLow,

  /// The receiver has no room for it: in his storage for a stored unit,
  /// on his field and in the units he owns for an active one (ECO-25).
  noRoom,

  /// The sender's money does not pay the fee (ECO-24).
  notEnoughMoney,
}

/// The outcome of sending a unit.
sealed class Sending {
  const new();
}

/// {@template send_accepted}
/// The unit goes; the sender paid [fee] and has [moneyLeft].
/// {@endtemplate}
final class SendAccepted extends Sending {
  /// {@macro send_accepted}
  const new({required this.fee, required this.moneyLeft});

  /// What the sender paid, destroyed (ECO-24).
  final int fee;

  /// The sender's money after the fee.
  final int moneyLeft;
}

/// {@template send_refused}
/// The unit stays, for [reason]; nothing is paid.
/// {@endtemplate}
final class SendRefused extends Sending {
  /// {@macro send_refused}
  const new(this.reason);

  /// Why.
  final SendRefusal reason;
}

/// {@template sharing_rules}
/// How a commander shares money and units with another commander of his
/// team (ECO-08, ECO-23 to ECO-25, decision 270), from `economy.yaml`'s
/// `sharing`.
/// {@endtemplate}
final class SharingRules {
  /// {@macro sharing_rules}
  const new(this.sharing);

  /// The `sharing` of `economy.yaml`.
  final Sharing sharing;

  /// Whether two commanders [distanceM] apart may share: both on the field
  /// (a null distance is one of them off it), within `radius_m`.
  bool withinReach(double? distanceM) =>
      distanceM != null && distanceM <= sharing.radiusM;

  /// What sending a unit of [level] costs: `unit_fee_per_level` w€ a level
  /// (ECO-24).
  int unitFee(int level) => sharing.unitFeePerLevel * level;

  /// Whether a unit of [type] may ever be sent: not the section's leader,
  /// a unit its own section owns (not the HQ nor the guild camp), and not a
  /// storage place (Q-ECO-07).
  bool typeSendable(UnitType type) =>
      !type.life.leadsSection &&
      type.owner == UnitOwnership.ownSection &&
      type.storagePlace == null;

  /// A commander with [money] sends a unit of [level] (ECO-23 to ECO-25):
  /// refused, in this order, when it is not [sendable], when the
  /// commanders are not [withinReach], when the receiver's level is below
  /// its buy level ([levelReached], `SectionLevel.mayReceive`), when the
  /// receiver has no room ([receiverHasRoom]), then when the money does not
  /// pay the fee. A refused send costs nothing.
  Sending sendUnit({
    required bool sendable,
    required bool withinReach,
    required bool levelReached,
    required bool receiverHasRoom,
    required int level,
    required int money,
  }) {
    final fee = unitFee(level);
    final refusal = switch (fee) {
      _ when !sendable => SendRefusal.notSendable,
      _ when !withinReach => SendRefusal.tooFar,
      _ when !levelReached => SendRefusal.levelTooLow,
      _ when !receiverHasRoom => SendRefusal.noRoom,
      _ when fee > money => SendRefusal.notEnoughMoney,
      _ => null,
    };
    return refusal == null
        ? SendAccepted(fee: fee, moneyLeft: money - fee)
        : SendRefused(refusal);
  }
}
