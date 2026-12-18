// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get iconColourTitle => 'Color de los iconos';

  @override
  String get iconColourFollowTheme => 'Seguir el tema';

  @override
  String get updateDownloading => 'Descargando actualización…';

  @override
  String get updateOpeningInstaller => 'Abriendo el instalador…';

  @override
  String get updateFailed =>
      'No se pudo completar la actualización automáticamente.';

  @override
  String get updateOpenInBrowser => 'Abrir en el navegador';

  @override
  String get lightingTitle => 'Iluminación';

  @override
  String get lightingMenuSubtitle =>
      'Controla la luz de tus impresoras desde el panel';

  @override
  String get lightingBanner =>
      'Elige qué impresoras tienen una luz que puedes controlar. Para cada una, actívala y define una pareja de macros Encender + Apagar, o una sola macro de Alternar. Opcionalmente elige una fuente de estado para que la bombilla muestre el estado real.';

  @override
  String get lightingNoPrinters => 'Aún no hay impresoras para configurar.';

  @override
  String get lightingShowOnTile => 'Mostrar en la tarjeta';

  @override
  String get lightingNeedMacro =>
      'Define una pareja Encender + Apagar o una macro de Alternar para activar.';

  @override
  String get lightingLoadFailed =>
      'No se pudieron cargar las macros de esta impresora (puede estar desconectada). Escribe los nombres manualmente abajo.';

  @override
  String get lightingOnMacro => 'Macro de luz ENCENDIDA';

  @override
  String get lightingOffMacro => 'Macro de luz APAGADA';

  @override
  String get lightingToggleMacro => 'Macro de alternar';

  @override
  String get lightingToggleSection => 'Opcional: método de alternar';

  @override
  String get lightingStatusSource => 'Fuente de estado de la luz';

  @override
  String get lightingStatusSourceHelp =>
      'Opcional. Un objeto de Klipper (p. ej. output_pin caselight) cuyo valor le indica a Moongate si la luz está encendida. Déjalo vacío para seguir tus toques en su lugar.';

  @override
  String get lightingStatusHint => 'Ejemplo: output_pin caselight';

  @override
  String get lightingNotSet => 'Sin definir';

  @override
  String get lightingPickMacro => 'Seleccionar una macro';

  @override
  String get lightingPickStatusSource => 'Seleccionar una fuente de estado';

  @override
  String get lightingManualHint => 'Escribe para filtrar o introduce un nombre';

  @override
  String get lightingNoMatch => 'Sin coincidencias';

  @override
  String get lightingClear => 'Borrar';

  @override
  String get lightTurnOn => 'Encender la luz';

  @override
  String get lightTurnOff => 'Apagar la luz';

  @override
  String get lightToggleFailed => 'No se pudo conectar con la impresora';

  @override
  String get powerTurnOn => 'Encender';

  @override
  String get powerTurnOff => 'Apagar';

  @override
  String powerConfirmOn(String name) {
    return '¿Encender $name?';
  }

  @override
  String powerConfirmOff(String name) {
    return '¿Apagar $name?';
  }

  @override
  String get powerToggleFailed => 'No se pudo cambiar la alimentación';

  @override
  String get powerLockedWhilePrinting => 'No se puede apagar mientras imprime';

  @override
  String get globalPowerButtonTitle => 'Botón de alimentación global';

  @override
  String get globalPowerButtonSubtitle =>
      'Un botón en la barra superior para encender o apagar toda tu flota';

  @override
  String get globalPowerTooltip => 'Alimentar todas las impresoras';

  @override
  String get globalPowerSheetTitle => 'Alimentar todas las impresoras';

  @override
  String get globalPowerOnAll => 'Encender todas';

  @override
  String get globalPowerSlideOff => 'desliza para apagar todas';

  @override
  String get globalPowerConfirmOnTitle => '¿Encender todas las impresoras?';

  @override
  String get globalPowerConfirmOnBody =>
      'Esto enciende todas las máquinas que podemos alcanzar.';

  @override
  String get globalPowerPrintingNote =>
      'Las impresoras que están imprimiendo se dejan encendidas';

  @override
  String get globalPowerStateWillSwitchOff => 'se apagará';

  @override
  String get globalPowerStateKeptPrinting => 'imprimiendo, se deja encendida';

  @override
  String get globalPowerStateOffline => 'sin conexión, omitida';

  @override
  String get globalPowerStateOnOff => 'encender / apagar';

  @override
  String get globalPowerStateOffOnly => 'solo apagar';

  @override
  String get globalPowerStateOnOnly => 'solo encender';

  @override
  String get globalPowerStateToggleOnly => 'solo alternar';

  @override
  String get globalPowerNothing =>
      'Aún no hay ninguna máquina con control de alimentación configurado';

  @override
  String globalPowerResultOn(int count, int total) {
    return 'Se encendieron $count de $total impresoras';
  }

  @override
  String globalPowerResultOff(int count, int total) {
    return 'Se apagaron $count de $total impresoras';
  }

  @override
  String get powerScreenTitle => 'Interruptor de alimentación avanzado';

  @override
  String get powerScreenBanner =>
      'Para impresoras cuya alimentación es una macro de Klipper en lugar de un dispositivo de alimentación de Moonraker. Actívalo y define una macro de Apagado (el caso habitual), una macro de Encendido, ambas, o una sola de alternancia. El botón de encendido de la tarjeta usa cualquiera de ellas.';

  @override
  String get powerUseSwitch => 'Usar macros';

  @override
  String get powerNeedMacro =>
      'Define al menos una macro: una de Apagado (o Encendido), o una de alternancia.';

  @override
  String get powerOnMacro => 'Macro de encendido';

  @override
  String get powerOffMacro => 'Macro de apagado';

  @override
  String get powerToggleSection => 'O una sola macro de alternancia';

  @override
  String get powerToggleMacro => 'Macro de alternancia';

  @override
  String get powerToggleBulkNote =>
      'Una macro de alternancia acciona el botón de encendido de la tarjeta. Para Alimentar todas las impresoras, define una macro de Encendido o de Apagado.';

  @override
  String get powerMenuTitle => 'Interruptor de alimentación avanzado';

  @override
  String get powerMenuSubtitle =>
      'Controlar la alimentación de la impresora con una macro';

  @override
  String get powerMacroTooltip => 'Alimentación';

  @override
  String powerMacroToggleConfirm(String name) {
    return '¿Cambiar la alimentación de $name?';
  }

  @override
  String powerMacroChooseTitle(String name) {
    return 'Cambiar la alimentación de $name';
  }

  @override
  String lightChooseTitle(String name) {
    return 'Cambiar la luz de $name';
  }

  @override
  String get tileOpacityTitle => 'Opacidad de las tarjetas';

  @override
  String get tileOpacityDesc =>
      'Cuán transparentes son las tarjetas (0-100), para que se vea un fondo. La cámara permanece opaca.';

  @override
  String get dashboardShowWebcams => 'Cámaras';

  @override
  String get dashboardShowWebcamsSubtitle =>
      'Mostrar u ocultar la cámara de cada impresora';

  @override
  String get updateNotesUnavailable =>
      'No se pudieron cargar las novedades: revisa tu conexión o consúltalas en GitHub.';

  @override
  String get updateViewOnGithub => 'Ver en GitHub';

  @override
  String get cameraConfigTooltip => 'Definir URL de la cámara';

  @override
  String get cameraConfigTitle => 'Cámara personalizada';

  @override
  String get cameraConfigDescription =>
      'Muestra una cámara que no está conectada a Klipper, como un teléfono antiguo usado como webcam. Introduce la dirección que aparece en los ajustes de webcam de Mainsail.';

  @override
  String get cameraConfigUrlLabel => 'URL de la cámara';

  @override
  String get cameraConfigRemoteNote =>
      'Funciona por Wi-Fi y de forma remota a través de tu impresora. De forma remota solo se pueden ver cámaras de tu red doméstica (direcciones privadas).';

  @override
  String get cameraConfigInvalid =>
      'Introduce una dirección completa, p. ej. http://192.168.0.107:8080/video';

  @override
  String get cameraConfigUseDefault => 'Usar cámara de Klipper';

  @override
  String get cameraConfigApply => 'Aplicar';

  @override
  String get dashboardShowCameraIcons => 'Iconos de config. de cámara';

  @override
  String get dashboardShowCameraIconsSubtitle =>
      'Mostrar el engranaje en cada cámara para definir una URL personalizada';

  @override
  String get appTitle => 'Moongate';

  @override
  String get languagePickerTitle => 'Elige tu idioma';

  @override
  String get languagePickerSubtitle =>
      'Puedes cambiarlo en cualquier momento desde el menú.';

  @override
  String get languagePickerContinue => 'Continuar';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonOk => 'Aceptar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonShowKeyboard => 'Mostrar teclado';

  @override
  String get dashboardSignInRetrying =>
      'Reconectando con la nube: el inicio de sesión está ocupado, reintentando. Tus impresoras volverán automáticamente.';

  @override
  String get dashboardIdentityLost =>
      'Moongate perdió su cuenta en la nube, por lo que las impresoras emparejadas antes aparecen desconectadas. En cada impresora ejecuta MOONGATE_RESET_OWNER en la consola y vuelve a emparejarla con el botón +.';

  @override
  String get dashboardIdentityLostDismiss => 'Entendido';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEnable => 'Activar';

  @override
  String get commonDisable => 'Desactivar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsRemoveAllTitle =>
      'Quitar todas las impresoras de este dispositivo';

  @override
  String get settingsRemoveAllSubtitle =>
      'Borra la caché local de impresoras. Tu cuenta de Supabase se conserva para que volver a vincular funcione sin problemas.';

  @override
  String get settingsRemoveAllConfirmTitle => '¿Quitar todas las impresoras?';

  @override
  String get settingsRemoveAllConfirmBody =>
      'Se quitarán de este dispositivo todas las impresoras vinculadas. Puedes volver a añadirlas ejecutando MOONGATE_PAIR en la impresora.';

  @override
  String get settingsRemoveAllConfirmAction => 'Quitar todas';

  @override
  String get dashboardAddPrinter => 'Añadir impresora';

  @override
  String get dashboardRemovePrinter => 'Quitar impresora';

  @override
  String get dashboardMenuTooltip => 'Menú';

  @override
  String get dashboardRemovePrinterTitle => '¿Quitar impresora?';

  @override
  String dashboardRemovePrinterBody(String name) {
    return '¿Quitar \"$name\" de Moongate?';
  }

  @override
  String get dashboardRemoveSupabaseUnreachable =>
      'Se quitó localmente, pero no se pudo conectar con Supabase. Ejecuta MOONGATE_RESET_OWNER en la Pi si falla la nueva vinculación.';

  @override
  String get dashboardBackUpConfig => 'Copia de seguridad';

  @override
  String get dashboardBackUpConfigSubtitle =>
      'Guarda en un archivo antes de reinstalar';

  @override
  String get dashboardRestoreConfig => 'Restaurar configuración';

  @override
  String get dashboardRestoreConfigSubtitle =>
      'Carga desde un archivo de copia de seguridad';

  @override
  String get dashboardThemeHeading => 'Tema';

  @override
  String get dashboardThemeSystem => 'Colores del teléfono';

  @override
  String get dashboardThemeDark => 'Oscuro';

  @override
  String get dashboardThemeLight => 'Claro';

  @override
  String get dashboardThemeCustom => 'Personalizado';

  @override
  String get dashboardFontHeading => 'Fuente';

  @override
  String get fontStandard => 'Predeterminada';

  @override
  String get fontRounded => 'Redondeada';

  @override
  String get fontSerif => 'Serif';

  @override
  String get fontReadable => 'Alta legibilidad';

  @override
  String get dashboardCustomiseColours => 'Personalizar colores';

  @override
  String get dashboardCustomiseColoursSubtitle =>
      'Edita los cinco espacios de color del tema - HEX o paleta';

  @override
  String get dashboardFontSizeHeading => 'Tamaño de visualización';

  @override
  String get dashboardLayoutHeading => 'Diseño del panel';

  @override
  String dashboardColumnCount(int count) {
    return '$count col';
  }

  @override
  String get dashboardRotateWithDevice => 'Girar con el dispositivo';

  @override
  String get dashboardRotateWithDeviceSubtitle =>
      'Permite la orientación horizontal';

  @override
  String get dashboardAutoArrange => 'Ordenar automáticamente por estado';

  @override
  String get dashboardAutoArrangeSubtitle =>
      'Ordena las casillas por actividad. Desactívalo para arrastrarlas a tu propio orden.';

  @override
  String get dashboardShowButtons => 'Mostrar botones del panel';

  @override
  String get dashboardShowButtonsSubtitle =>
      'Muestra los botones de añadir y reordenar en la parte inferior. Añade impresoras desde el menú cuando están ocultos.';

  @override
  String get dashboardShowEta => 'Mostrar tiempo restante';

  @override
  String get dashboardShowEtaSubtitle =>
      'Las casillas que están imprimiendo muestran el tiempo restante junto a las temperaturas.';

  @override
  String get dashboardEtaFormatRemaining => 'Tiempo restante';

  @override
  String get dashboardEtaFormatFinish => 'Hora de fin';

  @override
  String get dashboardReorderHint =>
      'Mantén y arrastra una casilla para reordenar';

  @override
  String get dashboardReorderStart => 'Reordenar';

  @override
  String get dashboardReorderDone => 'Listo';

  @override
  String get dashboardCameraFeedHeading => 'Cámara del panel';

  @override
  String get dashboardCameraFeedSubtitle =>
      'Con qué frecuencia las casillas actualizan la cámara. Las frecuencias más bajas usan muchos menos datos.';

  @override
  String get cameraFeedsMenuTitle => 'Cámaras del panel';

  @override
  String get cameraFeedsMenuSubtitle => 'Frecuencias de feed local y túnel';

  @override
  String get cameraFeedsIntro =>
      'Con qué frecuencia cada casilla actualiza su cámara. Moongate usa la velocidad Local mientras estás en Wi-Fi (incluso fuera de casa) y la velocidad Túnel con datos móviles, para mantener un flujo rápido en Wi-Fi y más ligero en datos móviles y ahorrar datos.';

  @override
  String get cameraFeedsLocalRate => 'Frecuencia del feed local';

  @override
  String get cameraFeedsTunnelRate => 'Frecuencia del feed por túnel';

  @override
  String get dashboardAboutHeading => 'Acerca de';

  @override
  String get dashboardWhatsNew => 'Novedades';

  @override
  String get dashboardWhatsNewSubtitle => 'Cambios recientes de un vistazo';

  @override
  String get dashboardHowPairingWorks => 'Cómo funciona la vinculación';

  @override
  String get dashboardHowPairingWorksSubtitle =>
      'Vinculación, reinstalación y restauración';

  @override
  String get dashboardReportProblem => 'Informar de un problema';

  @override
  String get dashboardReportProblemSubtitle =>
      'Envía un informe de error o comentarios';

  @override
  String get dashboardAppLock => 'Bloqueo de la app';

  @override
  String get dashboardAppLockOn =>
      'Activado - se requiere desbloqueo al iniciar';

  @override
  String get dashboardAppLockOff => 'Desactivado';

  @override
  String get dashboardBuyMeCoffee => 'Invítame a un café';

  @override
  String get dashboardBuyMeCoffeeSubtitle =>
      'Da una propina al desarrollador vía PayPal';

  @override
  String get dashboardDeleteData => 'Eliminar mis datos';

  @override
  String get dashboardDeleteDataSubtitle =>
      'Borra tu cuenta y tus impresoras de la nube';

  @override
  String get deleteDataConfirmTitle => '¿Eliminar mis datos?';

  @override
  String get deleteDataConfirmBody =>
      'Esto elimina permanentemente tu cuenta anónima y quita tus impresoras y ajustes de notificaciones de la nube. Tendrás que volver a vincular las impresoras. No se puede deshacer.';

  @override
  String get deleteDataDone => 'Tus datos se han eliminado';

  @override
  String get deleteDataError =>
      'No se pudieron eliminar tus datos. Inténtalo de nuevo.';

  @override
  String get donationPromptTitle => '¿Te gusta Moongate?';

  @override
  String get donationPromptBody =>
      'Moongate es un proyecto personal gratuito que hago en mi tiempo libre. Si te resulta útil, una pequeña propina ayuda a mantenerlo - sin presión, y no volveré a preguntar.';

  @override
  String get donationPromptLater => 'Quizás luego';

  @override
  String get dashboardSettings => 'Ajustes';

  @override
  String dashboardVersion(String version) {
    return 'Moongate v$version';
  }

  @override
  String get dashboardSaveBackupDialogTitle =>
      'Guardar copia de seguridad de Moongate';

  @override
  String get dashboardBackupFailed =>
      'Error en la copia de seguridad - no se pudo guardar el archivo.';

  @override
  String dashboardBackupSuccess(int count) {
    return 'Se hizo copia de seguridad de $count impresora(s). Este archivo puede restaurarlas en una instalación nueva - mantenlo privado.';
  }

  @override
  String dashboardBackupSuccessListOnly(int count) {
    return 'Se hizo copia de seguridad de $count impresora(s) (solo la lista - no se pudo conectar con la nube para obtener un código de restauración).';
  }

  @override
  String get dashboardInvalidBackupFile =>
      'Archivo de copia de seguridad no válido - elige un archivo de configuración de Moongate.';

  @override
  String dashboardRestoreReconnected(int added, int count) {
    return 'Se restauraron $added impresora(s) - $count reconectadas y volviendo a estar en línea.';
  }

  @override
  String dashboardRestoreNoneReconnected(int added) {
    return 'Se restauraron $added impresora(s), pero ninguna se reconectó - el código de restauración de la copia no coincidió con ninguna impresora (puede ser de una copia anterior o ya usado). Vuelve a vincularlas para ponerlas en línea.';
  }

  @override
  String dashboardRestoreListOnly(int added) {
    return 'Se restauraron $added impresora(s) (solo la lista). Vuelve a vincular cada impresora para ponerla en línea.';
  }

  @override
  String get dashboardRestoreApplied =>
      'Panel restaurado para coincidir con tu copia de seguridad.';

  @override
  String get dashboardRestoreExtrasTitle =>
      '¿Conservar tus impresoras actuales?';

  @override
  String dashboardRestoreExtrasBody(String names) {
    return 'Estas impresoras están en este panel pero no en la copia de seguridad: $names. Puedes conservarlas junto a las impresoras restauradas o quitarlas para que el panel coincida exactamente con la copia. Las impresoras quitadas siguen emparejadas: puedes volver a añadirlas o restaurarlas más tarde.';
  }

  @override
  String get dashboardRestoreExtrasKeep => 'Conservarlas';

  @override
  String get dashboardRestoreExtrasRemove => 'Quitarlas';

  @override
  String get dashboardRemoveSheetTitle => 'Quitar una impresora';

  @override
  String dashboardPrinterIdShort(String id) {
    return 'id $id…';
  }

  @override
  String get dashboardPairingHelpPluginTitle =>
      'Primero: instala el complemento de Pi';

  @override
  String get dashboardPairingHelpPluginBody =>
      'Moongate necesita que su complemento esté en ejecución en tu impresora Klipper antes de emparejar. Tras la instalación, ejecuta la macro MOONGATE_PAIR (o escríbela en la consola de Mainsail/Fluidd) para obtener un código de emparejamiento o una URL para emparejar con código QR.';

  @override
  String get dashboardPairingHelpPluginAction =>
      'Abrir la guía de inicio rápido';

  @override
  String get pluginUpdateTooltip => 'Actualización del complemento disponible';

  @override
  String get pluginUpdateTitle => 'Actualización del complemento disponible';

  @override
  String pluginUpdateBody(String current, String latest) {
    return 'Esta impresora ejecuta el complemento Moongate $current. La versión $latest está disponible.';
  }

  @override
  String get pluginUpdateVersionUnknown => 'una versión antigua';

  @override
  String get pluginUpdateNow => 'Actualizar ahora';

  @override
  String get pluginUpdateManual =>
      'Esta versión del complemento aún no puede actualizarse desde la app. En la interfaz web de la impresora: Mainsail (o Fluidd) → Software Updates → Moongate → Update.';

  @override
  String get pluginUpdateManualCopy =>
      'Este plugin se instaló a mano, así que la impresora no puede actualizarlo por sí sola. Actualízalo igual que lo instalaste: copia el nuevo archivo del plugin sobre el antiguo y reinicia Moonraker.';

  @override
  String get pluginUpdateBusyPrinting =>
      'Esta impresora está imprimiendo. Actualiza cuando termine la impresión.';

  @override
  String get pluginUpdateStarted =>
      'Actualización iniciada. Se ejecuta en segundo plano en la impresora - el icono desaparecerá cuando termine (alrededor de un minuto).';

  @override
  String get pluginUpdateFailed =>
      'No se pudo iniciar la actualización. Usa la interfaz web de la impresora: Software Updates → Moongate → Update.';

  @override
  String get dashboardPairingHelpPairOnceTitle => 'Vincula una vez';

  @override
  String get dashboardPairingHelpPairOnceBody =>
      'Escanea el QR (o introduce el código GATE) para añadir una impresora - ese enlace se guarda en esta app.';

  @override
  String get dashboardPairingHelpUpdatesTitle =>
      'Las actualizaciones de la app conservan tus impresoras';

  @override
  String get dashboardPairingHelpUpdatesBody =>
      'Actualizar Moongate nunca requiere volver a vincular.';

  @override
  String get dashboardPairingHelpReinstallTitle =>
      '¿Reinstalando o nuevo teléfono?';

  @override
  String get dashboardPairingHelpReinstallBody =>
      'Haz primero una copia de seguridad (Menú → Copia de seguridad); luego Restaurar pone tus impresoras de nuevo en línea - sin volver a vincular.';

  @override
  String get dashboardPairingHelpNoBackupTitle => '¿Sin copia de seguridad?';

  @override
  String get dashboardPairingHelpNoBackupBody =>
      'Ejecuta MOONGATE_RESET_OWNER en la consola de la impresora y vuelve a vincular.';

  @override
  String get dashboardDontShowAgain => 'No volver a mostrar esto';

  @override
  String dashboardUpdateAvailable(String version) {
    return 'Actualización disponible - v$version';
  }

  @override
  String get dashboardUpdateLater => 'Más tarde';

  @override
  String get dashboardUpdate => 'Actualizar';

  @override
  String get dashboardEmptyTitle => 'Aún no se han añadido impresoras';

  @override
  String get dashboardEmptyBody =>
      'Toca el botón de abajo para vincular tu primera impresora.';

  @override
  String get pairingTitle => 'Añadir impresora';

  @override
  String get pairingIntro =>
      'Ejecuta MOONGATE_PAIR en tu consola de Klipper - escanea el QR o escribe el código GATE que se muestra en la consola.';

  @override
  String get pairingNameLabel => 'Nombre de la impresora';

  @override
  String get pairingNameHint => 'p. ej. Voron 2.4';

  @override
  String get pairingScanButton => 'Escanear código QR';

  @override
  String get pairingScanRecommended => 'Recomendado - conecta al instante';

  @override
  String get pairingOr => 'O';

  @override
  String get pairingGateCodeLabel => 'Código GATE';

  @override
  String get pairingGateCodeHint =>
      'Escribe el código de 8 dígitos que aparece en tu consola de Klipper.';

  @override
  String get pairingGateCodeValid => 'El código parece válido ✓';

  @override
  String get pairingGateCodeWarning =>
      'Método alternativo. Sin el QR, la impresora puede tardar hasta aproximadamente un minuto en conectarse - está esperando a que se establezca el túnel seguro. Escanea el código QR de arriba para una conexión instantánea.';

  @override
  String get pairingCameraPermissionNeeded => 'Se necesita permiso de cámara';

  @override
  String get pairingCameraUnavailable => 'Cámara no disponible';

  @override
  String get pairingCancelScan => 'Cancelar escaneo';

  @override
  String pairingQrScanned(String code) {
    return 'QR escaneado - código $code';
  }

  @override
  String get pairingRescan => 'Volver a escanear';

  @override
  String get pairingAdvancedTitle =>
      'Avanzado - ¿impresora en una red personalizada?';

  @override
  String get pairingAdvancedBody =>
      'La mayoría puede dejar esto en blanco. Si tu impresora está detrás de un proxy inverso (Traefik, Caddy, NPM) o en Docker, introduce la misma dirección que usas para abrir su página web (Mainsail / Fluidd) en un navegador.';

  @override
  String get pairingAddressLabel => 'Dirección de la impresora';

  @override
  String get pairingAddressHint => '192.168.1.50:7125';

  @override
  String get pairingPairButton => 'Vincular impresora';

  @override
  String get pairingModeCloud => 'Nube de Moongate';

  @override
  String get pairingModeDirect => 'Directo (LAN/VPN)';

  @override
  String get pairingDirectIntro =>
      'Conecta directamente con la impresora a través de tu red o tu propia VPN - sin cuenta en la nube, funciona sin internet. La impresora debe instalarse en modo solo LAN.';

  @override
  String get pairingDirectScanHint =>
      'Escanea el QR de MOONGATE_PAIR o introduce la dirección abajo';

  @override
  String get pairingDirectAddressHelper =>
      'La dirección que usas para Mainsail / Fluidd en tu red';

  @override
  String get pairingAddButton => 'Añadir impresora';

  @override
  String pairingLanScanned(String url) {
    return 'Impresora LAN escaneada - $url';
  }

  @override
  String pairingNameHintCycled(String name) {
    return 'p. ej. $name';
  }

  @override
  String get pairingNameHintExamples =>
      'Voron 2.4|RatRig 300|Wilma|2.4 V3309|Printy McPrintface';

  @override
  String get pairingErrorNoName =>
      'Ponle primero un nombre a tu impresora - así la identificarás en el panel.';

  @override
  String get pairingDirectCaveatsTitle => 'Limitaciones del modo directo';

  @override
  String get pairingDirectCaveats =>
      '• Las notificaciones de impresión no funcionarán\n• Fuera de casa, la app solo se conecta a través de tu propia VPN\n• La red de tu móvil (o la subred VPN) debe estar en trusted_clients de Moonraker\n• Asigna a la impresora una dirección fija (reserva DHCP) - la app la guarda';

  @override
  String get pairingErrorNoAddress =>
      'Introduce la dirección de la impresora o escanea su código QR.';

  @override
  String get pairingRestoreHint =>
      '¿Reinstalando? Restaura tus impresoras guardadas desde un archivo de copia de seguridad. Aún tendrás que volver a vincular cada una para ponerla en línea.';

  @override
  String get pairingImportButton => 'Importar configuración desde archivo';

  @override
  String get pairingReportButton =>
      '¿Problemas para vincular? Envía un informe';

  @override
  String get pairingCameraPermissionTitle => 'Se requiere permiso de cámara';

  @override
  String get pairingCameraPermissionBody =>
      'Moongate necesita acceso a la cámara para escanear códigos QR.\n\nAbre Ajustes → Apps → Moongate → Permisos y activa Cámara; luego vuelve e inténtalo de nuevo.';

  @override
  String get pairingOpenSettings => 'Abrir Ajustes';

  @override
  String get pairingErrorNotMoongateQr =>
      'No es un código QR de Moongate. Ejecuta MOONGATE_PAIR en la impresora para generar uno.';

  @override
  String get pairingErrorOldQr =>
      'Este código QR es de una versión anterior de Moongate. Actualiza primero la Pi a v0.3.0.';

  @override
  String get pairingErrorNoCode =>
      'Escanea el código QR o escribe el código GATE de la consola de la impresora.';

  @override
  String get pairingErrorBadAddress =>
      'Esa dirección de impresora no parece correcta - prueba p. ej. 192.168.1.50:7125';

  @override
  String pairingErrorFailed(String error) {
    return 'Error de vinculación: $error';
  }

  @override
  String get pairingImportInvalidFile =>
      'Archivo de copia de seguridad no válido - elige un archivo de configuración de Moongate.';

  @override
  String get pairingImportNoNewPrinters =>
      'No se encontraron impresoras nuevas en ese archivo.';

  @override
  String pairingImportRestoredReconnected(int count, int reconnected) {
    return 'Se restauraron $count impresora(s) - $reconnected reconectadas, volviendo a estar en línea.';
  }

  @override
  String pairingImportRestoredRepair(int count) {
    return 'Se restauraron $count impresora(s) - vuelve a vincular cada Pi para ponerla en línea.';
  }

  @override
  String get customThemeTitle => 'Tema personalizado';

  @override
  String get customThemeResetTooltip =>
      'Restablecer a los valores predeterminados';

  @override
  String get customThemeResetConfirmTitle =>
      '¿Restablecer el tema personalizado?';

  @override
  String get customThemeResetConfirmBody =>
      'Los cinco espacios de color volverán a la paleta predeterminada de morado sobre oscuro.';

  @override
  String get customThemeReset => 'Restablecer';

  @override
  String get customThemePreview => 'Vista previa';

  @override
  String get customThemeAccent => 'Acento';

  @override
  String get customThemeAccentDesc =>
      'Botones, FAB, barras de progreso, enlaces';

  @override
  String get customThemeBackground => 'Fondo de página';

  @override
  String get customThemeBackgroundDesc => 'Detrás de cada pantalla';

  @override
  String get customThemeSurface => 'Tarjetas y casillas';

  @override
  String get customThemeSurfaceDesc =>
      'Casillas del panel, hojas, menú lateral';

  @override
  String get customThemeText => 'Texto';

  @override
  String get customThemeTextDesc =>
      'Texto de cuerpo y títulos sobre las superficies';

  @override
  String get customThemeError => 'Error / Parar';

  @override
  String get customThemeErrorDesc =>
      'Acciones destructivas, superposiciones de error';

  @override
  String get customThemeEstop => 'Botón de parada de emergencia';

  @override
  String get customThemeEstopDesc => 'Anillo e icono de parada de emergencia';

  @override
  String get customThemePresets => 'Preajustes';

  @override
  String get customThemeInvalidHex => 'No es un color hexadecimal válido';

  @override
  String get customThemeSamplePrinter => 'Impresora de ejemplo';

  @override
  String get customThemePrinting => 'Imprimiendo';

  @override
  String get tilePauseFailed =>
      'No se pudo conectar con la impresora - falló la pausa';

  @override
  String get tileResumeFailed =>
      'No se pudo conectar con la impresora - falló la reanudación';

  @override
  String get tileStopAgainToCancel =>
      'Pulsa PARAR de nuevo para cancelar la impresión';

  @override
  String get tileLocal => 'Local';

  @override
  String get tileTunnel => 'Túnel';

  @override
  String get tilePrinting => 'Imprimiendo';

  @override
  String get tilePaused => 'En pausa';

  @override
  String get tileResume => 'Reanudar';

  @override
  String get tilePause => 'Pausar';

  @override
  String get tileConfirmStop => 'Confirmar parada';

  @override
  String get tileStopPrint => 'Parar impresión';

  @override
  String get tileFirmwareRestart => 'Reiniciar firmware';

  @override
  String get tileEmergencyStop => 'Parada de emergencia · doble toque';

  @override
  String get tileEmergencyStopFailed =>
      'No se pudo conectar con la impresora - falló la parada de emergencia';

  @override
  String get tilePrintComplete => 'Impresión completada';

  @override
  String get tilePrintCancelled => 'Impresión cancelada';

  @override
  String get tilePrinterError => 'Error de la impresora';

  @override
  String get tileKlipperStarting => 'Klipper iniciándose';

  @override
  String get tileReady => 'Lista';

  @override
  String get tileOffline => 'Sin conexión';

  @override
  String get tileStartingUp => 'Iniciando…';

  @override
  String get tileConnected => 'Conectada';

  @override
  String get tileConnecting => 'Conectando…';

  @override
  String get tilePrinterUnreachable => 'Impresora inaccesible';

  @override
  String get tileWaitingForHeartbeat => 'Esperando la primera señal';

  @override
  String get tilePrinterIdle => 'Impresora inactiva';

  @override
  String get tileReachingPrinter => 'Contactando con la impresora';

  @override
  String get tileRemoteReady => 'Acceso remoto listo';

  @override
  String get tileRemoteConnecting => 'Conectando en remoto…';

  @override
  String get tileIdle => 'Inactiva';

  @override
  String get tileDone => 'Hecho';

  @override
  String get tileCancelled => 'Cancelada';

  @override
  String get tileClearJobTooltip => 'Borrar y poner como inactiva';

  @override
  String get tileClearJobFailed => 'No se pudo restablecer la impresora';

  @override
  String get dashboardBackgroundTitle => 'Fondo del panel';

  @override
  String get dashboardBackgroundNone => 'Ninguno - color del tema';

  @override
  String get dashboardBackgroundCustom => 'Imagen personalizada';

  @override
  String get dashboardBackgroundRemove => 'Quitar fondo';

  @override
  String get dashboardBackgroundSet => 'Fondo actualizado';

  @override
  String get uiGuideSectionTileButtons => 'Botones de la tarjeta';

  @override
  String get uiGuideFilesTitle => 'Imprimir un archivo';

  @override
  String get uiGuideFilesDesc =>
      'Explora los archivos G-code guardados en la impresora e inicia uno.';

  @override
  String get uiGuideMacrosTitle => 'Macros';

  @override
  String get uiGuideMacrosDesc =>
      'Ejecuta una de las macros de Klipper de la impresora.';

  @override
  String get uiGuidePowerTitle => 'Encendido';

  @override
  String get uiGuidePowerDesc =>
      'Enciende o apaga la impresora, cuando tiene un dispositivo de encendido.';

  @override
  String get uiGuideLightingTitle => 'Iluminación';

  @override
  String get uiGuideLightingDesc =>
      'Activa o desactiva la luz de la impresora; la bombilla se ilumina cuando está encendida.';

  @override
  String get uiGuideCameraViewTitle => 'Cámara';

  @override
  String get uiGuideCameraViewDesc =>
      'Abre la cámara en vivo a pantalla completa.';

  @override
  String get uiGuideCameraSetupTitle => 'Configuración de cámara';

  @override
  String get uiGuideCameraSetupDesc =>
      'Apunta una tarjeta a una cámara que no está conectada a Klipper.';

  @override
  String get uiGuideClearJobTitle => 'Borrar una impresión finalizada';

  @override
  String get uiGuideClearJobDesc =>
      'Toca la × en una tarjeta Hecho o Cancelada para volver a ponerla como inactiva.';

  @override
  String get tileError => 'Error';

  @override
  String get tileStarting => 'Iniciando';

  @override
  String get tileConnectingBadge => 'Conectando';

  @override
  String get appLockTitle => 'Bloqueo de la app';

  @override
  String get appLockIntro =>
      'Requiere un PIN -y opcionalmente tu huella o rostro- antes de que Moongate se abra. El bloqueo siempre aparece cuando la app se inicia de nuevo.';

  @override
  String get appLockSubtitle => 'Se requiere PIN para abrir la app';

  @override
  String get appLockBiometricTitle => 'Desbloqueo biométrico';

  @override
  String get appLockBiometricSubtitle =>
      'Usa huella o rostro - el PIN queda como alternativa';

  @override
  String get appLockChangePin => 'Cambiar PIN';

  @override
  String get appLockAutoLock => 'Bloqueo automático';

  @override
  String get appLockPinUpdated => 'PIN actualizado';

  @override
  String get appLockChoosePinTitle => 'Elige un PIN';

  @override
  String get appLockChoosePinSubtitle => 'Introduce de 4 a 6 dígitos';

  @override
  String get appLockConfirmPinTitle => 'Confirmar PIN';

  @override
  String get appLockPinsDontMatch => 'Los PIN no coinciden';

  @override
  String get appLockEnterCurrentPin => 'Introduce el PIN actual';

  @override
  String get appLockTimeoutImmediately => 'Inmediatamente';

  @override
  String get appLockTimeoutOneMinute => 'Después de 1 minuto';

  @override
  String get appLockTimeoutFiveMinutes => 'Después de 5 minutos';

  @override
  String get appLockTimeoutFifteenMinutes => 'Después de 15 minutos';

  @override
  String get appLockTimeoutColdLaunch => 'Solo al iniciar la app';

  @override
  String get lockEnterPin => 'Introduce tu PIN';

  @override
  String get lockSubtitle => 'Moongate está bloqueado';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Demasiados intentos. Inténtalo de nuevo en $seconds s';
  }

  @override
  String get lockWrongPin => 'PIN incorrecto';

  @override
  String get lockUseBiometrics => 'Usar biometría';

  @override
  String get lockForgotPin => '¿Olvidaste el PIN?';

  @override
  String get lockBiometricReason => 'Desbloquear Moongate';

  @override
  String get lockResetTitle => '¿Restablecer Moongate?';

  @override
  String get lockResetBody =>
      'Esto quita el bloqueo de la app y borra las impresoras vinculadas de este dispositivo para que puedas empezar de nuevo. Tus impresoras no se eliminan - vuelve a vincularlas ejecutando MOONGATE_PAIR en cada una.';

  @override
  String get lockResetConfirm => 'Restablecer';

  @override
  String get pinContinue => 'Continuar';

  @override
  String printerStartingUpRetry(int seconds) {
    return 'La impresora se está iniciando. Reintentando en $seconds s…';
  }

  @override
  String printerCouldNotReach(String error) {
    return 'No se pudo conectar con la impresora: $error';
  }

  @override
  String get printerDirectModeToggle => 'Modo directo (LAN/VPN)';

  @override
  String get printerDirectModeSubtitle =>
      'Habla con esta impresora solo a través de tu red o VPN - sin nube. Necesita la dirección de la impresora y que esté instalada en modo solo LAN.';

  @override
  String get printerDirectModeNeedsAddress =>
      'El modo directo necesita la dirección de la impresora';

  @override
  String get printerDirectModeOn =>
      'Modo directo activado - esta impresora ahora se conecta solo por tu red';

  @override
  String get printerDirectModeOff =>
      'Modo directo desactivado - conexión a la nube restaurada';

  @override
  String get printerAddressCleared => 'Dirección personalizada borrada';

  @override
  String get printerAddressUpdated => 'Dirección de la impresora actualizada';

  @override
  String printerTunnelUnreachable(String description) {
    return 'Túnel de Cloudflare inaccesible.\n$description';
  }

  @override
  String printerLinkPrinterNetworkOnly(String host) {
    return 'Ese enlace está en la red propia de la impresora ($host) y no se puede abrir desde aquí. Ábrelo cuando estés en la misma red.';
  }

  @override
  String printerWebUiRetry(int seconds) {
    return 'La interfaz web de la impresora aún no responde. Es normal durante un minuto aproximadamente tras el encendido. Reintentando en $seconds s…';
  }

  @override
  String get printerLocalOnlyNoLan =>
      'El acceso remoto está desactivado (Solo local) y esta impresora no está accesible en tu red.';

  @override
  String get localOnlyButtonTitle => 'Botón de solo local';

  @override
  String get localOnlyButtonSubtitle =>
      'Un botón en la barra superior que desactiva las conexiones remotas (túnel), de modo que solo se conectan las impresoras de tu red';

  @override
  String get localOnlyTooltip => 'Solo local';

  @override
  String get localOnlySnackOn =>
      'Conexiones remotas desactivadas - solo red local';

  @override
  String get localOnlySnackOff => 'Conexiones remotas reactivadas';

  @override
  String get printerEdit => 'Editar impresora';

  @override
  String get printerLocalNetwork => 'Red local';

  @override
  String get printerTunnelVia => 'Túnel vía Moongate';

  @override
  String get printerCameraTooltip => 'Cámara';

  @override
  String get printerRotateTooltip => 'Girar pantalla';

  @override
  String printerSwitchUiTooltip(String name) {
    return 'Cambiar a $name';
  }

  @override
  String get printerOpenWith => 'Abrir con';

  @override
  String printerUiPort(int port) {
    return 'puerto $port';
  }

  @override
  String get cameraConnecting => 'Conectando con la cámara…';

  @override
  String get cameraNoCamera =>
      'No hay ninguna cámara configurada para esta impresora.';

  @override
  String get cameraSwitchTooltip => 'Cambiar cámara';

  @override
  String get cameraPickerTitle => 'Cámaras';

  @override
  String get cameraPickerIntro =>
      'Elige qué cámara se muestra para esta impresora.';

  @override
  String get cameraPickerHint =>
      'Las cámaras se gestionan en la interfaz web de la impresora.';

  @override
  String get chamberPickerTitle => 'Sensor de cámara';

  @override
  String get chamberPickerIntro =>
      'Elige qué sensor usa la lectura de la cámara para esta impresora.';

  @override
  String get chamberPickerAuto => 'Automático';

  @override
  String chamberPickerAutoUses(String name) {
    return 'usa $name';
  }

  @override
  String get chamberPickerAutoNone => 'ningún sensor llamado chamber';

  @override
  String get chamberPickerSectionChamber => 'Sensores de cámara';

  @override
  String get chamberPickerSectionOther => 'Otros sensores';

  @override
  String get chamberPickerHint =>
      'Guardado para esta impresora. Se usa en todos los paneles, en casa y a través del túnel, y en las alertas de temperatura.';

  @override
  String get chamberPickerEmpty =>
      'No se han detectado sensores de temperatura. Inténtalo de nuevo cuando la impresora esté en línea.';

  @override
  String get queueTitle => 'Cola de impresión';

  @override
  String get queueChip => 'Cola';

  @override
  String get queueStateReady => 'Lista';

  @override
  String get queueStatePaused => 'En pausa';

  @override
  String get queueStateLoading => 'Cargando';

  @override
  String get queueStateStarting => 'Iniciando';

  @override
  String get queueIntroReady =>
      'El siguiente trabajo empieza cuando la impresora esté libre.';

  @override
  String get queueIntroPaused =>
      'En pausa. Toca Iniciar cola para lanzar el siguiente trabajo.';

  @override
  String get queueEmpty =>
      'No hay nada en cola. Añade archivos desde Iniciar impresión o toca Añadir archivos abajo.';

  @override
  String get queueFailed => 'La impresora no respondió. Inténtalo de nuevo.';

  @override
  String get queueAddFiles => 'Añadir archivos';

  @override
  String get queueStart => 'Iniciar cola';

  @override
  String get queuePause => 'Pausar cola';

  @override
  String get queueClear => 'Vaciar cola';

  @override
  String get queueClearConfirm =>
      '¿Quitar todos los trabajos en cola? La impresión en curso no se ve afectada.';

  @override
  String get queueMoveToFront => 'Mover al principio';

  @override
  String get queueRemove => 'Quitar de la cola';

  @override
  String get queueStartsWhenIdle => 'Empieza cuando la impresora esté libre';

  @override
  String get queueUpNext => 'A continuación';

  @override
  String get queueNext => 'Siguiente';

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cola',
      one: '1 en cola',
    );
    return '$_temp0';
  }

  @override
  String get queueAddTooltip => 'Añadir a la cola';

  @override
  String queueAddedToast(int count) {
    return 'En cola, $count en espera';
  }

  @override
  String get queueStartedToast => 'Cola iniciada';

  @override
  String get queuePausedToast => 'Cola en pausa';

  @override
  String get queueMovedToast => 'Movido al principio';

  @override
  String get queueRemovedToast => 'Quitado de la cola';

  @override
  String get queueHintManual =>
      'Esta impresora ejecuta un trabajo en cola por cada Inicio y luego se pausa. Para recorrer toda la cola sin supervisión, añade [job_queue] con automatic_transition: True en moonraker.conf y reinicia Moonraker.';

  @override
  String get queueHintAuto =>
      'Esta impresora recorre toda la cola por sí sola.';

  @override
  String get queueModeIntro => 'Toca un archivo para añadirlo a la cola.';

  @override
  String cameraFallbackName(int number) {
    return 'Cámara $number';
  }

  @override
  String get cameraHintBody =>
      'La cámara no se carga aquí en remoto - abre la cámara de Moongate.';

  @override
  String get cameraHintOpen => 'Abrir';

  @override
  String get webcamWakingUp => 'La cámara se está activando…';

  @override
  String get webcamUnreachable => 'Cámara inaccesible, comprueba su dirección';

  @override
  String get webcamUnreachableOldPlugin =>
      'Cámara inaccesible. El plugin de la impresora está desactualizado, actualizarlo puede arreglar la cámara.';

  @override
  String get customCameraDownNotice => 'Cámara personalizada inaccesible';

  @override
  String get configuredCameraDownNotice => 'Cámara configurada inaccesible';

  @override
  String get printerUnreachable => 'Impresora inaccesible';

  @override
  String get printerUseTunnel => 'Usar túnel';

  @override
  String get printerAddressInvalid => 'Prueba p. ej. 192.168.1.50:7125';

  @override
  String get printerNameLabel => 'Nombre de la impresora';

  @override
  String get printerAddressLabel => 'Dirección de la impresora (avanzado)';

  @override
  String get printerAddressHint => '192.168.1.50:7125';

  @override
  String get printerAddressHelper =>
      'Solo para configuraciones con proxy inverso / Docker. Déjalo en blanco para usar la detección automática.';

  @override
  String get feedbackTitle => 'Informar de un problema';

  @override
  String get feedbackTroublePairing => '¿Problemas para vincular?';

  @override
  String get feedbackDescription =>
      'Cuéntanos qué está pasando. La versión de tu app, el dispositivo, la red y los datos de la impresora se adjuntan automáticamente para ayudarnos a localizarlo.';

  @override
  String get feedbackPairingDescription =>
      'Describe qué ocurre cuando intentas añadir la impresora. Tus datos de red y de detección se adjuntan automáticamente para que podamos ver por qué no se conecta.';

  @override
  String get feedbackWhichPrinter => '¿Qué impresora? (opcional)';

  @override
  String get feedbackGeneralOption =>
      'General / no específico de una impresora';

  @override
  String get feedbackCommentLabel => '¿Qué salió mal?';

  @override
  String get feedbackCommentHint =>
      'p. ej. \"La impresora muestra Conectada / inactiva pero en realidad está lista - se abre bien cuando toco la casilla.\"';

  @override
  String get feedbackContactLabel => 'Correo o contacto (opcional)';

  @override
  String get feedbackContactHint => 'Solo si quieres una respuesta';

  @override
  String get feedbackSending => 'Enviando…';

  @override
  String get feedbackSend => 'Enviar informe';

  @override
  String get feedbackSuccess => 'Gracias - tu informe se ha enviado.';

  @override
  String get feedbackError =>
      'No se pudo enviar - comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get splashTagline => 'Control remoto de Klipper';

  @override
  String get uiGuideTitle => 'Guía de iconos';

  @override
  String get uiGuideMenuSubtitle => 'Qué significan los iconos del panel';

  @override
  String get uiGuideIntro =>
      'Una guía rápida de los iconos que verás en el panel.';

  @override
  String get uiGuideSectionConnection => 'Conexión';

  @override
  String get uiGuideSectionTemperatures => 'Temperaturas';

  @override
  String get uiGuideSectionControls => 'Controles de impresión';

  @override
  String get uiGuideSectionStatus => 'Estado';

  @override
  String get uiGuideSectionWebcam => 'Cámara y conexión';

  @override
  String get uiGuideLocalTitle => 'Red local';

  @override
  String get uiGuideLocalDesc =>
      'Conectada directamente por tu Wi-Fi - la ruta más rápida.';

  @override
  String get uiGuideTunnelTitle => 'Remoto (túnel)';

  @override
  String get uiGuideTunnelDesc =>
      'Conectada desde cualquier lugar a través del túnel seguro de Cloudflare.';

  @override
  String get uiGuideTunnelReadyTitle => 'Remoto listo';

  @override
  String get uiGuideTunnelReadyDesc =>
      'El túnel está activo, así que el acceso remoto está disponible.';

  @override
  String get uiGuideTunnelConnectingTitle => 'Conectando en remoto';

  @override
  String get uiGuideTunnelConnectingDesc =>
      'El túnel remoto aún se está estableciendo.';

  @override
  String get uiGuideHotendTitle => 'Hotend / boquilla';

  @override
  String get uiGuideHotendDesc => 'Temperatura actual de la boquilla.';

  @override
  String get uiGuideBedTitle => 'Cama caliente';

  @override
  String get uiGuideBedDesc => 'Temperatura actual de la cama.';

  @override
  String get uiGuideChamberTitle => 'Cámara interna';

  @override
  String get uiGuideChamberDesc =>
      'Temperatura de la cámara interna - se muestra solo si tu impresora la reporta.';

  @override
  String get uiGuideResumeTitle => 'Reanudar';

  @override
  String get uiGuideResumeDesc => 'Reanuda una impresión en pausa.';

  @override
  String get uiGuidePauseTitle => 'Pausar';

  @override
  String get uiGuidePauseDesc => 'Pausa la impresión actual.';

  @override
  String get uiGuideStopTitle => 'Parar';

  @override
  String get uiGuideStopDesc =>
      'Cancela la impresión - toca dos veces para confirmar.';

  @override
  String get uiGuideEstopTitle => 'Parada de emergencia';

  @override
  String get uiGuideEstopDesc =>
      'Toca dos veces el triángulo rojo para detener la impresora de inmediato (Klipper M112).';

  @override
  String get uiGuideFirmwareRestartTitle => 'Reiniciar firmware';

  @override
  String get uiGuideFirmwareRestartDesc =>
      'Reinicia Klipper cuando la impresora está inactiva o con error.';

  @override
  String get uiGuideStatusReadyTitle => 'Lista / completada';

  @override
  String get uiGuideStatusReadyDesc =>
      'La impresora está inactiva o terminó su última impresión.';

  @override
  String get uiGuideStatusCancelledTitle => 'Cancelada';

  @override
  String get uiGuideStatusCancelledDesc => 'La última impresión se canceló.';

  @override
  String get uiGuideStatusErrorTitle => 'Error';

  @override
  String get uiGuideStatusErrorDesc =>
      'Klipper informó de un error - abre la impresora para ver los detalles.';

  @override
  String get uiGuideStatusStartingTitle => 'Iniciando';

  @override
  String get uiGuideStatusStartingDesc =>
      'Klipper se está iniciando; los controles aparecen cuando esté lista.';

  @override
  String get uiGuideOfflineTitle => 'Sin conexión';

  @override
  String get uiGuideOfflineDesc =>
      'No se puede contactar con la impresora ahora mismo.';

  @override
  String get uiGuideNoWebcamTitle => 'Sin cámara';

  @override
  String get uiGuideNoWebcamDesc =>
      'No hay ninguna instantánea de cámara disponible para esta impresora.';

  @override
  String get uiGuideBack => 'Volver al panel';

  @override
  String get printNotifTitle => 'Notificaciones de impresión';

  @override
  String get printNotifSubtitle =>
      'Progreso y estado en vivo mientras la app está en segundo plano';

  @override
  String get printNotifPermissionNeeded =>
      'Permite las notificaciones para activar esto.';

  @override
  String get printNotifPromptTitle => '¿Recibir notificaciones de impresión?';

  @override
  String get printNotifPromptBody =>
      'Mira el estado en vivo de tus impresoras - progreso, temperaturas y avisos cuando una impresión empieza, termina o falla. Puedes cambiar esto cuando quieras en el menú.';

  @override
  String get printNotifPromptEnable => 'Activar';

  @override
  String get printNotifPromptNotNow => 'Ahora no';

  @override
  String get printNotifWatching => 'Vigilando tus impresoras…';

  @override
  String get printNotifWaitingActive =>
      'Esperando la actualización de estado de las impresoras';

  @override
  String get printNotifNoPrinters => 'Sin impresoras';

  @override
  String get printNotifNoneOnline => 'No hay impresoras en línea';

  @override
  String get notifOnlineOnlyTitle => 'Mostrar solo dispositivos en línea';

  @override
  String get notifOnlineOnlySubtitle =>
      'Ocultar las máquinas sin conexión de la notificación de estado';

  @override
  String get notifActiveOnlyTitle => 'Mostrar solo impresiones activas';

  @override
  String get notifActiveOnlySubtitle =>
      'Ocultar las impresoras en Listo o Inactivo de la notificación de estado';

  @override
  String get notifPollIntervalTitle => 'Frecuencia de actualización';

  @override
  String get notifContentTitle => 'Contenido de la notificación';

  @override
  String get notifContentSubtitle => 'Elige y reordena lo que se muestra';

  @override
  String get notifRosterTitle => 'Barra de estado de todas las impresoras';

  @override
  String get notifRosterShownSubtitle =>
      'Visible. Toca para ocultar solo esta barra en los ajustes de notificaciones de tu teléfono: las tarjetas de impresión siguen llegando.';

  @override
  String get notifRosterHiddenSubtitle =>
      'Oculta en los ajustes de notificaciones de tu teléfono. Toca para volver a mostrarla.';

  @override
  String get notifContentIntro =>
      'Elige qué detalles aparecen en la tarjeta de notificación de cada impresión y arrástralos en el orden que quieras.';

  @override
  String get notifContentPreview => 'Vista previa';

  @override
  String get notifFieldProgress => 'Progreso';

  @override
  String get notifFieldRemaining => 'Tiempo restante';

  @override
  String get notifFieldEta => 'Hora de fin';

  @override
  String get notifFieldHotend => 'Temp. fusor';

  @override
  String get notifFieldBed => 'Temp. cama';

  @override
  String get printAlertReady => 'Impresora lista';

  @override
  String get printAlertPaused => 'Impresión en pausa';

  @override
  String get printAlertFailed => 'Impresión fallida';

  @override
  String get printAlertError => 'Error de la impresora';

  @override
  String get printAlertFinished => 'Impresión terminada';

  @override
  String get notifWatchSectionTitle => 'Alertas de fin y de progreso';

  @override
  String get notifWatchSectionIntro =>
      'Avisos breves que también llegan a un reloj emparejado. La tarjeta de impresión en curso se queda en el teléfono: Android nunca pasa una tarjeta fija a un reloj.';

  @override
  String get notifFinishedAlertTitle => 'Vibrar al terminar una impresión';

  @override
  String get notifFinishedAlertSubtitle =>
      'Una alerta sonora en la categoría «Printer alerts», además de la tarjeta silenciosa de fin';

  @override
  String get notifMilestonesTitle => 'Hitos de progreso';

  @override
  String get notifMilestonesSubtitle =>
      'Un aviso breve al pasar cada paso, con el tiempo restante y la hora de fin';

  @override
  String get notifMilestoneOff => 'No';

  @override
  String get notifMilestoneEvery25 => 'Cada 25 %';

  @override
  String get notifMilestoneEvery10 => 'Cada 10 %';

  @override
  String get notifMilestoneHourly => 'Cada hora';

  @override
  String get printStatusReady => 'Lista';

  @override
  String get printStatusHeating => 'Calentando';

  @override
  String get printStatusIdle => 'Inactiva';

  @override
  String get printStatusOffline => 'Sin conexión';

  @override
  String get printStatusPaused => 'En pausa';

  @override
  String get printStatusComplete => 'Completada';

  @override
  String get printStatusCancelled => 'Cancelada';

  @override
  String get printStatusError => 'Error';

  @override
  String get printStatusStartingUp => 'Iniciando…';

  @override
  String get printStatusPrinting => 'Imprimiendo';

  @override
  String get printNotifStarted => 'Impresión iniciada';

  @override
  String get printNotifFinished => 'Finalizado';

  @override
  String get notifClearAction => 'Borrar';

  @override
  String get printAlertStarted => 'Impresión iniciada';

  @override
  String get printAlertResumed => 'Impresión reanudada';

  @override
  String get printAlertComplete => 'Impresión completada';

  @override
  String get printAlertCancelled => 'Impresión cancelada';

  @override
  String get tileOpenFiles => 'Imprimir un archivo';

  @override
  String get gcodeSheetTitle => 'Iniciar una impresión';

  @override
  String get gcodeLoading => 'Cargando archivos…';

  @override
  String get gcodeEmpty => 'No hay archivos G-code en esta impresora';

  @override
  String get gcodeError => 'No se pudieron cargar los archivos';

  @override
  String get gcodeStartButton => 'Iniciar impresión';

  @override
  String get gcodeStartAction => 'Iniciar';

  @override
  String get gcodeConfirmTitle => '¿Iniciar impresión?';

  @override
  String gcodeConfirmBody(String file) {
    return '¿Imprimir $file?';
  }

  @override
  String gcodeStarted(String file) {
    return 'Impresión de $file iniciada';
  }

  @override
  String get gcodeStartFailed => 'No se pudo iniciar la impresión';

  @override
  String get gcodeViewTooltip => 'Ver capas';

  @override
  String get gcodeViewerDownloading => 'Descargando archivo…';

  @override
  String get gcodeViewerParsing => 'Construyendo capas…';

  @override
  String get gcodeViewerError => 'No se pudo cargar este archivo';

  @override
  String get gcodeViewerNoLayers =>
      'No hay movimientos imprimibles en este archivo';

  @override
  String gcodeViewerLargeFile(String size) {
    return 'Este archivo ocupa $size. ¿Descargarlo por internet?';
  }

  @override
  String get gcodeViewerDownload => 'Descargar';

  @override
  String get gcodeViewerModeTemp => 'Temperatura';

  @override
  String get gcodeViewerModeFlow => 'Caudal';

  @override
  String get gcodeViewerModeTime => 'Tiempo por capa';

  @override
  String get gcodeViewerModeSpeed => 'Velocidad';

  @override
  String get gcodeViewerModeFan => 'Ventilador';

  @override
  String get gcodeViewerTempUnset =>
      'No definido en este archivo (lo fija una macro)';

  @override
  String gcodeViewerLayer(int n, int total) {
    return 'Capa $n / $total';
  }

  @override
  String gcodeViewerLayers(int count) {
    return '$count capas';
  }

  @override
  String get gcodeViewerOnlyLayer => 'Solo esta capa';

  @override
  String get gcodeViewerTopDown => 'Vista cenital';

  @override
  String get gcodeViewerLayerUp => 'Capa arriba';

  @override
  String get gcodeViewerLayerDown => 'Capa abajo';

  @override
  String get gcodeViewerModeColour => 'Color';

  @override
  String get gcodeViewerOpensWith => 'Se abre con';

  @override
  String get gcodeViewerOpenAuto => 'Automático';

  @override
  String get gcodeViewerOpenAutoHint =>
      'Color en archivos multimaterial, si no Ventilador';

  @override
  String get gcodeViewerOpenLast => 'Último usado';

  @override
  String get gcodeViewerKeyNoColours =>
      'Colores elegidos por la app (el archivo no trae)';

  @override
  String get gcodeViewerKeySameColours =>
      'Colores elegidos por la app (los del archivo son todos iguales)';

  @override
  String get gcodeSaveToPhone => 'Guardar en el teléfono';

  @override
  String gcodeSaved(String name) {
    return '$name guardado';
  }

  @override
  String get gcodeSaveFailed => 'No se pudo descargar el archivo';

  @override
  String get gcodeViewerKeySliced => 'Laminado';

  @override
  String get gcodeViewerKeyLoaded => 'Cargado';

  @override
  String get gcodeViewerKeyEmpty => 'vacío';

  @override
  String get gcodeViewerKeyLoadedNote =>
      'Lo que la impresora indica como cargado ahora. Un punto muestra el color laminado donde difiere.';

  @override
  String get gcodeInfoNoThumb => 'Sin imagen de vista previa en este archivo';

  @override
  String get gcodeInfoTooltip => 'Mantén pulsado para ampliar la imagen';

  @override
  String get tileMacros => 'Macros';

  @override
  String get macrosSheetTitle => 'Macros';

  @override
  String get macrosLoading => 'Cargando macros…';

  @override
  String get macrosError => 'No se pudieron cargar las macros';

  @override
  String get macrosEmpty => 'No hay macros en esta impresora';

  @override
  String get macroFavourite => 'Fijar arriba';

  @override
  String get macroUnfavourite => 'Dejar de fijar';

  @override
  String get macroConfirmTitle => '¿Ejecutar macro?';

  @override
  String macroConfirmBody(String macro) {
    return '¿Ejecutar $macro en esta impresora?';
  }

  @override
  String get macroRunAction => 'Ejecutar';

  @override
  String macroSent(String macro) {
    return '$macro enviada';
  }

  @override
  String macroFailed(String macro) {
    return 'No se pudo enviar $macro';
  }

  @override
  String get macroControlsTitle => 'Mis controles';

  @override
  String get macroControlCreate => 'Crear control';

  @override
  String get macroControlEdit => 'Editar control';

  @override
  String get macroControlLabel => 'Etiqueta';

  @override
  String get macroControlIcon => 'Icono';

  @override
  String get macroControlColor => 'Color';

  @override
  String get macroControlConfirm => 'Preguntar antes de ejecutar';

  @override
  String get macroControlParameters => 'Parámetros';

  @override
  String get macroControlAddParameter => 'Añadir parámetro';

  @override
  String get macroControlEditParameter => 'Editar parámetro';

  @override
  String get macroControlParameterName => 'Nombre del parámetro de macro';

  @override
  String get macroControlParameterLabel => 'Etiqueta visible';

  @override
  String get macroControlParameterType => 'Tipo de entrada';

  @override
  String get macroControlTypeNumber => 'Número';

  @override
  String get macroControlTypeText => 'Texto';

  @override
  String get macroControlTypeToggle => 'Interruptor';

  @override
  String get macroControlDefaultValue => 'Valor predeterminado';

  @override
  String get macroControlParameterInvalid =>
      'Usa un nombre único con letras, números o guiones bajos';

  @override
  String get macroControlPreview => 'Vista previa del comando';

  @override
  String get macroControlDeleteTitle => '¿Eliminar control?';

  @override
  String macroControlDeleteBody(String label) {
    return '¿Eliminar $label de tus controles de macros?';
  }

  @override
  String macroControlParameterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parámetros',
      one: '1 parámetro',
    );
    return '$_temp0';
  }

  @override
  String get controlPanelTitle => 'Panel de control';

  @override
  String get controlPanelCustomize => 'Personalizar';

  @override
  String get controlPanelPresets => 'Preajustes del panel';

  @override
  String get controlPanelPresetEssential =>
      'Esencial: temperaturas, movimiento y macros';

  @override
  String get controlPanelPresetMotion => 'Movimiento y temperaturas';

  @override
  String get controlPanelPresetMacros => 'Solo macros';

  @override
  String get controlPanelEditModule => 'Editar módulo';

  @override
  String get controlPanelAddModule => 'Añadir módulo';

  @override
  String get controlPanelTemperatures => 'Temperaturas';

  @override
  String get controlPanelMotion => 'Movimiento';

  @override
  String get controlPanelHeatersOff => 'Apagar calentadores';

  @override
  String get controlPanelHome => 'Inicio';

  @override
  String get controlPanelCommandSent => 'Comando enviado';

  @override
  String get controlPanelCommandFailed =>
      'La impresora no pudo ejecutar ese comando';

  @override
  String get controlPanelHomed => 'Referenciada';

  @override
  String get controlPanelNotHomed => 'Sin referenciar';

  @override
  String get controlPanelPositionUnknown => 'Posición desconocida';

  @override
  String get controlPanelSetPosition => 'Fijar posición a cero';

  @override
  String get controlPanelSetPositionConfirm =>
      'Esto indicará a Klipper que la posición X, Y y Z actual es cero sin mover la impresora. ¿Continuar?';

  @override
  String get controlPanelExtruder => 'Extrusor';

  @override
  String get controlPanelExtrude => 'Extruir';

  @override
  String get controlPanelRetract => 'Retraer';

  @override
  String get controlPanelNoMacroControls =>
      'Crea controles de macros para colocarlos aquí.';

  @override
  String get controlPanelManageMacros => 'Gestionar controles de macros';

  @override
  String get tileConsole => 'Consola';

  @override
  String get consoleSheetTitle => 'Consola';

  @override
  String get consoleLoading => 'Conectando con la impresora…';

  @override
  String get consoleError => 'No se pudo acceder a la consola de la impresora';

  @override
  String get consoleEmpty => 'Aún no hay salida de la consola';

  @override
  String get consoleInputHint => 'Comando G-code';

  @override
  String get consoleSend => 'Enviar';

  @override
  String get consoleSendFailed => 'El comando no llegó a la impresora';

  @override
  String get tileFileSystem => 'Sistema de archivos';

  @override
  String get fsSheetTitle => 'Sistema de archivos';

  @override
  String get fsLoading => 'Cargando archivos…';

  @override
  String get fsError => 'No se pudo cargar la lista de archivos';

  @override
  String get fsEmpty => 'No se encontraron archivos de configuración';

  @override
  String get fsHideBackups => 'Ocultar copias de seguridad y archivos ocultos';

  @override
  String get fsEditorLoadError => 'No se pudo abrir el archivo';

  @override
  String get fsViewOnly => 'Solo lectura';

  @override
  String get fsAutosaveBlock =>
      'Autoguardado de Klipper (SAVE_CONFIG) - solo lectura';

  @override
  String get fsBackupNote =>
      'Se guarda una copia de seguridad en la impresora antes del primer cambio';

  @override
  String get fsUnsavedChanges => 'Cambios sin guardar';

  @override
  String get fsSave => 'Guardar';

  @override
  String get fsSaveRestart => 'Guardar y reiniciar';

  @override
  String get fsSaved => 'Guardado';

  @override
  String get fsSaveFailed => 'No se pudo guardar el archivo';

  @override
  String get fsRestartSent => 'Reiniciando Klipper…';

  @override
  String get fsRestartOk => 'Klipper reiniciado';

  @override
  String get fsRestartFailedBanner => 'Klipper no volvió a arrancar';

  @override
  String get fsRestoreBackup => 'Restaurar copia de seguridad';

  @override
  String get fsRestored => 'Copia de seguridad restaurada';

  @override
  String get fsDiscardTitle => '¿Descartar cambios?';

  @override
  String get fsDiscardBody =>
      'Se perderán las modificaciones no guardadas de este archivo.';

  @override
  String get fsDiscard => 'Descartar';

  @override
  String get fsAddSection => 'Añadir sección';

  @override
  String get fsEditMacro => 'Editar macro';

  @override
  String get fsAddField => 'Añadir campo';

  @override
  String get fsAddInclude => 'Añadir inclusión';

  @override
  String get fsFileChanged =>
      'El archivo cambió en la impresora. Recárgalo antes de guardar.';

  @override
  String get fsExpectedInteger => 'Se esperaba un entero';

  @override
  String get fsExpectedNumber => 'Se esperaba un número';

  @override
  String get fsUseBoolean => 'Usa true/false, yes/no, on/off o 1/0';

  @override
  String fsMinimumValue(num value) {
    return 'Mínimo $value';
  }

  @override
  String fsMaximumValue(num value) {
    return 'Máximo $value';
  }

  @override
  String fsChooseValue(String values) {
    return 'Elige: $values';
  }

  @override
  String get preheatTitle => 'Precalentar';

  @override
  String get preheatHotend => 'Hotend';

  @override
  String get preheatBed => 'Cama';

  @override
  String get preheatHint =>
      'Deja un campo vacío para no cambiar ese calentador.';

  @override
  String get preheatSoakLabel =>
      'Tiempo de reposo tras alcanzar la temperatura';

  @override
  String get preheatSoakHelp => '0 = avisar en cuanto todo esté a temperatura.';

  @override
  String get preheatMinutes => 'min';

  @override
  String get preheatSet => 'Aplicar';

  @override
  String get preheatNotifWarning =>
      'Los avisos de calentamiento requieren activar las notificaciones de impresión.';

  @override
  String get preheatNotifEnable => 'Activar';

  @override
  String preheatSetConfirm(String summary) {
    return '$summary aplicado';
  }

  @override
  String preheatSoakIn(int minutes) {
    return 'aviso de calentamiento $minutes min después de alcanzar la temperatura';
  }

  @override
  String get preheatFailed => 'No se pudieron establecer las temperaturas';

  @override
  String get heatsoakDoneTitle => 'Calentamiento completado';

  @override
  String get preheatChamber => 'Cámara';

  @override
  String get preheatChamberHelp =>
      'Espera a que la cámara alcance este valor. La cama calienta la cámara, así que ajusta también una temperatura de cama.';

  @override
  String get preheatChamberNeedsBed =>
      'Ajusta también una temperatura de cama: la cama es lo que calienta la cámara.';

  @override
  String get preheatSoakSwitch => 'Aviso de calentamiento';

  @override
  String get preheatSoakSwitchHelp =>
      'Avisa cuando se alcancen todas las temperaturas ajustadas aquí, o tras el tiempo de reposo indicado abajo.';

  @override
  String heatsoakDoneSummary(String printer, String targets, int minutes) {
    return '$printer: $targets · $minutes min de reposo';
  }

  @override
  String get preheatAtTempArmed => 'aviso de temperatura activado';

  @override
  String get preheatAlertsAndroidOnly =>
      'Los avisos de calentamiento funcionan con el servicio de notificaciones de impresión de Android, así que aún no están disponibles en iPhone.';

  @override
  String get atTempTitle => 'A temperatura';

  @override
  String atTempBody(String printer, String targets) {
    return '$printer: $targets';
  }

  @override
  String get tutorialOfferTitle => '¿Quieres un recorrido rápido?';

  @override
  String get tutorialOfferBody =>
      '¿Te gustaría ver un breve recorrido de cómo funciona Moongate?';

  @override
  String get tutorialOfferDontRemind => 'No volver a recordármelo';

  @override
  String get tutorialOfferNo => 'No, gracias';

  @override
  String get tutorialOfferStart => 'Empezar tutorial';

  @override
  String get tutorialMenuTitle => 'Tutorial de la app';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialDone => 'Listo';

  @override
  String get tutorialSkip => 'Finalizar';

  @override
  String get tutorialBack => 'Atrás';

  @override
  String get tutorialLocalBar =>
      'La barra de color muestra cómo Moongate está llegando a esta impresora. Verde con un icono de Wi-Fi significa que estás en la misma red, una conexión local directa y rápida.';

  @override
  String get tutorialTunnelBar =>
      'Naranja con un icono de nube significa que estás fuera de casa, conectado de forma segura por internet a través del túnel de tu impresora. Moongate cambia entre ambas automáticamente.';

  @override
  String get tutorialRemoteBuilding =>
      'Cuando vinculas una impresora por primera vez, el acceso remoto no es instantáneo. Esta pequeña marca de nube significa que el túnel seguro aún se está estableciendo en segundo plano. Cuando se convierta en una nube verde con tic, podrás llegar a esta impresora desde cualquier lugar.';

  @override
  String get tutorialHotend =>
      'Este es tu hotend, la temperatura de la boquilla.';

  @override
  String get tutorialBed => 'Y esta es la cama caliente.';

  @override
  String get tutorialChamber =>
      'Si tu impresora tiene un sensor de cámara interna, su temperatura también aparece aquí.';

  @override
  String get tutorialTemps =>
      'Estas son las temperaturas en directo: el hotend (la boquilla), la cama caliente y, si tu impresora tiene un sensor de cámara interna, la cámara.';

  @override
  String get tutorialEstop =>
      'Esta es la parada de emergencia. Necesita un doble toque para activarse, así que no puede dispararse por accidente, y detiene la impresora de inmediato.';

  @override
  String get tutorialTools =>
      'Consola abre la consola G-code en vivo de esta impresora. Sistema de archivos explora sus archivos de configuración: printer.cfg se abre en un editor seguro con copia de seguridad automática. Ambos funcionan en casa y a través del túnel.';

  @override
  String get tutorialWebcam =>
      'Al tocar la vista de la cámara se abre la interfaz completa de la impresora, la pantalla en vivo de Klipper.';

  @override
  String get tutorialPreheatPress =>
      'Mantén pulsado el nombre de una impresora o sus temperaturas para mostrar el panel de precalentamiento.';

  @override
  String get tutorialPreheatSheet =>
      'Aquí puedes fijar los objetivos del hotend y la cama y un tiempo de calentamiento opcional.';

  @override
  String get tutorialAddPrinter =>
      'Toca el botón más en cualquier momento para añadir otra impresora y vincularla.';

  @override
  String get tutorialMenuIcon =>
      'Este es el menú. Puedes abrirlo en cualquier momento desde aquí.';

  @override
  String get tutorialMenuPrinters =>
      'Añade otra impresora, o quita una que ya no uses.';

  @override
  String get tutorialMenuBackup =>
      'Haz una copia de seguridad de tu configuración en un archivo, o restáurala en otro dispositivo.';

  @override
  String get tutorialMenuTheme =>
      'Elige un tema de color claro, oscuro o totalmente personalizado.';

  @override
  String get tutorialMenuDisplaySize =>
      'Arrastra esto para hacer todo más grande o más pequeño según tu vista.';

  @override
  String get tutorialMenuColumns =>
      'Distribuye tus impresoras en una, dos o tres columnas.';

  @override
  String get tutorialMenuCameras =>
      'Define con qué frecuencia se actualizan las cámaras, y enciende o apaga la cámara de cada impresora.';

  @override
  String get tutorialMenuAbout =>
      'Las novedades, cómo funciona la vinculación, una guía de iconos y dónde informar de un problema están todos aquí.';

  @override
  String get tutorialMenuSupport =>
      'Invitarme a un café ayuda a mantener Moongate gratis para todos.';

  @override
  String get tutorialMenuSettings =>
      'Ajustes tiene dos opciones dentro: borrar todas tus impresoras, o eliminar todos tus datos y empezar completamente de cero.';

  @override
  String get tutorialMenuLanguage =>
      'Y aquí puedes cambiar el idioma de la app - Moongate habla nueve. ¡Eso es todo el recorrido, disfruta!';

  @override
  String get notifPauseTooltip => 'Pausar supervisión';

  @override
  String get notifResumeTooltip => 'Reanudar supervisión';

  @override
  String get notifPausedSnack => 'Supervisión de impresión en pausa';

  @override
  String get notifResumedSnack => 'Supervisión de impresión reanudada';

  @override
  String get tutorialPauseButton =>
      'Esto pausa la supervisión de impresión. Cuando tus impresoras vayan a estar apagadas un tiempo, tócalo para detener las comprobaciones en segundo plano y ahorrar batería; toca de nuevo para reanudar.';

  @override
  String get gcodeSoakSwitch => 'Precalentar y estabilizar primero';

  @override
  String get gcodeSoakHelp =>
      'Calienta primero la cama, espera el tiempo de estabilización y luego inicia la impresión por sí solo. Se cancela desde la tarjeta de la impresora.';

  @override
  String get gcodeSoakMinutes => 'Estabilización (min)';

  @override
  String gcodeSoakFromFile(int bed) {
    return 'Según el archivo: cama $bed°';
  }

  @override
  String get gcodeSoakNeedsBed =>
      'Introduce una temperatura de cama para precalentar.';

  @override
  String get gcodeCoolSwitch =>
      'Avisarme cuando esté lo bastante frío para retirar la pieza';

  @override
  String gcodeCoolHelp(int delta, int bed, int chamber) {
    return 'Avisa cuando la cama y la cámara vuelvan a estar a $delta° de ahora (unos $bed° y $chamber°).';
  }

  @override
  String gcodeCoolHelpBed(int delta, int bed) {
    return 'Avisa cuando la cama vuelva a estar a $delta° de ahora (unos $bed°).';
  }

  @override
  String get gcodeNeedsPlugin =>
      'Actualiza el plugin Moongate de la impresora a 0.6.27 o superior para precalentar con estabilización y avisos de enfriamiento.';

  @override
  String gcodeSoakArmed(String printer, String file) {
    return '$printer precalentando · $file empezará tras la estabilización';
  }

  @override
  String get gcodeSoakArmFailed =>
      'No se pudo activar el precalentado en la impresora';

  @override
  String get gcodeCoolArmed => 'aviso de enfriamiento activado';

  @override
  String get gcodeCoolArmFailed =>
      'no se pudo activar el aviso de enfriamiento';

  @override
  String tempWatchSoakDoneMsg(String bed, String chamber, int minutes) {
    return 'Estabilización completa: cama $bed · cámara $chamber · mantenida $minutes min';
  }

  @override
  String tempWatchSoakDoneMsgBed(String bed, int minutes) {
    return 'Estabilización completa: cama $bed · mantenida $minutes min';
  }

  @override
  String tempWatchAtTempMsg(String bed, String chamber) {
    return 'A temperatura: cama $bed · cámara $chamber';
  }

  @override
  String tempWatchAtTempMsgBed(String bed) {
    return 'A temperatura: cama $bed';
  }

  @override
  String tempWatchCoolMsg(
      String bed, String chamber, String file, String mins) {
    return 'Listo para retirar: cama $bed · cámara $chamber · $file enfriado en $mins min';
  }

  @override
  String tempWatchCoolMsgBed(String bed, String file, String mins) {
    return 'Listo para retirar: cama $bed · $file enfriado en $mins min';
  }

  @override
  String tileSoaking(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'faltan $minutes min',
      one: 'falta 1 min',
    );
    return '$_temp0';
  }

  @override
  String get tileWaitingTemp => 'Esperando la temp.';

  @override
  String get tileCoolArmed => 'Aviso de enfriamiento activado';

  @override
  String get tileWatchCancelTitle => '¿Cancelar?';

  @override
  String tileWatchCancelSoak(String file) {
    return 'La estabilización se detiene y $file no empezará.';
  }

  @override
  String get tileWatchCancelWait =>
      'No se te avisará cuando se alcancen las temperaturas.';

  @override
  String get tileWatchCancelCool =>
      'No se te avisará cuando la impresora se haya enfriado.';

  @override
  String get tileWatchCancelAction => 'Cancelar';

  @override
  String get tileWatchKeep => 'Mantener';

  @override
  String get dashboardSingleMode => 'Panel de una impresora';

  @override
  String get dashboardSingleModeOn =>
      'Una impresora cada vez, a pantalla completa';

  @override
  String get dashboardSingleModeOff =>
      'Desactivado: se muestra el panel de varias impresoras';

  @override
  String get dashboardStyleTitle => '¿Una impresora o varias?';

  @override
  String get dashboardStyleBody =>
      'Elige el panel que mejor se adapte a tu forma de imprimir.';

  @override
  String get dashboardStyleSingleTitle => 'Solo una impresora';

  @override
  String get dashboardStyleSingleBody =>
      'Panel de una impresora: una impresora a pantalla completa con su cámara, controles y posición X Y Z.';

  @override
  String get dashboardStyleMultiTitle => 'Varias impresoras';

  @override
  String get dashboardStyleMultiBody =>
      'Panel de varias impresoras: todas tus impresoras juntas en mosaicos.';

  @override
  String get singlePreviousPrinter => 'Impresora anterior';

  @override
  String get singleNextPrinter => 'Impresora siguiente';

  @override
  String singlePrinterPosition(int index, int count) {
    return '$index de $count';
  }

  @override
  String get singleChoosePrinter => 'Elige una impresora';

  @override
  String singleLayer(int current, int total) {
    return 'Capa $current / $total';
  }

  @override
  String get singlePosition => 'Posición';

  @override
  String get singleMove => 'Mover';

  @override
  String get singlePrintFiles => 'Archivos de impresión';

  @override
  String get singleWebInterface => 'Interfaz web';

  @override
  String get widgetNoData =>
      'Activa las notificaciones de impresión en Moongate para alimentar este widget';

  @override
  String get widgetNoPrinters => 'Aún no hay impresoras emparejadas';

  @override
  String widgetUpdatedAt(String n) {
    return 'Actualizado $n';
  }

  @override
  String get widgetPoweredOff => 'Apagada';

  @override
  String get widgetStatus => 'Estado';

  @override
  String get announcementTagNews => 'Novedades';

  @override
  String get announcementTagImportant => 'Importante';
}
