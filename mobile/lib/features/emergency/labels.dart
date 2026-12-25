import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../mesh/protocol/constants.dart';

String sosCategoryLabel(AppLocalizations l, int code) => switch (SosCategory.fromCode(code)) {
  SosCategory.medical => l.sosCatMedical,
  SosCategory.floodRescue => l.sosCatFlood,
  SosCategory.trappedPerson => l.sosCatTrapped,
  SosCategory.fire => l.sosCatFire,
  SosCategory.foodShortage => l.sosCatFood,
  SosCategory.waterShortage => l.sosCatWater,
  SosCategory.shelterNeeded => l.sosCatShelter,
  SosCategory.missingPerson => l.sosCatMissing,
  SosCategory.other || null => l.sosCatOther,
};

IconData sosCategoryIcon(int code) => switch (SosCategory.fromCode(code)) {
  SosCategory.medical => Icons.medical_services_outlined,
  SosCategory.floodRescue => Icons.flood_outlined,
  SosCategory.trappedPerson => Icons.domain_disabled_outlined,
  SosCategory.fire => Icons.local_fire_department_outlined,
  SosCategory.foodShortage => Icons.restaurant_outlined,
  SosCategory.waterShortage => Icons.water_drop_outlined,
  SosCategory.shelterNeeded => Icons.night_shelter_outlined,
  SosCategory.missingPerson => Icons.person_search_outlined,
  SosCategory.other || null => Icons.report_gmailerrorred_outlined,
};

String sosStatusLabel(AppLocalizations l, int code) => switch (SosStatus.fromCode(code)) {
  SosStatus.active || null => l.sosStatusActive,
  SosStatus.assistanceOffered => l.sosStatusOffered,
  SosStatus.assistanceReported => l.sosStatusReported,
  SosStatus.resolvedBySender => l.sosStatusResolved,
  SosStatus.cancelled => l.sosStatusCancelled,
  SosStatus.expired => l.sosStatusExpired,
};

String safetyLabel(AppLocalizations l, int code) => switch (SafetyState.fromCode(code)) {
  SafetyState.safe || null => l.safetySafe,
  SafetyState.needAssistance => l.safetyNeedHelp,
  SafetyState.injured => l.safetyInjured,
  SafetyState.atShelter => l.safetyShelter,
  SafetyState.lookingForFamily => l.safetyFamily,
};

IconData safetyIcon(int code) => switch (SafetyState.fromCode(code)) {
  SafetyState.safe || null => Icons.check_circle_outline,
  SafetyState.needAssistance => Icons.front_hand_outlined,
  SafetyState.injured => Icons.healing_outlined,
  SafetyState.atShelter => Icons.night_shelter_outlined,
  SafetyState.lookingForFamily => Icons.family_restroom_outlined,
};
