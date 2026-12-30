import '../../data/models/patient.dart';
import '../../l10n/app_localizations.dart';

extension RelationshipLabel on Relationship {
  /// "ابن أو ابنة", "أب أو أم", ... in the app language.
  String label(AppLocalizations l10n) => switch (this) {
    Relationship.husband => l10n.relationHusband,
    Relationship.wife => l10n.relationWife,
    Relationship.mother => l10n.relationMother,
    Relationship.father => l10n.relationFather,
    Relationship.children => l10n.relationChildren,
    Relationship.grandchildren => l10n.relationGrandchildren,
    Relationship.siblings => l10n.relationSiblings,
    Relationship.grandparents => l10n.relationGrandparents,
    Relationship.helper => l10n.relationHelper,
    Relationship.parent => l10n.relationParent,
    Relationship.sibling => l10n.relationSibling,
    Relationship.child => l10n.relationChild,
    Relationship.other => l10n.relationOther,
  };
}
