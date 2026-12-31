// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonAppName => 'URCLINIC';

  @override
  String get commonTabHome => 'Home';

  @override
  String get commonTabAppointments => 'Appointments';

  @override
  String get commonTabProfile => 'Profile';

  @override
  String get commonBack => 'Back';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonPickDate => 'Choose a date';

  @override
  String get commonMale => 'Male';

  @override
  String get commonFemale => 'Female';

  @override
  String get commonFirstName => 'First name';

  @override
  String get commonSecondName => 'Middle name';

  @override
  String get commonLastName => 'Family name';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Phone number';

  @override
  String get commonBirthDate => 'Date of birth';

  @override
  String get commonGender => 'Gender';

  @override
  String get commonPassword => 'Password';

  @override
  String get authTagline => 'Your clinic, in your hands';

  @override
  String get authEmail => 'Email';

  @override
  String get authCivilId => 'Civil ID';

  @override
  String get authMiddleName => 'Middle name';

  @override
  String get authEmailRequired => 'Enter your email';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authPasswordRequired => 'Enter your password';

  @override
  String get authFieldRequired => 'This field is required';

  @override
  String get authPhoneMobile =>
      'A mobile number has 8 digits and starts with 5, 6, 9 or 41';

  @override
  String get profileOneContact =>
      'Change the email or the phone one at a time, not both';

  @override
  String get authPhoneInvalid => 'Enter a valid phone number';

  @override
  String authPhoneLength(String digits) {
    return 'The phone number must be $digits digits';
  }

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authTermsRequired => 'You must accept the terms and conditions';

  @override
  String get commonRequiredFields => 'Complete all required fields';

  @override
  String get authLogin => 'Log in';

  @override
  String get authLoggingIn => 'Signing in…';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authCreatingAccount => 'Creating account…';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNotMember => 'Not a member?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authRestoreTitle => 'Restore account';

  @override
  String get authRestoreBody =>
      'This account is pending deletion. Would you like to restore it?';

  @override
  String authRestoreBodyDays(String days) {
    return 'This account will be deleted in $days days. Would you like to restore it?';
  }

  @override
  String get authLater => 'Later';

  @override
  String get authAppleLogin => 'Continue with Apple';

  @override
  String get authGoogleLogin => 'Continue with Google';

  @override
  String get authAgreePrefix => 'I agree to the ';

  @override
  String get commonTerms => 'Terms and Conditions';

  @override
  String get authAnd => ' and ';

  @override
  String get commonPrivacy => 'Privacy Policy';

  @override
  String get authOtpTitle => 'Verification code';

  @override
  String get authOtpHeading => 'Enter the verification code';

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authVerify => 'Verify';

  @override
  String get authVerifying => 'Verifying…';

  @override
  String get authSend => 'Send';

  @override
  String authResetCodeSent(String email) {
    return 'If $email is registered, a 6-digit code is on its way';
  }

  @override
  String get authNewPassword => 'New password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordMismatch => 'The passwords do not match';

  @override
  String get authSavePassword => 'Save password';

  @override
  String get authPasswordChanged => 'Password changed. Log in';

  @override
  String get authForgotTitle => 'Forgot password';

  @override
  String get authEnableNotifTitle => 'Enable notifications';

  @override
  String get authEnableNotifBody =>
      'Get appointment reminders and clinic offers.';

  @override
  String get authEnableNotif => 'Enable notifications';

  @override
  String get authRetry => 'Try again';

  @override
  String get authSessionLoading => 'Checking your session…';

  @override
  String get authSessionUnavailable =>
      'Could not check your session. Check your connection.';

  @override
  String authCodeSentSms(String phoneLastTwo) {
    return 'We sent a code by text message to the number ending in $phoneLastTwo';
  }

  @override
  String get authCodeSentEmail => 'We sent a verification code to your email';

  @override
  String authResendCountdown(String time) {
    return 'Resend in $time';
  }

  @override
  String get authSignupAnd => ' and ';

  @override
  String get authSignupHaveAccount => 'Already have an account?';

  @override
  String get errorsNetwork =>
      'Could not reach the server. Check your internet connection';

  @override
  String get errorsInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorsDeletionPending => 'This account is pending deletion';

  @override
  String get errorsSmsUnavailable =>
      'The verification code cannot be sent right now';

  @override
  String get errorsTooManyRequests => 'Too many attempts. Please wait a moment';

  @override
  String get errorsInvalidCode => 'Incorrect code';

  @override
  String get errorsAccountExists =>
      'An account already exists with these details';

  @override
  String get errorsSmsCooldown => 'Please wait before requesting a new code';

  @override
  String get errorsEmergencyUnavailable =>
      'Emergency is not available right now';

  @override
  String get errorsSocialUnavailable =>
      'This sign-in method is currently unavailable';

  @override
  String get errorsSocialFailed => 'Sign-in failed. Please try again';

  @override
  String get errorsSocialAccountExists =>
      'An account already exists with this email. Sign in with your email and password';

  @override
  String get errorsSignupExpired => 'Sign-up expired. Please start again';

  @override
  String get authEmailTaken => 'This email is already registered';

  @override
  String get authPhoneTaken => 'This phone number is already registered';

  @override
  String get authCivilIdTaken => 'This Civil ID is already registered';

  @override
  String get errorsUnknown => 'Something went wrong. Please try again';

  @override
  String get commonOffers => 'Offers';

  @override
  String get homeSortBy => 'Sort by';

  @override
  String get homeInsuranceHint => 'Choose an insurance company';

  @override
  String get homeAll => 'All';

  @override
  String get homeSortAz => 'A to Z';

  @override
  String get homeNotificationsNew => 'Notifications, new items';

  @override
  String get homeNextAppointment => 'Your next appointment';

  @override
  String get homeClinics => 'Clinics';

  @override
  String get homeEmergencyHint => 'Clinics with emergency service only';

  @override
  String get homeSortZa => 'Z to A';

  @override
  String get homeNoClinics => 'No clinics';

  @override
  String get homeSortNearest => 'Nearest clinics';

  @override
  String get commonSearchHint => 'Search for a doctor, clinic, or service';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get commonDiscounts => 'Discounts available';

  @override
  String homeShowResults(String count) {
    return 'Show results ($count)';
  }

  @override
  String get homeAsk => 'Ask';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonEmergency => '24/7 emergency';

  @override
  String get commonInsurance => 'Accepts insurance';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get commonFilter => 'Filter';

  @override
  String get homeAd => 'Ad';

  @override
  String get homeClear => 'Clear';

  @override
  String get mapEmptyNote =>
      'The map is empty because no clinics are registered yet. Clinics appear once registered.';

  @override
  String get commonMap => 'Map';

  @override
  String get offersTitle => 'All offers';

  @override
  String get offersFilterTitle => 'Filter offers';

  @override
  String get commonClinic => 'Clinic';

  @override
  String get commonSpecialties => 'Specialties';

  @override
  String get commonServices => 'Services';

  @override
  String get commonClinicHint => 'Enter the clinic name';

  @override
  String get commonSpecialtyHint => 'Enter the specialty name';

  @override
  String get commonServiceHint => 'Enter the service name';

  @override
  String get offersNoLive => 'No live offers';

  @override
  String get offersNoMatch => 'No offers match this choice';

  @override
  String get offersClearFilter => 'Clear filter';

  @override
  String get offersSortTitle => 'Sort offers';

  @override
  String get offersSortSoonest => 'Ending soon';

  @override
  String get offersSortHighest => 'Highest discount';

  @override
  String get offersSortLowest => 'Lowest discount';

  @override
  String get clinicDetailsTitle => 'Clinic details';

  @override
  String get clinicPhotos => 'Photos of the clinic';

  @override
  String get clinicLogo => 'Clinic logo';

  @override
  String get clinicCall => 'Call';

  @override
  String get commonAddress => 'Address';

  @override
  String get clinicHours => 'Hours';

  @override
  String get commonInsurance2 => 'Insurance';

  @override
  String get clinicEmergencyHint => 'Book now and head to the clinic';

  @override
  String get clinicBookNow => 'Book now';

  @override
  String get clinicDepartmentOffer => 'Offer';

  @override
  String get clinicDepartments => 'Departments';

  @override
  String get clinicChooseDoctor => 'Choose a doctor';

  @override
  String get clinicHoursTitle => 'Working hours';

  @override
  String get clinicClosed => 'Closed';

  @override
  String get clinicGoogleMaps => 'Google Maps location';

  @override
  String get clinicInsurersTitle => 'Accepted insurance companies';

  @override
  String get clinicCoverageNote =>
      'Coverage varies by policy. Check with the clinic before your appointment.';

  @override
  String get pickerAddReport => 'Add a medical report';

  @override
  String get pickerAddFiles => 'Add medical files';

  @override
  String get pickerPhotos => 'Photo album';

  @override
  String get pickerFiles => 'Files';

  @override
  String get pickerCamera => 'Camera';

  @override
  String get pickerFormats => 'PDF, JPG or PNG';

  @override
  String get pickerRemoveFile => 'Remove file';

  @override
  String get pickerPermissionTitle =>
      '“URCLINIC” would like to access the camera and photos';

  @override
  String get pickerPermissionBody =>
      'To upload your documents and medical reports.';

  @override
  String get pickerDeny => 'Don’t allow';

  @override
  String get pickerAllow => 'Allow';

  @override
  String get pickerDenied =>
      'Permission denied. You can change it from your phone settings.';

  @override
  String get bookingBookNow => 'Book now';

  @override
  String get bookingAboutDoctor => 'About the doctor';

  @override
  String get bookingDoctorDetails => 'Doctor details';

  @override
  String get bookingInstagram => 'Instagram';

  @override
  String get bookingAboutMe => 'About me';

  @override
  String get commonSpecialty => 'Specialty';

  @override
  String get bookingQualification => 'Qualification';

  @override
  String get bookingBookAppointmentNow => 'Book an appointment now';

  @override
  String get bookingFormTitle => 'Booking form';

  @override
  String get bookingMorning => 'AM';

  @override
  String get bookingEvening => 'PM';

  @override
  String get bookingBooked => 'Booked';

  @override
  String get bookingBookingFor => 'Booking for';

  @override
  String get bookingMe => 'Me';

  @override
  String get bookingDependant => 'Dependent patient';

  @override
  String get bookingAddPatient => 'Add a new patient';

  @override
  String get bookingAddHistory => 'Add medical history';

  @override
  String get bookingReportOptional => 'Medical report (optional)';

  @override
  String get bookingChooseTime => 'Choose time';

  @override
  String bookingAvailableSlots(String n) {
    return 'Available slots: $n';
  }

  @override
  String get bookingToday => 'Today';

  @override
  String get bookingNoDependants => 'You have no dependants';

  @override
  String get bookingSumDate => 'Date:';

  @override
  String get bookingSumTime => 'Time:';

  @override
  String get bookingSumDepartment => 'Department:';

  @override
  String get bookingSumDoctor => 'Doctor:';

  @override
  String get bookingSumClinic => 'Clinic:';

  @override
  String get bookingSumArea => 'Area:';

  @override
  String get bookingSumPatient => 'Patient:';

  @override
  String get bookingNext => 'Next →';

  @override
  String get bookingSummaryTitle => 'Appointment summary';

  @override
  String get bookingDate => 'Date';

  @override
  String get commonTime => 'Time';

  @override
  String get bookingDepartment => 'Department';

  @override
  String get commonDoctor => 'Doctor';

  @override
  String get bookingArea => 'Area';

  @override
  String get commonPatient => 'Patient';

  @override
  String get commonAppointmentNo => 'Appointment number';

  @override
  String get bookingConfirm => 'Confirm booking';

  @override
  String get bookingSuccess => 'Appointment booked successfully';

  @override
  String get bookingGoToAppointments => 'Go to appointments';

  @override
  String get emergencySheetTitle => 'Emergency booking';

  @override
  String get emergencyBookingFor => 'Booking for';

  @override
  String get emergencyBook => 'Book';

  @override
  String get emergencySummaryTitle => 'Emergency booking summary';

  @override
  String get emergencyType => 'Type';

  @override
  String get emergencyNow => 'Now';

  @override
  String get emergencySumTime => 'Time:';

  @override
  String get emergencyTitle => 'Emergency booking';

  @override
  String get emergencySuccess => 'Emergency booking confirmed';

  @override
  String get emergencyNumber => 'Booking number';

  @override
  String get emergencyBookedAt => 'Booking time';

  @override
  String get emergencyClinicName => 'Clinic name';

  @override
  String get emergencyStatus => 'Status';

  @override
  String get commonGoToClinic => 'Head to the clinic';

  @override
  String get emergencyLocation => 'Location';

  @override
  String get emergencyCallClinic => 'Call the clinic';

  @override
  String get searchIdle =>
      'Type a doctor, clinic, speciality or service, or choose from “Filter”';

  @override
  String get searchNoResults => 'No results';

  @override
  String get searchResultsTitle => 'Search results';

  @override
  String get searchResultsTypes =>
      'Doctors · Clinics · Specialities · Services';

  @override
  String searchInBranches(String count) {
    return 'In $count branches';
  }

  @override
  String get searchAllDoctors => 'All doctors in this speciality';

  @override
  String get searchFilterButton => 'Search filter';

  @override
  String get searchDoctor => 'Doctor';

  @override
  String get searchClinic => 'Clinic';

  @override
  String get searchSpecialty => 'Specialty';

  @override
  String get searchService => 'Service';

  @override
  String get searchInsuranceHint => 'Enter the insurance company name';

  @override
  String searchUnder(String name) {
    return 'Under: $name';
  }

  @override
  String get searchFemale => 'Female doctor';

  @override
  String get commonMyAppointments => 'My appointments';

  @override
  String get appointmentsUpcoming => 'Upcoming';

  @override
  String get appointmentsCompleted => 'Completed';

  @override
  String get appointmentsEmpty => 'No appointments';

  @override
  String get appointmentsCancelled => 'Cancelled';

  @override
  String get appointmentsConfirmCancel =>
      'Are you sure you want to cancel the appointment?';

  @override
  String get appointmentsCancelAppointment => 'Cancel appointment';

  @override
  String get appointmentsCancelledDone => 'Appointment cancelled';

  @override
  String get appointmentsInClinic => 'In clinic';

  @override
  String get appointmentsDoctorLabel => 'Doctor: ';

  @override
  String get appointmentsStatusLabel => 'Appointment: ';

  @override
  String get appointmentsClearFilter => 'Clear filter';

  @override
  String get appointmentsDetails => 'Appointment details';

  @override
  String get detailsDateTime => 'Date & time:';

  @override
  String get detailsBookingNo => 'Booking no.:';

  @override
  String get detailsType => 'Type:';

  @override
  String get detailsBookedAt => 'Booked at:';

  @override
  String get detailsSpeciality => 'Speciality:';

  @override
  String get detailsDoctor => 'Doctor:';

  @override
  String get detailsClinic => 'Clinic:';

  @override
  String get detailsStatus => 'Status:';

  @override
  String get detailsPatient => 'Patient:';

  @override
  String get detailsCancelReason => 'Cancellation reason (from clinic):';

  @override
  String get detailsHistory => 'Medical history';

  @override
  String get commonConfirmed => 'Confirmed';

  @override
  String get commonCancelledTag => 'Cancelled';

  @override
  String get commonByClinic => 'Cancelled by the clinic';

  @override
  String get commonByYou => 'Cancelled by you';

  @override
  String get commonByDeletion => 'Cancelled due to account deletion';

  @override
  String get notificationsReadAll => 'Mark all as read';

  @override
  String get profileEmailPasswordTitle => 'Current password';

  @override
  String get profileEmailPasswordBody =>
      'Enter your current password to change your email';

  @override
  String get profileContinue => 'Continue';

  @override
  String get profileEditProfile => 'Edit profile';

  @override
  String get profileMedical => 'Medical profile';

  @override
  String get profileOtherPatient => 'Another patient';

  @override
  String get profileMyAppointmentsHint => 'View your appointment details';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonAbout => 'About the app';

  @override
  String get commonContactUs => 'Contact us';

  @override
  String get contactWhatsapp => 'WhatsApp';

  @override
  String get contactCall => 'Phone call';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEditHint => 'Customise your profile';

  @override
  String get profileMedicalHint =>
      'Yes/No questions, e.g.: Do you have high blood pressure? Are you diabetic?';

  @override
  String get profileNotificationsHint =>
      'Appointment alerts and latest updates';

  @override
  String get profileOtherPatientHint => 'Manage other patients';

  @override
  String get profileSettingsHint =>
      'Notifications, change password, appearance and more';

  @override
  String get profileAboutHint => 'Privacy Policy and Terms & Conditions';

  @override
  String get profileContactHint => 'WhatsApp';

  @override
  String get profileLogoutHint => 'Securely log out of your account';

  @override
  String get profileVerifyTitle => 'Verify your email';

  @override
  String get profileVerifyBody => 'We sent a verification link to your email';

  @override
  String get profileResend => 'Resend';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileUpdate => 'Update';

  @override
  String get profileMedicalNote =>
      'Your medical profile is only visible to the clinic you book with.';

  @override
  String get profileYes => 'Yes';

  @override
  String get profileNo => 'No';

  @override
  String get profileDocuments => 'Medical documents (optional)';

  @override
  String get profileManagePatients => 'Manage patients';

  @override
  String get profileAddPatient => 'Add patient';

  @override
  String get profilePatientData => 'Patient details';

  @override
  String get profileRelation => 'Relationship';

  @override
  String get profileChoose => 'Choose';

  @override
  String get profileContact => 'Contact details (optional)';

  @override
  String get profileMedicalFiles => 'Medical files (optional)';

  @override
  String get profileSave => 'Save';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsArabic => 'العربية';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsWrongCurrentPassword => 'Current password is incorrect';

  @override
  String get settingsPasswordChanged => 'Password changed';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteBody =>
      'Your account will be permanently deleted after 60 days, and you can restore it before then. Your upcoming appointments will be cancelled.';

  @override
  String get settingsConfirmDelete => 'Confirm deletion request';

  @override
  String get settingsDeletingBody =>
      'You requested to delete your account. Within 60 days of the request you can restore it, but cancelled appointments will not be restored. After that the deletion is permanent and nothing can be recovered.';

  @override
  String get settingsRestore => 'Restore account';

  @override
  String get settingsDeletionPending => 'Your account is waiting for deletion';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsHelp => 'Help and support';

  @override
  String get settingsCancellation => 'Cancellation policy';

  @override
  String get settingsDataDeletion => 'Request data deletion';

  @override
  String get settingsAboutUs => 'About us';

  @override
  String get widgetKuwaitCode => '+965';

  @override
  String get widgetSearch => 'Search';

  @override
  String get widgetClose => 'Close';

  @override
  String get widgetEmergency => 'Emergency';

  @override
  String get widgetAttended => 'Attended';

  @override
  String get widgetNoShow => 'No-show';

  @override
  String get widgetArrived => 'Arrived';

  @override
  String get widgetNotArrived => 'Not arrived';

  @override
  String get widgetCancel => 'Cancel';

  @override
  String get widgetDiscount => 'off';

  @override
  String get widgetAmountDiscount => 'KD off';

  @override
  String offersSortLabel(String sort) {
    return 'Sort: $sort';
  }

  @override
  String commonRemove(String label) {
    return 'Remove $label';
  }

  @override
  String clinicSeeAllCount(String count) {
    return 'See all ($count)';
  }

  @override
  String clinicServicesList(String services) {
    return 'Services: $services';
  }

  @override
  String clinicInsurerLogo(String name) {
    return '$name logo';
  }

  @override
  String bookingConfirmedFor(String name) {
    return '$name, your booking is confirmed';
  }

  @override
  String emergencyGoNowTo(String clinic) {
    return 'Head to $clinic now';
  }

  @override
  String commonApptHash(String number) {
    return 'Appointment #$number';
  }

  @override
  String settingsDeletingIn(String days) {
    return 'Your account will be deleted in $days days';
  }

  @override
  String widgetFilterCount(String count) {
    return 'Filter ($count)';
  }

  @override
  String widgetBookingLabel(String number) {
    return 'Booking #$number';
  }

  @override
  String widgetHolderLine(String name) {
    return 'Account holder: $name';
  }

  @override
  String widgetPatientLine(String name) {
    return 'Patient: $name';
  }

  @override
  String widgetReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String widgetUntil(String date) {
    return 'Until $date';
  }

  @override
  String widgetRange(String from, String to) {
    return 'From $from to $to · Book from the app';
  }

  @override
  String widgetPercent(String number) {
    return '$number%';
  }

  @override
  String profileUnread(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String get appointmentsRetry => 'Try again';

  @override
  String get errorViewOffline => 'No internet connection';

  @override
  String get errorViewUnknown => 'Something went wrong, try again';

  @override
  String get commonRetry => 'Try again';

  @override
  String get relationHusband => 'Husband';

  @override
  String get relationWife => 'Wife';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationFather => 'Father';

  @override
  String get relationChildren => 'Children';

  @override
  String get relationGrandchildren => 'Grandchildren';

  @override
  String get relationSiblings => 'Siblings';

  @override
  String get relationGrandparents => 'Grandparents';

  @override
  String get relationHelper => 'Domestic worker';

  @override
  String get profileContactDetails => 'Contact details';

  @override
  String get profileChooseRelation => 'Choose the relationship';

  @override
  String get profileNoPatients => 'No patients found';

  @override
  String get profileNoPatientsHint =>
      'A patient added while booking appears here automatically';

  @override
  String get relationParent => 'Parent';

  @override
  String get relationSibling => 'Sibling';

  @override
  String get relationChild => 'Child';

  @override
  String get relationOther => 'Other relative';

  @override
  String get bookingLeaveLabel => 'Leave';

  @override
  String get bookingNoTimesDay => 'No times on this day';

  @override
  String get bookingNoTimesPeriod => 'No times in this period';

  @override
  String bookingDoctorOnLeave(String date) {
    return 'The doctor is on leave until $date';
  }

  @override
  String get errorsReportNotFound =>
      'One of the attached reports is no longer there, go back and add it again';

  @override
  String get errorsAlreadyStarted =>
      'The appointment time has come, it cannot be cancelled';

  @override
  String get appointmentsShowResults => 'Show results';

  @override
  String get errorsSharedDependant =>
      'This patient is linked to more than one account and cannot be edited in the app';

  @override
  String get profileFilesNotUploaded =>
      'The patient was saved, but some files were not uploaded';

  @override
  String get errorsStaleCode =>
      'Your account details changed after the code was sent. Ask for a new code';

  @override
  String get errorsLocationDenied =>
      'Location permission is denied. Allow it in the phone\'s settings';

  @override
  String get errorsLocationDisabled => 'Turn on location on your phone';

  @override
  String get errorsLocationUnavailable =>
      'We couldn\'t find your location. Try again';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get offerDetailsTitle => 'Offer details';

  @override
  String get offerBooked => 'Booked with an offer';

  @override
  String get offerBook => 'Book with this offer';

  @override
  String get offerLabel => 'Offer';

  @override
  String get offerDiscount => 'Discount';

  @override
  String get offerServices => 'Services';

  @override
  String get offerPeriod => 'Period';

  @override
  String offerRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String offerUntil(String date) {
    return 'Until $date';
  }

  @override
  String offerSince(String date) {
    return 'From $date';
  }

  @override
  String get offerBookWithout => 'Book without the offer';

  @override
  String get errorsOfferUnavailable => 'The offer is no longer available';

  @override
  String get errorsSlotTaken => 'This time was just booked, pick another time';

  @override
  String get emergencyAlreadyRequested =>
      'You already have an open emergency request';

  @override
  String get reportTooLarge => 'The file is larger than 10 MB';

  @override
  String get reportUnsupported =>
      'This format is not supported, choose a PDF, JPG or PNG';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsTitleBooking => 'Your booking is confirmed';

  @override
  String get notificationsTitleCancelled => 'Appointment cancelled';

  @override
  String get notificationsTitleReminder => 'Appointment reminder';

  @override
  String get notificationsTitleClinicCancelled =>
      'The clinic cancelled your appointment';

  @override
  String notificationsBodyCancelledShort(String number) {
    return 'Your appointment #$number was cancelled';
  }

  @override
  String notificationsBodyClinicCancelled(String number) {
    return 'The clinic cancelled your appointment #$number';
  }

  @override
  String get notificationsTitleReminder2h => 'Your appointment is in 2 hours';

  @override
  String get notificationsTitleReminder24h => 'Appointment reminder';

  @override
  String get notificationsAgoNow => 'Just now';

  @override
  String notificationsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsBodyBooking(String number, String date, String time) {
    return 'Your appointment no. $number on $date at $time';
  }

  @override
  String notificationsBodyCancelled(String number, String date, String time) {
    return 'Your appointment no. $number on $date at $time was cancelled';
  }

  @override
  String notificationsBodyReminder(String date, String time) {
    return 'Your appointment on $date at $time';
  }

  @override
  String get authHi => 'Hi!';

  @override
  String get authWelcome => 'Welcome to URCLINIC';

  @override
  String get authSocialTitle => 'Complete your details';

  @override
  String authSocialNote(String provider) {
    return 'You signed in with $provider. Fill in the missing fields to create your account.';
  }

  @override
  String authCivilIdLength(String country, String digits) {
    return 'A civil ID in $country must be $digits';
  }

  @override
  String commonCivilIdHint(String digits) {
    return 'Civil ID ($digits)';
  }

  @override
  String commonDigitCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n digits',
    );
    return '$_temp0';
  }

  @override
  String get commonDay => 'Day';

  @override
  String get commonMonth => 'Month';

  @override
  String get commonYear => 'Year';

  @override
  String get commonChooseCountry => 'Choose country';

  @override
  String get commonCountryKw => 'Kuwait';

  @override
  String get commonCountrySa => 'Saudi Arabia';

  @override
  String get commonCountryAe => 'UAE';

  @override
  String get commonCountryQa => 'Qatar';

  @override
  String get commonCountryBh => 'Bahrain';

  @override
  String get commonCountryOm => 'Oman';

  @override
  String get authPhoneHint => 'Phone number';

  @override
  String get profileOtpPhoneTitle => 'Confirm your new phone number';

  @override
  String get profileOtpEmailTitle => 'Confirm your new email';

  @override
  String get profileEmailNotVerified => 'Not verified · Verify now';

  @override
  String get profileVerificationSent =>
      'We sent the verification link to your email';

  @override
  String get profileSaved => 'Changes saved';
}
