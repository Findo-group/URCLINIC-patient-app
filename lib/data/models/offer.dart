import 'package:equatable/equatable.dart';

/// "10", "12.5" or "7.25": no trailing zeros, at most 3 decimals.
String formatDiscount(double value) =>
    value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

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
    this.specialityId,
    this.services = const [],
    this.serviceIds = const [],
    this.isAmount = false,
  });

  final String id;

  /// A percent (1-100), or Kuwaiti dinars when [isAmount].
  final double discount;

  /// `discountType: amount`: "٧٫٥ د.ك خصم" instead of "٢٠٪ خصم".
  final bool isAmount;

  String get discountLabel => formatDiscount(discount);

  /// "تنظيف الأسنان"
  final String title;
  final String clinicId;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String clinicLabel;
  final DateTime? startDate;
  final DateTime endDate;

  /// Department used by the offers filter, e.g. "تقويم الأسنان".
  final String? specialty;

  /// Server id of [specialty]; null for an offer the clinic typed itself.
  final String? specialityId;

  /// The services the discount is on.
  final List<String> services;
  final List<String> serviceIds;

  /// The services of the offers filter; a typed offer is its own.
  List<String> get filterServices =>
      services.isEmpty && specialityId == null ? [title] : services;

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
    specialityId,
    services,
    serviceIds,
  ];
}
