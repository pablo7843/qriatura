// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'QR Shield';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get saveChangesButton => 'Guardar Cambios';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String cannotOpen(Object url) {
    return 'No se puede abrir: $url';
  }

  @override
  String get highRiskTitle => 'Riesgo Alto';

  @override
  String get openAtMyRisk => 'Abrir bajo mi riesgo';

  @override
  String get openContent => 'Abrir contenido';

  @override
  String get copy => 'Copiar';

  @override
  String get signOut => 'Cerrar Sesión';

  @override
  String get signIn => 'Iniciar Sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get noData => '—';

  @override
  String get unexpectedError => 'Ocurrió un error inesperado';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get securityTip => 'Consejo de Seguridad';

  @override
  String get none => 'Ninguna';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get loginTitle => 'Iniciar Sesión';

  @override
  String get loginShieldTagline => 'Tu escudo de seguridad digital';

  @override
  String get loginSubtitle => 'Introduce tus credenciales para continuar';

  @override
  String get welcomeBack => '¡Bienvenido de nuevo!';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get forgotPasswordPrompt => '¿Olvidaste tu contraseña?';

  @override
  String get loginButton => 'Iniciar Sesión';

  @override
  String get loginNoAccount => '¿No tienes cuenta? ';

  @override
  String get loginRegisterLink => 'Regístrate';

  @override
  String get noAccountPrompt => '¿No tienes cuenta? Regístrate aquí';

  @override
  String get validEmailError => 'Introduce un email válido';

  @override
  String get passwordLengthError =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get resetPasswordTitle => 'Recuperar Contraseña';

  @override
  String get resetPasswordInstructions =>
      'Introduce el email de tu cuenta y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get sendLinkButton => 'Enviar Enlace';

  @override
  String get validEmailRequired => 'Por favor, introduce un email válido.';

  @override
  String recoveryLinkSent(Object email) {
    return 'Se ha enviado un enlace de recuperación a $email. Revisa tu bandeja.';
  }

  @override
  String errorSendingLink(Object message) {
    return 'Error al enviar el enlace: $message';
  }

  @override
  String get resetUnexpectedError =>
      'Ocurrió un error inesperado al solicitar el restablecimiento.';

  @override
  String get registerTitle => 'Crear Cuenta';

  @override
  String get registerJoin => 'Únete a QR Shield';

  @override
  String get registerDescription =>
      'Crea una cuenta gratuita para guardar tu historial.';

  @override
  String get registerEmailLabel => 'Correo electrónico';

  @override
  String get registerUsernameLabel => 'Nombre de usuario';

  @override
  String get registerPasswordLabel => 'Contraseña';

  @override
  String get registerConfirmLabel => 'Confirmar contraseña';

  @override
  String get registerMinChars => 'Mínimo 6 caracteres.';

  @override
  String get registerConfirmEmpty => 'Confirma tu contraseña.';

  @override
  String get registerUsernameError =>
      'El nombre debe tener al menos 2 caracteres.';

  @override
  String get registerButton => 'Crear Cuenta';

  @override
  String get registerSuccess =>
      '¡Cuenta creada! Revisa tu correo para confirmar.';

  @override
  String get registerPasswordsMismatch => 'Las contraseñas no coinciden.';

  @override
  String get registerHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get registerLoginLink => 'Inicia Sesión';

  @override
  String get scanScreenTitle => 'Escanear QR';

  @override
  String get scanAnalyzing => 'Analizando amenazas…';

  @override
  String get scanQueryingDb => 'Consultando base de datos';

  @override
  String get scanInstruction => 'Apunta la cámara al código QR';

  @override
  String get scanInstructionSub => 'Se detectará automáticamente';

  @override
  String get resultScreenTitle => 'Resultado del Análisis';

  @override
  String get resultSafeTitle => 'Sitio Seguro';

  @override
  String get resultWarningTitle => 'Posible Riesgo';

  @override
  String get resultDangerTitle => 'Amenaza Detectada';

  @override
  String get resultSafeSubtitle => 'No se encontraron amenazas conocidas.';

  @override
  String get resultWarningSubtitle =>
      'Procede con precaución antes de continuar.';

  @override
  String get resultDangerSubtitle =>
      'Este contenido puede comprometer tu seguridad.';

  @override
  String get resultDetectedContent => 'Contenido detectado';

  @override
  String get resultDangerClassified => 'Este contenido fue clasificado como';

  @override
  String get resultDangerWord => 'PELIGROSO';

  @override
  String get resultDangerExposure => 'Podrías estar expuesto a:';

  @override
  String get resultDangerReason1 => 'Robo de credenciales';

  @override
  String get resultDangerReason2 => 'Instalación de malware';

  @override
  String get resultDangerReason3 => 'Ataques de phishing';

  @override
  String get resultScanAnother => 'Escanear otro código';

  @override
  String get homeWelcome => 'Bienvenido a QR Shield';

  @override
  String get homeScanButton => 'Escanear Código';

  @override
  String homeGreeting(Object name) {
    return '¡Hola de nuevo, $name!';
  }

  @override
  String get homeTagline => 'Detecta amenazas en QR codes al instante.';

  @override
  String get homeActivity => 'Tu actividad';

  @override
  String get homeSeeAll => 'Ver todo';

  @override
  String get homeStatTotal => 'Total';

  @override
  String get homeStatSafe => 'Seguros';

  @override
  String get homeStatWarning => 'Alertas';

  @override
  String get homeStatDanger => 'Peligros';

  @override
  String get homeLoginPromptTitle => 'Guarda tu historial';

  @override
  String get homeLoginPromptBody =>
      'Inicia sesión para ver estadísticas y sincronizar tus escaneos.';

  @override
  String get homeLoginPromptButton => 'Iniciar Sesión →';

  @override
  String get homeTip0 =>
      'Nunca escanees QR codes de fuentes desconocidas o no verificadas.';

  @override
  String get homeTip1 =>
      'Verifica siempre el dominio antes de introducir datos personales.';

  @override
  String get homeTip2 =>
      'Los QR codes en lugares públicos pueden haber sido manipulados.';

  @override
  String get homeTip3 =>
      'Desconfía de QR codes que te pidan instalar aplicaciones.';

  @override
  String get homeTip4 =>
      'Un QR legítimo de un banco nunca te pedirá tu contraseña completa.';

  @override
  String get homeTip5 =>
      'Si el resultado es sospechoso, no abras el enlace aunque parezca familiar.';

  @override
  String get homeTip6 =>
      'Usa siempre una red Wi-Fi de confianza cuando escanees QR en comercios.';

  @override
  String homePhotoError(Object error) {
    return 'Error al obtener la foto de perfil: $error';
  }

  @override
  String get historyTitle => 'Historial de Escaneos';

  @override
  String get historyLoginRequired => 'Inicia sesión para ver tu historial.';

  @override
  String get historyLoadError => 'Error al cargar el historial';

  @override
  String get historyFilterAll => 'Todos';

  @override
  String get historyFilterSafe => 'Seguros';

  @override
  String get historyFilterWarning => 'Alertas';

  @override
  String get historyFilterDanger => 'Peligros';

  @override
  String get historyRiskSafe => 'Seguro';

  @override
  String get historyRiskWarning => 'Alerta';

  @override
  String get historyRiskDanger => 'Peligro';

  @override
  String get historyEmptyTitle => 'Aún no tienes escaneos';

  @override
  String get historyEmptyBody =>
      'Tus escaneos se guardarán aquí automáticamente.';

  @override
  String get historyFilterEmptyTitle => 'Sin resultados para este filtro';

  @override
  String get historyFilterEmptyBody => 'Prueba seleccionando otro filtro.';

  @override
  String get histDetailTitle => 'Detalle del Escaneo';

  @override
  String get histDetailSafe => 'Contenido Seguro';

  @override
  String get histDetailWarning => 'Posible Riesgo';

  @override
  String get histDetailDanger => 'Amenaza Detectada';

  @override
  String get histDetailType => 'Tipo';

  @override
  String get histDetailDateTime => 'Fecha y hora';

  @override
  String get histDetailId => 'ID de escaneo';

  @override
  String get histDetailContent => 'Contenido escaneado';

  @override
  String histDetailNotFound(Object id) {
    return 'Escaneo #$id no encontrado';
  }

  @override
  String get histDetailDangerWarning =>
      'Este contenido fue marcado como PELIGROSO. Al continuar te expones a robo de datos, phishing o malware.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAccessibility => 'Accesibilidad';

  @override
  String get settingsFontSmall => 'Pequeño';

  @override
  String get settingsFontNormal => 'Normal';

  @override
  String get settingsFontLarge => 'Grande';

  @override
  String get settingsVersion => 'v1.0.0 · Powered by URLhaus';

  @override
  String get languageSetting => 'Idioma de la Aplicación';

  @override
  String get themeSetting => 'Tema de la Aplicación';

  @override
  String get systemTheme => 'Predeterminado';

  @override
  String get lightTheme => 'Modo Claro';

  @override
  String get darkTheme => 'Modo Oscuro';

  @override
  String get fontSizeSetting => 'Tamaño del Texto';

  @override
  String get selectLanguageTitle => 'Seleccionar Idioma';

  @override
  String get languageInstructions =>
      'Selecciona una bandera para cambiar el idioma de la aplicación. Recuerda guardar los cambios.';

  @override
  String get profileTitle => 'Mi Perfil';

  @override
  String get profileUsername => 'Nombre de Usuario';

  @override
  String get profileEmail => 'Correo Electrónico';

  @override
  String get profileSaveChanges => 'Guardar Cambios';

  @override
  String get profilePhotoUpdated => 'Foto de perfil actualizada.';

  @override
  String profileStorageError(Object message) {
    return 'Error de Storage: $message';
  }

  @override
  String get profileSaveError => 'Error al guardar cambios.';

  @override
  String get profileSignOutTitle => 'Cerrar Sesión';

  @override
  String get profileSignOutConfirm =>
      '¿Estás seguro? Tu información se mantendrá.';

  @override
  String get drawerLoginPrompt => 'Inicia sesión para más funciones';

  @override
  String get drawerOnline => 'En línea';

  @override
  String get drawerScanQr => 'Escanear QR';

  @override
  String get drawerHistory => 'Historial';

  @override
  String get drawerProfile => 'Perfil';

  @override
  String get drawerTools => 'Herramientas de Seguridad';

  @override
  String get drawerSettings => 'Configuración';

  @override
  String get drawerSectionTools => 'HERRAMIENTAS';

  @override
  String get drawerSectionSettings => 'AJUSTES';

  @override
  String get drawerSignOutTitle => '¿Cerrar Sesión?';

  @override
  String get drawerSignOutBody =>
      '¿Estás seguro? Perderás acceso al historial y otras funciones privadas.';

  @override
  String drawerSignOutError(Object error) {
    return 'Error al cerrar sesión: $error';
  }

  @override
  String get toolsTitle => 'Herramientas de Seguridad';

  @override
  String get toolsSectionForensics => 'ANÁLISIS Y FORENSE';

  @override
  String get toolsUrlInspectorTitle => 'Inspector de URL';

  @override
  String get toolsUrlInspectorDesc =>
      'Análisis forense detallado de cualquier enlace';

  @override
  String get toolsHashTitle => 'Generador de Hash';

  @override
  String get toolsHashDesc => 'MD5, SHA-1, SHA-256 y SHA-512';

  @override
  String get toolsSectionCoding => 'CODIFICACIÓN Y GENERACIÓN';

  @override
  String get toolsEncoderTitle => 'Codificador';

  @override
  String get toolsEncoderDesc => 'Base64, URL encode y codificación Hex';

  @override
  String get toolsQrGenTitle => 'Generar QR';

  @override
  String get toolsQrGenDesc => 'Crea códigos QR desde texto o URL';

  @override
  String get toolsEduTitle => 'Modo Educativo';

  @override
  String get toolsEduBody =>
      'Estas herramientas están diseñadas para análisis de seguridad, CTFs y aprendizaje en ciberseguridad.';

  @override
  String get urlInspectorTitle => 'Inspector de URL';

  @override
  String get urlInspectorInputLabel => 'Introduce una URL para analizar';

  @override
  String get urlInspectorHint => 'https://ejemplo.com/ruta';

  @override
  String get urlInspectorButton => 'Analizar';

  @override
  String get urlInspectorValidate => 'Introduce una URL.';

  @override
  String get urlInspectorResultSafe => 'SEGURO';

  @override
  String get urlInspectorResultWarning => 'ADVERTENCIA';

  @override
  String get urlInspectorResultDanger => 'PELIGROSO';

  @override
  String urlInspectorResultPrefix(Object label) {
    return 'Resultado: $label';
  }

  @override
  String get urlInspectorSafeDesc =>
      'No se detectaron señales de amenaza local.';

  @override
  String get urlInspectorWarningDesc =>
      'Hay indicadores sospechosos. Procede con cuidado.';

  @override
  String get urlInspectorDangerDesc =>
      'Indicadores críticos de peligro detectados.';

  @override
  String get urlInspectorSectionDomain => 'Información del Dominio';

  @override
  String get urlInspectorSectionThreats => 'Análisis de Amenazas';

  @override
  String get urlInspectorSectionCloud => 'Verificación en la Nube';

  @override
  String get urlInspectorProtocol => 'Protocolo';

  @override
  String get urlInspectorTld => 'TLD';

  @override
  String get urlInspectorSubdomains => 'Subdominios';

  @override
  String get urlInspectorUrlLength => 'Longitud URL';

  @override
  String get urlInspectorIpDirect => 'Dirección IP directa';

  @override
  String get urlInspectorHomoglyph => 'Homoglifos (spoofing visual)';

  @override
  String get urlInspectorShortener => 'Acortador de URL';

  @override
  String get urlInspectorDangerExt => 'Extensión peligrosa';

  @override
  String get urlInspectorPhishingKw => 'Keywords de phishing';

  @override
  String get urlInspectorTrustedDomain => 'Dominio de confianza';

  @override
  String get urlInspectorDetected => 'Detectada ⚠️';

  @override
  String get urlInspectorNotDetected => 'No detectada';

  @override
  String get urlInspectorHiddenDest => 'Sí — destino oculto';

  @override
  String get urlInspectorWhitelist => 'Sí (lista blanca)';

  @override
  String urlInspectorChars(Object count) {
    return '$count caracteres';
  }

  @override
  String urlInspectorLevels(Object count) {
    return '$count nivel(es)';
  }

  @override
  String urlInspectorCloudMalicious(Object threat) {
    return '⛔ MALICIOSO — $threat';
  }

  @override
  String get urlInspectorCloudClean =>
      '✅ No encontrado en base de datos de amenazas';

  @override
  String get urlInspectorCloudOffline => '⚠️ Sin conexión a nube';

  @override
  String get urlInspectorCloudDesc =>
      'Consulta URLhaus (base de datos de amenazas global) para verificar si esta URL ha sido reportada.';

  @override
  String get urlInspectorCloudButton => 'Verificar en URLhaus';

  @override
  String get urlInspectorChecking => 'Consultando…';

  @override
  String get urlInspectorHost => 'Host';

  @override
  String get hashTitle => 'Generador de Hashes';

  @override
  String get hashClear => 'Limpiar';

  @override
  String get hashInputHint => 'Escribe el texto a hashear…';

  @override
  String get hashInfoText =>
      'Los hashes son funciones unidireccionales. Útiles para verificar integridad de archivos, comparar contraseñas y análisis forense.';

  @override
  String hashCopied(Object algo) {
    return '$algo copiado';
  }

  @override
  String get hashResultsLabel => 'Resultados en tiempo real';

  @override
  String get hashMd5Note => 'Obsoleto para seguridad, útil en checksums';

  @override
  String get hashSha1Note => 'Depreciado para firmas digitales';

  @override
  String get hashSha256Note => 'Estándar recomendado actualmente';

  @override
  String get hashSha512Note => 'Mayor seguridad, más lento';

  @override
  String get hashEmptyLabel => 'Escribe algo para generar sus hashes';

  @override
  String get encoderTitle => 'Codificador de Texto';

  @override
  String get encoderInputHint => 'Escribe o pega texto aquí…';

  @override
  String get encoderBase64Note =>
      'Codificación binaria→texto. Usada en JWT, emails, payload de malware.';

  @override
  String get encoderUrlNote =>
      'Escapa caracteres especiales en URLs. Útil para SQL injection en URLs.';

  @override
  String get encoderHexNote =>
      'Representa bytes como pares hexadecimales. Común en análisis de shellcode.';

  @override
  String get encoderEncodePrefix => 'Codificar → ';

  @override
  String get encoderDecodePrefix => 'Decodificar ← ';

  @override
  String get encoderInputLabel => 'Entrada';

  @override
  String get encoderOutputLabel => 'Resultado';

  @override
  String get encoderOutputHint => 'El resultado aparecerá aquí…';

  @override
  String get encoderResultCopied => 'Resultado copiado';

  @override
  String get encoderSwapTooltip => 'Intercambiar campos';

  @override
  String encoderFormatError(Object message) {
    return 'Formato inválido: $message';
  }

  @override
  String get encoderDecodeError => 'Error al decodificar.';

  @override
  String get qrGenTitle => 'Generador de QR';

  @override
  String get qrGenInputHint => 'URL, texto, WiFi, email, número de teléfono…';

  @override
  String get qrGenErrorCorrection => 'Corrección de errores:';

  @override
  String get qrGenButton => 'Generar QR';

  @override
  String get qrGenContentLabel => 'Contenido codificado';

  @override
  String get qrGenEmpty => 'El QR aparecerá aquí';

  @override
  String get qrGenCopied => 'Contenido copiado';
}
