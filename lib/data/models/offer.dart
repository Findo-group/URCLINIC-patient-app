import 'package:equatable/equatable.dart';

class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.discount,
    required this.title,
    required this.clinicId,
    required this.clinicLabel,
    required this.endDate,
    this.startDate,
    this.specialty,
    this.isAmount = false,
  });

  final String id;

  /// A percent (1-100), or Kuwaiti dinars when [isAmount].
  final double discount;

  /// `discountType: amount`: "٧٫٥ د.ك خصم" instead of "٢٠٪ خصم".
  final bool isAmount;

  /// "10", "12.5" or "7.25": no trailing zeros, at most 3 decimals.
  String get discountLabel {
    final text = discount.toStringAsFixed(3);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// "تنظيف الأسنان"
  final String title;
  final String clinicId;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String clinicLabel;
  final DateTime? startDate;
  final DateTime endDate;

  /// Department used by the offers filter, e.g. "تقويم الأسنان".
  final String? specialty;

  /// Every shown field: a language switch changes the texts, not the id.
  @override
  List<Object?> get props => [
    id,
    discount,
    isAmount,
    title,
    clinicId,
    clinicLabel,
    startDate,
    endDate,
    specialty,
  ];
}
