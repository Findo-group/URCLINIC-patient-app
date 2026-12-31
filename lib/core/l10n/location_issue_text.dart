import '../../data/models/geo_point.dart';
import 'l10n.dart';

extension LocationIssueText on LocationIssue {
  String text(AppLocalizations l10n) => switch (this) {
    LocationIssue.denied => l10n.errorsLocationDenied,
    LocationIssue.disabled => l10n.errorsLocationDisabled,
    LocationIssue.unavailable => l10n.errorsLocationUnavailable,
  };
}
