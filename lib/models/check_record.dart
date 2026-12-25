import 'package:equatable/equatable.dart';

import 'verdict.dart';

/// Запись журнала: что проверили и каким был худший результат.
class CheckRecord extends Equatable {
  const CheckRecord({
    this.id = '',
    required this.barcode,
    required this.productName,
    required this.level,
    required this.checkedAt,
  });

  final String id;
  final String barcode;
  final String productName;
  final VerdictLevel level;
  final DateTime checkedAt;

  factory CheckRecord.fromMap(String id, Map<String, dynamic> map) =>
      CheckRecord(
        id: id,
        barcode: map['barcode'] as String? ?? '',
        productName: map['productName'] as String? ?? '',
        level: VerdictLevel.values.asNameMap()[map['level']] ??
            VerdictLevel.unknown,
        checkedAt: DateTime.fromMillisecondsSinceEpoch(
          map['checkedAt'] as int? ?? 0,
        ),
      );

  Map<String, dynamic> toMap() => {
        'barcode': barcode,
        'productName': productName,
        'level': level.name,
        'checkedAt': checkedAt.millisecondsSinceEpoch,
      };

  @override
  List<Object?> get props => [id, barcode, productName, level, checkedAt];
}
