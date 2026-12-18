// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get iconColourTitle => 'Couleur des icônes';

  @override
  String get iconColourFollowTheme => 'Suivre le thème';

  @override
  String get updateDownloading => 'Téléchargement de la mise à jour…';

  @override
  String get updateOpeningInstaller => 'Ouverture de l\'installateur…';

  @override
  String get updateFailed =>
      'Impossible de terminer la mise à jour automatiquement.';

  @override
  String get updateOpenInBrowser => 'Ouvrir dans le navigateur';

  @override
  String get lightingTitle => 'Éclairage';

  @override
  String get lightingMenuSubtitle =>
      'Contrôlez l\'éclairage de vos imprimantes depuis le tableau de bord';

  @override
  String get lightingBanner =>
      'Choisissez les imprimantes dont vous pouvez contrôler l\'éclairage. Pour chacune, activez-la et définissez soit une paire de macros Marche + Arrêt, soit une seule macro Bascule. Vous pouvez aussi choisir une source d\'état pour que l\'ampoule indique l\'état réel.';

  @override
  String get lightingNoPrinters =>
      'Aucune imprimante à configurer pour l\'instant.';

  @override
  String get lightingShowOnTile => 'Afficher sur la tuile';

  @override
  String get lightingNeedMacro =>
      'Définissez une paire Marche + Arrêt ou une macro Bascule pour activer.';

  @override
  String get lightingLoadFailed =>
      'Impossible de charger les macros de cette imprimante (peut-être hors ligne). Saisissez les noms manuellement ci-dessous.';

  @override
  String get lightingOnMacro => 'Macro Lumière ON';

  @override
  String get lightingOffMacro => 'Macro Lumière OFF';

  @override
  String get lightingToggleMacro => 'Macro Bascule';

  @override
  String get lightingToggleSection => 'Facultatif - méthode bascule';

  @override
  String get lightingStatusSource => 'Source d\'état de la lumière';

  @override
  String get lightingStatusSourceHelp =>
      'Facultatif. Un objet Klipper (ex. output_pin caselight) dont la valeur indique à Moongate si la lumière est allumée. Laissez vide pour suivre vos appuis à la place.';

  @override
  String get lightingStatusHint => 'Exemple : output_pin caselight';

  @override
  String get lightingNotSet => 'Non défini';

  @override
  String get lightingPickMacro => 'Sélectionner une macro';

  @override
  String get lightingPickStatusSource => 'Sélectionner une source d\'état';

  @override
  String get lightingManualHint => 'Tapez pour filtrer ou saisissez un nom';

  @override
  String get lightingNoMatch => 'Aucune correspondance';

  @override
  String get lightingClear => 'Effacer';

  @override
  String get lightTurnOn => 'Allumer la lumière';

  @override
  String get lightTurnOff => 'Éteindre la lumière';

  @override
  String get lightToggleFailed => 'Imprimante injoignable';

  @override
  String get powerTurnOn => 'Allumer';

  @override
  String get powerTurnOff => 'Éteindre';

  @override
  String powerConfirmOn(String name) {
    return 'Allumer $name ?';
  }

  @override
  String powerConfirmOff(String name) {
    return 'Éteindre $name ?';
  }

  @override
  String get powerToggleFailed => 'Impossible de changer l\'alimentation';

  @override
  String get powerLockedWhilePrinting =>
      'Extinction impossible pendant l\'impression';

  @override
  String get globalPowerButtonTitle => 'Bouton d\'alimentation global';

  @override
  String get globalPowerButtonSubtitle =>
      'Un bouton dans la barre supérieure pour allumer ou éteindre tout votre parc';

  @override
  String get globalPowerTooltip => 'Alimenter toutes les imprimantes';

  @override
  String get globalPowerSheetTitle => 'Alimenter toutes les imprimantes';

  @override
  String get globalPowerOnAll => 'Tout allumer';

  @override
  String get globalPowerSlideOff => 'glisser pour tout éteindre';

  @override
  String get globalPowerConfirmOnTitle => 'Allumer toutes les imprimantes ?';

  @override
  String get globalPowerConfirmOnBody =>
      'Cela allume chaque machine que nous pouvons joindre.';

  @override
  String get globalPowerPrintingNote =>
      'Les imprimantes en cours d\'impression restent allumées';

  @override
  String get globalPowerStateWillSwitchOff => 'sera éteinte';

  @override
  String get globalPowerStateKeptPrinting => 'en impression, laissée allumée';

  @override
  String get globalPowerStateOffline => 'hors ligne, ignorée';

  @override
  String get globalPowerStateOnOff => 'marche / arrêt';

  @override
  String get globalPowerStateOffOnly => 'arrêt seul';

  @override
  String get globalPowerStateOnOnly => 'marche seule';

  @override
  String get globalPowerStateToggleOnly => 'bascule seule';

  @override
  String get globalPowerNothing =>
      'Aucune machine n\'a encore de contrôle d\'alimentation configuré';

  @override
  String globalPowerResultOn(int count, int total) {
    return '$count imprimantes sur $total allumées';
  }

  @override
  String globalPowerResultOff(int count, int total) {
    return '$count imprimantes sur $total éteintes';
  }

  @override
  String get powerScreenTitle => 'Interrupteur d\'alimentation avancé';

  @override
  String get powerScreenBanner =>
      'Pour les imprimantes dont l\'alimentation est une macro Klipper plutôt qu\'un périphérique d\'alimentation Moonraker. Activez-le et définissez une macro Arrêt (le cas courant), une macro Marche, les deux, ou une seule bascule. Le bouton d\'alimentation de la tuile utilise l\'une d\'elles.';

  @override
  String get powerUseSwitch => 'Utiliser des macros';

  @override
  String get powerNeedMacro =>
      'Définissez au moins une macro : une macro Arrêt (ou Marche), ou une bascule.';

  @override
  String get powerOnMacro => 'Macro de mise sous tension';

  @override
  String get powerOffMacro => 'Macro de mise hors tension';

  @override
  String get powerToggleSection => 'Ou une seule macro de bascule';

  @override
  String get powerToggleMacro => 'Macro de bascule d\'alimentation';

  @override
  String get powerToggleBulkNote =>
      'Une bascule actionne le bouton d\'alimentation de la tuile. Pour Alimenter toutes les imprimantes, définissez une macro Marche et/ou Arrêt.';

  @override
  String get powerMenuTitle => 'Interrupteur d\'alimentation avancé';

  @override
  String get powerMenuSubtitle =>
      'Contrôler l\'alimentation de l\'imprimante avec une macro';

  @override
  String get powerMacroTooltip => 'Alimentation';

  @override
  String powerMacroToggleConfirm(String name) {
    return 'Basculer l\'alimentation de $name ?';
  }

  @override
  String powerMacroChooseTitle(String name) {
    return 'Commander l\'alimentation de $name';
  }

  @override
  String lightChooseTitle(String name) {
    return 'Commander la lumière de $name';
  }

  @override
  String get tileOpacityTitle => 'Opacité des tuiles';

  @override
  String get tileOpacityDesc =>
      'Niveau de transparence des tuiles (0-100), pour laisser apparaître un arrière-plan. Le flux caméra reste opaque.';

  @override
  String get dashboardShowWebcams => 'Webcams';

  @override
  String get dashboardShowWebcamsSubtitle =>
      'Afficher ou masquer la webcam de chaque imprimante';

  @override
  String get updateNotesUnavailable =>
      'Impossible de charger les nouveautés - vérifiez votre connexion, ou consultez-les sur GitHub.';

  @override
  String get updateViewOnGithub => 'Voir sur GitHub';

  @override
  String get cameraConfigTooltip => 'Définir l\'URL de la caméra';

  @override
  String get cameraConfigTitle => 'Caméra personnalisée';

  @override
  String get cameraConfigDescription =>
      'Affichez une caméra qui n\'est pas connectée à Klipper - par exemple un ancien téléphone utilisé comme webcam. Saisissez l\'adresse indiquée dans les paramètres webcam de Mainsail.';

  @override
  String get cameraConfigUrlLabel => 'URL de la caméra';

  @override
  String get cameraConfigRemoteNote =>
      'Fonctionne en Wi-Fi et à distance via votre imprimante. À distance, seules les caméras de votre réseau domestique (adresses privées) sont accessibles.';

  @override
  String get cameraConfigInvalid =>
      'Saisissez une adresse complète, p. ex. http://192.168.0.107:8080/video';

  @override
  String get cameraConfigUseDefault => 'Utiliser la caméra Klipper';

  @override
  String get cameraConfigApply => 'Appliquer';

  @override
  String get dashboardShowCameraIcons => 'Icônes de config caméra';

  @override
  String get dashboardShowCameraIconsSubtitle =>
      'Afficher l\'engrenage sur chaque caméra pour définir une URL personnalisée';

  @override
  String get appTitle => 'Moongate';

  @override
  String get languagePickerTitle => 'Choisissez votre langue';

  @override
  String get languagePickerSubtitle =>
      'Vous pouvez la modifier à tout moment depuis le menu.';

  @override
  String get languagePickerContinue => 'Continuer';

  @override
  String get menuLanguage => 'Langue';

  @override
  String get languageSystemDefault => 'Langue du système';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonShowKeyboard => 'Afficher le clavier';

  @override
  String get dashboardSignInRetrying =>
      'Reconnexion au cloud - la connexion est occupée, nouvelle tentative. Vos imprimantes reviendront automatiquement.';

  @override
  String get dashboardIdentityLost =>
      'Moongate a perdu son compte cloud, les imprimantes appairées auparavant apparaissent donc hors ligne. Sur chaque imprimante, lancez MOONGATE_RESET_OWNER dans la console, puis appairez-la à nouveau avec le bouton +.';

  @override
  String get dashboardIdentityLostDismiss => 'Compris';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEnable => 'Activer';

  @override
  String get commonDisable => 'Désactiver';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsRemoveAllTitle =>
      'Retirer toutes les imprimantes de cet appareil';

  @override
  String get settingsRemoveAllSubtitle =>
      'Vide le cache local des imprimantes. Votre compte Supabase est conservé pour que le réappairage se fasse sans difficulté.';

  @override
  String get settingsRemoveAllConfirmTitle =>
      'Retirer toutes les imprimantes ?';

  @override
  String get settingsRemoveAllConfirmBody =>
      'Toutes les imprimantes appairées seront retirées de cet appareil. Vous pourrez les rajouter en exécutant MOONGATE_PAIR sur l\'imprimante.';

  @override
  String get settingsRemoveAllConfirmAction => 'Tout retirer';

  @override
  String get dashboardAddPrinter => 'Ajouter une imprimante';

  @override
  String get dashboardRemovePrinter => 'Retirer une imprimante';

  @override
  String get dashboardMenuTooltip => 'Menu';

  @override
  String get dashboardRemovePrinterTitle => 'Retirer l\'imprimante ?';

  @override
  String dashboardRemovePrinterBody(String name) {
    return 'Retirer « $name » de Moongate ?';
  }

  @override
  String get dashboardRemoveSupabaseUnreachable =>
      'Retirée localement, mais Supabase est injoignable. Exécutez MOONGATE_RESET_OWNER sur le Pi si le réappairage échoue.';

  @override
  String get dashboardBackUpConfig => 'Sauvegarder la config';

  @override
  String get dashboardBackUpConfigSubtitle =>
      'Enregistrer dans un fichier avant de réinstaller';

  @override
  String get dashboardRestoreConfig => 'Restaurer la config';

  @override
  String get dashboardRestoreConfigSubtitle =>
      'Charger depuis un fichier de sauvegarde';

  @override
  String get dashboardThemeHeading => 'Thème';

  @override
  String get dashboardThemeSystem => 'Couleurs du téléphone';

  @override
  String get dashboardThemeDark => 'Sombre';

  @override
  String get dashboardThemeLight => 'Clair';

  @override
  String get dashboardThemeCustom => 'Personnalisé';

  @override
  String get dashboardFontHeading => 'Police';

  @override
  String get fontStandard => 'Par défaut';

  @override
  String get fontRounded => 'Arrondie';

  @override
  String get fontSerif => 'Serif';

  @override
  String get fontReadable => 'Haute lisibilité';

  @override
  String get dashboardCustomiseColours => 'Personnaliser les couleurs';

  @override
  String get dashboardCustomiseColoursSubtitle =>
      'Modifier les cinq emplacements du thème - HEX ou palette';

  @override
  String get dashboardFontSizeHeading => 'Taille d\'affichage';

  @override
  String get dashboardLayoutHeading => 'Disposition du tableau de bord';

  @override
  String dashboardColumnCount(int count) {
    return '$count col.';
  }

  @override
  String get dashboardRotateWithDevice => 'Pivoter avec l\'appareil';

  @override
  String get dashboardRotateWithDeviceSubtitle =>
      'Déverrouille l\'orientation paysage';

  @override
  String get dashboardAutoArrange => 'Trier automatiquement par état';

  @override
  String get dashboardAutoArrangeSubtitle =>
      'Trie les tuiles par activité. Désactivez pour glisser les tuiles dans votre ordre.';

  @override
  String get dashboardShowButtons => 'Afficher les boutons du tableau de bord';

  @override
  String get dashboardShowButtonsSubtitle =>
      'Affiche les boutons d\'ajout et de réorganisation en bas. Ajoutez des imprimantes depuis le menu lorsqu\'ils sont masqués.';

  @override
  String get dashboardShowEta => 'Afficher le temps restant';

  @override
  String get dashboardShowEtaSubtitle =>
      'Les tuiles en cours d\'impression affichent le temps restant à côté des températures.';

  @override
  String get dashboardEtaFormatRemaining => 'Temps restant';

  @override
  String get dashboardEtaFormatFinish => 'Heure de fin';

  @override
  String get dashboardReorderHint =>
      'Maintenez et glissez une tuile pour réorganiser';

  @override
  String get dashboardReorderStart => 'Réorganiser';

  @override
  String get dashboardReorderDone => 'Terminé';

  @override
  String get dashboardCameraFeedHeading => 'Flux caméra du tableau de bord';

  @override
  String get dashboardCameraFeedSubtitle =>
      'Fréquence de rafraîchissement de la caméra sur les tuiles. Une fréquence plus basse consomme beaucoup moins de données.';

  @override
  String get cameraFeedsMenuTitle => 'Flux caméra du tableau de bord';

  @override
  String get cameraFeedsMenuSubtitle => 'Débits des flux local et tunnel';

  @override
  String get cameraFeedsIntro =>
      'Fréquence de rafraîchissement de la caméra de chaque tuile. Moongate utilise le débit Local tant que vous êtes en Wi-Fi (même hors de chez vous) et le débit Tunnel en données mobiles - un flux rapide en Wi-Fi et plus léger en cellulaire pour économiser les données.';

  @override
  String get cameraFeedsLocalRate => 'Débit du flux local';

  @override
  String get cameraFeedsTunnelRate => 'Débit du flux tunnel';

  @override
  String get dashboardAboutHeading => 'À propos';

  @override
  String get dashboardWhatsNew => 'Nouveautés';

  @override
  String get dashboardWhatsNewSubtitle =>
      'Les changements récents en un coup d\'œil';

  @override
  String get dashboardHowPairingWorks => 'Comment fonctionne l\'appairage';

  @override
  String get dashboardHowPairingWorksSubtitle =>
      'Appairage, réinstallation et restauration';

  @override
  String get dashboardReportProblem => 'Signaler un problème';

  @override
  String get dashboardReportProblemSubtitle =>
      'Envoyer un rapport de bug ou un retour';

  @override
  String get dashboardAppLock => 'Verrouillage de l\'app';

  @override
  String get dashboardAppLockOn =>
      'Activé - déverrouillage requis au lancement';

  @override
  String get dashboardAppLockOff => 'Désactivé';

  @override
  String get dashboardBuyMeCoffee => 'Offrez-moi un café';

  @override
  String get dashboardBuyMeCoffeeSubtitle =>
      'Soutenez le développeur via PayPal';

  @override
  String get dashboardDeleteData => 'Supprimer mes données';

  @override
  String get dashboardDeleteDataSubtitle =>
      'Effacer votre compte et vos imprimantes du cloud';

  @override
  String get deleteDataConfirmTitle => 'Supprimer mes données ?';

  @override
  String get deleteDataConfirmBody =>
      'Cela supprime définitivement votre compte anonyme et retire vos imprimantes et vos réglages de notifications du cloud. Vos imprimantes devront être appairées à nouveau. Cette action est irréversible.';

  @override
  String get deleteDataDone => 'Vos données ont été supprimées';

  @override
  String get deleteDataError =>
      'Impossible de supprimer vos données. Veuillez réessayer.';

  @override
  String get donationPromptTitle => 'Vous aimez Moongate ?';

  @override
  String get donationPromptBody =>
      'Moongate est un projet perso gratuit que je développe sur mon temps libre. S\'il vous est utile, un petit pourboire aide à le faire vivre - sans pression, et je ne le redemanderai pas.';

  @override
  String get donationPromptLater => 'Plus tard';

  @override
  String get dashboardSettings => 'Paramètres';

  @override
  String dashboardVersion(String version) {
    return 'Moongate v$version';
  }

  @override
  String get dashboardSaveBackupDialogTitle =>
      'Enregistrer la sauvegarde Moongate';

  @override
  String get dashboardBackupFailed =>
      'Échec de la sauvegarde - impossible d\'enregistrer le fichier.';

  @override
  String dashboardBackupSuccess(int count) {
    return '$count imprimante(s) sauvegardée(s). Ce fichier permet de les restaurer sur une nouvelle installation - gardez-le confidentiel.';
  }

  @override
  String dashboardBackupSuccessListOnly(int count) {
    return '$count imprimante(s) sauvegardée(s) (liste uniquement - le cloud était injoignable pour générer un code de restauration).';
  }

  @override
  String get dashboardInvalidBackupFile =>
      'Fichier de sauvegarde non valide - veuillez choisir un fichier de config Moongate.';

  @override
  String dashboardRestoreReconnected(int added, int count) {
    return '$added imprimante(s) restaurée(s) - $count reconnectée(s) et bientôt en ligne.';
  }

  @override
  String dashboardRestoreNoneReconnected(int added) {
    return '$added imprimante(s) restaurée(s), mais aucune reconnectée - le code de restauration de la sauvegarde ne correspond à aucune imprimante (il provient peut-être d\'une ancienne sauvegarde, ou a déjà été utilisé). Réappairez-les pour les remettre en ligne.';
  }

  @override
  String dashboardRestoreListOnly(int added) {
    return '$added imprimante(s) restaurée(s) (liste uniquement). Réappairez chaque imprimante pour la remettre en ligne.';
  }

  @override
  String get dashboardRestoreApplied =>
      'Tableau de bord restauré pour correspondre à votre sauvegarde.';

  @override
  String get dashboardRestoreExtrasTitle =>
      'Conserver vos imprimantes actuelles ?';

  @override
  String dashboardRestoreExtrasBody(String names) {
    return 'Ces imprimantes sont sur ce tableau de bord mais pas dans la sauvegarde : $names. Vous pouvez les conserver aux côtés des imprimantes restaurées, ou les retirer pour que le tableau de bord corresponde exactement à la sauvegarde. Les imprimantes retirées restent appairées - vous pourrez les rajouter ou les restaurer plus tard.';
  }

  @override
  String get dashboardRestoreExtrasKeep => 'Les conserver';

  @override
  String get dashboardRestoreExtrasRemove => 'Les retirer';

  @override
  String get dashboardRemoveSheetTitle => 'Retirer une imprimante';

  @override
  String dashboardPrinterIdShort(String id) {
    return 'id $id…';
  }

  @override
  String get dashboardPairingHelpPluginTitle =>
      'D\'abord : installez le plugin Pi';

  @override
  String get dashboardPairingHelpPluginBody =>
      'Moongate nécessite que son plugin soit en cours d\'exécution sur votre imprimante Klipper avant l\'association. Après l\'installation, lancez la macro MOONGATE_PAIR (ou saisissez-la dans la console Mainsail/Fluidd) pour obtenir un code d\'association ou une URL pour l\'association par QR code.';

  @override
  String get dashboardPairingHelpPluginAction =>
      'Ouvrir le guide de démarrage rapide';

  @override
  String get pluginUpdateTooltip => 'Mise à jour du plugin disponible';

  @override
  String get pluginUpdateTitle => 'Mise à jour du plugin disponible';

  @override
  String pluginUpdateBody(String current, String latest) {
    return 'Cette imprimante utilise le plugin Moongate $current. La version $latest est disponible.';
  }

  @override
  String get pluginUpdateVersionUnknown => 'une ancienne version';

  @override
  String get pluginUpdateNow => 'Mettre à jour';

  @override
  String get pluginUpdateManual =>
      'Cette version du plugin ne peut pas encore être mise à jour depuis l\'app. Sur l\'interface web de l\'imprimante : Mainsail (ou Fluidd) → Software Updates → Moongate → Update.';

  @override
  String get pluginUpdateManualCopy =>
      'Ce plugin a été installé à la main, l\'imprimante ne peut donc pas le mettre à jour elle-même. Mettez-le à jour comme il a été installé : copiez le nouveau fichier du plugin par-dessus l\'ancien, puis redémarrez Moonraker.';

  @override
  String get pluginUpdateBusyPrinting =>
      'Cette imprimante est en cours d\'impression. Mettez à jour une fois l\'impression terminée.';

  @override
  String get pluginUpdateStarted =>
      'Mise à jour lancée. Elle s\'exécute en arrière-plan sur l\'imprimante - l\'icône disparaît une fois terminée (environ une minute).';

  @override
  String get pluginUpdateFailed =>
      'Impossible de lancer la mise à jour. Utilisez l\'interface web de l\'imprimante : Software Updates → Moongate → Update.';

  @override
  String get dashboardPairingHelpPairOnceTitle => 'Appairer une seule fois';

  @override
  String get dashboardPairingHelpPairOnceBody =>
      'Scannez le QR (ou saisissez le code GATE) pour ajouter une imprimante - ce lien est enregistré dans cette app.';

  @override
  String get dashboardPairingHelpUpdatesTitle =>
      'Les mises à jour conservent vos imprimantes';

  @override
  String get dashboardPairingHelpUpdatesBody =>
      'Mettre à jour Moongate ne nécessite jamais de réappairage.';

  @override
  String get dashboardPairingHelpReinstallTitle =>
      'Réinstallation ou nouveau téléphone ?';

  @override
  String get dashboardPairingHelpReinstallBody =>
      'Sauvegardez d\'abord (Menu → Sauvegarder la config), puis Restaurer remet vos imprimantes en ligne - sans réappairage.';

  @override
  String get dashboardPairingHelpNoBackupTitle => 'Pas de sauvegarde ?';

  @override
  String get dashboardPairingHelpNoBackupBody =>
      'Exécutez MOONGATE_RESET_OWNER dans la console de l\'imprimante, puis appairez à nouveau.';

  @override
  String get dashboardDontShowAgain => 'Ne plus afficher';

  @override
  String dashboardUpdateAvailable(String version) {
    return 'Mise à jour disponible - v$version';
  }

  @override
  String get dashboardUpdateLater => 'Plus tard';

  @override
  String get dashboardUpdate => 'Mettre à jour';

  @override
  String get dashboardEmptyTitle => 'Aucune imprimante ajoutée';

  @override
  String get dashboardEmptyBody =>
      'Touchez le bouton ci-dessous pour appairer votre première imprimante.';

  @override
  String get pairingTitle => 'Ajouter une imprimante';

  @override
  String get pairingIntro =>
      'Exécutez MOONGATE_PAIR dans votre console Klipper - scannez le QR ou saisissez le code GATE affiché dans la console.';

  @override
  String get pairingNameLabel => 'Nom de l\'imprimante';

  @override
  String get pairingNameHint => 'ex. Voron 2.4';

  @override
  String get pairingScanButton => 'Scanner le QR code';

  @override
  String get pairingScanRecommended => 'Recommandé - connexion instantanée';

  @override
  String get pairingOr => 'OU';

  @override
  String get pairingGateCodeLabel => 'Code GATE';

  @override
  String get pairingGateCodeHint =>
      'Saisissez le code à 8 chiffres affiché dans votre console Klipper.';

  @override
  String get pairingGateCodeValid => 'Le code semble valide ✓';

  @override
  String get pairingGateCodeWarning =>
      'Méthode alternative. Sans le QR, l\'imprimante peut mettre jusqu\'à une minute environ à se connecter - elle attend l\'établissement du tunnel sécurisé. Scannez le QR code ci-dessus pour une connexion instantanée.';

  @override
  String get pairingCameraPermissionNeeded => 'Autorisation caméra requise';

  @override
  String get pairingCameraUnavailable => 'Caméra indisponible';

  @override
  String get pairingCancelScan => 'Annuler le scan';

  @override
  String pairingQrScanned(String code) {
    return 'QR scanné - code $code';
  }

  @override
  String get pairingRescan => 'Rescanner';

  @override
  String get pairingAdvancedTitle =>
      'Avancé - imprimante sur un réseau personnalisé ?';

  @override
  String get pairingAdvancedBody =>
      'La plupart des utilisateurs peuvent laisser ce champ vide. Si votre imprimante est derrière un reverse proxy (Traefik, Caddy, NPM) ou dans Docker, saisissez l\'adresse que vous utilisez pour ouvrir sa page web (Mainsail / Fluidd) dans un navigateur.';

  @override
  String get pairingAddressLabel => 'Adresse de l\'imprimante';

  @override
  String get pairingAddressHint => '192.168.1.50:7125';

  @override
  String get pairingPairButton => 'Appairer l\'imprimante';

  @override
  String get pairingModeCloud => 'Cloud Moongate';

  @override
  String get pairingModeDirect => 'Direct (LAN/VPN)';

  @override
  String get pairingDirectIntro =>
      'Se connecte directement à l\'imprimante via votre réseau ou votre propre VPN - pas de compte cloud, fonctionne hors ligne. L\'imprimante doit être installée en mode LAN uniquement.';

  @override
  String get pairingDirectScanHint =>
      'Scannez le QR de MOONGATE_PAIR ou saisissez l\'adresse ci-dessous';

  @override
  String get pairingDirectAddressHelper =>
      'L\'adresse que vous utilisez pour Mainsail / Fluidd sur votre réseau';

  @override
  String get pairingAddButton => 'Ajouter l\'imprimante';

  @override
  String pairingLanScanned(String url) {
    return 'Imprimante LAN scannée - $url';
  }

  @override
  String pairingNameHintCycled(String name) {
    return 'ex. $name';
  }

  @override
  String get pairingNameHintExamples =>
      'Voron 2.4|RatRig 300|Wilma|2.4 V3309|Printy McPrintface';

  @override
  String get pairingErrorNoName =>
      'Donnez d\'abord un nom à votre imprimante - c\'est ainsi que vous la repérerez sur le tableau de bord.';

  @override
  String get pairingDirectCaveatsTitle => 'Limites du mode direct';

  @override
  String get pairingDirectCaveats =>
      '• Les notifications d\'impression ne fonctionneront pas\n• Hors de chez vous, l\'app ne se connecte que via votre propre VPN\n• Le réseau de votre téléphone (ou le sous-réseau VPN) doit figurer dans trusted_clients de Moonraker\n• Donnez à l\'imprimante une adresse fixe (réservation DHCP) - l\'app la mémorise';

  @override
  String get pairingErrorNoAddress =>
      'Saisissez l\'adresse de l\'imprimante ou scannez son code QR.';

  @override
  String get pairingRestoreHint =>
      'Réinstallation ? Restaurez vos imprimantes enregistrées depuis un fichier de sauvegarde. Vous devrez tout de même réappairer chacune pour la remettre en ligne.';

  @override
  String get pairingImportButton => 'Importer la config depuis un fichier';

  @override
  String get pairingReportButton =>
      'Problème d\'appairage ? Envoyer un rapport';

  @override
  String get pairingCameraPermissionTitle => 'Autorisation caméra requise';

  @override
  String get pairingCameraPermissionBody =>
      'Moongate a besoin d\'accéder à la caméra pour scanner les QR codes.\n\nOuvrez Paramètres → Applications → Moongate → Autorisations et activez Caméra, puis revenez et réessayez.';

  @override
  String get pairingOpenSettings => 'Ouvrir les paramètres';

  @override
  String get pairingErrorNotMoongateQr =>
      'Ce n\'est pas un QR code Moongate. Exécutez MOONGATE_PAIR sur l\'imprimante pour en générer un.';

  @override
  String get pairingErrorOldQr =>
      'Ce QR code provient d\'une ancienne version de Moongate. Mettez d\'abord le Pi à jour vers la v0.3.0.';

  @override
  String get pairingErrorNoCode =>
      'Scannez le QR code, ou saisissez le code GATE depuis la console de l\'imprimante.';

  @override
  String get pairingErrorBadAddress =>
      'Cette adresse d\'imprimante semble incorrecte - essayez par ex. 192.168.1.50:7125';

  @override
  String pairingErrorFailed(String error) {
    return 'Échec de l\'appairage : $error';
  }

  @override
  String get pairingImportInvalidFile =>
      'Fichier de sauvegarde non valide - veuillez choisir un fichier de config Moongate.';

  @override
  String get pairingImportNoNewPrinters =>
      'Aucune nouvelle imprimante trouvée dans ce fichier.';

  @override
  String pairingImportRestoredReconnected(int count, int reconnected) {
    return '$count imprimante(s) restaurée(s) - $reconnected reconnectée(s), bientôt en ligne.';
  }

  @override
  String pairingImportRestoredRepair(int count) {
    return '$count imprimante(s) restaurée(s) - réappairez chaque Pi pour le remettre en ligne.';
  }

  @override
  String get customThemeTitle => 'Thème personnalisé';

  @override
  String get customThemeResetTooltip => 'Réinitialiser aux valeurs par défaut';

  @override
  String get customThemeResetConfirmTitle =>
      'Réinitialiser le thème personnalisé ?';

  @override
  String get customThemeResetConfirmBody =>
      'Les cinq emplacements de couleur seront rétablis à la palette violet sur fond sombre par défaut.';

  @override
  String get customThemeReset => 'Réinitialiser';

  @override
  String get customThemePreview => 'Aperçu';

  @override
  String get customThemeAccent => 'Accent';

  @override
  String get customThemeAccentDesc =>
      'Boutons, FAB, barres de progression, liens';

  @override
  String get customThemeBackground => 'Arrière-plan des pages';

  @override
  String get customThemeBackgroundDesc => 'Derrière chaque écran';

  @override
  String get customThemeSurface => 'Cartes et tuiles';

  @override
  String get customThemeSurfaceDesc =>
      'Tuiles du tableau de bord, feuilles, menu latéral';

  @override
  String get customThemeText => 'Texte';

  @override
  String get customThemeTextDesc =>
      'Texte du corps et des titres sur les surfaces';

  @override
  String get customThemeError => 'Erreur / Arrêt';

  @override
  String get customThemeErrorDesc =>
      'Actions destructrices, superpositions d\'erreur';

  @override
  String get customThemeEstop => 'Bouton d\'arrêt d\'urgence';

  @override
  String get customThemeEstopDesc => 'Anneau et icône de l\'arrêt d\'urgence';

  @override
  String get customThemePresets => 'Préréglages';

  @override
  String get customThemeInvalidHex => 'Couleur hexadécimale non valide';

  @override
  String get customThemeSamplePrinter => 'Imprimante d\'exemple';

  @override
  String get customThemePrinting => 'Impression';

  @override
  String get tilePauseFailed =>
      'Imprimante injoignable - échec de la mise en pause';

  @override
  String get tileResumeFailed => 'Imprimante injoignable - échec de la reprise';

  @override
  String get tileStopAgainToCancel =>
      'Appuyez à nouveau sur STOP pour annuler l\'impression';

  @override
  String get tileLocal => 'Local';

  @override
  String get tileTunnel => 'Tunnel';

  @override
  String get tilePrinting => 'Impression';

  @override
  String get tilePaused => 'En pause';

  @override
  String get tileResume => 'Reprendre';

  @override
  String get tilePause => 'Pause';

  @override
  String get tileConfirmStop => 'Confirmer l\'arrêt';

  @override
  String get tileStopPrint => 'Arrêter l\'impression';

  @override
  String get tileFirmwareRestart => 'Redémarrage du firmware';

  @override
  String get tileEmergencyStop => 'Arrêt d\'urgence · appuyer deux fois';

  @override
  String get tileEmergencyStopFailed =>
      'Imprimante injoignable - échec de l\'arrêt d\'urgence';

  @override
  String get tilePrintComplete => 'Impression terminée';

  @override
  String get tilePrintCancelled => 'Impression annulée';

  @override
  String get tilePrinterError => 'Erreur de l\'imprimante';

  @override
  String get tileKlipperStarting => 'Démarrage de Klipper';

  @override
  String get tileReady => 'Prête';

  @override
  String get tileOffline => 'Hors ligne';

  @override
  String get tileStartingUp => 'Démarrage…';

  @override
  String get tileConnected => 'Connectée';

  @override
  String get tileConnecting => 'Connexion…';

  @override
  String get tilePrinterUnreachable => 'Imprimante injoignable';

  @override
  String get tileWaitingForHeartbeat => 'En attente du premier signal';

  @override
  String get tilePrinterIdle => 'Imprimante inactive';

  @override
  String get tileReachingPrinter => 'Connexion à l\'imprimante';

  @override
  String get tileRemoteReady => 'Accès distant prêt';

  @override
  String get tileRemoteConnecting => 'Connexion distante…';

  @override
  String get tileIdle => 'Inactive';

  @override
  String get tileDone => 'Terminée';

  @override
  String get tileCancelled => 'Annulée';

  @override
  String get tileClearJobTooltip => 'Effacer et remettre en inactivité';

  @override
  String get tileClearJobFailed => 'Impossible de réinitialiser l\'imprimante';

  @override
  String get dashboardBackgroundTitle => 'Arrière-plan du tableau de bord';

  @override
  String get dashboardBackgroundNone => 'Aucun - couleur du thème';

  @override
  String get dashboardBackgroundCustom => 'Image personnalisée';

  @override
  String get dashboardBackgroundRemove => 'Supprimer l\'arrière-plan';

  @override
  String get dashboardBackgroundSet => 'Arrière-plan mis à jour';

  @override
  String get uiGuideSectionTileButtons => 'Boutons de la tuile';

  @override
  String get uiGuideFilesTitle => 'Imprimer un fichier';

  @override
  String get uiGuideFilesDesc =>
      'Parcourez les fichiers G-code stockés sur l\'imprimante et lancez-en un.';

  @override
  String get uiGuideMacrosTitle => 'Macros';

  @override
  String get uiGuideMacrosDesc =>
      'Exécutez l\'une des macros Klipper de l\'imprimante.';

  @override
  String get uiGuidePowerTitle => 'Alimentation';

  @override
  String get uiGuidePowerDesc =>
      'Allumez ou éteignez l\'imprimante, lorsqu\'elle dispose d\'un appareil d\'alimentation.';

  @override
  String get uiGuideLightingTitle => 'Éclairage';

  @override
  String get uiGuideLightingDesc =>
      'Activez/désactivez la lumière de l\'imprimante ; l\'ampoule s\'allume quand elle est active.';

  @override
  String get uiGuideCameraViewTitle => 'Caméra';

  @override
  String get uiGuideCameraViewDesc =>
      'Ouvrez la caméra en direct en plein écran.';

  @override
  String get uiGuideCameraSetupTitle => 'Configuration de la caméra';

  @override
  String get uiGuideCameraSetupDesc =>
      'Pointez une tuile vers une caméra non reliée à Klipper.';

  @override
  String get uiGuideClearJobTitle => 'Effacer une impression terminée';

  @override
  String get uiGuideClearJobDesc =>
      'Touchez le × d\'une tuile Terminée ou Annulée pour la remettre en inactivité.';

  @override
  String get tileError => 'Erreur';

  @override
  String get tileStarting => 'Démarrage';

  @override
  String get tileConnectingBadge => 'Connexion';

  @override
  String get appLockTitle => 'Verrouillage de l\'app';

  @override
  String get appLockIntro =>
      'Exiger un code PIN - et éventuellement votre empreinte ou votre visage - avant l\'ouverture de Moongate. Le verrouillage apparaît toujours lorsque l\'app est lancée à neuf.';

  @override
  String get appLockSubtitle => 'Code PIN requis pour ouvrir l\'app';

  @override
  String get appLockBiometricTitle => 'Déverrouillage biométrique';

  @override
  String get appLockBiometricSubtitle =>
      'Utiliser l\'empreinte ou le visage - le PIN reste un recours';

  @override
  String get appLockChangePin => 'Modifier le code PIN';

  @override
  String get appLockAutoLock => 'Verrouillage automatique';

  @override
  String get appLockPinUpdated => 'Code PIN mis à jour';

  @override
  String get appLockChoosePinTitle => 'Choisir un code PIN';

  @override
  String get appLockChoosePinSubtitle => 'Saisissez 4 à 6 chiffres';

  @override
  String get appLockConfirmPinTitle => 'Confirmer le code PIN';

  @override
  String get appLockPinsDontMatch => 'Les codes PIN ne correspondent pas';

  @override
  String get appLockEnterCurrentPin => 'Saisir le code PIN actuel';

  @override
  String get appLockTimeoutImmediately => 'Immédiatement';

  @override
  String get appLockTimeoutOneMinute => 'Après 1 minute';

  @override
  String get appLockTimeoutFiveMinutes => 'Après 5 minutes';

  @override
  String get appLockTimeoutFifteenMinutes => 'Après 15 minutes';

  @override
  String get appLockTimeoutColdLaunch => 'Uniquement au lancement de l\'app';

  @override
  String get lockEnterPin => 'Saisissez votre code PIN';

  @override
  String get lockSubtitle => 'Moongate est verrouillé';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Trop de tentatives. Réessayez dans $seconds s';
  }

  @override
  String get lockWrongPin => 'Code PIN incorrect';

  @override
  String get lockUseBiometrics => 'Utiliser la biométrie';

  @override
  String get lockForgotPin => 'Code PIN oublié ?';

  @override
  String get lockBiometricReason => 'Déverrouiller Moongate';

  @override
  String get lockResetTitle => 'Réinitialiser Moongate ?';

  @override
  String get lockResetBody =>
      'Cela supprime le verrouillage de l\'app et efface les imprimantes appairées de cet appareil pour repartir de zéro. Vos imprimantes ne sont pas supprimées - réappairez-les en exécutant MOONGATE_PAIR sur chacune.';

  @override
  String get lockResetConfirm => 'Réinitialiser';

  @override
  String get pinContinue => 'Continuer';

  @override
  String printerStartingUpRetry(int seconds) {
    return 'L\'imprimante démarre. Nouvelle tentative dans $seconds s…';
  }

  @override
  String printerCouldNotReach(String error) {
    return 'Imprimante injoignable : $error';
  }

  @override
  String get printerDirectModeToggle => 'Mode direct (LAN/VPN)';

  @override
  String get printerDirectModeSubtitle =>
      'Communique avec cette imprimante uniquement via votre réseau ou VPN - sans cloud. Nécessite l\'adresse de l\'imprimante, installée en mode LAN uniquement.';

  @override
  String get printerDirectModeNeedsAddress =>
      'Le mode direct nécessite l\'adresse de l\'imprimante';

  @override
  String get printerDirectModeOn =>
      'Mode direct activé - cette imprimante se connecte désormais uniquement via votre réseau';

  @override
  String get printerDirectModeOff =>
      'Mode direct désactivé - connexion cloud rétablie';

  @override
  String get printerAddressCleared => 'Adresse personnalisée effacée';

  @override
  String get printerAddressUpdated => 'Adresse de l\'imprimante mise à jour';

  @override
  String printerTunnelUnreachable(String description) {
    return 'Tunnel Cloudflare injoignable.\n$description';
  }

  @override
  String printerLinkPrinterNetworkOnly(String host) {
    return 'Ce lien se trouve sur le réseau de l\'imprimante ($host) et n\'est pas joignable d\'ici. Ouvrez-le quand vous serez sur le même réseau.';
  }

  @override
  String printerWebUiRetry(int seconds) {
    return 'L\'interface web de l\'imprimante ne répond pas encore. C\'est normal pendant environ une minute après la mise en marche. Nouvelle tentative dans $seconds s…';
  }

  @override
  String get printerLocalOnlyNoLan =>
      'L\'accès à distance est désactivé (Local uniquement) et cette imprimante n\'est pas joignable sur votre réseau.';

  @override
  String get localOnlyButtonTitle => 'Bouton local uniquement';

  @override
  String get localOnlyButtonSubtitle =>
      'Un bouton dans la barre supérieure qui coupe les connexions distantes (tunnel), pour ne connecter que les imprimantes de votre réseau';

  @override
  String get localOnlyTooltip => 'Local uniquement';

  @override
  String get localOnlySnackOn =>
      'Connexions distantes coupées - réseau local uniquement';

  @override
  String get localOnlySnackOff => 'Connexions distantes rétablies';

  @override
  String get printerEdit => 'Modifier l\'imprimante';

  @override
  String get printerLocalNetwork => 'Réseau local';

  @override
  String get printerTunnelVia => 'Tunnel via Moongate';

  @override
  String get printerCameraTooltip => 'Caméra';

  @override
  String get printerRotateTooltip => 'Pivoter l\'écran';

  @override
  String printerSwitchUiTooltip(String name) {
    return 'Passer à $name';
  }

  @override
  String get printerOpenWith => 'Ouvrir avec';

  @override
  String printerUiPort(int port) {
    return 'port $port';
  }

  @override
  String get cameraConnecting => 'Connexion à la caméra…';

  @override
  String get cameraNoCamera =>
      'Aucune caméra configurée pour cette imprimante.';

  @override
  String get cameraSwitchTooltip => 'Changer de caméra';

  @override
  String get cameraPickerTitle => 'Caméras';

  @override
  String get cameraPickerIntro =>
      'Choisissez la caméra à afficher pour cette imprimante.';

  @override
  String get cameraPickerHint =>
      'Les caméras se gèrent dans l\'interface web de l\'imprimante.';

  @override
  String get chamberPickerTitle => 'Capteur de caisson';

  @override
  String get chamberPickerIntro =>
      'Choisissez le capteur utilisé pour la température du caisson de cette imprimante.';

  @override
  String get chamberPickerAuto => 'Auto';

  @override
  String chamberPickerAutoUses(String name) {
    return 'utilise $name';
  }

  @override
  String get chamberPickerAutoNone => 'aucun capteur nommé chamber';

  @override
  String get chamberPickerSectionChamber => 'Capteurs de caisson';

  @override
  String get chamberPickerSectionOther => 'Autres capteurs';

  @override
  String get chamberPickerHint =>
      'Enregistré pour cette imprimante. Utilisé sur chaque tableau de bord, à la maison et via le tunnel, et pour les alertes de température.';

  @override
  String get chamberPickerEmpty =>
      'Aucun capteur de température signalé. Réessayez quand l\'imprimante est en ligne.';

  @override
  String get queueTitle => 'File d\'impression';

  @override
  String get queueChip => 'File';

  @override
  String get queueStateReady => 'Prête';

  @override
  String get queueStatePaused => 'En pause';

  @override
  String get queueStateLoading => 'Chargement';

  @override
  String get queueStateStarting => 'Démarrage';

  @override
  String get queueIntroReady =>
      'Le prochain travail démarre dès que l\'imprimante est libre.';

  @override
  String get queueIntroPaused =>
      'En pause. Touchez Démarrer la file pour lancer le prochain travail.';

  @override
  String get queueEmpty =>
      'Rien dans la file. Ajoutez des fichiers depuis Lancer une impression, ou touchez Ajouter des fichiers ci-dessous.';

  @override
  String get queueFailed => 'L\'imprimante n\'a pas répondu. Réessayez.';

  @override
  String get queueAddFiles => 'Ajouter des fichiers';

  @override
  String get queueStart => 'Démarrer la file';

  @override
  String get queuePause => 'Mettre la file en pause';

  @override
  String get queueClear => 'Vider la file';

  @override
  String get queueClearConfirm =>
      'Retirer tous les travaux en attente ? L\'impression en cours n\'est pas concernée.';

  @override
  String get queueMoveToFront => 'Mettre en tête';

  @override
  String get queueRemove => 'Retirer de la file';

  @override
  String get queueStartsWhenIdle => 'Démarre dès que l\'imprimante est libre';

  @override
  String get queueUpNext => 'À suivre';

  @override
  String get queueNext => 'Suivant';

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '1 en attente',
    );
    return '$_temp0';
  }

  @override
  String get queueAddTooltip => 'Ajouter à la file';

  @override
  String queueAddedToast(int count) {
    return 'Ajouté, $count en attente';
  }

  @override
  String get queueStartedToast => 'File démarrée';

  @override
  String get queuePausedToast => 'File en pause';

  @override
  String get queueMovedToast => 'Mis en tête de file';

  @override
  String get queueRemovedToast => 'Retiré de la file';

  @override
  String get queueHintManual =>
      'Cette imprimante lance un travail en attente par Démarrer, puis se met en pause. Pour parcourir toute la file sans surveillance, ajoutez [job_queue] avec automatic_transition: True dans moonraker.conf et redémarrez Moonraker.';

  @override
  String get queueHintAuto =>
      'Cette imprimante parcourt toute la file d\'elle-même.';

  @override
  String get queueModeIntro => 'Touchez un fichier pour l\'ajouter à la file.';

  @override
  String cameraFallbackName(int number) {
    return 'Caméra $number';
  }

  @override
  String get cameraHintBody =>
      'La webcam ne se charge pas ici à distance - ouvrez la caméra Moongate.';

  @override
  String get cameraHintOpen => 'Ouvrir';

  @override
  String get webcamWakingUp => 'La caméra se réveille…';

  @override
  String get webcamUnreachable => 'Caméra injoignable, vérifiez son adresse';

  @override
  String get webcamUnreachableOldPlugin =>
      'Caméra injoignable. Le plugin de l\'imprimante est obsolète, le mettre à jour peut réparer la caméra.';

  @override
  String get customCameraDownNotice => 'Caméra personnalisée injoignable';

  @override
  String get configuredCameraDownNotice => 'Caméra configurée injoignable';

  @override
  String get printerUnreachable => 'Imprimante injoignable';

  @override
  String get printerUseTunnel => 'Utiliser le tunnel';

  @override
  String get printerAddressInvalid => 'Essayez par ex. 192.168.1.50:7125';

  @override
  String get printerNameLabel => 'Nom de l\'imprimante';

  @override
  String get printerAddressLabel => 'Adresse de l\'imprimante (avancé)';

  @override
  String get printerAddressHint => '192.168.1.50:7125';

  @override
  String get printerAddressHelper =>
      'Uniquement pour les configurations reverse proxy / Docker. Laissez vide pour utiliser la découverte automatique.';

  @override
  String get feedbackTitle => 'Signaler un problème';

  @override
  String get feedbackTroublePairing => 'Problème d\'appairage ?';

  @override
  String get feedbackDescription =>
      'Dites-nous ce qui se passe. La version de votre app, votre appareil, votre réseau et les détails de l\'imprimante sont joints automatiquement pour nous aider à identifier le problème.';

  @override
  String get feedbackPairingDescription =>
      'Décrivez ce qui se passe lorsque vous essayez d\'ajouter l\'imprimante. Vos détails de réseau et de découverte sont joints automatiquement afin que nous puissions voir pourquoi la connexion échoue.';

  @override
  String get feedbackWhichPrinter => 'Quelle imprimante ? (facultatif)';

  @override
  String get feedbackGeneralOption => 'Général / non lié à une imprimante';

  @override
  String get feedbackCommentLabel => 'Qu\'est-ce qui n\'a pas fonctionné ?';

  @override
  String get feedbackCommentHint =>
      'ex. « L\'imprimante affiche Connectée / inactive mais elle est en réalité prête - elle s\'ouvre normalement quand je touche la tuile. »';

  @override
  String get feedbackContactLabel => 'E-mail ou contact (facultatif)';

  @override
  String get feedbackContactHint => 'Uniquement si vous souhaitez une réponse';

  @override
  String get feedbackSending => 'Envoi…';

  @override
  String get feedbackSend => 'Envoyer le rapport';

  @override
  String get feedbackSuccess => 'Merci - votre rapport a été envoyé.';

  @override
  String get feedbackError =>
      'Envoi impossible - vérifiez votre connexion et réessayez.';

  @override
  String get splashTagline => 'Contrôle à distance pour Klipper';

  @override
  String get uiGuideTitle => 'Guide des icônes';

  @override
  String get uiGuideMenuSubtitle =>
      'La signification des icônes du tableau de bord';

  @override
  String get uiGuideIntro =>
      'Un guide rapide des icônes que vous verrez sur le tableau de bord.';

  @override
  String get uiGuideSectionConnection => 'Connexion';

  @override
  String get uiGuideSectionTemperatures => 'Températures';

  @override
  String get uiGuideSectionControls => 'Commandes d\'impression';

  @override
  String get uiGuideSectionStatus => 'État';

  @override
  String get uiGuideSectionWebcam => 'Caméra et connexion';

  @override
  String get uiGuideLocalTitle => 'Réseau local';

  @override
  String get uiGuideLocalDesc =>
      'Connecté directement via votre Wi-Fi - le chemin le plus rapide.';

  @override
  String get uiGuideTunnelTitle => 'À distance (tunnel)';

  @override
  String get uiGuideTunnelDesc =>
      'Connecté depuis n\'importe où via le tunnel Cloudflare sécurisé.';

  @override
  String get uiGuideTunnelReadyTitle => 'Accès distant prêt';

  @override
  String get uiGuideTunnelReadyDesc =>
      'Le tunnel est actif, l\'accès distant est donc disponible.';

  @override
  String get uiGuideTunnelConnectingTitle => 'Connexion distante';

  @override
  String get uiGuideTunnelConnectingDesc =>
      'Le tunnel distant est encore en cours d\'établissement.';

  @override
  String get uiGuideHotendTitle => 'Tête chauffante / buse';

  @override
  String get uiGuideHotendDesc => 'Température actuelle de la buse.';

  @override
  String get uiGuideBedTitle => 'Plateau chauffant';

  @override
  String get uiGuideBedDesc => 'Température actuelle du plateau.';

  @override
  String get uiGuideChamberTitle => 'Caisson';

  @override
  String get uiGuideChamberDesc =>
      'Température du caisson - affichée uniquement si votre imprimante en signale une.';

  @override
  String get uiGuideResumeTitle => 'Reprendre';

  @override
  String get uiGuideResumeDesc => 'Reprendre une impression en pause.';

  @override
  String get uiGuidePauseTitle => 'Pause';

  @override
  String get uiGuidePauseDesc => 'Mettre l\'impression en cours en pause.';

  @override
  String get uiGuideStopTitle => 'Arrêter';

  @override
  String get uiGuideStopDesc =>
      'Annuler l\'impression - touchez deux fois pour confirmer.';

  @override
  String get uiGuideEstopTitle => 'Arrêt d\'urgence';

  @override
  String get uiGuideEstopDesc =>
      'Double-touchez le triangle rouge pour arrêter immédiatement l\'imprimante (Klipper M112).';

  @override
  String get uiGuideFirmwareRestartTitle => 'Redémarrage du firmware';

  @override
  String get uiGuideFirmwareRestartDesc =>
      'Redémarrer Klipper lorsque l\'imprimante est inactive ou en erreur.';

  @override
  String get uiGuideStatusReadyTitle => 'Prête / terminée';

  @override
  String get uiGuideStatusReadyDesc =>
      'L\'imprimante est inactive, ou a terminé sa dernière impression.';

  @override
  String get uiGuideStatusCancelledTitle => 'Annulée';

  @override
  String get uiGuideStatusCancelledDesc =>
      'La dernière impression a été annulée.';

  @override
  String get uiGuideStatusErrorTitle => 'Erreur';

  @override
  String get uiGuideStatusErrorDesc =>
      'Klipper a signalé une erreur - ouvrez l\'imprimante pour plus de détails.';

  @override
  String get uiGuideStatusStartingTitle => 'Démarrage';

  @override
  String get uiGuideStatusStartingDesc =>
      'Klipper démarre ; les commandes apparaissent une fois qu\'il est prêt.';

  @override
  String get uiGuideOfflineTitle => 'Hors ligne';

  @override
  String get uiGuideOfflineDesc =>
      'L\'imprimante est injoignable pour le moment.';

  @override
  String get uiGuideNoWebcamTitle => 'Pas de caméra';

  @override
  String get uiGuideNoWebcamDesc =>
      'Aucun instantané de webcam n\'est disponible pour cette imprimante.';

  @override
  String get uiGuideBack => 'Retour au tableau de bord';

  @override
  String get printNotifTitle => 'Notifications d\'impression';

  @override
  String get printNotifSubtitle =>
      'Progression et statut en direct lorsque l\'application est en arrière-plan';

  @override
  String get printNotifPermissionNeeded =>
      'Autorisez les notifications pour activer ceci.';

  @override
  String get printNotifPromptTitle =>
      'Recevoir les notifications d\'impression ?';

  @override
  String get printNotifPromptBody =>
      'Voyez le statut en direct de vos imprimantes - progression, températures et alertes au démarrage, à la fin ou en cas d\'erreur d\'une impression. Vous pouvez changer cela à tout moment dans le menu.';

  @override
  String get printNotifPromptEnable => 'Activer';

  @override
  String get printNotifPromptNotNow => 'Plus tard';

  @override
  String get printNotifWatching => 'Surveillance de vos imprimantes…';

  @override
  String get printNotifWaitingActive =>
      'En attente de la mise à jour d\'état des imprimantes';

  @override
  String get printNotifNoPrinters => 'Aucune imprimante';

  @override
  String get printNotifNoneOnline => 'Aucune imprimante en ligne';

  @override
  String get notifOnlineOnlyTitle =>
      'Afficher uniquement les appareils en ligne';

  @override
  String get notifOnlineOnlySubtitle =>
      'Masquer les machines hors ligne de la notification d\'état';

  @override
  String get notifActiveOnlyTitle =>
      'Afficher uniquement les impressions en cours';

  @override
  String get notifActiveOnlySubtitle =>
      'Masquer les imprimantes Prête ou Inactive de la notification d\'état';

  @override
  String get notifPollIntervalTitle => 'Fréquence de mise à jour';

  @override
  String get notifContentTitle => 'Contenu de la notification';

  @override
  String get notifContentSubtitle => 'Choisir et réorganiser l\'affichage';

  @override
  String get notifRosterTitle => 'Barre d\'état de toutes les imprimantes';

  @override
  String get notifRosterShownSubtitle =>
      'Affichée. Touchez pour masquer uniquement cette barre dans les paramètres de notifications de votre téléphone - les cartes d\'impression continuent d\'arriver.';

  @override
  String get notifRosterHiddenSubtitle =>
      'Masquée dans les paramètres de notifications de votre téléphone. Touchez pour l\'afficher à nouveau.';

  @override
  String get notifContentIntro =>
      'Choisissez les détails affichés sur la carte de notification de chaque impression, et faites-les glisser dans l\'ordre souhaité.';

  @override
  String get notifContentPreview => 'Aperçu';

  @override
  String get notifFieldProgress => 'Progression';

  @override
  String get notifFieldRemaining => 'Temps restant';

  @override
  String get notifFieldEta => 'Heure de fin';

  @override
  String get notifFieldHotend => 'Temp. buse';

  @override
  String get notifFieldBed => 'Temp. plateau';

  @override
  String get printAlertReady => 'Imprimante prête';

  @override
  String get printAlertPaused => 'Impression en pause';

  @override
  String get printAlertFailed => 'Échec de l\'impression';

  @override
  String get printAlertError => 'Erreur de l\'imprimante';

  @override
  String get printAlertFinished => 'Impression terminée';

  @override
  String get notifWatchSectionTitle => 'Alertes de fin et de progression';

  @override
  String get notifWatchSectionIntro =>
      'De courtes alertes qui atteignent aussi une montre associée. La carte d\'impression en cours reste sur le téléphone : Android ne transmet jamais une carte épinglée à une montre.';

  @override
  String get notifFinishedAlertTitle =>
      'Vibrer quand une impression se termine';

  @override
  String get notifFinishedAlertSubtitle =>
      'Une alerte sonore dans la catégorie « Printer alerts », en plus de la carte de fin silencieuse';

  @override
  String get notifMilestonesTitle => 'Jalons de progression';

  @override
  String get notifMilestonesSubtitle =>
      'Une courte alerte à chaque étape franchie, avec le temps restant et l\'heure de fin';

  @override
  String get notifMilestoneOff => 'Désactivé';

  @override
  String get notifMilestoneEvery25 => 'Tous les 25 %';

  @override
  String get notifMilestoneEvery10 => 'Tous les 10 %';

  @override
  String get notifMilestoneHourly => 'Toutes les heures';

  @override
  String get printStatusReady => 'Prête';

  @override
  String get printStatusHeating => 'Chauffe';

  @override
  String get printStatusIdle => 'Inactive';

  @override
  String get printStatusOffline => 'Hors ligne';

  @override
  String get printStatusPaused => 'En pause';

  @override
  String get printStatusComplete => 'Terminée';

  @override
  String get printStatusCancelled => 'Annulée';

  @override
  String get printStatusError => 'Erreur';

  @override
  String get printStatusStartingUp => 'Démarrage…';

  @override
  String get printStatusPrinting => 'Impression';

  @override
  String get printNotifStarted => 'Impression démarrée';

  @override
  String get printNotifFinished => 'Terminé';

  @override
  String get notifClearAction => 'Effacer';

  @override
  String get printAlertStarted => 'Impression démarrée';

  @override
  String get printAlertResumed => 'Impression reprise';

  @override
  String get printAlertComplete => 'Impression terminée';

  @override
  String get printAlertCancelled => 'Impression annulée';

  @override
  String get tileOpenFiles => 'Imprimer un fichier';

  @override
  String get gcodeSheetTitle => 'Démarrer une impression';

  @override
  String get gcodeLoading => 'Chargement des fichiers…';

  @override
  String get gcodeEmpty => 'Aucun fichier G-code sur cette imprimante';

  @override
  String get gcodeError => 'Impossible de charger les fichiers';

  @override
  String get gcodeStartButton => 'Lancer l\'impression';

  @override
  String get gcodeStartAction => 'Démarrer';

  @override
  String get gcodeConfirmTitle => 'Lancer l\'impression ?';

  @override
  String gcodeConfirmBody(String file) {
    return 'Lancer l\'impression de $file ?';
  }

  @override
  String gcodeStarted(String file) {
    return 'Impression de $file lancée';
  }

  @override
  String get gcodeStartFailed => 'Impossible de lancer l\'impression';

  @override
  String get gcodeViewTooltip => 'Voir les couches';

  @override
  String get gcodeViewerDownloading => 'Téléchargement du fichier…';

  @override
  String get gcodeViewerParsing => 'Construction des couches…';

  @override
  String get gcodeViewerError => 'Impossible de charger ce fichier';

  @override
  String get gcodeViewerNoLayers =>
      'Aucun mouvement imprimable dans ce fichier';

  @override
  String gcodeViewerLargeFile(String size) {
    return 'Ce fichier fait $size. Le télécharger via internet ?';
  }

  @override
  String get gcodeViewerDownload => 'Télécharger';

  @override
  String get gcodeViewerModeTemp => 'Température';

  @override
  String get gcodeViewerModeFlow => 'Débit';

  @override
  String get gcodeViewerModeTime => 'Temps par couche';

  @override
  String get gcodeViewerModeSpeed => 'Vitesse';

  @override
  String get gcodeViewerModeFan => 'Ventilateur';

  @override
  String get gcodeViewerTempUnset =>
      'Non défini dans ce fichier (une macro s\'en charge)';

  @override
  String gcodeViewerLayer(int n, int total) {
    return 'Couche $n / $total';
  }

  @override
  String gcodeViewerLayers(int count) {
    return '$count couches';
  }

  @override
  String get gcodeViewerOnlyLayer => 'Cette couche seule';

  @override
  String get gcodeViewerTopDown => 'Vue du dessus';

  @override
  String get gcodeViewerLayerUp => 'Couche suivante';

  @override
  String get gcodeViewerLayerDown => 'Couche précédente';

  @override
  String get gcodeViewerModeColour => 'Couleur';

  @override
  String get gcodeViewerOpensWith => 'S\'ouvre avec';

  @override
  String get gcodeViewerOpenAuto => 'Auto';

  @override
  String get gcodeViewerOpenAutoHint =>
      'Couleur pour les fichiers multi-matériaux, sinon Ventilateur';

  @override
  String get gcodeViewerOpenLast => 'Dernier utilisé';

  @override
  String get gcodeViewerKeyNoColours =>
      'Couleurs choisies par l\'appli (aucune dans le fichier)';

  @override
  String get gcodeViewerKeySameColours =>
      'Couleurs choisies par l\'appli (celles du fichier sont toutes identiques)';

  @override
  String get gcodeSaveToPhone => 'Enregistrer sur le téléphone';

  @override
  String gcodeSaved(String name) {
    return '$name enregistré';
  }

  @override
  String get gcodeSaveFailed => 'Impossible de télécharger le fichier';

  @override
  String get gcodeViewerKeySliced => 'Tranché';

  @override
  String get gcodeViewerKeyLoaded => 'Chargé';

  @override
  String get gcodeViewerKeyEmpty => 'vide';

  @override
  String get gcodeViewerKeyLoadedNote =>
      'Ce que l\'imprimante dit avoir chargé. Un point montre la couleur tranchée quand elle diffère.';

  @override
  String get gcodeInfoNoThumb => 'Pas d\'aperçu dans ce fichier';

  @override
  String get gcodeInfoTooltip => 'Maintenir pour agrandir l\'image';

  @override
  String get tileMacros => 'Macros';

  @override
  String get macrosSheetTitle => 'Macros';

  @override
  String get macrosLoading => 'Chargement des macros…';

  @override
  String get macrosError => 'Impossible de charger les macros';

  @override
  String get macrosEmpty => 'Aucune macro sur cette imprimante';

  @override
  String get macroFavourite => 'Épingler en haut';

  @override
  String get macroUnfavourite => 'Désépingler';

  @override
  String get macroConfirmTitle => 'Exécuter la macro ?';

  @override
  String macroConfirmBody(String macro) {
    return 'Exécuter $macro sur cette imprimante ?';
  }

  @override
  String get macroRunAction => 'Exécuter';

  @override
  String macroSent(String macro) {
    return '$macro envoyée';
  }

  @override
  String macroFailed(String macro) {
    return 'Impossible d\'envoyer $macro';
  }

  @override
  String get macroControlsTitle => 'Mes commandes';

  @override
  String get macroControlCreate => 'Créer une commande';

  @override
  String get macroControlEdit => 'Modifier la commande';

  @override
  String get macroControlLabel => 'Libellé';

  @override
  String get macroControlIcon => 'Icône';

  @override
  String get macroControlColor => 'Couleur';

  @override
  String get macroControlConfirm => 'Demander avant l\'exécution';

  @override
  String get macroControlParameters => 'Paramètres';

  @override
  String get macroControlAddParameter => 'Ajouter un paramètre';

  @override
  String get macroControlEditParameter => 'Modifier le paramètre';

  @override
  String get macroControlParameterName => 'Nom du paramètre de macro';

  @override
  String get macroControlParameterLabel => 'Libellé affiché';

  @override
  String get macroControlParameterType => 'Type de saisie';

  @override
  String get macroControlTypeNumber => 'Nombre';

  @override
  String get macroControlTypeText => 'Texte';

  @override
  String get macroControlTypeToggle => 'Interrupteur';

  @override
  String get macroControlDefaultValue => 'Valeur par défaut';

  @override
  String get macroControlParameterInvalid =>
      'Utilisez un nom unique avec lettres, chiffres ou traits de soulignement';

  @override
  String get macroControlPreview => 'Aperçu de la commande';

  @override
  String get macroControlDeleteTitle => 'Supprimer la commande ?';

  @override
  String macroControlDeleteBody(String label) {
    return 'Supprimer $label de vos commandes de macros ?';
  }

  @override
  String macroControlParameterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paramètres',
      one: '1 paramètre',
    );
    return '$_temp0';
  }

  @override
  String get controlPanelTitle => 'Panneau de commande';

  @override
  String get controlPanelCustomize => 'Personnaliser';

  @override
  String get controlPanelPresets => 'Préréglages du panneau';

  @override
  String get controlPanelPresetEssential =>
      'Essentiel : températures, mouvements et macros';

  @override
  String get controlPanelPresetMotion => 'Mouvements et températures';

  @override
  String get controlPanelPresetMacros => 'Macros uniquement';

  @override
  String get controlPanelEditModule => 'Modifier le module';

  @override
  String get controlPanelAddModule => 'Ajouter un module';

  @override
  String get controlPanelTemperatures => 'Températures';

  @override
  String get controlPanelMotion => 'Mouvements';

  @override
  String get controlPanelHeatersOff => 'Éteindre les chauffages';

  @override
  String get controlPanelHome => 'Origine';

  @override
  String get controlPanelCommandSent => 'Commande envoyée';

  @override
  String get controlPanelCommandFailed =>
      'L\'imprimante n\'a pas pu exécuter cette commande';

  @override
  String get controlPanelHomed => 'Initialisée';

  @override
  String get controlPanelNotHomed => 'Non initialisée';

  @override
  String get controlPanelPositionUnknown => 'Position inconnue';

  @override
  String get controlPanelSetPosition => 'Définir la position à zéro';

  @override
  String get controlPanelSetPositionConfirm =>
      'Ceci indique à Klipper que les positions X, Y et Z actuelles sont zéro sans déplacer l’imprimante. Continuer ?';

  @override
  String get controlPanelExtruder => 'Extrudeur';

  @override
  String get controlPanelExtrude => 'Extruder';

  @override
  String get controlPanelRetract => 'Rétracter';

  @override
  String get controlPanelNoMacroControls =>
      'Créez des commandes de macros pour les placer ici.';

  @override
  String get controlPanelManageMacros => 'Gérer les commandes de macros';

  @override
  String get tileConsole => 'Console';

  @override
  String get consoleSheetTitle => 'Console';

  @override
  String get consoleLoading => 'Connexion à l\'imprimante…';

  @override
  String get consoleError => 'Console de l\'imprimante inaccessible';

  @override
  String get consoleEmpty => 'Aucune sortie console pour l\'instant';

  @override
  String get consoleInputHint => 'Commande G-code';

  @override
  String get consoleSend => 'Envoyer';

  @override
  String get consoleSendFailed => 'La commande n\'a pas atteint l\'imprimante';

  @override
  String get tileFileSystem => 'Système de fichiers';

  @override
  String get fsSheetTitle => 'Système de fichiers';

  @override
  String get fsLoading => 'Chargement des fichiers…';

  @override
  String get fsError => 'Impossible de charger la liste des fichiers';

  @override
  String get fsEmpty => 'Aucun fichier de configuration trouvé';

  @override
  String get fsHideBackups => 'Masquer les sauvegardes et fichiers cachés';

  @override
  String get fsEditorLoadError => 'Impossible d\'ouvrir le fichier';

  @override
  String get fsViewOnly => 'Lecture seule';

  @override
  String get fsAutosaveBlock =>
      'Autosauvegarde Klipper (SAVE_CONFIG) - lecture seule';

  @override
  String get fsBackupNote =>
      'Une copie de sauvegarde est enregistrée sur l\'imprimante avant la première modification';

  @override
  String get fsUnsavedChanges => 'Modifications non enregistrées';

  @override
  String get fsSave => 'Enregistrer';

  @override
  String get fsSaveRestart => 'Enregistrer et redémarrer';

  @override
  String get fsSaved => 'Enregistré';

  @override
  String get fsSaveFailed => 'Impossible d\'enregistrer le fichier';

  @override
  String get fsRestartSent => 'Redémarrage de Klipper…';

  @override
  String get fsRestartOk => 'Klipper redémarré';

  @override
  String get fsRestartFailedBanner => 'Klipper n\'est pas reparti';

  @override
  String get fsRestoreBackup => 'Restaurer la sauvegarde';

  @override
  String get fsRestored => 'Sauvegarde restaurée';

  @override
  String get fsDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get fsDiscardBody =>
      'Les modifications non enregistrées de ce fichier seront perdues.';

  @override
  String get fsDiscard => 'Abandonner';

  @override
  String get fsAddSection => 'Ajouter une section';

  @override
  String get fsEditMacro => 'Modifier la macro';

  @override
  String get fsAddField => 'Ajouter un champ';

  @override
  String get fsAddInclude => 'Ajouter une inclusion';

  @override
  String get fsFileChanged =>
      'Le fichier a changé sur l’imprimante. Rechargez-le avant d’enregistrer.';

  @override
  String get fsExpectedInteger => 'Nombre entier attendu';

  @override
  String get fsExpectedNumber => 'Nombre attendu';

  @override
  String get fsUseBoolean => 'Utilisez true/false, yes/no, on/off ou 1/0';

  @override
  String fsMinimumValue(num value) {
    return 'Minimum $value';
  }

  @override
  String fsMaximumValue(num value) {
    return 'Maximum $value';
  }

  @override
  String fsChooseValue(String values) {
    return 'Choisissez : $values';
  }

  @override
  String get preheatTitle => 'Préchauffer';

  @override
  String get preheatHotend => 'Hotend';

  @override
  String get preheatBed => 'Plateau';

  @override
  String get preheatHint =>
      'Laissez un champ vide pour ne pas modifier ce chauffage.';

  @override
  String get preheatSoakLabel =>
      'Temps de maintien après la mise en température';

  @override
  String get preheatSoakHelp => '0 = alerte dès que tout est à température.';

  @override
  String get preheatMinutes => 'min';

  @override
  String get preheatSet => 'Appliquer';

  @override
  String get preheatNotifWarning =>
      'Les alertes de chauffe nécessitent l\'activation des notifications d\'impression.';

  @override
  String get preheatNotifEnable => 'Activer';

  @override
  String preheatSetConfirm(String summary) {
    return '$summary appliqué';
  }

  @override
  String preheatSoakIn(int minutes) {
    return 'alerte de chauffe $minutes min après la mise en température';
  }

  @override
  String get preheatFailed => 'Impossible de régler les températures';

  @override
  String get heatsoakDoneTitle => 'Chauffe terminée';

  @override
  String get preheatChamber => 'Caisson';

  @override
  String get preheatChamberHelp =>
      'Attendre que le caisson atteigne cette valeur. Le plateau chauffe le caisson : réglez aussi une température de plateau.';

  @override
  String get preheatChamberNeedsBed =>
      'Réglez aussi une température de plateau : c\'est le plateau qui chauffe le caisson.';

  @override
  String get preheatSoakSwitch => 'Alerte de chauffe';

  @override
  String get preheatSoakSwitchHelp =>
      'Alerte dès que toutes les températures réglées ici sont atteintes, ou après le temps de maintien ci-dessous.';

  @override
  String heatsoakDoneSummary(String printer, String targets, int minutes) {
    return '$printer : $targets · maintenu $minutes min';
  }

  @override
  String get preheatAtTempArmed => 'alerte de température activée';

  @override
  String get preheatAlertsAndroidOnly =>
      'Les alertes de chauffe passent par le service de notifications d\'impression Android ; elles ne sont pas encore disponibles sur iPhone.';

  @override
  String get atTempTitle => 'À température';

  @override
  String atTempBody(String printer, String targets) {
    return '$printer : $targets';
  }

  @override
  String get tutorialOfferTitle => 'Faire un tour rapide ?';

  @override
  String get tutorialOfferBody =>
      'Souhaitez-vous une présentation rapide du fonctionnement de Moongate ?';

  @override
  String get tutorialOfferDontRemind => 'Ne plus me le rappeler';

  @override
  String get tutorialOfferNo => 'Non merci';

  @override
  String get tutorialOfferStart => 'Démarrer le tutoriel';

  @override
  String get tutorialMenuTitle => 'Tutoriel de l\'app';

  @override
  String get tutorialNext => 'Suivant';

  @override
  String get tutorialDone => 'Terminé';

  @override
  String get tutorialSkip => 'Terminer';

  @override
  String get tutorialBack => 'Retour';

  @override
  String get tutorialLocalBar =>
      'La barre de couleur indique comment Moongate joint cette imprimante. Vert avec une icône Wi-Fi signifie que vous êtes sur le même réseau, une connexion locale directe et rapide.';

  @override
  String get tutorialTunnelBar =>
      'Orange avec une icône nuage signifie que vous êtes hors de chez vous, connecté en toute sécurité via internet par le tunnel de votre imprimante. Moongate bascule automatiquement entre les deux.';

  @override
  String get tutorialRemoteBuilding =>
      'Lorsque vous appairez une imprimante pour la première fois, l\'accès distant n\'est pas immédiat. Ce petit nuage signifie que le tunnel sécurisé est encore en cours d\'établissement en arrière-plan. Une fois qu\'il devient un nuage vert coché, vous pouvez joindre cette imprimante de partout.';

  @override
  String get tutorialHotend => 'Voici votre hotend, la température de la buse.';

  @override
  String get tutorialBed => 'Et voici le plateau chauffant.';

  @override
  String get tutorialChamber =>
      'Si votre imprimante possède un capteur de caisson, sa température s\'affiche aussi ici.';

  @override
  String get tutorialTemps =>
      'Voici les températures en direct : le hotend (la buse), le plateau chauffant et, si votre imprimante possède un capteur de caisson, le caisson.';

  @override
  String get tutorialEstop =>
      'Voici l\'arrêt d\'urgence. Il faut un double appui pour le déclencher, afin d\'éviter tout déclenchement accidentel, et il arrête l\'imprimante immédiatement.';

  @override
  String get tutorialTools =>
      'Console ouvre la console G-code en direct de cette imprimante. Système de fichiers parcourt ses fichiers de configuration : printer.cfg s\'ouvre dans un éditeur sûr avec sauvegarde automatique. Les deux fonctionnent à la maison et via le tunnel.';

  @override
  String get tutorialWebcam =>
      'Toucher la vue caméra ouvre l\'interface complète de l\'imprimante, l\'écran Klipper en direct.';

  @override
  String get tutorialPreheatPress =>
      'Maintenez le nom d\'une imprimante ou ses températures pour afficher le panneau de préchauffage.';

  @override
  String get tutorialPreheatSheet =>
      'Ici, vous pouvez définir les consignes de la buse et du plateau ainsi qu\'un temps de chauffe optionnel.';

  @override
  String get tutorialAddPrinter =>
      'Touchez le bouton plus à tout moment pour ajouter une autre imprimante et l\'appairer.';

  @override
  String get tutorialMenuIcon =>
      'Voici le menu. Vous pouvez l\'ouvrir à tout moment depuis ici.';

  @override
  String get tutorialMenuPrinters =>
      'Ajoutez une autre imprimante, ou retirez-en une que vous n\'utilisez plus.';

  @override
  String get tutorialMenuBackup =>
      'Sauvegardez votre configuration dans un fichier, ou restaurez-la sur un autre appareil.';

  @override
  String get tutorialMenuTheme =>
      'Choisissez un thème de couleurs clair, sombre ou entièrement personnalisé.';

  @override
  String get tutorialMenuDisplaySize =>
      'Faites glisser ceci pour tout agrandir ou réduire selon votre confort visuel.';

  @override
  String get tutorialMenuColumns =>
      'Disposez vos imprimantes sur une, deux ou trois colonnes.';

  @override
  String get tutorialMenuCameras =>
      'Réglez la fréquence de rafraîchissement des flux webcam, et activez ou désactivez la caméra de chaque imprimante.';

  @override
  String get tutorialMenuAbout =>
      'Les nouveautés, le fonctionnement de l\'appairage, un guide des icônes et où signaler un problème se trouvent tous ici.';

  @override
  String get tutorialMenuSupport =>
      'M\'offrir un café aide à garder Moongate gratuit pour tous.';

  @override
  String get tutorialMenuSettings =>
      'Les paramètres contiennent deux options : effacer toutes vos imprimantes, ou supprimer toutes vos données et repartir de zéro.';

  @override
  String get tutorialMenuLanguage =>
      'Et vous pouvez changer la langue de l\'app ici - Moongate en parle neuf. Voilà pour le tour, profitez-en !';

  @override
  String get notifPauseTooltip => 'Suspendre la surveillance';

  @override
  String get notifResumeTooltip => 'Reprendre la surveillance';

  @override
  String get notifPausedSnack => 'Surveillance d\'impression suspendue';

  @override
  String get notifResumedSnack => 'Surveillance d\'impression reprise';

  @override
  String get tutorialPauseButton =>
      'Ceci suspend la surveillance d\'impression. Quand vos imprimantes seront éteintes un moment, appuyez ici pour arrêter les vérifications en arrière-plan et économiser la batterie, puis appuyez à nouveau pour reprendre.';

  @override
  String get gcodeSoakSwitch => 'Préchauffer et stabiliser d\'abord';

  @override
  String get gcodeSoakHelp =>
      'Chauffe d\'abord le plateau, attend le temps de chauffe, puis lance l\'impression tout seul. Annulable depuis la tuile de l\'imprimante.';

  @override
  String get gcodeSoakMinutes => 'Chauffe (min)';

  @override
  String gcodeSoakFromFile(int bed) {
    return 'D\'après le fichier : plateau $bed°';
  }

  @override
  String get gcodeSoakNeedsBed =>
      'Indiquez une température de plateau à préchauffer.';

  @override
  String get gcodeCoolSwitch =>
      'Me prévenir quand c\'est assez froid pour retirer la pièce';

  @override
  String gcodeCoolHelp(int delta, int bed, int chamber) {
    return 'Alerte quand le plateau et le caisson sont revenus à $delta° près de maintenant (environ $bed° et $chamber°).';
  }

  @override
  String gcodeCoolHelpBed(int delta, int bed) {
    return 'Alerte quand le plateau est revenu à $delta° près de maintenant (environ $bed°).';
  }

  @override
  String get gcodeNeedsPlugin =>
      'Mettez à jour le plugin Moongate de l\'imprimante (0.6.27 ou plus) pour le préchauffage avec chauffe et les alertes de refroidissement.';

  @override
  String gcodeSoakArmed(String printer, String file) {
    return '$printer préchauffe · $file démarrera après la chauffe';
  }

  @override
  String get gcodeSoakArmFailed =>
      'Impossible d\'armer le préchauffage sur l\'imprimante';

  @override
  String get gcodeCoolArmed => 'alerte de refroidissement armée';

  @override
  String get gcodeCoolArmFailed =>
      'impossible d\'armer l\'alerte de refroidissement';

  @override
  String tempWatchSoakDoneMsg(String bed, String chamber, int minutes) {
    return 'Chauffe terminée : plateau $bed · caisson $chamber · maintenue $minutes min';
  }

  @override
  String tempWatchSoakDoneMsgBed(String bed, int minutes) {
    return 'Chauffe terminée : plateau $bed · maintenue $minutes min';
  }

  @override
  String tempWatchAtTempMsg(String bed, String chamber) {
    return 'En température : plateau $bed · caisson $chamber';
  }

  @override
  String tempWatchAtTempMsgBed(String bed) {
    return 'En température : plateau $bed';
  }

  @override
  String tempWatchCoolMsg(
      String bed, String chamber, String file, String mins) {
    return 'Prêt à retirer : plateau $bed · caisson $chamber · $file refroidi en $mins min';
  }

  @override
  String tempWatchCoolMsgBed(String bed, String file, String mins) {
    return 'Prêt à retirer : plateau $bed · $file refroidi en $mins min';
  }

  @override
  String tileSoaking(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min restantes',
      one: '1 min restante',
    );
    return '$_temp0';
  }

  @override
  String get tileWaitingTemp => 'Attente de la temp.';

  @override
  String get tileCoolArmed => 'Alerte de refroidissement armée';

  @override
  String get tileWatchCancelTitle => 'Annuler ?';

  @override
  String tileWatchCancelSoak(String file) {
    return 'La chauffe s\'arrête et $file ne démarrera pas.';
  }

  @override
  String get tileWatchCancelWait =>
      'Vous ne serez pas prévenu quand les températures seront atteintes.';

  @override
  String get tileWatchCancelCool =>
      'Vous ne serez pas prévenu quand l\'imprimante aura refroidi.';

  @override
  String get tileWatchCancelAction => 'Annuler';

  @override
  String get tileWatchKeep => 'Garder';

  @override
  String get dashboardSingleMode => 'Tableau de bord mono-imprimante';

  @override
  String get dashboardSingleModeOn =>
      'Une imprimante à la fois, en plein écran';

  @override
  String get dashboardSingleModeOff =>
      'Désactivé : tableau de bord multi-imprimantes affiché';

  @override
  String get dashboardStyleTitle => 'Une imprimante ou plusieurs ?';

  @override
  String get dashboardStyleBody =>
      'Choisissez le tableau de bord adapté à votre façon d\'imprimer.';

  @override
  String get dashboardStyleSingleTitle => 'Une seule imprimante';

  @override
  String get dashboardStyleSingleBody =>
      'Tableau de bord mono-imprimante : une imprimante en plein écran avec sa caméra, ses commandes et sa position X Y Z.';

  @override
  String get dashboardStyleMultiTitle => 'Plusieurs imprimantes';

  @override
  String get dashboardStyleMultiBody =>
      'Tableau de bord multi-imprimantes : toutes vos imprimantes côte à côte sous forme de tuiles.';

  @override
  String get singlePreviousPrinter => 'Imprimante précédente';

  @override
  String get singleNextPrinter => 'Imprimante suivante';

  @override
  String singlePrinterPosition(int index, int count) {
    return '$index sur $count';
  }

  @override
  String get singleChoosePrinter => 'Choisir une imprimante';

  @override
  String singleLayer(int current, int total) {
    return 'Couche $current / $total';
  }

  @override
  String get singlePosition => 'Position';

  @override
  String get singleMove => 'Déplacer';

  @override
  String get singlePrintFiles => 'Fichiers d\'impression';

  @override
  String get singleWebInterface => 'Interface web';

  @override
  String get widgetNoData =>
      'Activez les notifications d\'impression dans Moongate pour alimenter ce widget';

  @override
  String get widgetNoPrinters => 'Aucune imprimante associée pour l\'instant';

  @override
  String widgetUpdatedAt(String n) {
    return 'Mis à jour $n';
  }

  @override
  String get widgetPoweredOff => 'Éteinte';

  @override
  String get widgetStatus => 'État';

  @override
  String get announcementTagNews => 'Nouveautés';

  @override
  String get announcementTagImportant => 'Important';
}
