import 'package:flutter/painting.dart';

/// Design tokens from the `CSS` string in `docs/demo-v2/patient.js`.
/// Never hard-code colours inside screens; use these.
abstract final class AppColors {
  static const blue = Color(0xFF0074AD);
  static const blueInk = Color(0xFF006CA1);
  static const blueDeep = Color(0xFF0B5E8E);
  static const blueSoft = Color(0xFFE3F1F9);
  static const sky = Color(0xFFDDEEF8);
  static const navy = Color(0xFF003C5A);
  static const ink = Color(0xFF14212B);
  static const inkSoft = Color(0xFF3A4651);
  static const muted = Color(0xFF4F5B66);
  static const page = Color(0xFFF3F5F9);
  static const card = Color(0xFFFFFFFF);
  static const divider = Color(0xFFEEF1F4);
  static const controlLine = Color(0xFF7A8590);
  static const graySoft = Color(0xFFEEF1F4);
  static const green = Color(0xFF09C241);
  static const greenSoft = Color(0xFFE2F3E7);
  static const red = Color(0xFFC92A2A);
  static const redInk = Color(0xFFA32020);
  static const redSoft = Color(0xFFFDECEC);
  static const redLine = Color(0xFFF1B9B9);
  static const orange = Color(0xFFC2410C);
  static const orangeSoft = Color(0xFFFFF1E6);
  static const orangeLine = Color(0xFFF3C9A8);
  static const amber = Color(0xFF9A5B00);
  static const amberSoft = Color(0xFFFFF2DC);
  static const dependant = Color(0xFF5B3E96);
  static const dependantSoft = Color(0xFFF0EDF8);
  static const insSoft = Color(0xFFE6F1F8);
  static const booked = Color(0xFF5C6670);
  static const onBooked = Color(0xFFE2E7EB);
  static const leave = Color(0xFFE9ECEF);
  static const placeholder = Color(0xFF9CC6E2);
  static const grab = Color(0xFFDDE3EA);
  static const onColor = Color(0xFFFFFFFF);

  /// C3 map land (`.up-map` background).
  static const mapLand = Color(0xFFEEF0EA);
  static const overlay = Color(0x73001E2D); // rgba(0,30,45,.45)
  static const focusRing = Color(0xFF003C5A);

  // Fields (`.inp`)
  static const fieldLine = Color(0xFFE6EAF0);
  static const fieldFocusLine = Color(0xFF9CC6E2);
  static const fieldFocus = Color(0xFFEAF4FB);
  static const fieldErrorLine = Color(0xFFE03131);
  static const fieldError = Color(0xFFFFF5F5);

  // Controls (`.chk`, `.radio`, `.switch`, `.btn.off`, `.tabs`)
  static const checkLine = Color(0xFFADB5BD);
  static const toggleOff = Color(0xFFCED4DA);
  static const disabled = Color(0xFFE6E9ED);
  static const onDisabled = Color(0xFF8A939C);
  static const tabPill = Color(0xFFE3EFF6);
  static const tabIdle = Color(0xFF8A9297);

  // Forms (`.inp`, `.chip`, `.roundbtn`, `.authtop`)
  static const hint = Color(0xFF7A8591);
  static const chipLine = Color(0xFFDDE3EA);
  static const chipInk = Color(0xFF33414D);
  static const socialBg = Color(0xFFE9ECEF);
  static const onBlueSoft = Color(0xFFD6E9F5);

  // Home (`.hhero`, `.hsearch`, `.bnr`, `.sortbtn`, `.offer.tk`)
  static const heroTop = Color(0xFF0E6A9E);
  static const heroBottom = Color(0xFF073F61);
  static const searchHint = Color(0xFF7C8589);
  static const searchTile = Color(0xFFE9F2F7);
  static const badge = Color(0xFFF59F00);
  static const softLine = Color(0xFFE7EAEE);
  static const sortInk = Color(0xFF3B4A54);
  static const offerNote = Color(0xFFB4530B);
  static const ticketSub = Color(0xFF6F7A80);
  static const bannerFrom = Color(0xFFDCEBF6);
  static const bannerTo = Color(0xFFBFD7E8);
  static const scrim = Color(0x99000000);
  static const scrimClear = Color(0x0D000000);
  static const adGlass = Color(0x33FFFFFF);
  static const adDark = Color(0x800F1423);
  static const heroShadow = Color(0x73073F61);
  static const askShadow = Color(0x8C0B5E8E);

  // Appointments (`.apill`, `.ast`, `.redc`, `.fsec`)
  static const apptPill = Color(0xFFFBEFEF);
  static const statusInk = Color(0xFF00507A);
  static const statusOk = Color(0xFF1F9D55);
  static const redCircle = Color(0xFFFCE4E4);
  static const sectionInk = Color(0xFF55636E);

  // Clinic page (`.clogo`, `.gcount`, `.erbtn`)
  static const indigo = Color(0xFF5C6BC0);
  static const sumBox = Color(0xFFF5F6F8);
  static const searchLine = Color(0xFFD7E6F0);
  static const searchShadow = Color(0x1A003C5A);
  static const unreadTint = Color(0xFFE9F1F8);
  static const menuIconBg = Color(0xFFF0F3F7);
  static const verifyBg = Color(0xFFFFF4E5);
  static const verifyLine = Color(0xFFF5C77E);
  static const verifyInk = Color(0xFF7A4B00);
  static const verifyIcon = Color(0xFFB7791F);
  static const avatarBg = Color(0xFFE6E9ED);
  static const daySelected = Color(0xFFDCEBF6);
  static const logoBg = Color(0xFFE6EEF4);
  static const counterBg = Color(0x73000000);
  static const redShadow = Color(0x59C92A2A);
  static const okSoft = Color(0xFFE7F6EE);
  static const okInk = Color(0xFF1F7A47);
}
