import '../../data/models/appointment.dart';
import 'l10n.dart';
import 'relationship_label.dart';

extension AppointmentPatientText on Appointment {
  /// The dependant's name, with what they are to the account holder when the
  /// server says: "عمر (ابن أو ابنة)". Null for the holder's own appointment.
  String? dependantLabel(AppLocalizations l10n) {
    final name = dependantName;
    if (name == null) return null;
    final relation = relationship;
    return relation == null ? name : '$name (${relation.label(l10n)})';
  }
}
