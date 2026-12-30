import 'package:equatable/equatable.dart';

/// The information pages the app links to (`GET /app-settings`, about).
enum LegalPage { privacy, terms, help, cancellation, about }

/// The ways to reach support or a clinic: a WhatsApp chat or a phone call.
enum ContactChoice { whatsapp, call }

/// Contact and information links from `GET /app-settings`. Every link may
/// be null: the page that shows it then leaves it out.
class AppSettings extends Equatable {
  const AppSettings({
    this.whatsapp,
    this.whatsappUrl,
    this.privacyUrl,
    this.termsUrl,
    this.helpUrl,
    this.cancellationUrl,
    this.aboutUrl,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] as Map<String, dynamic>? ?? const {};
    final about = json['about'] as Map<String, dynamic>? ?? const {};
    String? link(Object? v) => v is String && v.isNotEmpty ? v : null;
    return AppSettings(
      whatsapp: link(contact['whatsapp']),
      whatsappUrl: link(contact['whatsappUrl']),
      privacyUrl: link(about['privacyPolicyUrl']),
      termsUrl: link(about['termsUrl']),
      helpUrl: link(about['helpUrl']),
      cancellationUrl: link(about['cancellationPolicyUrl']),
      aboutUrl: link(about['aboutUrl']),
    );
  }

  /// "تواصل معنا": the company's WhatsApp chat.
  final String? whatsappUrl;

  /// The same contact as a phone number, used for the call option.
  final String? whatsapp;
  final String? privacyUrl;
  final String? termsUrl;
  final String? helpUrl;
  final String? cancellationUrl;
  final String? aboutUrl;

  String? urlOf(LegalPage page) => switch (page) {
    LegalPage.privacy => privacyUrl,
    LegalPage.terms => termsUrl,
    LegalPage.help => helpUrl,
    LegalPage.cancellation => cancellationUrl,
    LegalPage.about => aboutUrl,
  };

  @override
  List<Object?> get props => [
    whatsapp,
    whatsappUrl,
    privacyUrl,
    termsUrl,
    helpUrl,
    cancellationUrl,
    aboutUrl,
  ];
}
