import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'QR Shield'**
  String get appTitle;

  /// No description provided for @cancelButton.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelButton;

  /// No description provided for @saveChangesButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get saveChangesButton;

  /// No description provided for @copiedToClipboard.
  ///
  /// In es, this message translates to:
  /// **'Copiado al portapapeles'**
  String get copiedToClipboard;

  /// No description provided for @cannotOpen.
  ///
  /// In es, this message translates to:
  /// **'No se puede abrir: {url}'**
  String cannotOpen(Object url);

  /// No description provided for @highRiskTitle.
  ///
  /// In es, this message translates to:
  /// **'Riesgo Alto'**
  String get highRiskTitle;

  /// No description provided for @openAtMyRisk.
  ///
  /// In es, this message translates to:
  /// **'Abrir bajo mi riesgo'**
  String get openAtMyRisk;

  /// No description provided for @openContent.
  ///
  /// In es, this message translates to:
  /// **'Abrir contenido'**
  String get openContent;

  /// No description provided for @copy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar Sesión'**
  String get signOut;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get register;

  /// No description provided for @noData.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get noData;

  /// No description provided for @unexpectedError.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado'**
  String get unexpectedError;

  /// No description provided for @errorWithMessage.
  ///
  /// In es, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(Object message);

  /// No description provided for @securityTip.
  ///
  /// In es, this message translates to:
  /// **'Consejo de Seguridad'**
  String get securityTip;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get none;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get loginTitle;

  /// No description provided for @loginShieldTagline.
  ///
  /// In es, this message translates to:
  /// **'Tu escudo de seguridad digital'**
  String get loginShieldTagline;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Introduce tus credenciales para continuar'**
  String get loginSubtitle;

  /// No description provided for @welcomeBack.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido de nuevo!'**
  String get welcomeBack;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @forgotPasswordPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPasswordPrompt;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? '**
  String get loginNoAccount;

  /// No description provided for @loginRegisterLink.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get loginRegisterLink;

  /// No description provided for @noAccountPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? Regístrate aquí'**
  String get noAccountPrompt;

  /// No description provided for @validEmailError.
  ///
  /// In es, this message translates to:
  /// **'Introduce un email válido'**
  String get validEmailError;

  /// No description provided for @passwordLengthError.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get passwordLengthError;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar Contraseña'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordInstructions.
  ///
  /// In es, this message translates to:
  /// **'Introduce el email de tu cuenta y te enviaremos un enlace para restablecer tu contraseña.'**
  String get resetPasswordInstructions;

  /// No description provided for @sendLinkButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar Enlace'**
  String get sendLinkButton;

  /// No description provided for @validEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor, introduce un email válido.'**
  String get validEmailRequired;

  /// No description provided for @recoveryLinkSent.
  ///
  /// In es, this message translates to:
  /// **'Se ha enviado un enlace de recuperación a {email}. Revisa tu bandeja.'**
  String recoveryLinkSent(Object email);

  /// No description provided for @errorSendingLink.
  ///
  /// In es, this message translates to:
  /// **'Error al enviar el enlace: {message}'**
  String errorSendingLink(Object message);

  /// No description provided for @resetUnexpectedError.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado al solicitar el restablecimiento.'**
  String get resetUnexpectedError;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear Cuenta'**
  String get registerTitle;

  /// No description provided for @registerJoin.
  ///
  /// In es, this message translates to:
  /// **'Únete a QR Shield'**
  String get registerJoin;

  /// No description provided for @registerDescription.
  ///
  /// In es, this message translates to:
  /// **'Crea una cuenta gratuita para guardar tu historial.'**
  String get registerDescription;

  /// No description provided for @registerEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get registerEmailLabel;

  /// No description provided for @registerUsernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get registerUsernameLabel;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get registerPasswordLabel;

  /// No description provided for @registerConfirmLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get registerConfirmLabel;

  /// No description provided for @registerMinChars.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres.'**
  String get registerMinChars;

  /// No description provided for @registerConfirmEmpty.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu contraseña.'**
  String get registerConfirmEmpty;

  /// No description provided for @registerUsernameError.
  ///
  /// In es, this message translates to:
  /// **'El nombre debe tener al menos 2 caracteres.'**
  String get registerUsernameError;

  /// No description provided for @registerButton.
  ///
  /// In es, this message translates to:
  /// **'Crear Cuenta'**
  String get registerButton;

  /// No description provided for @registerSuccess.
  ///
  /// In es, this message translates to:
  /// **'¡Cuenta creada! Revisa tu correo para confirmar.'**
  String get registerSuccess;

  /// No description provided for @registerPasswordsMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get registerPasswordsMismatch;

  /// No description provided for @registerHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? '**
  String get registerHaveAccount;

  /// No description provided for @registerLoginLink.
  ///
  /// In es, this message translates to:
  /// **'Inicia Sesión'**
  String get registerLoginLink;

  /// No description provided for @scanScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear QR'**
  String get scanScreenTitle;

  /// No description provided for @scanAnalyzing.
  ///
  /// In es, this message translates to:
  /// **'Analizando amenazas…'**
  String get scanAnalyzing;

  /// No description provided for @scanQueryingDb.
  ///
  /// In es, this message translates to:
  /// **'Consultando base de datos'**
  String get scanQueryingDb;

  /// No description provided for @scanInstruction.
  ///
  /// In es, this message translates to:
  /// **'Apunta la cámara al código QR'**
  String get scanInstruction;

  /// No description provided for @scanInstructionSub.
  ///
  /// In es, this message translates to:
  /// **'Se detectará automáticamente'**
  String get scanInstructionSub;

  /// No description provided for @resultScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Resultado del Análisis'**
  String get resultScreenTitle;

  /// No description provided for @resultSafeTitle.
  ///
  /// In es, this message translates to:
  /// **'Sitio Seguro'**
  String get resultSafeTitle;

  /// No description provided for @resultWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Posible Riesgo'**
  String get resultWarningTitle;

  /// No description provided for @resultDangerTitle.
  ///
  /// In es, this message translates to:
  /// **'Amenaza Detectada'**
  String get resultDangerTitle;

  /// No description provided for @resultSafeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron amenazas conocidas.'**
  String get resultSafeSubtitle;

  /// No description provided for @resultWarningSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Procede con precaución antes de continuar.'**
  String get resultWarningSubtitle;

  /// No description provided for @resultDangerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Este contenido puede comprometer tu seguridad.'**
  String get resultDangerSubtitle;

  /// No description provided for @resultDetectedContent.
  ///
  /// In es, this message translates to:
  /// **'Contenido detectado'**
  String get resultDetectedContent;

  /// No description provided for @resultDangerClassified.
  ///
  /// In es, this message translates to:
  /// **'Este contenido fue clasificado como'**
  String get resultDangerClassified;

  /// No description provided for @resultDangerWord.
  ///
  /// In es, this message translates to:
  /// **'PELIGROSO'**
  String get resultDangerWord;

  /// No description provided for @resultDangerExposure.
  ///
  /// In es, this message translates to:
  /// **'Podrías estar expuesto a:'**
  String get resultDangerExposure;

  /// No description provided for @resultDangerReason1.
  ///
  /// In es, this message translates to:
  /// **'Robo de credenciales'**
  String get resultDangerReason1;

  /// No description provided for @resultDangerReason2.
  ///
  /// In es, this message translates to:
  /// **'Instalación de malware'**
  String get resultDangerReason2;

  /// No description provided for @resultDangerReason3.
  ///
  /// In es, this message translates to:
  /// **'Ataques de phishing'**
  String get resultDangerReason3;

  /// No description provided for @resultScanAnother.
  ///
  /// In es, this message translates to:
  /// **'Escanear otro código'**
  String get resultScanAnother;

  /// No description provided for @homeWelcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a QR Shield'**
  String get homeWelcome;

  /// No description provided for @homeScanButton.
  ///
  /// In es, this message translates to:
  /// **'Escanear Código'**
  String get homeScanButton;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'¡Hola de nuevo, {name}!'**
  String homeGreeting(Object name);

  /// No description provided for @homeTagline.
  ///
  /// In es, this message translates to:
  /// **'Detecta amenazas en QR codes al instante.'**
  String get homeTagline;

  /// No description provided for @homeActivity.
  ///
  /// In es, this message translates to:
  /// **'Tu actividad'**
  String get homeActivity;

  /// No description provided for @homeSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get homeSeeAll;

  /// No description provided for @homeStatTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get homeStatTotal;

  /// No description provided for @homeStatSafe.
  ///
  /// In es, this message translates to:
  /// **'Seguros'**
  String get homeStatSafe;

  /// No description provided for @homeStatWarning.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get homeStatWarning;

  /// No description provided for @homeStatDanger.
  ///
  /// In es, this message translates to:
  /// **'Peligros'**
  String get homeStatDanger;

  /// No description provided for @homeLoginPromptTitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda tu historial'**
  String get homeLoginPromptTitle;

  /// No description provided for @homeLoginPromptBody.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver estadísticas y sincronizar tus escaneos.'**
  String get homeLoginPromptBody;

  /// No description provided for @homeLoginPromptButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión →'**
  String get homeLoginPromptButton;

  /// No description provided for @homeTip0.
  ///
  /// In es, this message translates to:
  /// **'Nunca escanees QR codes de fuentes desconocidas o no verificadas.'**
  String get homeTip0;

  /// No description provided for @homeTip1.
  ///
  /// In es, this message translates to:
  /// **'Verifica siempre el dominio antes de introducir datos personales.'**
  String get homeTip1;

  /// No description provided for @homeTip2.
  ///
  /// In es, this message translates to:
  /// **'Los QR codes en lugares públicos pueden haber sido manipulados.'**
  String get homeTip2;

  /// No description provided for @homeTip3.
  ///
  /// In es, this message translates to:
  /// **'Desconfía de QR codes que te pidan instalar aplicaciones.'**
  String get homeTip3;

  /// No description provided for @homeTip4.
  ///
  /// In es, this message translates to:
  /// **'Un QR legítimo de un banco nunca te pedirá tu contraseña completa.'**
  String get homeTip4;

  /// No description provided for @homeTip5.
  ///
  /// In es, this message translates to:
  /// **'Si el resultado es sospechoso, no abras el enlace aunque parezca familiar.'**
  String get homeTip5;

  /// No description provided for @homeTip6.
  ///
  /// In es, this message translates to:
  /// **'Usa siempre una red Wi-Fi de confianza cuando escanees QR en comercios.'**
  String get homeTip6;

  /// No description provided for @homePhotoError.
  ///
  /// In es, this message translates to:
  /// **'Error al obtener la foto de perfil: {error}'**
  String homePhotoError(Object error);

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Escaneos'**
  String get historyTitle;

  /// No description provided for @historyLoginRequired.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver tu historial.'**
  String get historyLoginRequired;

  /// No description provided for @historyLoadError.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar el historial'**
  String get historyLoadError;

  /// No description provided for @historyFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get historyFilterAll;

  /// No description provided for @historyFilterSafe.
  ///
  /// In es, this message translates to:
  /// **'Seguros'**
  String get historyFilterSafe;

  /// No description provided for @historyFilterWarning.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get historyFilterWarning;

  /// No description provided for @historyFilterDanger.
  ///
  /// In es, this message translates to:
  /// **'Peligros'**
  String get historyFilterDanger;

  /// No description provided for @historyRiskSafe.
  ///
  /// In es, this message translates to:
  /// **'Seguro'**
  String get historyRiskSafe;

  /// No description provided for @historyRiskWarning.
  ///
  /// In es, this message translates to:
  /// **'Alerta'**
  String get historyRiskWarning;

  /// No description provided for @historyRiskDanger.
  ///
  /// In es, this message translates to:
  /// **'Peligro'**
  String get historyRiskDanger;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes escaneos'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Tus escaneos se guardarán aquí automáticamente.'**
  String get historyEmptyBody;

  /// No description provided for @historyFilterEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados para este filtro'**
  String get historyFilterEmptyTitle;

  /// No description provided for @historyFilterEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Prueba seleccionando otro filtro.'**
  String get historyFilterEmptyBody;

  /// No description provided for @histDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle del Escaneo'**
  String get histDetailTitle;

  /// No description provided for @histDetailSafe.
  ///
  /// In es, this message translates to:
  /// **'Contenido Seguro'**
  String get histDetailSafe;

  /// No description provided for @histDetailWarning.
  ///
  /// In es, this message translates to:
  /// **'Posible Riesgo'**
  String get histDetailWarning;

  /// No description provided for @histDetailDanger.
  ///
  /// In es, this message translates to:
  /// **'Amenaza Detectada'**
  String get histDetailDanger;

  /// No description provided for @histDetailType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get histDetailType;

  /// No description provided for @histDetailDateTime.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora'**
  String get histDetailDateTime;

  /// No description provided for @histDetailId.
  ///
  /// In es, this message translates to:
  /// **'ID de escaneo'**
  String get histDetailId;

  /// No description provided for @histDetailContent.
  ///
  /// In es, this message translates to:
  /// **'Contenido escaneado'**
  String get histDetailContent;

  /// No description provided for @histDetailNotFound.
  ///
  /// In es, this message translates to:
  /// **'Escaneo #{id} no encontrado'**
  String histDetailNotFound(Object id);

  /// No description provided for @histDetailDangerWarning.
  ///
  /// In es, this message translates to:
  /// **'Este contenido fue marcado como PELIGROSO. Al continuar te expones a robo de datos, phishing o malware.'**
  String get histDetailDangerWarning;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @settingsAccessibility.
  ///
  /// In es, this message translates to:
  /// **'Accesibilidad'**
  String get settingsAccessibility;

  /// No description provided for @settingsFontSmall.
  ///
  /// In es, this message translates to:
  /// **'Pequeño'**
  String get settingsFontSmall;

  /// No description provided for @settingsFontNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get settingsFontNormal;

  /// No description provided for @settingsFontLarge.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get settingsFontLarge;

  /// No description provided for @settingsVersion.
  ///
  /// In es, this message translates to:
  /// **'v1.0.0 · Powered by URLhaus'**
  String get settingsVersion;

  /// No description provided for @languageSetting.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la Aplicación'**
  String get languageSetting;

  /// No description provided for @themeSetting.
  ///
  /// In es, this message translates to:
  /// **'Tema de la Aplicación'**
  String get themeSetting;

  /// No description provided for @systemTheme.
  ///
  /// In es, this message translates to:
  /// **'Predeterminado'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo Claro'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo Oscuro'**
  String get darkTheme;

  /// No description provided for @fontSizeSetting.
  ///
  /// In es, this message translates to:
  /// **'Tamaño del Texto'**
  String get fontSizeSetting;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Idioma'**
  String get selectLanguageTitle;

  /// No description provided for @languageInstructions.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una bandera para cambiar el idioma de la aplicación. Recuerda guardar los cambios.'**
  String get languageInstructions;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi Perfil'**
  String get profileTitle;

  /// No description provided for @profileUsername.
  ///
  /// In es, this message translates to:
  /// **'Nombre de Usuario'**
  String get profileUsername;

  /// No description provided for @profileEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo Electrónico'**
  String get profileEmail;

  /// No description provided for @profileSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get profileSaveChanges;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil actualizada.'**
  String get profilePhotoUpdated;

  /// No description provided for @profileStorageError.
  ///
  /// In es, this message translates to:
  /// **'Error de Storage: {message}'**
  String profileStorageError(Object message);

  /// No description provided for @profileSaveError.
  ///
  /// In es, this message translates to:
  /// **'Error al guardar cambios.'**
  String get profileSaveError;

  /// No description provided for @profileSignOutTitle.
  ///
  /// In es, this message translates to:
  /// **'Cerrar Sesión'**
  String get profileSignOutTitle;

  /// No description provided for @profileSignOutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro? Tu información se mantendrá.'**
  String get profileSignOutConfirm;

  /// No description provided for @drawerLoginPrompt.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para más funciones'**
  String get drawerLoginPrompt;

  /// No description provided for @drawerOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get drawerOnline;

  /// No description provided for @drawerScanQr.
  ///
  /// In es, this message translates to:
  /// **'Escanear QR'**
  String get drawerScanQr;

  /// No description provided for @drawerHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get drawerHistory;

  /// No description provided for @drawerProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get drawerProfile;

  /// No description provided for @drawerTools.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de Seguridad'**
  String get drawerTools;

  /// No description provided for @drawerSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get drawerSettings;

  /// No description provided for @drawerSectionTools.
  ///
  /// In es, this message translates to:
  /// **'HERRAMIENTAS'**
  String get drawerSectionTools;

  /// No description provided for @drawerSectionSettings.
  ///
  /// In es, this message translates to:
  /// **'AJUSTES'**
  String get drawerSectionSettings;

  /// No description provided for @drawerSignOutTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar Sesión?'**
  String get drawerSignOutTitle;

  /// No description provided for @drawerSignOutBody.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro? Perderás acceso al historial y otras funciones privadas.'**
  String get drawerSignOutBody;

  /// No description provided for @drawerSignOutError.
  ///
  /// In es, this message translates to:
  /// **'Error al cerrar sesión: {error}'**
  String drawerSignOutError(Object error);

  /// No description provided for @toolsTitle.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de Seguridad'**
  String get toolsTitle;

  /// No description provided for @toolsSectionForensics.
  ///
  /// In es, this message translates to:
  /// **'ANÁLISIS Y FORENSE'**
  String get toolsSectionForensics;

  /// No description provided for @toolsUrlInspectorTitle.
  ///
  /// In es, this message translates to:
  /// **'Inspector de URL'**
  String get toolsUrlInspectorTitle;

  /// No description provided for @toolsUrlInspectorDesc.
  ///
  /// In es, this message translates to:
  /// **'Análisis forense detallado de cualquier enlace'**
  String get toolsUrlInspectorDesc;

  /// No description provided for @toolsHashTitle.
  ///
  /// In es, this message translates to:
  /// **'Generador de Hash'**
  String get toolsHashTitle;

  /// No description provided for @toolsHashDesc.
  ///
  /// In es, this message translates to:
  /// **'MD5, SHA-1, SHA-256 y SHA-512'**
  String get toolsHashDesc;

  /// No description provided for @toolsSectionCoding.
  ///
  /// In es, this message translates to:
  /// **'CODIFICACIÓN Y GENERACIÓN'**
  String get toolsSectionCoding;

  /// No description provided for @toolsEncoderTitle.
  ///
  /// In es, this message translates to:
  /// **'Codificador'**
  String get toolsEncoderTitle;

  /// No description provided for @toolsEncoderDesc.
  ///
  /// In es, this message translates to:
  /// **'Base64, URL encode y codificación Hex'**
  String get toolsEncoderDesc;

  /// No description provided for @toolsQrGenTitle.
  ///
  /// In es, this message translates to:
  /// **'Generar QR'**
  String get toolsQrGenTitle;

  /// No description provided for @toolsQrGenDesc.
  ///
  /// In es, this message translates to:
  /// **'Crea códigos QR desde texto o URL'**
  String get toolsQrGenDesc;

  /// No description provided for @toolsEduTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo Educativo'**
  String get toolsEduTitle;

  /// No description provided for @toolsEduBody.
  ///
  /// In es, this message translates to:
  /// **'Estas herramientas están diseñadas para análisis de seguridad, CTFs y aprendizaje en ciberseguridad.'**
  String get toolsEduBody;

  /// No description provided for @urlInspectorTitle.
  ///
  /// In es, this message translates to:
  /// **'Inspector de URL'**
  String get urlInspectorTitle;

  /// No description provided for @urlInspectorInputLabel.
  ///
  /// In es, this message translates to:
  /// **'Introduce una URL para analizar'**
  String get urlInspectorInputLabel;

  /// No description provided for @urlInspectorHint.
  ///
  /// In es, this message translates to:
  /// **'https://ejemplo.com/ruta'**
  String get urlInspectorHint;

  /// No description provided for @urlInspectorButton.
  ///
  /// In es, this message translates to:
  /// **'Analizar'**
  String get urlInspectorButton;

  /// No description provided for @urlInspectorValidate.
  ///
  /// In es, this message translates to:
  /// **'Introduce una URL.'**
  String get urlInspectorValidate;

  /// No description provided for @urlInspectorResultSafe.
  ///
  /// In es, this message translates to:
  /// **'SEGURO'**
  String get urlInspectorResultSafe;

  /// No description provided for @urlInspectorResultWarning.
  ///
  /// In es, this message translates to:
  /// **'ADVERTENCIA'**
  String get urlInspectorResultWarning;

  /// No description provided for @urlInspectorResultDanger.
  ///
  /// In es, this message translates to:
  /// **'PELIGROSO'**
  String get urlInspectorResultDanger;

  /// No description provided for @urlInspectorResultPrefix.
  ///
  /// In es, this message translates to:
  /// **'Resultado: {label}'**
  String urlInspectorResultPrefix(Object label);

  /// No description provided for @urlInspectorSafeDesc.
  ///
  /// In es, this message translates to:
  /// **'No se detectaron señales de amenaza local.'**
  String get urlInspectorSafeDesc;

  /// No description provided for @urlInspectorWarningDesc.
  ///
  /// In es, this message translates to:
  /// **'Hay indicadores sospechosos. Procede con cuidado.'**
  String get urlInspectorWarningDesc;

  /// No description provided for @urlInspectorDangerDesc.
  ///
  /// In es, this message translates to:
  /// **'Indicadores críticos de peligro detectados.'**
  String get urlInspectorDangerDesc;

  /// No description provided for @urlInspectorSectionDomain.
  ///
  /// In es, this message translates to:
  /// **'Información del Dominio'**
  String get urlInspectorSectionDomain;

  /// No description provided for @urlInspectorSectionThreats.
  ///
  /// In es, this message translates to:
  /// **'Análisis de Amenazas'**
  String get urlInspectorSectionThreats;

  /// No description provided for @urlInspectorSectionCloud.
  ///
  /// In es, this message translates to:
  /// **'Verificación en la Nube'**
  String get urlInspectorSectionCloud;

  /// No description provided for @urlInspectorProtocol.
  ///
  /// In es, this message translates to:
  /// **'Protocolo'**
  String get urlInspectorProtocol;

  /// No description provided for @urlInspectorTld.
  ///
  /// In es, this message translates to:
  /// **'TLD'**
  String get urlInspectorTld;

  /// No description provided for @urlInspectorSubdomains.
  ///
  /// In es, this message translates to:
  /// **'Subdominios'**
  String get urlInspectorSubdomains;

  /// No description provided for @urlInspectorUrlLength.
  ///
  /// In es, this message translates to:
  /// **'Longitud URL'**
  String get urlInspectorUrlLength;

  /// No description provided for @urlInspectorIpDirect.
  ///
  /// In es, this message translates to:
  /// **'Dirección IP directa'**
  String get urlInspectorIpDirect;

  /// No description provided for @urlInspectorHomoglyph.
  ///
  /// In es, this message translates to:
  /// **'Homoglifos (spoofing visual)'**
  String get urlInspectorHomoglyph;

  /// No description provided for @urlInspectorShortener.
  ///
  /// In es, this message translates to:
  /// **'Acortador de URL'**
  String get urlInspectorShortener;

  /// No description provided for @urlInspectorDangerExt.
  ///
  /// In es, this message translates to:
  /// **'Extensión peligrosa'**
  String get urlInspectorDangerExt;

  /// No description provided for @urlInspectorPhishingKw.
  ///
  /// In es, this message translates to:
  /// **'Keywords de phishing'**
  String get urlInspectorPhishingKw;

  /// No description provided for @urlInspectorTrustedDomain.
  ///
  /// In es, this message translates to:
  /// **'Dominio de confianza'**
  String get urlInspectorTrustedDomain;

  /// No description provided for @urlInspectorDetected.
  ///
  /// In es, this message translates to:
  /// **'Detectada ⚠️'**
  String get urlInspectorDetected;

  /// No description provided for @urlInspectorNotDetected.
  ///
  /// In es, this message translates to:
  /// **'No detectada'**
  String get urlInspectorNotDetected;

  /// No description provided for @urlInspectorHiddenDest.
  ///
  /// In es, this message translates to:
  /// **'Sí — destino oculto'**
  String get urlInspectorHiddenDest;

  /// No description provided for @urlInspectorWhitelist.
  ///
  /// In es, this message translates to:
  /// **'Sí (lista blanca)'**
  String get urlInspectorWhitelist;

  /// No description provided for @urlInspectorChars.
  ///
  /// In es, this message translates to:
  /// **'{count} caracteres'**
  String urlInspectorChars(Object count);

  /// No description provided for @urlInspectorLevels.
  ///
  /// In es, this message translates to:
  /// **'{count} nivel(es)'**
  String urlInspectorLevels(Object count);

  /// No description provided for @urlInspectorCloudMalicious.
  ///
  /// In es, this message translates to:
  /// **'⛔ MALICIOSO — {threat}'**
  String urlInspectorCloudMalicious(Object threat);

  /// No description provided for @urlInspectorCloudClean.
  ///
  /// In es, this message translates to:
  /// **'✅ No encontrado en base de datos de amenazas'**
  String get urlInspectorCloudClean;

  /// No description provided for @urlInspectorCloudOffline.
  ///
  /// In es, this message translates to:
  /// **'⚠️ Sin conexión a nube'**
  String get urlInspectorCloudOffline;

  /// No description provided for @urlInspectorCloudDesc.
  ///
  /// In es, this message translates to:
  /// **'Consulta URLhaus (base de datos de amenazas global) para verificar si esta URL ha sido reportada.'**
  String get urlInspectorCloudDesc;

  /// No description provided for @urlInspectorCloudButton.
  ///
  /// In es, this message translates to:
  /// **'Verificar en URLhaus'**
  String get urlInspectorCloudButton;

  /// No description provided for @urlInspectorChecking.
  ///
  /// In es, this message translates to:
  /// **'Consultando…'**
  String get urlInspectorChecking;

  /// No description provided for @urlInspectorHost.
  ///
  /// In es, this message translates to:
  /// **'Host'**
  String get urlInspectorHost;

  /// No description provided for @hashTitle.
  ///
  /// In es, this message translates to:
  /// **'Generador de Hashes'**
  String get hashTitle;

  /// No description provided for @hashClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get hashClear;

  /// No description provided for @hashInputHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe el texto a hashear…'**
  String get hashInputHint;

  /// No description provided for @hashInfoText.
  ///
  /// In es, this message translates to:
  /// **'Los hashes son funciones unidireccionales. Útiles para verificar integridad de archivos, comparar contraseñas y análisis forense.'**
  String get hashInfoText;

  /// No description provided for @hashCopied.
  ///
  /// In es, this message translates to:
  /// **'{algo} copiado'**
  String hashCopied(Object algo);

  /// No description provided for @hashResultsLabel.
  ///
  /// In es, this message translates to:
  /// **'Resultados en tiempo real'**
  String get hashResultsLabel;

  /// No description provided for @hashMd5Note.
  ///
  /// In es, this message translates to:
  /// **'Obsoleto para seguridad, útil en checksums'**
  String get hashMd5Note;

  /// No description provided for @hashSha1Note.
  ///
  /// In es, this message translates to:
  /// **'Depreciado para firmas digitales'**
  String get hashSha1Note;

  /// No description provided for @hashSha256Note.
  ///
  /// In es, this message translates to:
  /// **'Estándar recomendado actualmente'**
  String get hashSha256Note;

  /// No description provided for @hashSha512Note.
  ///
  /// In es, this message translates to:
  /// **'Mayor seguridad, más lento'**
  String get hashSha512Note;

  /// No description provided for @hashEmptyLabel.
  ///
  /// In es, this message translates to:
  /// **'Escribe algo para generar sus hashes'**
  String get hashEmptyLabel;

  /// No description provided for @encoderTitle.
  ///
  /// In es, this message translates to:
  /// **'Codificador de Texto'**
  String get encoderTitle;

  /// No description provided for @encoderInputHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe o pega texto aquí…'**
  String get encoderInputHint;

  /// No description provided for @encoderBase64Note.
  ///
  /// In es, this message translates to:
  /// **'Codificación binaria→texto. Usada en JWT, emails, payload de malware.'**
  String get encoderBase64Note;

  /// No description provided for @encoderUrlNote.
  ///
  /// In es, this message translates to:
  /// **'Escapa caracteres especiales en URLs. Útil para SQL injection en URLs.'**
  String get encoderUrlNote;

  /// No description provided for @encoderHexNote.
  ///
  /// In es, this message translates to:
  /// **'Representa bytes como pares hexadecimales. Común en análisis de shellcode.'**
  String get encoderHexNote;

  /// No description provided for @encoderEncodePrefix.
  ///
  /// In es, this message translates to:
  /// **'Codificar → '**
  String get encoderEncodePrefix;

  /// No description provided for @encoderDecodePrefix.
  ///
  /// In es, this message translates to:
  /// **'Decodificar ← '**
  String get encoderDecodePrefix;

  /// No description provided for @encoderInputLabel.
  ///
  /// In es, this message translates to:
  /// **'Entrada'**
  String get encoderInputLabel;

  /// No description provided for @encoderOutputLabel.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get encoderOutputLabel;

  /// No description provided for @encoderOutputHint.
  ///
  /// In es, this message translates to:
  /// **'El resultado aparecerá aquí…'**
  String get encoderOutputHint;

  /// No description provided for @encoderResultCopied.
  ///
  /// In es, this message translates to:
  /// **'Resultado copiado'**
  String get encoderResultCopied;

  /// No description provided for @encoderSwapTooltip.
  ///
  /// In es, this message translates to:
  /// **'Intercambiar campos'**
  String get encoderSwapTooltip;

  /// No description provided for @encoderFormatError.
  ///
  /// In es, this message translates to:
  /// **'Formato inválido: {message}'**
  String encoderFormatError(Object message);

  /// No description provided for @encoderDecodeError.
  ///
  /// In es, this message translates to:
  /// **'Error al decodificar.'**
  String get encoderDecodeError;

  /// No description provided for @qrGenTitle.
  ///
  /// In es, this message translates to:
  /// **'Generador de QR'**
  String get qrGenTitle;

  /// No description provided for @qrGenInputHint.
  ///
  /// In es, this message translates to:
  /// **'URL, texto, WiFi, email, número de teléfono…'**
  String get qrGenInputHint;

  /// No description provided for @qrGenErrorCorrection.
  ///
  /// In es, this message translates to:
  /// **'Corrección de errores:'**
  String get qrGenErrorCorrection;

  /// No description provided for @qrGenButton.
  ///
  /// In es, this message translates to:
  /// **'Generar QR'**
  String get qrGenButton;

  /// No description provided for @qrGenContentLabel.
  ///
  /// In es, this message translates to:
  /// **'Contenido codificado'**
  String get qrGenContentLabel;

  /// No description provided for @qrGenEmpty.
  ///
  /// In es, this message translates to:
  /// **'El QR aparecerá aquí'**
  String get qrGenEmpty;

  /// No description provided for @qrGenCopied.
  ///
  /// In es, this message translates to:
  /// **'Contenido copiado'**
  String get qrGenCopied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
