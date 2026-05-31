// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'QR Shield';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get saveChangesButton => 'Save Changes';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String cannotOpen(Object url) {
    return 'Cannot open: $url';
  }

  @override
  String get highRiskTitle => 'High Risk';

  @override
  String get openAtMyRisk => 'Open at my own risk';

  @override
  String get openContent => 'Open content';

  @override
  String get copy => 'Copy';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signIn => 'Log In';

  @override
  String get register => 'Register';

  @override
  String get noData => '—';

  @override
  String get unexpectedError => 'An unexpected error occurred';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get securityTip => 'Security Tip';

  @override
  String get none => 'None';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loginTitle => 'Log In';

  @override
  String get loginShieldTagline => 'Your digital security shield';

  @override
  String get loginSubtitle => 'Enter your credentials to continue';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPasswordPrompt => 'Forgot your password?';

  @override
  String get loginButton => 'Log In';

  @override
  String get loginNoAccount => 'Don\'t have an account? ';

  @override
  String get loginRegisterLink => 'Register';

  @override
  String get noAccountPrompt => 'Don\'t have an account? Register here';

  @override
  String get validEmailError => 'Please enter a valid email';

  @override
  String get passwordLengthError => 'Password must be at least 6 characters';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get resetPasswordInstructions =>
      'Enter your account email and we\'ll send you a link to reset your password.';

  @override
  String get sendLinkButton => 'Send Link';

  @override
  String get validEmailRequired => 'Please enter a valid email address.';

  @override
  String recoveryLinkSent(Object email) {
    return 'A recovery link has been sent to $email. Check your inbox.';
  }

  @override
  String errorSendingLink(Object message) {
    return 'Error sending link: $message';
  }

  @override
  String get resetUnexpectedError =>
      'An unexpected error occurred when requesting the reset.';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerJoin => 'Join QR Shield';

  @override
  String get registerDescription =>
      'Create a free account to save your history.';

  @override
  String get registerEmailLabel => 'Email address';

  @override
  String get registerUsernameLabel => 'Username';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerConfirmLabel => 'Confirm password';

  @override
  String get registerMinChars => 'Minimum 6 characters.';

  @override
  String get registerConfirmEmpty => 'Please confirm your password.';

  @override
  String get registerUsernameError => 'Name must be at least 2 characters.';

  @override
  String get registerButton => 'Create Account';

  @override
  String get registerSuccess => 'Account created! Check your email to confirm.';

  @override
  String get registerPasswordsMismatch => 'Passwords do not match.';

  @override
  String get registerHaveAccount => 'Already have an account? ';

  @override
  String get registerLoginLink => 'Log In';

  @override
  String get scanScreenTitle => 'Scan QR';

  @override
  String get scanAnalyzing => 'Analyzing threats…';

  @override
  String get scanQueryingDb => 'Querying threat database';

  @override
  String get scanInstruction => 'Point the camera at the QR code';

  @override
  String get scanInstructionSub => 'It will be detected automatically';

  @override
  String get resultScreenTitle => 'Analysis Result';

  @override
  String get resultSafeTitle => 'Safe Site';

  @override
  String get resultWarningTitle => 'Possible Risk';

  @override
  String get resultDangerTitle => 'Threat Detected';

  @override
  String get resultSafeSubtitle => 'No known threats found.';

  @override
  String get resultWarningSubtitle => 'Proceed with caution before continuing.';

  @override
  String get resultDangerSubtitle =>
      'This content may compromise your security.';

  @override
  String get resultDetectedContent => 'Detected content';

  @override
  String get resultDangerClassified => 'This content was classified as';

  @override
  String get resultDangerWord => 'DANGEROUS';

  @override
  String get resultDangerExposure => 'You could be exposed to:';

  @override
  String get resultDangerReason1 => 'Credential theft';

  @override
  String get resultDangerReason2 => 'Malware installation';

  @override
  String get resultDangerReason3 => 'Phishing attacks';

  @override
  String get resultScanAnother => 'Scan another code';

  @override
  String get homeWelcome => 'Welcome to QR Shield';

  @override
  String get homeScanButton => 'Scan Code';

  @override
  String homeGreeting(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get homeTagline => 'Detect QR code threats instantly.';

  @override
  String get homeActivity => 'Your activity';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeStatTotal => 'Total';

  @override
  String get homeStatSafe => 'Safe';

  @override
  String get homeStatWarning => 'Alerts';

  @override
  String get homeStatDanger => 'Risks';

  @override
  String get homeLoginPromptTitle => 'Save your history';

  @override
  String get homeLoginPromptBody =>
      'Log in to view statistics and sync your scans.';

  @override
  String get homeLoginPromptButton => 'Log In →';

  @override
  String get homeTip0 =>
      'Never scan QR codes from unknown or unverified sources.';

  @override
  String get homeTip1 =>
      'Always verify the domain before entering personal data.';

  @override
  String get homeTip2 =>
      'QR codes in public places may have been tampered with.';

  @override
  String get homeTip3 =>
      'Be wary of QR codes asking you to install applications.';

  @override
  String get homeTip4 =>
      'A legitimate bank QR code will never ask for your full password.';

  @override
  String get homeTip5 =>
      'If the result looks suspicious, don\'t open the link even if it looks familiar.';

  @override
  String get homeTip6 =>
      'Always use a trusted Wi-Fi network when scanning QR codes in stores.';

  @override
  String homePhotoError(Object error) {
    return 'Error fetching profile photo: $error';
  }

  @override
  String get historyTitle => 'Scan History';

  @override
  String get historyLoginRequired => 'Log in to view your history.';

  @override
  String get historyLoadError => 'Error loading history';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterSafe => 'Safe';

  @override
  String get historyFilterWarning => 'Alerts';

  @override
  String get historyFilterDanger => 'Risks';

  @override
  String get historyRiskSafe => 'Safe';

  @override
  String get historyRiskWarning => 'Alert';

  @override
  String get historyRiskDanger => 'Risk';

  @override
  String get historyEmptyTitle => 'No scans yet';

  @override
  String get historyEmptyBody => 'Your scans will be saved here automatically.';

  @override
  String get historyFilterEmptyTitle => 'No results for this filter';

  @override
  String get historyFilterEmptyBody => 'Try selecting a different filter.';

  @override
  String get histDetailTitle => 'Scan Detail';

  @override
  String get histDetailSafe => 'Safe Content';

  @override
  String get histDetailWarning => 'Possible Risk';

  @override
  String get histDetailDanger => 'Threat Detected';

  @override
  String get histDetailType => 'Type';

  @override
  String get histDetailDateTime => 'Date & time';

  @override
  String get histDetailId => 'Scan ID';

  @override
  String get histDetailContent => 'Scanned content';

  @override
  String histDetailNotFound(Object id) {
    return 'Scan #$id not found';
  }

  @override
  String get histDetailDangerWarning =>
      'This content was marked as DANGEROUS. Continuing exposes you to data theft, phishing or malware.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsFontSmall => 'Small';

  @override
  String get settingsFontNormal => 'Normal';

  @override
  String get settingsFontLarge => 'Large';

  @override
  String get settingsVersion => 'v1.0.0 · Powered by URLhaus';

  @override
  String get languageSetting => 'App Language';

  @override
  String get themeSetting => 'App Theme';

  @override
  String get systemTheme => 'System Default';

  @override
  String get lightTheme => 'Light Mode';

  @override
  String get darkTheme => 'Dark Mode';

  @override
  String get fontSizeSetting => 'Text Size';

  @override
  String get selectLanguageTitle => 'Select Language';

  @override
  String get languageInstructions =>
      'Select a flag to change the app language. Remember to save changes.';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileEmail => 'Email Address';

  @override
  String get profileSaveChanges => 'Save Changes';

  @override
  String get profilePhotoUpdated => 'Profile photo updated.';

  @override
  String profileStorageError(Object message) {
    return 'Storage error: $message';
  }

  @override
  String get profileSaveError => 'Error saving changes.';

  @override
  String get profileSignOutTitle => 'Sign Out';

  @override
  String get profileSignOutConfirm =>
      'Are you sure? Your information will be kept.';

  @override
  String get drawerLoginPrompt => 'Log in for more features';

  @override
  String get drawerOnline => 'Online';

  @override
  String get drawerScanQr => 'Scan QR';

  @override
  String get drawerHistory => 'History';

  @override
  String get drawerProfile => 'Profile';

  @override
  String get drawerTools => 'Security Tools';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerSectionTools => 'TOOLS';

  @override
  String get drawerSectionSettings => 'SETTINGS';

  @override
  String get drawerSignOutTitle => 'Sign Out?';

  @override
  String get drawerSignOutBody =>
      'Are you sure? You\'ll lose access to history and other private features.';

  @override
  String drawerSignOutError(Object error) {
    return 'Error signing out: $error';
  }

  @override
  String get toolsTitle => 'Security Tools';

  @override
  String get toolsSectionForensics => 'ANALYSIS & FORENSICS';

  @override
  String get toolsUrlInspectorTitle => 'URL Inspector';

  @override
  String get toolsUrlInspectorDesc => 'Detailed forensic analysis of any link';

  @override
  String get toolsHashTitle => 'Hash Generator';

  @override
  String get toolsHashDesc => 'MD5, SHA-1, SHA-256 and SHA-512';

  @override
  String get toolsSectionCoding => 'ENCODING & GENERATION';

  @override
  String get toolsEncoderTitle => 'Encoder';

  @override
  String get toolsEncoderDesc => 'Base64, URL encoding and Hex encoding';

  @override
  String get toolsQrGenTitle => 'Generate QR';

  @override
  String get toolsQrGenDesc => 'Create QR codes from text or URL';

  @override
  String get toolsEduTitle => 'Educational Mode';

  @override
  String get toolsEduBody =>
      'These tools are designed for security analysis, CTFs and cybersecurity learning.';

  @override
  String get urlInspectorTitle => 'URL Inspector';

  @override
  String get urlInspectorInputLabel => 'Enter a URL to analyze';

  @override
  String get urlInspectorHint => 'https://example.com/path';

  @override
  String get urlInspectorButton => 'Analyze';

  @override
  String get urlInspectorValidate => 'Please enter a URL.';

  @override
  String get urlInspectorResultSafe => 'SAFE';

  @override
  String get urlInspectorResultWarning => 'WARNING';

  @override
  String get urlInspectorResultDanger => 'DANGEROUS';

  @override
  String urlInspectorResultPrefix(Object label) {
    return 'Result: $label';
  }

  @override
  String get urlInspectorSafeDesc => 'No local threat signals detected.';

  @override
  String get urlInspectorWarningDesc =>
      'Suspicious indicators found. Proceed with care.';

  @override
  String get urlInspectorDangerDesc => 'Critical danger indicators detected.';

  @override
  String get urlInspectorSectionDomain => 'Domain Information';

  @override
  String get urlInspectorSectionThreats => 'Threat Analysis';

  @override
  String get urlInspectorSectionCloud => 'Cloud Verification';

  @override
  String get urlInspectorProtocol => 'Protocol';

  @override
  String get urlInspectorTld => 'TLD';

  @override
  String get urlInspectorSubdomains => 'Subdomains';

  @override
  String get urlInspectorUrlLength => 'URL Length';

  @override
  String get urlInspectorIpDirect => 'Direct IP address';

  @override
  String get urlInspectorHomoglyph => 'Homoglyphs (visual spoofing)';

  @override
  String get urlInspectorShortener => 'URL shortener';

  @override
  String get urlInspectorDangerExt => 'Dangerous extension';

  @override
  String get urlInspectorPhishingKw => 'Phishing keywords';

  @override
  String get urlInspectorTrustedDomain => 'Trusted domain';

  @override
  String get urlInspectorDetected => 'Detected ⚠️';

  @override
  String get urlInspectorNotDetected => 'Not detected';

  @override
  String get urlInspectorHiddenDest => 'Yes — hidden destination';

  @override
  String get urlInspectorWhitelist => 'Yes (whitelist)';

  @override
  String urlInspectorChars(Object count) {
    return '$count characters';
  }

  @override
  String urlInspectorLevels(Object count) {
    return '$count level(s)';
  }

  @override
  String urlInspectorCloudMalicious(Object threat) {
    return '⛔ MALICIOUS — $threat';
  }

  @override
  String get urlInspectorCloudClean => '✅ Not found in threat database';

  @override
  String get urlInspectorCloudOffline => '⚠️ No cloud connection';

  @override
  String get urlInspectorCloudDesc =>
      'Queries URLhaus (global threat database) to check if this URL has been reported.';

  @override
  String get urlInspectorCloudButton => 'Check on URLhaus';

  @override
  String get urlInspectorChecking => 'Checking…';

  @override
  String get urlInspectorHost => 'Host';

  @override
  String get hashTitle => 'Hash Generator';

  @override
  String get hashClear => 'Clear';

  @override
  String get hashInputHint => 'Type the text to hash…';

  @override
  String get hashInfoText =>
      'Hashes are one-way functions. Useful for verifying file integrity, comparing passwords and forensic analysis.';

  @override
  String hashCopied(Object algo) {
    return '$algo copied';
  }

  @override
  String get hashResultsLabel => 'Real-time results';

  @override
  String get hashMd5Note => 'Obsolete for security, useful in checksums';

  @override
  String get hashSha1Note => 'Deprecated for digital signatures';

  @override
  String get hashSha256Note => 'Currently recommended standard';

  @override
  String get hashSha512Note => 'Higher security, slower';

  @override
  String get hashEmptyLabel => 'Type something to generate its hashes';

  @override
  String get encoderTitle => 'Text Encoder';

  @override
  String get encoderInputHint => 'Type or paste text here…';

  @override
  String get encoderBase64Note =>
      'Binary→text encoding. Used in JWT, emails, malware payloads.';

  @override
  String get encoderUrlNote =>
      'Escapes special characters in URLs. Useful for SQL injection in URLs.';

  @override
  String get encoderHexNote =>
      'Represents bytes as hex pairs. Common in shellcode analysis.';

  @override
  String get encoderEncodePrefix => 'Encode → ';

  @override
  String get encoderDecodePrefix => 'Decode ← ';

  @override
  String get encoderInputLabel => 'Input';

  @override
  String get encoderOutputLabel => 'Result';

  @override
  String get encoderOutputHint => 'The result will appear here…';

  @override
  String get encoderResultCopied => 'Result copied';

  @override
  String get encoderSwapTooltip => 'Swap fields';

  @override
  String encoderFormatError(Object message) {
    return 'Invalid format: $message';
  }

  @override
  String get encoderDecodeError => 'Error decoding.';

  @override
  String get qrGenTitle => 'QR Generator';

  @override
  String get qrGenInputHint => 'URL, text, WiFi, email, phone number…';

  @override
  String get qrGenErrorCorrection => 'Error correction:';

  @override
  String get qrGenButton => 'Generate QR';

  @override
  String get qrGenContentLabel => 'Encoded content';

  @override
  String get qrGenEmpty => 'The QR will appear here';

  @override
  String get qrGenCopied => 'Content copied';
}
