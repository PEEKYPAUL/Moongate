import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh')
  ];

  /// Row title for the app-wide icon colour setting in the Theme section.
  ///
  /// In en, this message translates to:
  /// **'Icon colour'**
  String get iconColourTitle;

  /// Icon colour option and subtitle meaning the icons keep the colour the active theme gives them (the default).
  ///
  /// In en, this message translates to:
  /// **'Follow theme'**
  String get iconColourFollowTheme;

  /// Title of the in-app update dialog while the new APK is downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get updateDownloading;

  /// Shown in the update dialog once the download finishes and the system installer is launching.
  ///
  /// In en, this message translates to:
  /// **'Opening installer…'**
  String get updateOpeningInstaller;

  /// Shown when the in-app update download or install fails; the user is offered the browser fallback.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the update automatically.'**
  String get updateFailed;

  /// Button that falls back to downloading the update via the system browser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get updateOpenInBrowser;

  /// Title of the Lighting setup screen and its hamburger-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get lightingTitle;

  /// Subtitle of the Lighting item in the hamburger menu.
  ///
  /// In en, this message translates to:
  /// **'Control your printers\' lights from the dashboard'**
  String get lightingMenuSubtitle;

  /// Instruction banner at the top of the Lighting screen.
  ///
  /// In en, this message translates to:
  /// **'Choose which printers have a light you can control. For each, turn it on and set either an On + Off macro pair, or a single Toggle macro. Optionally pick a status source so the bulb shows the real on/off state.'**
  String get lightingBanner;

  /// Empty state on the Lighting screen when no printers are paired.
  ///
  /// In en, this message translates to:
  /// **'No printers to set up yet.'**
  String get lightingNoPrinters;

  /// Label by the per-printer switch that shows the light bulb on the dashboard tile.
  ///
  /// In en, this message translates to:
  /// **'Show on tile'**
  String get lightingShowOnTile;

  /// Hint shown when the enable switch is disabled because no light macro is set.
  ///
  /// In en, this message translates to:
  /// **'Set an On + Off pair or a Toggle macro to enable.'**
  String get lightingNeedMacro;

  /// Shown on a printer's lighting card when its macro list couldn't be fetched.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this printer\'s macros (it may be offline). Type names manually below.'**
  String get lightingLoadFailed;

  /// Label for the macro that turns the light on.
  ///
  /// In en, this message translates to:
  /// **'Lights ON macro'**
  String get lightingOnMacro;

  /// Label for the macro that turns the light off.
  ///
  /// In en, this message translates to:
  /// **'Lights OFF macro'**
  String get lightingOffMacro;

  /// Label for a single macro that toggles the light.
  ///
  /// In en, this message translates to:
  /// **'Toggle macro'**
  String get lightingToggleMacro;

  /// Section caption above the optional single-toggle macro field.
  ///
  /// In en, this message translates to:
  /// **'Optional - toggle method'**
  String get lightingToggleSection;

  /// Label for the optional Klipper object that reports the light's on/off state.
  ///
  /// In en, this message translates to:
  /// **'Light Status Source'**
  String get lightingStatusSource;

  /// Help text under the light status source field.
  ///
  /// In en, this message translates to:
  /// **'Optional. The Klipper object that reports the light\'s state - e.g. output_pin caselight (not a raw pin like PE3). Leave blank to just track your taps.'**
  String get lightingStatusSourceHelp;

  /// Italic placeholder inside the Light Status Source text field; clears when the user types.
  ///
  /// In en, this message translates to:
  /// **'Example: output_pin caselight'**
  String get lightingStatusHint;

  /// Placeholder shown for a lighting field that has no value selected.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get lightingNotSet;

  /// Title of the dialog for choosing a macro.
  ///
  /// In en, this message translates to:
  /// **'Select a macro'**
  String get lightingPickMacro;

  /// Title of the dialog for choosing a light status object.
  ///
  /// In en, this message translates to:
  /// **'Select the light status pin'**
  String get lightingPickStatusSource;

  /// Label of the filter / manual-entry field at the top of the macro/object picker dialog.
  ///
  /// In en, this message translates to:
  /// **'Type to filter, or enter a name'**
  String get lightingManualHint;

  /// Shown in the macro/object picker when the typed filter matches none of the live entries.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get lightingNoMatch;

  /// Button that clears a selected macro/object.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get lightingClear;

  /// Tooltip on the dashboard bulb when the light is off.
  ///
  /// In en, this message translates to:
  /// **'Turn light on'**
  String get lightTurnOn;

  /// Tooltip on the dashboard bulb when the light is on.
  ///
  /// In en, this message translates to:
  /// **'Turn light off'**
  String get lightTurnOff;

  /// Snackbar shown when running the light macro failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the printer'**
  String get lightToggleFailed;

  /// Tooltip / confirm-button label to switch the printer's power device on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get powerTurnOn;

  /// Tooltip / confirm-button label to switch the printer's power device off.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get powerTurnOff;

  /// Confirmation dialog title before powering a device on.
  ///
  /// In en, this message translates to:
  /// **'Turn {name} on?'**
  String powerConfirmOn(String name);

  /// Confirmation dialog title before powering a device off.
  ///
  /// In en, this message translates to:
  /// **'Turn {name} off?'**
  String powerConfirmOff(String name);

  /// Snackbar shown when toggling a Moonraker power device failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the printer\'s power'**
  String get powerToggleFailed;

  /// Tooltip on the greyed-out power button when Moonraker locks the device during a print.
  ///
  /// In en, this message translates to:
  /// **'Can\'t power off while printing'**
  String get powerLockedWhilePrinting;

  /// Drawer toggle that adds a power-all-machines button to the dashboard top bar.
  ///
  /// In en, this message translates to:
  /// **'Global power button'**
  String get globalPowerButtonTitle;

  /// Subtitle under the global power button drawer toggle.
  ///
  /// In en, this message translates to:
  /// **'A top-bar button to power your whole fleet on or off'**
  String get globalPowerButtonSubtitle;

  /// Tooltip on the global power button in the dashboard top bar.
  ///
  /// In en, this message translates to:
  /// **'Power all machines'**
  String get globalPowerTooltip;

  /// Title of the global power bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Power all machines'**
  String get globalPowerSheetTitle;

  /// Button that switches every reachable machine's power devices on.
  ///
  /// In en, this message translates to:
  /// **'Power on all'**
  String get globalPowerOnAll;

  /// Label inside the slide-to-confirm control that powers every machine off.
  ///
  /// In en, this message translates to:
  /// **'slide to power off all'**
  String get globalPowerSlideOff;

  /// Confirm dialog title before powering all machines on.
  ///
  /// In en, this message translates to:
  /// **'Power on all machines?'**
  String get globalPowerConfirmOnTitle;

  /// Confirm dialog body before powering all machines on.
  ///
  /// In en, this message translates to:
  /// **'This switches on every machine we can reach.'**
  String get globalPowerConfirmOnBody;

  /// Note in the global power sheet explaining printing machines are excluded from power-off.
  ///
  /// In en, this message translates to:
  /// **'Machines that are printing are left on'**
  String get globalPowerPrintingNote;

  /// Per-machine label in the global power sheet: this machine will be switched off.
  ///
  /// In en, this message translates to:
  /// **'will switch off'**
  String get globalPowerStateWillSwitchOff;

  /// Per-machine label: machine is printing so it is left powered on.
  ///
  /// In en, this message translates to:
  /// **'printing, kept on'**
  String get globalPowerStateKeptPrinting;

  /// Per-machine label: machine is unreachable so it is skipped.
  ///
  /// In en, this message translates to:
  /// **'offline, skipped'**
  String get globalPowerStateOffline;

  /// Per-machine capability label in the global power sheet: this machine can be switched on or off.
  ///
  /// In en, this message translates to:
  /// **'on / off'**
  String get globalPowerStateOnOff;

  /// Per-machine capability label: this machine can only be switched off.
  ///
  /// In en, this message translates to:
  /// **'off only'**
  String get globalPowerStateOffOnly;

  /// Per-machine capability label: this machine can only be switched on.
  ///
  /// In en, this message translates to:
  /// **'on only'**
  String get globalPowerStateOnOnly;

  /// Per-machine label: only a toggle macro is set, usable from the tile button but not the bulk on/off action.
  ///
  /// In en, this message translates to:
  /// **'toggle only'**
  String get globalPowerStateToggleOnly;

  /// Shown in the global power sheet when no machine has a power device or power macro configured.
  ///
  /// In en, this message translates to:
  /// **'No machines have power control set up yet'**
  String get globalPowerNothing;

  /// Snackbar after powering machines on.
  ///
  /// In en, this message translates to:
  /// **'Powered on {count} of {total} machines'**
  String globalPowerResultOn(int count, int total);

  /// Snackbar after powering machines off.
  ///
  /// In en, this message translates to:
  /// **'Powered off {count} of {total} machines'**
  String globalPowerResultOff(int count, int total);

  /// Title of the Advanced Power Switch setup screen.
  ///
  /// In en, this message translates to:
  /// **'Advanced Power Switch'**
  String get powerScreenTitle;

  /// Instruction banner at the top of the Advanced Power Switch screen.
  ///
  /// In en, this message translates to:
  /// **'For printers whose power is a Klipper macro rather than a Moonraker power device. Turn it on and set a Power Off macro (the common case), a Power On macro, both, or a single toggle. The tile\'s power button uses any of them.'**
  String get powerScreenBanner;

  /// Per-printer switch on the Advanced Power screen: drive the power button with macros.
  ///
  /// In en, this message translates to:
  /// **'Use macros'**
  String get powerUseSwitch;

  /// Hint shown when a printer has no usable power macro configured yet.
  ///
  /// In en, this message translates to:
  /// **'Set at least one macro: a Power Off (or Power On) macro, or a toggle.'**
  String get powerNeedMacro;

  /// Label for the macro that powers the printer on.
  ///
  /// In en, this message translates to:
  /// **'Power On macro'**
  String get powerOnMacro;

  /// Label for the macro that powers the printer off.
  ///
  /// In en, this message translates to:
  /// **'Power Off macro'**
  String get powerOffMacro;

  /// Section header above the optional single toggle power macro.
  ///
  /// In en, this message translates to:
  /// **'Or a single toggle macro'**
  String get powerToggleSection;

  /// Label for a single macro that toggles the printer's power.
  ///
  /// In en, this message translates to:
  /// **'Power Toggle macro'**
  String get powerToggleMacro;

  /// Note under the toggle macro field explaining a toggle is not used by the global Power all machines action.
  ///
  /// In en, this message translates to:
  /// **'A toggle works the tile\'s power button. For Power all machines, set a Power On and/or Power Off macro.'**
  String get powerToggleBulkNote;

  /// Drawer menu entry that opens the Advanced Power Switch screen.
  ///
  /// In en, this message translates to:
  /// **'Advanced Power Switch'**
  String get powerMenuTitle;

  /// Subtitle for the Advanced Power Switch drawer entry.
  ///
  /// In en, this message translates to:
  /// **'Control printer power with a macro'**
  String get powerMenuSubtitle;

  /// Tooltip on the tile power button when it is driven by macros.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get powerMacroTooltip;

  /// Confirm dialog title before running the power toggle macro.
  ///
  /// In en, this message translates to:
  /// **'Switch {name} power?'**
  String powerMacroToggleConfirm(String name);

  /// Title of the On/Off chooser shown when a printer has separate power on/off macros and the state is unknown.
  ///
  /// In en, this message translates to:
  /// **'Switch {name} power'**
  String powerMacroChooseTitle(String name);

  /// Title of the On/Off chooser shown for a light with on/off macros but no toggle or status source.
  ///
  /// In en, this message translates to:
  /// **'Switch {name} light'**
  String lightChooseTitle(String name);

  /// Custom-theme setting: printer-tile background opacity (0-100).
  ///
  /// In en, this message translates to:
  /// **'Tile opacity'**
  String get tileOpacityTitle;

  /// Help text for the tile opacity field on the Custom theme screen.
  ///
  /// In en, this message translates to:
  /// **'How see-through the tiles are (0-100), so a background shows through. The camera feed stays solid.'**
  String get tileOpacityDesc;

  /// Drawer entry that opens the per-printer Webcams sheet.
  ///
  /// In en, this message translates to:
  /// **'Webcams'**
  String get dashboardShowWebcams;

  /// Subtitle under the Webcams drawer entry, and the header of the Webcams sheet.
  ///
  /// In en, this message translates to:
  /// **'Show or hide each printer\'s webcam'**
  String get dashboardShowWebcamsSubtitle;

  /// Shown in the update overlay when the changelog couldn't be fetched.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load what\'s new - check your connection, or view it on GitHub.'**
  String get updateNotesUnavailable;

  /// Button in the update overlay that opens the GitHub releases page.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get updateViewOnGithub;

  /// Tooltip on the small gear shown in the corner of a dashboard tile's webcam.
  ///
  /// In en, this message translates to:
  /// **'Set camera URL'**
  String get cameraConfigTooltip;

  /// Title of the dialog for setting a tile's external camera URL.
  ///
  /// In en, this message translates to:
  /// **'Custom camera'**
  String get cameraConfigTitle;

  /// Explanatory text at the top of the custom-camera dialog.
  ///
  /// In en, this message translates to:
  /// **'Show a camera that isn\'t connected to Klipper - like an old phone used as a webcam. Enter the address shown in Mainsail\'s webcam settings.'**
  String get cameraConfigDescription;

  /// Label for the camera URL text field.
  ///
  /// In en, this message translates to:
  /// **'Camera URL'**
  String get cameraConfigUrlLabel;

  /// Note under the URL field explaining LAN vs remote reachability.
  ///
  /// In en, this message translates to:
  /// **'Works on Wi-Fi, and remotely through your printer. Only cameras on your home network (private addresses) can be reached remotely.'**
  String get cameraConfigRemoteNote;

  /// Validation error shown when the entered camera URL is not a valid http(s) address.
  ///
  /// In en, this message translates to:
  /// **'Enter a full address, e.g. http://192.168.0.107:8080/video'**
  String get cameraConfigInvalid;

  /// Button that clears the custom camera and reverts to the Klipper/Pi camera.
  ///
  /// In en, this message translates to:
  /// **'Use Klipper camera'**
  String get cameraConfigUseDefault;

  /// Button that saves the entered custom camera URL.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cameraConfigApply;

  /// Drawer toggle title for showing/hiding the per-tile camera gear.
  ///
  /// In en, this message translates to:
  /// **'Camera config icons'**
  String get dashboardShowCameraIcons;

  /// Subtitle under the camera-config-icons toggle.
  ///
  /// In en, this message translates to:
  /// **'Show the gear on each camera for setting a custom URL'**
  String get dashboardShowCameraIconsSubtitle;

  /// The application name.
  ///
  /// In en, this message translates to:
  /// **'Moongate'**
  String get appTitle;

  /// Title of the first-run language selection prompt.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// Supporting text under the first-run language picker title.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time from the menu.'**
  String get languagePickerSubtitle;

  /// Button that confirms the selected language and closes the picker.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languagePickerContinue;

  /// Drawer menu item that reopens the language picker.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// Language option that follows the device's system language.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// Generic Cancel button label, reused across dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic OK / acknowledge button label.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Generic Close button label.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Generic Save button label.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic Done button label.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Generic Retry button label.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Tooltip / accessibility label on the keyboard icon that re-opens the soft keyboard for a text field.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard'**
  String get commonShowKeyboard;

  /// Dashboard banner shown while the app has no cloud session yet (anonymous sign-in rate-limited); it retries automatically and clears once connected.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to the cloud - sign-in is busy, retrying. Your printers will come back automatically.'**
  String get dashboardSignInRetrying;

  /// Dashboard banner shown once the app found its cloud identity replaced (session lost); printers paired under the old identity need a re-pair.
  ///
  /// In en, this message translates to:
  /// **'Moongate lost its cloud account, so printers paired before now show offline. On each printer run MOONGATE_RESET_OWNER in the console, then pair it again with the + button.'**
  String get dashboardIdentityLost;

  /// Dismiss button on the identity-lost banner.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get dashboardIdentityLostDismiss;

  /// Generic Remove button label.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// Generic Delete button label.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic Enable button label.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get commonEnable;

  /// Generic Disable button label.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get commonDisable;

  /// Title of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Destructive action that clears every paired printer from this device.
  ///
  /// In en, this message translates to:
  /// **'Remove all printers from this device'**
  String get settingsRemoveAllTitle;

  /// Explains what the 'remove all printers' action does and does not delete.
  ///
  /// In en, this message translates to:
  /// **'Clears the local printer cache. Your Supabase account is kept so re-pairing works seamlessly.'**
  String get settingsRemoveAllSubtitle;

  /// Confirmation dialog title before removing all printers.
  ///
  /// In en, this message translates to:
  /// **'Remove all printers?'**
  String get settingsRemoveAllConfirmTitle;

  /// Confirmation dialog body. 'MOONGATE_PAIR' is a literal command name and must not be translated.
  ///
  /// In en, this message translates to:
  /// **'All paired printers will be removed from this device. You can re-add them by running MOONGATE_PAIR on the printer.'**
  String get settingsRemoveAllConfirmBody;

  /// Confirm button that removes all printers.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get settingsRemoveAllConfirmAction;

  /// Drawer item, FAB tooltip, and empty-state button to start pairing a printer.
  ///
  /// In en, this message translates to:
  /// **'Add printer'**
  String get dashboardAddPrinter;

  /// Drawer item that opens the remove-a-printer sheet.
  ///
  /// In en, this message translates to:
  /// **'Remove printer'**
  String get dashboardRemovePrinter;

  /// Tooltip for the app bar button that opens the navigation drawer.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get dashboardMenuTooltip;

  /// Title of the confirm-removal dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove printer?'**
  String get dashboardRemovePrinterTitle;

  /// Body of the confirm-removal dialog, naming the printer.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from Moongate?'**
  String dashboardRemovePrinterBody(String name);

  /// Snackbar when a printer was removed locally but the cloud row could not be released.
  ///
  /// In en, this message translates to:
  /// **'Removed locally, but couldn’t reach Supabase. Run MOONGATE_RESET_OWNER on the Pi if re-pairing fails.'**
  String get dashboardRemoveSupabaseUnreachable;

  /// Drawer item to export the printer list to a file.
  ///
  /// In en, this message translates to:
  /// **'Back up config'**
  String get dashboardBackUpConfig;

  /// Subtitle for the back-up-config drawer item.
  ///
  /// In en, this message translates to:
  /// **'Save to a file before reinstalling'**
  String get dashboardBackUpConfigSubtitle;

  /// Drawer item to import a printer list from a backup file.
  ///
  /// In en, this message translates to:
  /// **'Restore config'**
  String get dashboardRestoreConfig;

  /// Subtitle for the restore-config drawer item.
  ///
  /// In en, this message translates to:
  /// **'Load from a backup file'**
  String get dashboardRestoreConfigSubtitle;

  /// Section heading for theme selection in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get dashboardThemeHeading;

  /// Theme radio option: use the phone's own system (Material You) colours. Android 12+ only.
  ///
  /// In en, this message translates to:
  /// **'Phone colours'**
  String get dashboardThemeSystem;

  /// Theme radio option: dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dashboardThemeDark;

  /// Theme radio option: light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get dashboardThemeLight;

  /// Theme radio option: custom colour theme.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get dashboardThemeCustom;

  /// Drawer item / dialog title for choosing the app's typeface.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get dashboardFontHeading;

  /// App font option: the platform default typeface.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fontStandard;

  /// App font option: a rounded sans-serif typeface.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get fontRounded;

  /// App font option: a serif typeface.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get fontSerif;

  /// App font option: a high-readability / accessibility typeface.
  ///
  /// In en, this message translates to:
  /// **'High-readability'**
  String get fontReadable;

  /// Drawer item to open the custom colour editor.
  ///
  /// In en, this message translates to:
  /// **'Customise colours'**
  String get dashboardCustomiseColours;

  /// Subtitle for the customise-colours drawer item.
  ///
  /// In en, this message translates to:
  /// **'Edit the five theme slots - HEX or palette'**
  String get dashboardCustomiseColoursSubtitle;

  /// Section heading for the display-size slider in the drawer (scales both text and icons).
  ///
  /// In en, this message translates to:
  /// **'Display size'**
  String get dashboardFontSizeHeading;

  /// Section heading for dashboard layout options in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Dashboard layout'**
  String get dashboardLayoutHeading;

  /// Segmented-button label for the dashboard grid column count (e.g. '2 col').
  ///
  /// In en, this message translates to:
  /// **'{count} col'**
  String dashboardColumnCount(int count);

  /// Switch title to allow landscape orientation.
  ///
  /// In en, this message translates to:
  /// **'Rotate with device'**
  String get dashboardRotateWithDevice;

  /// Subtitle for the rotate-with-device switch.
  ///
  /// In en, this message translates to:
  /// **'Unlocks landscape orientation'**
  String get dashboardRotateWithDeviceSubtitle;

  /// Drawer switch title: auto-sort tiles by live status vs. a manual order.
  ///
  /// In en, this message translates to:
  /// **'Auto-arrange by status'**
  String get dashboardAutoArrange;

  /// Subtitle under the auto-arrange switch.
  ///
  /// In en, this message translates to:
  /// **'Sort tiles by activity. Turn off to drag tiles into your own order.'**
  String get dashboardAutoArrangeSubtitle;

  /// Dashboard Layout switch title: show/hide the floating add + reorder buttons at the bottom of the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Show dashboard buttons'**
  String get dashboardShowButtons;

  /// Subtitle under the show-dashboard-buttons switch.
  ///
  /// In en, this message translates to:
  /// **'Show the add and reorder buttons at the bottom. Add printers from the menu when hidden.'**
  String get dashboardShowButtonsSubtitle;

  /// Dashboard Layout switch title: show/hide the time chip on printing tiles.
  ///
  /// In en, this message translates to:
  /// **'Show time remaining'**
  String get dashboardShowEta;

  /// Subtitle under the show-time-remaining switch.
  ///
  /// In en, this message translates to:
  /// **'Printing tiles show the time left next to the temperatures.'**
  String get dashboardShowEtaSubtitle;

  /// Segmented-button label: the tile time chip shows the remaining duration (e.g. ~1h09m).
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get dashboardEtaFormatRemaining;

  /// Segmented-button label: the tile time chip shows the projected wall-clock finish time (e.g. 15:27).
  ///
  /// In en, this message translates to:
  /// **'Finish time'**
  String get dashboardEtaFormatFinish;

  /// Hint shown above the dashboard grid when manual drag-to-reorder is active.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag a tile to reorder'**
  String get dashboardReorderHint;

  /// Bottom-left button to enter manual tile-reorder mode.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get dashboardReorderStart;

  /// Bottom-left button to finish reordering and lock the tile order.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dashboardReorderDone;

  /// Section heading for the dashboard webcam refresh setting.
  ///
  /// In en, this message translates to:
  /// **'Dashboard camera feed'**
  String get dashboardCameraFeedHeading;

  /// Explanatory text under the dashboard camera feed heading.
  ///
  /// In en, this message translates to:
  /// **'How often tiles refresh the camera. Lower rates use much less data.'**
  String get dashboardCameraFeedSubtitle;

  /// Drawer entry + bottom-sheet title for the per-path camera feed rates.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Camera Feeds'**
  String get cameraFeedsMenuTitle;

  /// Drawer subtitle under the Dashboard Camera Feeds entry.
  ///
  /// In en, this message translates to:
  /// **'Local & tunnel feed rates'**
  String get cameraFeedsMenuSubtitle;

  /// Explanatory line at the top of the Dashboard Camera Feeds sheet.
  ///
  /// In en, this message translates to:
  /// **'How often each tile refreshes its camera. Moongate uses the Local rate while you\'re on Wi-Fi (even away from home), and the Tunnel rate on mobile data - keeping a fast feed on Wi-Fi and a lighter one on cellular to save data.'**
  String get cameraFeedsIntro;

  /// Label above the Raw/1s/3s/5s picker for the LAN webcam refresh rate.
  ///
  /// In en, this message translates to:
  /// **'Local feed polling rate'**
  String get cameraFeedsLocalRate;

  /// Label above the Raw/1s/3s/5s picker for the remote (tunnel) webcam refresh rate.
  ///
  /// In en, this message translates to:
  /// **'Tunnel feed polling rate'**
  String get cameraFeedsTunnelRate;

  /// Section heading for the About group in the drawer.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get dashboardAboutHeading;

  /// Drawer item and changelog dialog title showing recent changes.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get dashboardWhatsNew;

  /// Subtitle for the What's new drawer item.
  ///
  /// In en, this message translates to:
  /// **'Recent changes at a glance'**
  String get dashboardWhatsNewSubtitle;

  /// Drawer item and pairing-help dialog title.
  ///
  /// In en, this message translates to:
  /// **'How pairing works'**
  String get dashboardHowPairingWorks;

  /// Subtitle for the How pairing works drawer item.
  ///
  /// In en, this message translates to:
  /// **'Pairing, reinstalling & restore'**
  String get dashboardHowPairingWorksSubtitle;

  /// Drawer item to open the feedback / bug-report sheet.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get dashboardReportProblem;

  /// Subtitle for the Report a problem drawer item.
  ///
  /// In en, this message translates to:
  /// **'Send a bug report or feedback'**
  String get dashboardReportProblemSubtitle;

  /// Drawer item to open app-lock settings.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get dashboardAppLock;

  /// App-lock drawer subtitle when the lock is enabled.
  ///
  /// In en, this message translates to:
  /// **'On - unlock required on launch'**
  String get dashboardAppLockOn;

  /// App-lock drawer subtitle when the lock is disabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get dashboardAppLockOff;

  /// Drawer item that opens the PayPal donation link.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get dashboardBuyMeCoffee;

  /// Subtitle for the Buy me a coffee drawer item.
  ///
  /// In en, this message translates to:
  /// **'Tip the dev via PayPal'**
  String get dashboardBuyMeCoffeeSubtitle;

  /// Destructive drawer item that deletes the user's anonymous account and cloud records.
  ///
  /// In en, this message translates to:
  /// **'Delete my data'**
  String get dashboardDeleteData;

  /// Subtitle for the Delete my data drawer item.
  ///
  /// In en, this message translates to:
  /// **'Erase your account and printers from the cloud'**
  String get dashboardDeleteDataSubtitle;

  /// Title of the confirmation dialog for deleting all of the user's data.
  ///
  /// In en, this message translates to:
  /// **'Delete my data?'**
  String get deleteDataConfirmTitle;

  /// Body of the confirmation dialog warning what Delete my data does.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your anonymous account and removes your printers and notification settings from the cloud. Your printers will need to be paired again. This can\'t be undone.'**
  String get deleteDataConfirmBody;

  /// Snackbar shown after the user's data is successfully deleted.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted'**
  String get deleteDataDone;

  /// Snackbar shown when data deletion fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your data. Please try again.'**
  String get deleteDataError;

  /// Title of the one-time first-run donation prompt.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Moongate?'**
  String get donationPromptTitle;

  /// Body text of the one-time first-run donation prompt.
  ///
  /// In en, this message translates to:
  /// **'Moongate is a free side-project I build in my spare time. If it\'s useful to you, a small tip helps keep it going - no pressure, and I won\'t ask again.'**
  String get donationPromptBody;

  /// Dismiss button on the donation prompt.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get donationPromptLater;

  /// Drawer item that opens the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get dashboardSettings;

  /// App version footer in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Moongate v{version}'**
  String dashboardVersion(String version);

  /// Title of the system Save File dialog when exporting a backup.
  ///
  /// In en, this message translates to:
  /// **'Save Moongate backup'**
  String get dashboardSaveBackupDialogTitle;

  /// Snackbar shown when saving the backup file fails.
  ///
  /// In en, this message translates to:
  /// **'Backup failed - could not save the file.'**
  String get dashboardBackupFailed;

  /// Snackbar after a successful backup that includes a restore code.
  ///
  /// In en, this message translates to:
  /// **'Backed up {count} printer(s). This file can restore them on a new install - keep it private.'**
  String dashboardBackupSuccess(int count);

  /// Snackbar after a backup when the cloud restore code could not be minted.
  ///
  /// In en, this message translates to:
  /// **'Backed up {count} printer(s) (list only - couldn’t reach the cloud for a restore code).'**
  String dashboardBackupSuccessListOnly(int count);

  /// Snackbar shown when the chosen restore file is not a valid Moongate backup.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file - please pick a Moongate config file.'**
  String get dashboardInvalidBackupFile;

  /// Snackbar after restore when some printers reconnected via the restore code.
  ///
  /// In en, this message translates to:
  /// **'{added} printer(s) restored - {count} reconnected and coming back online.'**
  String dashboardRestoreReconnected(int added, int count);

  /// Snackbar after restore when a restore code was present but matched no printers.
  ///
  /// In en, this message translates to:
  /// **'{added} printer(s) restored, but none reconnected - the backup’s restore code didn’t match any printers (it may be from an older backup, or already used). Re-pair them to bring them online.'**
  String dashboardRestoreNoneReconnected(int added);

  /// Snackbar after restore when the backup had no restore code.
  ///
  /// In en, this message translates to:
  /// **'{added} printer(s) restored (list only). Re-pair each printer to bring it online.'**
  String dashboardRestoreListOnly(int added);

  /// Snackbar after a restore that re-applied an existing dashboard (reordered / updated / removed tiles) with no brand-new printers added.
  ///
  /// In en, this message translates to:
  /// **'Dashboard restored to match your backup.'**
  String get dashboardRestoreApplied;

  /// Title of the dialog shown when a restore finds printers on the dashboard that the backup doesn't include.
  ///
  /// In en, this message translates to:
  /// **'Keep your current printers?'**
  String get dashboardRestoreExtrasTitle;

  /// Body of the restore keep-or-remove dialog; lists the printers the backup doesn't include.
  ///
  /// In en, this message translates to:
  /// **'These printers are on this dashboard but not in the backup: {names}. You can keep them alongside the restored printers, or remove them so the dashboard matches the backup exactly. Removed printers stay paired - you can re-add or restore them later.'**
  String dashboardRestoreExtrasBody(String names);

  /// Default button on the restore dialog: keep the extra printers alongside the restored ones (merge).
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get dashboardRestoreExtrasKeep;

  /// Button on the restore dialog: remove the extra printers so the dashboard matches the backup exactly.
  ///
  /// In en, this message translates to:
  /// **'Remove them'**
  String get dashboardRestoreExtrasRemove;

  /// Heading of the bottom sheet listing printers to remove.
  ///
  /// In en, this message translates to:
  /// **'Remove a printer'**
  String get dashboardRemoveSheetTitle;

  /// Subtitle showing a truncated printer id in the remove sheet.
  ///
  /// In en, this message translates to:
  /// **'id {id}…'**
  String dashboardPrinterIdShort(String id);

  /// Pairing-help item title: the Pi plugin must be installed before pairing.
  ///
  /// In en, this message translates to:
  /// **'First: install the Pi plugin'**
  String get dashboardPairingHelpPluginTitle;

  /// Pairing-help item body telling first-time users to install the Pi plugin and run MOONGATE_PAIR to get a pairing code.
  ///
  /// In en, this message translates to:
  /// **'Moongate requires its plugin to be running on your Klipper printer before pairing. After installation, run the MOONGATE_PAIR macro (or enter it in the Mainsail/Fluidd console) to get a pairing code or URL for QR-code pairing.'**
  String get dashboardPairingHelpPluginBody;

  /// Button label that opens the GitHub quick-start guide.
  ///
  /// In en, this message translates to:
  /// **'Open the quick-start guide here'**
  String get dashboardPairingHelpPluginAction;

  /// Tooltip/semantic label of the tile badge shown while the printer's Pi plugin is outdated.
  ///
  /// In en, this message translates to:
  /// **'Plugin update available'**
  String get pluginUpdateTooltip;

  /// Title of the plugin-update dialog.
  ///
  /// In en, this message translates to:
  /// **'Plugin update available'**
  String get pluginUpdateTitle;

  /// Body of the plugin-update dialog.
  ///
  /// In en, this message translates to:
  /// **'This printer is running Moongate plugin {current}. Version {latest} is available.'**
  String pluginUpdateBody(String current, String latest);

  /// Stands in for {current} when the plugin is too old to report a version.
  ///
  /// In en, this message translates to:
  /// **'an old version'**
  String get pluginUpdateVersionUnknown;

  /// Button that starts the one-tap plugin update.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get pluginUpdateNow;

  /// Instructions shown for plugins that predate the remote-update action.
  ///
  /// In en, this message translates to:
  /// **'This plugin version can\'t be updated from the app yet. On the printer\'s web interface: Mainsail (or Fluidd) → Software Updates → Moongate → Update.'**
  String get pluginUpdateManual;

  /// Update-dialog hint for a manual (hand-copied) plugin install, plugin 0.6.24+ reporting it can't self-update - the Software Updates panel doesn't apply there.
  ///
  /// In en, this message translates to:
  /// **'This plugin was installed by hand, so the printer can\'t update it itself. Update it the same way it was installed: copy the new plugin file over the old one, then restart Moonraker.'**
  String get pluginUpdateManualCopy;

  /// Hint shown instead of the update button while the printer is printing.
  ///
  /// In en, this message translates to:
  /// **'This printer is mid-print. Update once the print has finished.'**
  String get pluginUpdateBusyPrinting;

  /// Snackbar after the update request was accepted.
  ///
  /// In en, this message translates to:
  /// **'Update started. It runs on the printer in the background - the icon disappears once it\'s done (about a minute).'**
  String get pluginUpdateStarted;

  /// Snackbar when the update request failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the update. Use the printer\'s web interface: Software Updates → Moongate → Update.'**
  String get pluginUpdateFailed;

  /// Pairing-help item title: pairing only needs to happen once.
  ///
  /// In en, this message translates to:
  /// **'Pair once'**
  String get dashboardPairingHelpPairOnceTitle;

  /// Pairing-help item body for 'Pair once'.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR (or enter the GATE code) to add a printer - that link is saved in this app.'**
  String get dashboardPairingHelpPairOnceBody;

  /// Pairing-help item title: updating the app does not lose printers.
  ///
  /// In en, this message translates to:
  /// **'App updates keep your printers'**
  String get dashboardPairingHelpUpdatesTitle;

  /// Pairing-help item body for app updates.
  ///
  /// In en, this message translates to:
  /// **'Updating Moongate never needs a re-pair.'**
  String get dashboardPairingHelpUpdatesBody;

  /// Pairing-help item title about reinstalling or moving to a new phone.
  ///
  /// In en, this message translates to:
  /// **'Reinstalling or new phone?'**
  String get dashboardPairingHelpReinstallTitle;

  /// Pairing-help item body about backing up and restoring.
  ///
  /// In en, this message translates to:
  /// **'Back up first (Menu → Back up config), then Restore brings your printers back online - no re-pairing.'**
  String get dashboardPairingHelpReinstallBody;

  /// Pairing-help item title for the no-backup recovery path.
  ///
  /// In en, this message translates to:
  /// **'No backup?'**
  String get dashboardPairingHelpNoBackupTitle;

  /// Pairing-help item body for the no-backup recovery path. 'MOONGATE_RESET_OWNER' is a literal command name.
  ///
  /// In en, this message translates to:
  /// **'Run MOONGATE_RESET_OWNER on the printer\'s console, then pair again.'**
  String get dashboardPairingHelpNoBackupBody;

  /// Checkbox in the pairing-help dialog to stop it auto-showing on launch.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get dashboardDontShowAgain;

  /// Update banner text announcing a newer app version.
  ///
  /// In en, this message translates to:
  /// **'Update available - v{version}'**
  String dashboardUpdateAvailable(String version);

  /// Update banner button to dismiss the banner for now.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dashboardUpdateLater;

  /// Update banner button that opens the APK download link.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get dashboardUpdate;

  /// Empty-state title shown when no printers are configured.
  ///
  /// In en, this message translates to:
  /// **'No printers added yet'**
  String get dashboardEmptyTitle;

  /// Empty-state body prompting the user to pair their first printer.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to pair your first printer.'**
  String get dashboardEmptyBody;

  /// AppBar title of the pair-a-printer screen.
  ///
  /// In en, this message translates to:
  /// **'Add Printer'**
  String get pairingTitle;

  /// Intro text at the top of the pairing screen. 'MOONGATE_PAIR' is a literal console command.
  ///
  /// In en, this message translates to:
  /// **'Run MOONGATE_PAIR in your Klipper console - scan the QR or type the GATE code shown on the console.'**
  String get pairingIntro;

  /// Label for the printer-name text field.
  ///
  /// In en, this message translates to:
  /// **'Printer name'**
  String get pairingNameLabel;

  /// Placeholder example inside the printer-name field. 'Voron 2.4' is a printer model name.
  ///
  /// In en, this message translates to:
  /// **'e.g. Voron 2.4'**
  String get pairingNameHint;

  /// Button that opens the camera to scan the pairing QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get pairingScanButton;

  /// Subtext under the Scan QR button promoting it as the fast path.
  ///
  /// In en, this message translates to:
  /// **'Recommended - connects instantly'**
  String get pairingScanRecommended;

  /// Divider label between the QR-scan option and the manual GATE-code option.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get pairingOr;

  /// Label above the manual pairing-code entry. 'GATE' is the literal code prefix.
  ///
  /// In en, this message translates to:
  /// **'GATE code'**
  String get pairingGateCodeLabel;

  /// Helper text prompting the user to enter the GATE code.
  ///
  /// In en, this message translates to:
  /// **'Type the 8-digit code shown in your Klipper console.'**
  String get pairingGateCodeHint;

  /// Confirmation shown once both GATE-code boxes are filled correctly.
  ///
  /// In en, this message translates to:
  /// **'Code looks valid ✓'**
  String get pairingGateCodeValid;

  /// Warning that the manual GATE-code path is slower than scanning the QR.
  ///
  /// In en, this message translates to:
  /// **'Alternative method. Without the QR, the printer can take up to about a minute to come online - it\'s waiting for the secure tunnel to connect. Scan the QR code above for an instant connection.'**
  String get pairingGateCodeWarning;

  /// Scanner overlay message when camera permission was denied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission needed'**
  String get pairingCameraPermissionNeeded;

  /// Scanner overlay message when the camera cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get pairingCameraUnavailable;

  /// Button that closes the QR scanner without pairing.
  ///
  /// In en, this message translates to:
  /// **'Cancel scan'**
  String get pairingCancelScan;

  /// Confirmation banner after a successful QR scan, showing the enrollment code.
  ///
  /// In en, this message translates to:
  /// **'QR scanned - code {code}'**
  String pairingQrScanned(String code);

  /// Button that discards the scanned code and reopens the scanner.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get pairingRescan;

  /// Expandable section title for entering a custom printer address.
  ///
  /// In en, this message translates to:
  /// **'Advanced - printer on a custom network?'**
  String get pairingAdvancedTitle;

  /// Explanation of when to use the advanced custom-address field. Traefik, Caddy, NPM, Docker, Mainsail, Fluidd are product names.
  ///
  /// In en, this message translates to:
  /// **'Most people can leave this blank. If your printer is behind a reverse proxy (Traefik, Caddy, NPM) or in Docker, enter the same address you use to open its web page (Mainsail / Fluidd) in a browser.'**
  String get pairingAdvancedBody;

  /// Label for the advanced custom-address text field.
  ///
  /// In en, this message translates to:
  /// **'Printer address'**
  String get pairingAddressLabel;

  /// Example IP:port placeholder; not translatable text.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.50:7125'**
  String get pairingAddressHint;

  /// Primary button that submits the pairing request.
  ///
  /// In en, this message translates to:
  /// **'Pair printer'**
  String get pairingPairButton;

  /// Add-printer mode segment: the normal cloud pairing path (GATE code / QR, tunnel + LAN).
  ///
  /// In en, this message translates to:
  /// **'Moongate cloud'**
  String get pairingModeCloud;

  /// Add-printer mode segment: the cloudless direct-connection path over LAN or the user's own VPN.
  ///
  /// In en, this message translates to:
  /// **'Direct (LAN/VPN)'**
  String get pairingModeDirect;

  /// Intro text at the top of the pairing screen when Direct (LAN/VPN) mode is selected.
  ///
  /// In en, this message translates to:
  /// **'Connects straight to the printer over your network or your own VPN - no cloud account, works offline. The printer must be installed in LAN-only mode.'**
  String get pairingDirectIntro;

  /// Subtext under the Scan QR button in Direct mode. 'MOONGATE_PAIR' is a literal console command.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR from MOONGATE_PAIR, or enter the address below'**
  String get pairingDirectScanHint;

  /// Helper text under the Direct-mode address field. Mainsail and Fluidd are product names.
  ///
  /// In en, this message translates to:
  /// **'The address you use for Mainsail / Fluidd on your network'**
  String get pairingDirectAddressHelper;

  /// Primary button in Direct mode - adds the printer locally, no cloud pairing.
  ///
  /// In en, this message translates to:
  /// **'Add printer'**
  String get pairingAddButton;

  /// Confirmation banner after scanning a Direct-mode (moongate://lan) QR, showing the printer's LAN address.
  ///
  /// In en, this message translates to:
  /// **'LAN printer scanned - {url}'**
  String pairingLanScanned(String url);

  /// Hint inside the empty printer-name field; {name} cycles through pairingNameHintExamples every ~2s.
  ///
  /// In en, this message translates to:
  /// **'e.g. {name}'**
  String pairingNameHintCycled(String name);

  /// Pipe-separated example printer names cycled in the name hint. Mostly printer models (keep as-is); the fun ones may be localised.
  ///
  /// In en, this message translates to:
  /// **'Voron 2.4|RatRig 300|Wilma|2.4 V3309|Printy McPrintface'**
  String get pairingNameHintExamples;

  /// Error when tapping Pair/Add with an empty printer-name field. Naming is required; there is no default name.
  ///
  /// In en, this message translates to:
  /// **'Give your printer a name first - it\'s how you\'ll spot it on the dashboard.'**
  String get pairingErrorNoName;

  /// Title of the info panel listing what Direct (LAN/VPN) mode cannot do.
  ///
  /// In en, this message translates to:
  /// **'Direct mode limitations'**
  String get pairingDirectCaveatsTitle;

  /// Bullet list of Direct-mode limitations and prerequisites. 'trusted_clients' is a literal Moonraker config key; keep the newline bullets.
  ///
  /// In en, this message translates to:
  /// **'• Print notifications won\'t work\n• Away from home, the app connects only through your own VPN\n• Your phone\'s network (or VPN subnet) must be in Moonraker\'s trusted_clients\n• Give the printer a fixed address (DHCP reservation) - the app stores it'**
  String get pairingDirectCaveats;

  /// Error when tapping Add in Direct mode with no address typed and no QR scanned.
  ///
  /// In en, this message translates to:
  /// **'Enter the printer\'s address, or scan its QR code.'**
  String get pairingErrorNoAddress;

  /// Helper text above the restore-from-backup button.
  ///
  /// In en, this message translates to:
  /// **'Reinstalling? Restore your saved printers from a backup file. You\'ll still re-pair each one to bring it online.'**
  String get pairingRestoreHint;

  /// Button that opens a file picker to restore printers from a backup file.
  ///
  /// In en, this message translates to:
  /// **'Import config from file'**
  String get pairingImportButton;

  /// Button that opens the bug-report sheet pre-filled with the pairing state.
  ///
  /// In en, this message translates to:
  /// **'Trouble pairing? Send a report'**
  String get pairingReportButton;

  /// Title of the dialog shown when camera permission is permanently denied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get pairingCameraPermissionTitle;

  /// Body of the permanently-denied camera-permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Moongate needs camera access to scan QR codes.\n\nOpen Settings → Apps → Moongate → Permissions and enable Camera, then come back and try again.'**
  String get pairingCameraPermissionBody;

  /// Button that opens the OS app-settings page so the user can grant camera permission.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get pairingOpenSettings;

  /// Error when the scanned QR is not a Moongate pairing code.
  ///
  /// In en, this message translates to:
  /// **'Not a Moongate QR code. Run MOONGATE_PAIR on the printer to generate one.'**
  String get pairingErrorNotMoongateQr;

  /// Error when the scanned QR uses an unsupported older pairing format.
  ///
  /// In en, this message translates to:
  /// **'This QR code is from an older Moongate version. Update the Pi to v0.3.0 first.'**
  String get pairingErrorOldQr;

  /// Error when the user taps Pair without providing a QR scan or GATE code.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code, or type the GATE code from the printer console.'**
  String get pairingErrorNoCode;

  /// Error when the advanced custom address cannot be parsed.
  ///
  /// In en, this message translates to:
  /// **'That printer address doesn\'t look right - try e.g. 192.168.1.50:7125'**
  String get pairingErrorBadAddress;

  /// Generic pairing failure message with the underlying error detail.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed: {error}'**
  String pairingErrorFailed(String error);

  /// Snackbar shown when the chosen restore file is not a valid Moongate backup.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file - please pick a Moongate config file.'**
  String get pairingImportInvalidFile;

  /// Snackbar shown when a restore file contains no printers to add.
  ///
  /// In en, this message translates to:
  /// **'No new printers found in that file.'**
  String get pairingImportNoNewPrinters;

  /// Snackbar after restoring printers when some reconnected automatically.
  ///
  /// In en, this message translates to:
  /// **'{count} printer(s) restored - {reconnected} reconnected, coming back online.'**
  String pairingImportRestoredReconnected(int count, int reconnected);

  /// Snackbar after restoring printers when the user must re-pair each one.
  ///
  /// In en, this message translates to:
  /// **'{count} printer(s) restored - re-pair each Pi to bring it online.'**
  String pairingImportRestoredRepair(int count);

  /// Title of the custom-theme colour editor screen.
  ///
  /// In en, this message translates to:
  /// **'Custom theme'**
  String get customThemeTitle;

  /// Tooltip on the app-bar action that reverts all colour slots to defaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get customThemeResetTooltip;

  /// Title of the confirmation dialog before resetting the custom theme.
  ///
  /// In en, this message translates to:
  /// **'Reset custom theme?'**
  String get customThemeResetConfirmTitle;

  /// Body of the confirmation dialog explaining what resetting the custom theme does.
  ///
  /// In en, this message translates to:
  /// **'All five colour slots will be reverted to the default purple-on-dark palette.'**
  String get customThemeResetConfirmBody;

  /// Confirm button that resets the custom theme to defaults.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get customThemeReset;

  /// Section label above the live preview tile in the custom-theme editor.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get customThemePreview;

  /// Label for the accent colour slot.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get customThemeAccent;

  /// Description of where the accent colour is used.
  ///
  /// In en, this message translates to:
  /// **'Buttons, FAB, progress bars, links'**
  String get customThemeAccentDesc;

  /// Label for the page-background colour slot.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get customThemeBackground;

  /// Description of where the page-background colour is used.
  ///
  /// In en, this message translates to:
  /// **'Behind every screen'**
  String get customThemeBackgroundDesc;

  /// Label for the surface (cards and tiles) colour slot.
  ///
  /// In en, this message translates to:
  /// **'Cards & tiles'**
  String get customThemeSurface;

  /// Description of where the surface colour is used.
  ///
  /// In en, this message translates to:
  /// **'Dashboard tiles, sheets, drawer'**
  String get customThemeSurfaceDesc;

  /// Label for the text colour slot.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get customThemeText;

  /// Description of where the text colour is used.
  ///
  /// In en, this message translates to:
  /// **'Body and heading text on surfaces'**
  String get customThemeTextDesc;

  /// Label for the error/stop colour slot.
  ///
  /// In en, this message translates to:
  /// **'Error / Stop'**
  String get customThemeError;

  /// Description of where the error/stop colour is used.
  ///
  /// In en, this message translates to:
  /// **'Destructive actions, error overlays'**
  String get customThemeErrorDesc;

  /// Label for the emergency-stop colour slot.
  ///
  /// In en, this message translates to:
  /// **'E-STOP button'**
  String get customThemeEstop;

  /// Description of where the E-stop colour is used.
  ///
  /// In en, this message translates to:
  /// **'Emergency-stop ring and icon'**
  String get customThemeEstopDesc;

  /// Label above the grid of preset colours in the colour picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get customThemePresets;

  /// Inline error shown when the typed hex value is not a valid 6-digit colour.
  ///
  /// In en, this message translates to:
  /// **'Not a valid hex colour'**
  String get customThemeInvalidHex;

  /// Placeholder printer name shown in the custom-theme preview tile.
  ///
  /// In en, this message translates to:
  /// **'Sample printer'**
  String get customThemeSamplePrinter;

  /// Sample 'Printing' status label shown in the custom-theme preview tile.
  ///
  /// In en, this message translates to:
  /// **'Printing'**
  String get customThemePrinting;

  /// Snackbar shown when a pause command could not reach the printer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach printer - pause failed'**
  String get tilePauseFailed;

  /// Snackbar shown when a resume command could not reach the printer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach printer - resume failed'**
  String get tileResumeFailed;

  /// Snackbar prompting the user to tap stop a second time to confirm cancelling the print.
  ///
  /// In en, this message translates to:
  /// **'Press STOP again to cancel the print'**
  String get tileStopAgainToCancel;

  /// Connection label shown when the printer is reached over the local network.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get tileLocal;

  /// Connection label shown when the printer is reached over the remote tunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel'**
  String get tileTunnel;

  /// Status label/badge shown while the printer is actively printing.
  ///
  /// In en, this message translates to:
  /// **'Printing'**
  String get tilePrinting;

  /// Status label/badge shown while the print is paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get tilePaused;

  /// Tooltip on the resume-print control button.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get tileResume;

  /// Tooltip on the pause-print control button.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get tilePause;

  /// Tooltip on the stop button when a second tap is required to confirm cancelling.
  ///
  /// In en, this message translates to:
  /// **'Confirm stop'**
  String get tileConfirmStop;

  /// Tooltip on the stop-print control button.
  ///
  /// In en, this message translates to:
  /// **'Stop print'**
  String get tileStopPrint;

  /// Tooltip on the firmware-restart button shown when the printer is idle.
  ///
  /// In en, this message translates to:
  /// **'Firmware restart'**
  String get tileFirmwareRestart;

  /// Tooltip on the red emergency-stop triangle under the connection label; double-tap triggers it.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop · double-tap'**
  String get tileEmergencyStop;

  /// Snackbar shown when an emergency-stop command could not reach the printer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach printer - emergency stop failed'**
  String get tileEmergencyStopFailed;

  /// Idle-row label shown when the last print finished successfully.
  ///
  /// In en, this message translates to:
  /// **'Print complete'**
  String get tilePrintComplete;

  /// Idle-row label shown when the last print was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Print cancelled'**
  String get tilePrintCancelled;

  /// Idle-row label shown when the printer is in an error state.
  ///
  /// In en, this message translates to:
  /// **'Printer error'**
  String get tilePrinterError;

  /// Idle-row label shown while Klipper firmware is starting up. 'Klipper' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Klipper starting'**
  String get tileKlipperStarting;

  /// Idle-row label shown when the printer is ready and idle.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get tileReady;

  /// Label shown when the printer is unreachable on any path.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get tileOffline;

  /// Probe overlay label shown while the Pi has not yet sent its first heartbeat.
  ///
  /// In en, this message translates to:
  /// **'Starting up…'**
  String get tileStartingUp;

  /// Probe overlay label shown when the Pi is reachable but the printer is idle/waiting.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get tileConnected;

  /// Probe overlay label shown while the first poll is in flight.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get tileConnecting;

  /// Probe overlay sub-text shown when the printer is offline.
  ///
  /// In en, this message translates to:
  /// **'Printer unreachable'**
  String get tilePrinterUnreachable;

  /// Probe overlay sub-text shown while waiting for the Pi's first heartbeat.
  ///
  /// In en, this message translates to:
  /// **'Waiting for first heartbeat'**
  String get tileWaitingForHeartbeat;

  /// Probe overlay sub-text shown when the printer is reachable but idle.
  ///
  /// In en, this message translates to:
  /// **'Printer idle'**
  String get tilePrinterIdle;

  /// Probe overlay sub-text shown while the first poll is in flight.
  ///
  /// In en, this message translates to:
  /// **'Reaching printer'**
  String get tileReachingPrinter;

  /// Tooltip on the tunnel-status dot when remote access is available.
  ///
  /// In en, this message translates to:
  /// **'Remote access ready'**
  String get tileRemoteReady;

  /// Tooltip on the tunnel-status dot while the remote tunnel is still establishing.
  ///
  /// In en, this message translates to:
  /// **'Remote connecting…'**
  String get tileRemoteConnecting;

  /// Status badge shown when the printer is in standby/idle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get tileIdle;

  /// Status badge shown when the print has completed.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tileDone;

  /// Status badge shown when the print was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tileCancelled;

  /// Tooltip on the × in a Done/Cancelled status badge.
  ///
  /// In en, this message translates to:
  /// **'Clear and set to idle'**
  String get tileClearJobTooltip;

  /// Snackbar shown when clearing the finished job (SDCARD_RESET_FILE) failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reset the printer'**
  String get tileClearJobFailed;

  /// Drawer row title for the custom dashboard background image setting.
  ///
  /// In en, this message translates to:
  /// **'Dashboard background'**
  String get dashboardBackgroundTitle;

  /// Subtitle for the dashboard background row when no custom image is set.
  ///
  /// In en, this message translates to:
  /// **'None - theme colour'**
  String get dashboardBackgroundNone;

  /// Subtitle for the dashboard background row when a custom image is set.
  ///
  /// In en, this message translates to:
  /// **'Custom image'**
  String get dashboardBackgroundCustom;

  /// Tooltip on the button that clears the custom dashboard background.
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get dashboardBackgroundRemove;

  /// Snackbar confirming a new dashboard background image was applied.
  ///
  /// In en, this message translates to:
  /// **'Background updated'**
  String get dashboardBackgroundSet;

  /// Icon-guide section header for the action buttons on a printer tile.
  ///
  /// In en, this message translates to:
  /// **'Tile buttons'**
  String get uiGuideSectionTileButtons;

  /// Icon-guide entry title for the folder / print-a-file button.
  ///
  /// In en, this message translates to:
  /// **'Print a file'**
  String get uiGuideFilesTitle;

  /// Icon-guide description for the folder / print-a-file button.
  ///
  /// In en, this message translates to:
  /// **'Browse the printer\'s stored G-code files and start one.'**
  String get uiGuideFilesDesc;

  /// Icon-guide entry title for the macros button.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get uiGuideMacrosTitle;

  /// Icon-guide description for the macros button.
  ///
  /// In en, this message translates to:
  /// **'Run one of the printer\'s Klipper macros.'**
  String get uiGuideMacrosDesc;

  /// Icon-guide entry title for the power on/off button.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get uiGuidePowerTitle;

  /// Icon-guide description for the power on/off button.
  ///
  /// In en, this message translates to:
  /// **'Switch the printer on or off, when it has a power device.'**
  String get uiGuidePowerDesc;

  /// Icon-guide entry title for the lighting bulb button.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get uiGuideLightingTitle;

  /// Icon-guide description for the lighting bulb button.
  ///
  /// In en, this message translates to:
  /// **'Toggle the printer\'s light; the bulb glows when it\'s on.'**
  String get uiGuideLightingDesc;

  /// Icon-guide entry title for the camera view (eye) button.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get uiGuideCameraViewTitle;

  /// Icon-guide description for the camera view (eye) button.
  ///
  /// In en, this message translates to:
  /// **'Open the live camera full-screen.'**
  String get uiGuideCameraViewDesc;

  /// Icon-guide entry title for the camera-config gear button.
  ///
  /// In en, this message translates to:
  /// **'Camera setup'**
  String get uiGuideCameraSetupTitle;

  /// Icon-guide description for the camera-config gear button.
  ///
  /// In en, this message translates to:
  /// **'Point a tile at a camera that isn\'t wired into Klipper.'**
  String get uiGuideCameraSetupDesc;

  /// Icon-guide entry title for the × that clears a finished or cancelled job.
  ///
  /// In en, this message translates to:
  /// **'Clear a finished print'**
  String get uiGuideClearJobTitle;

  /// Icon-guide description for the × that clears a finished or cancelled job.
  ///
  /// In en, this message translates to:
  /// **'Tap the × on a Done or Cancelled tile to set it back to Idle.'**
  String get uiGuideClearJobDesc;

  /// Status badge shown when the printer is in an error state.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get tileError;

  /// Status badge shown while Klipper is reachable but still initialising.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get tileStarting;

  /// Status badge shown before the first poll completes.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get tileConnectingBadge;

  /// Title of the App lock settings screen and the master enable/disable switch.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockTitle;

  /// Introductory paragraph explaining what the app lock does.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN - and optionally your fingerprint or face - before Moongate will open. The lock always appears when the app is started fresh.'**
  String get appLockIntro;

  /// Subtitle under the App lock enable switch.
  ///
  /// In en, this message translates to:
  /// **'PIN required to open the app'**
  String get appLockSubtitle;

  /// Title of the biometric unlock toggle in App lock settings.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get appLockBiometricTitle;

  /// Subtitle under the biometric unlock toggle.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face - PIN stays as a fallback'**
  String get appLockBiometricSubtitle;

  /// List tile that opens the change-PIN flow in App lock settings.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get appLockChangePin;

  /// Label for the auto-lock timeout setting and the title of its option picker dialog.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get appLockAutoLock;

  /// Snackbar confirmation shown after the PIN is successfully changed.
  ///
  /// In en, this message translates to:
  /// **'PIN updated'**
  String get appLockPinUpdated;

  /// Title of the sheet where the user enters a new PIN.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get appLockChoosePinTitle;

  /// Subtitle of the choose-PIN sheet. '4-6' is a digit-length range.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-6 digits'**
  String get appLockChoosePinSubtitle;

  /// Title of the sheet where the user re-enters the PIN to confirm it.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get appLockConfirmPinTitle;

  /// Validation error shown when the confirmation PIN differs from the first entry.
  ///
  /// In en, this message translates to:
  /// **'PINs don\'t match'**
  String get appLockPinsDontMatch;

  /// Title of the sheet that asks the user to verify their existing PIN.
  ///
  /// In en, this message translates to:
  /// **'Enter current PIN'**
  String get appLockEnterCurrentPin;

  /// Auto-lock timeout option: re-lock as soon as the app is backgrounded.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get appLockTimeoutImmediately;

  /// Auto-lock timeout option: re-lock one minute after backgrounding.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get appLockTimeoutOneMinute;

  /// Auto-lock timeout option: re-lock five minutes after backgrounding.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get appLockTimeoutFiveMinutes;

  /// Auto-lock timeout option: re-lock fifteen minutes after backgrounding.
  ///
  /// In en, this message translates to:
  /// **'After 15 minutes'**
  String get appLockTimeoutFifteenMinutes;

  /// Auto-lock timeout option: never re-lock a running app, only on a fresh launch.
  ///
  /// In en, this message translates to:
  /// **'Only on app launch'**
  String get appLockTimeoutColdLaunch;

  /// Title on the full-screen lock prompting the user to enter their PIN.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get lockEnterPin;

  /// Subtitle on the lock screen indicating the app is currently locked.
  ///
  /// In en, this message translates to:
  /// **'Moongate is locked'**
  String get lockSubtitle;

  /// Lockout countdown shown after too many wrong PIN attempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s'**
  String lockTooManyAttempts(int seconds);

  /// Error shown when an entered PIN is incorrect.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get lockWrongPin;

  /// Button on the lock screen that triggers the biometric prompt.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get lockUseBiometrics;

  /// Link on the lock screen that starts the reset-app escape hatch.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgotPin;

  /// Reason string shown by the OS biometric dialog when unlocking the app.
  ///
  /// In en, this message translates to:
  /// **'Unlock Moongate'**
  String get lockBiometricReason;

  /// Title of the confirmation dialog for the 'Forgot PIN?' reset.
  ///
  /// In en, this message translates to:
  /// **'Reset Moongate?'**
  String get lockResetTitle;

  /// Body of the reset confirmation dialog. 'MOONGATE_PAIR' is a literal command name.
  ///
  /// In en, this message translates to:
  /// **'This removes the app lock and clears the paired printers from this device so you can start over. Your printers are not deleted - re-pair them by running MOONGATE_PAIR on each one.'**
  String get lockResetBody;

  /// Confirm button that resets the app from the 'Forgot PIN?' dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get lockResetConfirm;

  /// Button under the PIN keypad that submits a variable-length PIN.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pinContinue;

  /// Error-overlay text shown when the printer's remote access isn't up yet; auto-retries after the given number of seconds.
  ///
  /// In en, this message translates to:
  /// **'Printer is starting up. Retrying in {seconds}s…'**
  String printerStartingUpRetry(int seconds);

  /// Error-overlay text when fetching printer access fails. {error} is a technical error string.
  ///
  /// In en, this message translates to:
  /// **'Could not reach printer: {error}'**
  String printerCouldNotReach(String error);

  /// Switch in the edit-printer dialog that flips a cloud-paired printer to the cloudless direct connection and back.
  ///
  /// In en, this message translates to:
  /// **'Direct (LAN/VPN) mode'**
  String get printerDirectModeToggle;

  /// Subtitle under the Direct-mode switch explaining what it does and its prerequisites.
  ///
  /// In en, this message translates to:
  /// **'Talk to this printer only over your network or VPN - no cloud. Needs the printer address, and the printer installed in LAN-only mode.'**
  String get printerDirectModeSubtitle;

  /// Address-field error when saving with Direct mode on but no address set.
  ///
  /// In en, this message translates to:
  /// **'Direct mode needs the printer address'**
  String get printerDirectModeNeedsAddress;

  /// Snackbar after switching a printer to Direct (LAN/VPN) mode.
  ///
  /// In en, this message translates to:
  /// **'Direct mode on - this printer now connects over your network only'**
  String get printerDirectModeOn;

  /// Snackbar after switching a printer back from Direct mode to the cloud connection.
  ///
  /// In en, this message translates to:
  /// **'Direct mode off - cloud connection restored'**
  String get printerDirectModeOff;

  /// Snackbar confirming the custom printer address override was removed.
  ///
  /// In en, this message translates to:
  /// **'Custom address cleared'**
  String get printerAddressCleared;

  /// Snackbar confirming the custom printer address override was saved.
  ///
  /// In en, this message translates to:
  /// **'Printer address updated'**
  String get printerAddressUpdated;

  /// Error-overlay text when the WebView fails to load over the Cloudflare tunnel. 'Cloudflare' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare tunnel unreachable.\n{description}'**
  String printerTunnelUnreachable(String description);

  /// Snack bar shown when, over the tunnel, a link inside the printer page points at a private / local address (Spoolman on the Pi, a camera's LAN address) that cannot be reached from away. {host} is that address.
  ///
  /// In en, this message translates to:
  /// **'That link is on the printer\'s own network ({host}) and can\'t be reached from here. Open it when you\'re on the same network.'**
  String printerLinkPrinterNetworkOnly(String host);

  /// Error-overlay text when the main page returns a server error (e.g. Cloudflare 502 while the Pi's web stack is still booting behind a live tunnel); auto-retries after the given number of seconds.
  ///
  /// In en, this message translates to:
  /// **'The printer\'s web interface isn\'t answering yet. This is normal for a minute or so after switching on. Retrying in {seconds}s…'**
  String printerWebUiRetry(int seconds);

  /// Error-overlay text on the printer page when Local-only mode is active and the printer has no reachable LAN address. 'Local only' matches localOnlyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remote access is switched off (Local only) and this printer isn\'t reachable on your network.'**
  String get printerLocalOnlyNoLan;

  /// Menu switch title: reveals the app-bar cloud toggle that turns remote (tunnel) connections off.
  ///
  /// In en, this message translates to:
  /// **'Local-only button'**
  String get localOnlyButtonTitle;

  /// Menu switch subtitle for the Local-only button.
  ///
  /// In en, this message translates to:
  /// **'A button in the top bar that turns remote (tunnel) connections off, so only printers on your network connect'**
  String get localOnlyButtonSubtitle;

  /// Tooltip on the app-bar cloud toggle that switches remote (tunnel) connections off and on.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get localOnlyTooltip;

  /// Snackbar shown when the Local-only toggle is switched ON (remote/tunnel disabled).
  ///
  /// In en, this message translates to:
  /// **'Remote connections off - local network only'**
  String get localOnlySnackOn;

  /// Snackbar shown when the Local-only toggle is switched OFF (remote/tunnel restored).
  ///
  /// In en, this message translates to:
  /// **'Remote connections back on'**
  String get localOnlySnackOff;

  /// Tooltip on the app-bar edit button and title of the edit-printer dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit printer'**
  String get printerEdit;

  /// App-bar subtitle indicating the printer is loaded directly over the LAN.
  ///
  /// In en, this message translates to:
  /// **'Local network'**
  String get printerLocalNetwork;

  /// App-bar subtitle indicating the printer is loaded remotely through the Moongate tunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel via Moongate'**
  String get printerTunnelVia;

  /// Tooltip on the printer detail screen's app-bar button that opens the full-screen Moongate camera view.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get printerCameraTooltip;

  /// Tooltip on the printer detail screen's app-bar button that holds the page in landscape; tapping again returns to the app's rotation setting.
  ///
  /// In en, this message translates to:
  /// **'Rotate screen'**
  String get printerRotateTooltip;

  /// Tooltip on the printer page's app-bar button that switches the page to the printer's other web interface (Mainsail / Fluidd). {name} is the interface it switches TO.
  ///
  /// In en, this message translates to:
  /// **'Switch to {name}'**
  String printerSwitchUiTooltip(String name);

  /// Title of the picker sheet listing the printer's web interfaces when it serves three or more.
  ///
  /// In en, this message translates to:
  /// **'Open with'**
  String get printerOpenWith;

  /// Subtitle of one interface in the picker: the port it is served on.
  ///
  /// In en, this message translates to:
  /// **'port {port}'**
  String printerUiPort(int port);

  /// Shown on the full-screen camera view while the first status poll is in flight.
  ///
  /// In en, this message translates to:
  /// **'Connecting to camera…'**
  String get cameraConnecting;

  /// Shown on the full-screen camera view when the printer reports no webcam and no custom camera is set.
  ///
  /// In en, this message translates to:
  /// **'No camera configured for this printer.'**
  String get cameraNoCamera;

  /// Tooltip on the tile / full-screen button that opens the camera picker sheet - shown only when the printer reports more than one camera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get cameraSwitchTooltip;

  /// Title of the camera picker bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get cameraPickerTitle;

  /// Intro line under the camera picker sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Pick which camera to show for this printer.'**
  String get cameraPickerIntro;

  /// Footnote at the bottom of the camera picker sheet - cameras are added/renamed in Mainsail/Fluidd, not in the app.
  ///
  /// In en, this message translates to:
  /// **'Cameras are managed in your printer\'s web interface.'**
  String get cameraPickerHint;

  /// Title of the chamber sensor picker sheet (opened by holding the chamber temperature chip).
  ///
  /// In en, this message translates to:
  /// **'Chamber sensor'**
  String get chamberPickerTitle;

  /// Intro line under the chamber picker sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Pick which sensor the chamber reading uses for this printer.'**
  String get chamberPickerIntro;

  /// First row of the chamber picker: let the app choose the sensor (the one named exactly 'chamber', else the first whose name contains 'chamber').
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get chamberPickerAuto;

  /// Subtitle of the Auto row naming the sensor it currently resolves to. {name} is that sensor's name.
  ///
  /// In en, this message translates to:
  /// **'uses {name}'**
  String chamberPickerAutoUses(String name);

  /// Subtitle of the Auto row when the printer has no sensor whose name contains 'chamber'.
  ///
  /// In en, this message translates to:
  /// **'no sensor named chamber'**
  String get chamberPickerAutoNone;

  /// Section label above the sensors whose name contains 'chamber'.
  ///
  /// In en, this message translates to:
  /// **'Chamber sensors'**
  String get chamberPickerSectionChamber;

  /// Section label above every other temperature sensor on the printer.
  ///
  /// In en, this message translates to:
  /// **'Other sensors'**
  String get chamberPickerSectionOther;

  /// Footnote at the bottom of the chamber picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Saved for this printer. Used on every dashboard, at home and over the tunnel, and by the temperature alerts.'**
  String get chamberPickerHint;

  /// Shown in the chamber picker when the printer did not answer with any temperature sensors.
  ///
  /// In en, this message translates to:
  /// **'No temperature sensors reported. Try again when the printer is online.'**
  String get chamberPickerEmpty;

  /// Title of the print queue sheet (Moonraker's job queue).
  ///
  /// In en, this message translates to:
  /// **'Print queue'**
  String get queueTitle;

  /// Short label on the Queue chip (single-printer tool row and the Start a print header); a count may follow it.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueChip;

  /// Queue state pill: the next job will start when the printer is idle.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get queueStateReady;

  /// Queue state pill: the queue will not start the next job until the user taps Start queue.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get queueStatePaused;

  /// Queue state pill: Moonraker is loading the next job.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get queueStateLoading;

  /// Queue state pill: Moonraker is starting the next job.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get queueStateStarting;

  /// Intro line under the queue title while the queue is running.
  ///
  /// In en, this message translates to:
  /// **'The next job starts when the printer is idle.'**
  String get queueIntroReady;

  /// Intro line under the queue title while the queue is paused.
  ///
  /// In en, this message translates to:
  /// **'Paused. Tap Start queue to run the next job.'**
  String get queueIntroPaused;

  /// Shown in the queue sheet when nothing is queued.
  ///
  /// In en, this message translates to:
  /// **'Nothing queued. Add files from Start a print, or tap Add files below.'**
  String get queueEmpty;

  /// Shown when the printer did not answer a queue request.
  ///
  /// In en, this message translates to:
  /// **'The printer did not answer. Try again.'**
  String get queueFailed;

  /// Button in the queue sheet that opens the file list in add-to-queue mode.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get queueAddFiles;

  /// Button that starts the queue (Moonraker job_queue start).
  ///
  /// In en, this message translates to:
  /// **'Start queue'**
  String get queueStart;

  /// Button that pauses the queue (Moonraker job_queue pause).
  ///
  /// In en, this message translates to:
  /// **'Pause queue'**
  String get queuePause;

  /// Button / dialog title that removes every queued job.
  ///
  /// In en, this message translates to:
  /// **'Clear queue'**
  String get queueClear;

  /// Body of the confirm dialog before clearing the queue.
  ///
  /// In en, this message translates to:
  /// **'Remove every queued job? The print that is running is not affected.'**
  String get queueClearConfirm;

  /// Tooltip of the per-job button that moves it to the front of the queue (Moonraker can only jump to the front, not reorder freely).
  ///
  /// In en, this message translates to:
  /// **'Move to front'**
  String get queueMoveToFront;

  /// Tooltip of the per-job button that removes it from the queue.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get queueRemove;

  /// Subtitle of the first queued job while the queue is running.
  ///
  /// In en, this message translates to:
  /// **'Starts when the printer is idle'**
  String get queueStartsWhenIdle;

  /// Label of the 'Up next' line on the single-printer status card, followed by the first queued file.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get queueUpNext;

  /// Short label of the 'Next' line on a dashboard tile, followed by the first queued file.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get queueNext;

  /// How many jobs are queued, shown after the Up next line and on the Queue chip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 queued} other{{count} queued}}'**
  String queueCount(int count);

  /// Tooltip of the per-file button in Start a print that adds the file to the queue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get queueAddTooltip;

  /// Toast after a file was added to the queue. {count} is how many jobs are now queued.
  ///
  /// In en, this message translates to:
  /// **'Queued, {count} in line'**
  String queueAddedToast(int count);

  /// Toast after the queue was started.
  ///
  /// In en, this message translates to:
  /// **'Queue started'**
  String get queueStartedToast;

  /// Toast after the queue was paused.
  ///
  /// In en, this message translates to:
  /// **'Queue paused'**
  String get queuePausedToast;

  /// Toast after a job was moved to the front.
  ///
  /// In en, this message translates to:
  /// **'Moved to the front'**
  String get queueMovedToast;

  /// Toast after a job was removed from the queue.
  ///
  /// In en, this message translates to:
  /// **'Removed from the queue'**
  String get queueRemovedToast;

  /// Footnote in the queue sheet when Moonraker's [job_queue] automatic_transition is off: the queue pauses after each job it loads. Names the config line to change it; keep the config text as is.
  ///
  /// In en, this message translates to:
  /// **'This printer runs one queued job per Start, then pauses. To run the whole queue unattended, add [job_queue] with automatic_transition: True to moonraker.conf and restart Moonraker.'**
  String get queueHintManual;

  /// Footnote in the queue sheet when Moonraker's [job_queue] automatic_transition is on.
  ///
  /// In en, this message translates to:
  /// **'This printer runs through the whole queue on its own.'**
  String get queueHintAuto;

  /// Intro line of Start a print while it is in add-to-queue mode (tap a file to queue it).
  ///
  /// In en, this message translates to:
  /// **'Tap a file to add it to the queue.'**
  String get queueModeIntro;

  /// Fallback label in the camera picker for a camera whose Moonraker entry has no name; {number} is its 1-based position.
  ///
  /// In en, this message translates to:
  /// **'Camera {number}'**
  String cameraFallbackName(int number);

  /// Dismissible hint on the printer page, shown only over the tunnel for an external camera, pointing the user to the native full-screen camera view.
  ///
  /// In en, this message translates to:
  /// **'Webcam won\'t load here remotely - open the Moongate camera.'**
  String get cameraHintBody;

  /// Button on the camera-discoverability hint that opens the full-screen Moongate camera view.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get cameraHintOpen;

  /// Shown with a spinner in the webcam box while the first frame is still being fetched - on-demand cameras (go2rtc) take a moment to start.
  ///
  /// In en, this message translates to:
  /// **'Camera waking up…'**
  String get webcamWakingUp;

  /// Shown in the webcam box when every fetch failed and the wake window gave up - the camera is off or its address is wrong.
  ///
  /// In en, this message translates to:
  /// **'Camera unreachable, check its address'**
  String get webcamUnreachable;

  /// Unreachable-camera message when the printer also reports an outdated Moongate plugin - old plugins have served broken camera info, so the plugin is the first thing to try.
  ///
  /// In en, this message translates to:
  /// **'Camera unreachable. The printer\'s plugin is out of date, updating it may fix the camera.'**
  String get webcamUnreachableOldPlugin;

  /// Tappable notice on the webcam tile while a dead custom camera override has been set aside and the printer's own camera is shown instead - tapping opens the camera dialog.
  ///
  /// In en, this message translates to:
  /// **'Custom camera unreachable'**
  String get customCameraDownNotice;

  /// Tappable notice on the webcam tile while the camera address from the printer's own webcam config keeps failing and the default camera path is shown instead - tapping opens the camera dialog.
  ///
  /// In en, this message translates to:
  /// **'Configured camera unreachable'**
  String get configuredCameraDownNotice;

  /// Heading on the full-screen error overlay when the printer cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Printer unreachable'**
  String get printerUnreachable;

  /// Button on the error overlay that retries loading via the tunnel instead of the LAN.
  ///
  /// In en, this message translates to:
  /// **'Use tunnel'**
  String get printerUseTunnel;

  /// Validation error under the printer-address field when the value can't be parsed.
  ///
  /// In en, this message translates to:
  /// **'Try e.g. 192.168.1.50:7125'**
  String get printerAddressInvalid;

  /// Label for the printer-name text field in the edit-printer dialog.
  ///
  /// In en, this message translates to:
  /// **'Printer name'**
  String get printerNameLabel;

  /// Label for the optional advanced printer-address override field.
  ///
  /// In en, this message translates to:
  /// **'Printer address (advanced)'**
  String get printerAddressLabel;

  /// Example IP:port placeholder; not translatable text.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.50:7125'**
  String get printerAddressHint;

  /// Helper text under the advanced printer-address field explaining when to set it.
  ///
  /// In en, this message translates to:
  /// **'Only for reverse-proxy / Docker setups. Leave blank to use automatic discovery.'**
  String get printerAddressHelper;

  /// Title of the feedback bottom sheet when opened from the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get feedbackTitle;

  /// Title of the feedback bottom sheet when opened from the pairing screen.
  ///
  /// In en, this message translates to:
  /// **'Trouble pairing?'**
  String get feedbackTroublePairing;

  /// Explanatory text under the feedback title when opened from the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Tell us what\'s happening. Your app version, device, network and printer details are attached automatically to help us track it down.'**
  String get feedbackDescription;

  /// Explanatory text under the feedback title when opened from the pairing screen.
  ///
  /// In en, this message translates to:
  /// **'Describe what happens when you try to add the printer. Your network + discovery details are attached automatically so we can see why it isn\'t connecting.'**
  String get feedbackPairingDescription;

  /// Label for the optional dropdown selecting which printer the report concerns.
  ///
  /// In en, this message translates to:
  /// **'Which printer? (optional)'**
  String get feedbackWhichPrinter;

  /// Dropdown option for feedback not tied to a specific printer.
  ///
  /// In en, this message translates to:
  /// **'General / not printer-specific'**
  String get feedbackGeneralOption;

  /// Label for the main free-text feedback field.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get feedbackCommentLabel;

  /// Example placeholder text shown in the main feedback field.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Printer shows Connected / idle but it\'s actually ready - opens fine when I tap the tile.\"'**
  String get feedbackCommentHint;

  /// Label for the optional contact field on the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'Email or contact (optional)'**
  String get feedbackContactLabel;

  /// Placeholder text in the optional contact field.
  ///
  /// In en, this message translates to:
  /// **'Only if you want a reply'**
  String get feedbackContactHint;

  /// Send-button label while the feedback report is being submitted.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// Send-button label on the feedback sheet.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get feedbackSend;

  /// Snackbar confirming the feedback report was submitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks - your report was sent.'**
  String get feedbackSuccess;

  /// Snackbar shown when submitting the feedback report fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send - check your connection and try again.'**
  String get feedbackError;

  /// Tagline under the MOONGATE wordmark on the splash screen. 'Klipper' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Klipper remote control'**
  String get splashTagline;

  /// Title of the icon-guide screen and its drawer menu entry.
  ///
  /// In en, this message translates to:
  /// **'Icon guide'**
  String get uiGuideTitle;

  /// Subtitle for the icon-guide drawer menu entry.
  ///
  /// In en, this message translates to:
  /// **'What the dashboard icons mean'**
  String get uiGuideMenuSubtitle;

  /// Introductory line at the top of the icon-guide screen.
  ///
  /// In en, this message translates to:
  /// **'A quick guide to the icons you\'ll see on the dashboard.'**
  String get uiGuideIntro;

  /// Section header for connection icons.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get uiGuideSectionConnection;

  /// Section header for temperature icons.
  ///
  /// In en, this message translates to:
  /// **'Temperatures'**
  String get uiGuideSectionTemperatures;

  /// Section header for print-control icons.
  ///
  /// In en, this message translates to:
  /// **'Print controls'**
  String get uiGuideSectionControls;

  /// Section header for status icons.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get uiGuideSectionStatus;

  /// Section header for camera and connection-state icons.
  ///
  /// In en, this message translates to:
  /// **'Camera & connection'**
  String get uiGuideSectionWebcam;

  /// Icon-guide entry title for the local-network (Wi-Fi) connection icon.
  ///
  /// In en, this message translates to:
  /// **'Local network'**
  String get uiGuideLocalTitle;

  /// Icon-guide description for the local-network connection icon.
  ///
  /// In en, this message translates to:
  /// **'Connected directly over your Wi-Fi - the fastest path.'**
  String get uiGuideLocalDesc;

  /// Icon-guide entry title for the remote/tunnel connection icon.
  ///
  /// In en, this message translates to:
  /// **'Remote (tunnel)'**
  String get uiGuideTunnelTitle;

  /// Icon-guide description for the remote/tunnel connection icon. 'Cloudflare' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Connected from anywhere through the secure Cloudflare tunnel.'**
  String get uiGuideTunnelDesc;

  /// Icon-guide entry title for the tunnel-ready icon.
  ///
  /// In en, this message translates to:
  /// **'Remote ready'**
  String get uiGuideTunnelReadyTitle;

  /// Icon-guide description for the tunnel-ready icon.
  ///
  /// In en, this message translates to:
  /// **'The tunnel is up, so remote access is available.'**
  String get uiGuideTunnelReadyDesc;

  /// Icon-guide entry title for the tunnel-connecting icon.
  ///
  /// In en, this message translates to:
  /// **'Remote connecting'**
  String get uiGuideTunnelConnectingTitle;

  /// Icon-guide description for the tunnel-connecting icon.
  ///
  /// In en, this message translates to:
  /// **'The remote tunnel is still establishing.'**
  String get uiGuideTunnelConnectingDesc;

  /// Icon-guide entry title for the hotend temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Hotend / nozzle'**
  String get uiGuideHotendTitle;

  /// Icon-guide description for the hotend temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Current nozzle temperature.'**
  String get uiGuideHotendDesc;

  /// Icon-guide entry title for the heated-bed temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Heated bed'**
  String get uiGuideBedTitle;

  /// Icon-guide description for the heated-bed temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Current bed temperature.'**
  String get uiGuideBedDesc;

  /// Icon-guide entry title for the chamber temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Chamber'**
  String get uiGuideChamberTitle;

  /// Icon-guide description for the chamber temperature icon.
  ///
  /// In en, this message translates to:
  /// **'Chamber temperature - shown only if your printer reports one.'**
  String get uiGuideChamberDesc;

  /// Icon-guide entry title for the resume-print control.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get uiGuideResumeTitle;

  /// Icon-guide description for the resume-print control.
  ///
  /// In en, this message translates to:
  /// **'Resume a paused print.'**
  String get uiGuideResumeDesc;

  /// Icon-guide entry title for the pause-print control.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get uiGuidePauseTitle;

  /// Icon-guide description for the pause-print control.
  ///
  /// In en, this message translates to:
  /// **'Pause the current print.'**
  String get uiGuidePauseDesc;

  /// Icon-guide entry title for the stop-print control.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get uiGuideStopTitle;

  /// Icon-guide description for the stop-print control.
  ///
  /// In en, this message translates to:
  /// **'Cancel the print - tap twice to confirm.'**
  String get uiGuideStopDesc;

  /// Icon-guide entry title for the emergency-stop control.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop'**
  String get uiGuideEstopTitle;

  /// Icon-guide description for the emergency-stop control.
  ///
  /// In en, this message translates to:
  /// **'Double-tap the red triangle to stop the printer immediately (Klipper M112).'**
  String get uiGuideEstopDesc;

  /// Icon-guide entry title for the firmware-restart control.
  ///
  /// In en, this message translates to:
  /// **'Firmware restart'**
  String get uiGuideFirmwareRestartTitle;

  /// Icon-guide description for the firmware-restart control. 'Klipper' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Restart Klipper when the printer is idle or in error.'**
  String get uiGuideFirmwareRestartDesc;

  /// Icon-guide entry title for the ready/complete status icon.
  ///
  /// In en, this message translates to:
  /// **'Ready / complete'**
  String get uiGuideStatusReadyTitle;

  /// Icon-guide description for the ready/complete status icon.
  ///
  /// In en, this message translates to:
  /// **'The printer is idle, or finished its last print.'**
  String get uiGuideStatusReadyDesc;

  /// Icon-guide entry title for the cancelled status icon.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get uiGuideStatusCancelledTitle;

  /// Icon-guide description for the cancelled status icon.
  ///
  /// In en, this message translates to:
  /// **'The last print was cancelled.'**
  String get uiGuideStatusCancelledDesc;

  /// Icon-guide entry title for the error status icon.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get uiGuideStatusErrorTitle;

  /// Icon-guide description for the error status icon. 'Klipper' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Klipper reported an error - open the printer for details.'**
  String get uiGuideStatusErrorDesc;

  /// Icon-guide entry title for the starting-up status icon.
  ///
  /// In en, this message translates to:
  /// **'Starting up'**
  String get uiGuideStatusStartingTitle;

  /// Icon-guide description for the starting-up status icon. 'Klipper' is a product name.
  ///
  /// In en, this message translates to:
  /// **'Klipper is starting; controls appear once it\'s ready.'**
  String get uiGuideStatusStartingDesc;

  /// Icon-guide entry title for the offline icon.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get uiGuideOfflineTitle;

  /// Icon-guide description for the offline icon.
  ///
  /// In en, this message translates to:
  /// **'The printer can\'t be reached right now.'**
  String get uiGuideOfflineDesc;

  /// Icon-guide entry title for the no-webcam icon.
  ///
  /// In en, this message translates to:
  /// **'No camera'**
  String get uiGuideNoWebcamTitle;

  /// Icon-guide description for the no-webcam icon.
  ///
  /// In en, this message translates to:
  /// **'No webcam snapshot is available for this printer.'**
  String get uiGuideNoWebcamDesc;

  /// Button at the bottom of the icon-guide popup that closes it and returns to the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get uiGuideBack;

  /// Drawer toggle label for the opt-in print-notification service.
  ///
  /// In en, this message translates to:
  /// **'Print notifications'**
  String get printNotifTitle;

  /// Subtitle under the print-notifications drawer toggle.
  ///
  /// In en, this message translates to:
  /// **'Live progress and status while the app is in the background'**
  String get printNotifSubtitle;

  /// Snackbar shown when the user declines the notification permission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications to turn this on.'**
  String get printNotifPermissionNeeded;

  /// Title of the first-run prompt offering to enable print notifications.
  ///
  /// In en, this message translates to:
  /// **'Get print notifications?'**
  String get printNotifPromptTitle;

  /// Body of the first-run print-notifications prompt.
  ///
  /// In en, this message translates to:
  /// **'See live status for your printers - progress, temperatures, and alerts when a print starts, finishes or errors. You can change this any time in the menu.'**
  String get printNotifPromptBody;

  /// Button that enables print notifications from the first-run prompt.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get printNotifPromptEnable;

  /// Button that dismisses the first-run print-notifications prompt without enabling.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get printNotifPromptNotNow;

  /// Persistent notification text shown before the first poll completes.
  ///
  /// In en, this message translates to:
  /// **'Watching your printers…'**
  String get printNotifWatching;

  /// Persistent notification text when 'Show only active prints' is on and every printer is Ready or Idle, so the list is empty: the bar waits for a print to start.
  ///
  /// In en, this message translates to:
  /// **'Waiting for printer(s) update status'**
  String get printNotifWaitingActive;

  /// Persistent notification text when no printers are paired.
  ///
  /// In en, this message translates to:
  /// **'No printers'**
  String get printNotifNoPrinters;

  /// Persistent status-notification text shown when 'Show only online devices' is on and every printer is offline.
  ///
  /// In en, this message translates to:
  /// **'No printers online'**
  String get printNotifNoneOnline;

  /// Drawer toggle under Print notifications: when on, the persistent status notification lists only online printers.
  ///
  /// In en, this message translates to:
  /// **'Show only online devices'**
  String get notifOnlineOnlyTitle;

  /// Subtitle under the 'Show only online devices' drawer toggle.
  ///
  /// In en, this message translates to:
  /// **'Hide offline machines from the status notification'**
  String get notifOnlineOnlySubtitle;

  /// Drawer toggle under Print notifications: hide printers that read Ready or Idle from the persistent status notification, so only printers that are printing, heating, paused, in error or starting up are listed.
  ///
  /// In en, this message translates to:
  /// **'Show only active prints'**
  String get notifActiveOnlyTitle;

  /// Subtitle under the 'Show only active prints' drawer toggle. 'Ready' and 'Idle' are the roster's own status words (printStatusReady / printStatusIdle).
  ///
  /// In en, this message translates to:
  /// **'Hide Ready and Idle printers from the status notification'**
  String get notifActiveOnlySubtitle;

  /// Heading above the print-notification poll-interval picker (5s / 10s / 15s / 30s / 1m).
  ///
  /// In en, this message translates to:
  /// **'Update frequency'**
  String get notifPollIntervalTitle;

  /// Title of the screen (and its drawer item) for choosing which fields show in the print notification.
  ///
  /// In en, this message translates to:
  /// **'Notification content'**
  String get notifContentTitle;

  /// Subtitle under the Notification content drawer item.
  ///
  /// In en, this message translates to:
  /// **'Choose & reorder what\'s shown'**
  String get notifContentSubtitle;

  /// Drawer item for the persistent all-printers status notification; tapping opens its category in Android's notification settings.
  ///
  /// In en, this message translates to:
  /// **'All printers status bar'**
  String get notifRosterTitle;

  /// Subtitle when the status-bar notification category is visible; tapping opens Android's settings page for it.
  ///
  /// In en, this message translates to:
  /// **'Shown. Tap to hide just this bar in your phone\'s notification settings - print cards keep coming.'**
  String get notifRosterShownSubtitle;

  /// Subtitle when the user has blocked the status-bar notification category in Android's settings.
  ///
  /// In en, this message translates to:
  /// **'Hidden in your phone\'s notification settings. Tap to show it again.'**
  String get notifRosterHiddenSubtitle;

  /// Intro text at the top of the Notification content screen.
  ///
  /// In en, this message translates to:
  /// **'Pick which details appear on each print\'s notification card, and drag them into the order you want.'**
  String get notifContentIntro;

  /// Label above the live preview of the notification line.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get notifContentPreview;

  /// Notification field name: the print progress percentage (e.g. 56%).
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get notifFieldProgress;

  /// Notification field name: estimated time left on the print (e.g. ~14m).
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get notifFieldRemaining;

  /// Notification field name: the clock time the print is projected to finish (e.g. 1:20 PM).
  ///
  /// In en, this message translates to:
  /// **'Finish time'**
  String get notifFieldEta;

  /// Notification field name: the hotend/nozzle temperature.
  ///
  /// In en, this message translates to:
  /// **'Hotend temp'**
  String get notifFieldHotend;

  /// Notification field name: the heated bed temperature.
  ///
  /// In en, this message translates to:
  /// **'Bed temp'**
  String get notifFieldBed;

  /// Pop-up alert when a printer recovers to ready after an error (e.g. a firmware restart).
  ///
  /// In en, this message translates to:
  /// **'Printer ready'**
  String get printAlertReady;

  /// Loud alert when a running print pauses (filament-runout macro or a manual pause); the filename follows after a colon.
  ///
  /// In en, this message translates to:
  /// **'Print paused'**
  String get printAlertPaused;

  /// Loud alert when a print fails; Klipper's reason (or the filename) follows after a colon.
  ///
  /// In en, this message translates to:
  /// **'Print failed'**
  String get printAlertFailed;

  /// Loud alert when Klipper itself shuts down or errors out; the shutdown reason follows after a colon.
  ///
  /// In en, this message translates to:
  /// **'Printer error'**
  String get printAlertError;

  /// Loud opt-in alert when a print completes (v0.9.79); the filename and the print time follow, dot-separated.
  ///
  /// In en, this message translates to:
  /// **'Print finished'**
  String get printAlertFinished;

  /// Section header on the Notification content screen for the watch-friendly extras.
  ///
  /// In en, this message translates to:
  /// **'Finished and progress alerts'**
  String get notifWatchSectionTitle;

  /// Explains that these alerts reach a paired smartwatch while the pinned live card cannot (Android never bridges ongoing notifications).
  ///
  /// In en, this message translates to:
  /// **'Short alerts that also reach a paired watch. The live print card stays on the phone: Android never passes a pinned card to a watch.'**
  String get notifWatchSectionIntro;

  /// Switch: post a loud alert when a print completes.
  ///
  /// In en, this message translates to:
  /// **'Buzz when a print finishes'**
  String get notifFinishedAlertTitle;

  /// Subtitle of that switch. 'Printer alerts' is the Android notification category's name, shown in English in Android settings.
  ///
  /// In en, this message translates to:
  /// **'A loud alert in the Printer alerts category, on top of the quiet finished card'**
  String get notifFinishedAlertSubtitle;

  /// Row: how often a running print posts a short progress alert.
  ///
  /// In en, this message translates to:
  /// **'Progress milestones'**
  String get notifMilestonesTitle;

  /// Subtitle of the milestones row.
  ///
  /// In en, this message translates to:
  /// **'A short alert as the print passes each step, with time left and the finish time'**
  String get notifMilestonesSubtitle;

  /// Milestone picker option: none.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notifMilestoneOff;

  /// Milestone picker option: an alert at 25, 50 and 75 percent.
  ///
  /// In en, this message translates to:
  /// **'Every 25%'**
  String get notifMilestoneEvery25;

  /// Milestone picker option: an alert every 10 percent.
  ///
  /// In en, this message translates to:
  /// **'Every 10%'**
  String get notifMilestoneEvery10;

  /// Milestone picker option: an alert every hour of printing.
  ///
  /// In en, this message translates to:
  /// **'Every hour'**
  String get notifMilestoneHourly;

  /// Printer status in the notification: idle and ready to print.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get printStatusReady;

  /// Printer status: a heater is ramping up to its target during pre-print warm-up; followed by current→target temps.
  ///
  /// In en, this message translates to:
  /// **'Heating'**
  String get printStatusHeating;

  /// Printer status: reachable but Klipper is not active (e.g. power toggle off).
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get printStatusIdle;

  /// Printer status: unreachable.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get printStatusOffline;

  /// Printer status: a print is paused (followed by the percentage).
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get printStatusPaused;

  /// Printer status: the print finished.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get printStatusComplete;

  /// Printer status: the print was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get printStatusCancelled;

  /// Printer status: the printer reported an error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get printStatusError;

  /// Printer status: connecting / Klipper starting.
  ///
  /// In en, this message translates to:
  /// **'Starting up'**
  String get printStatusStartingUp;

  /// Printer status on the roster: a print is running.
  ///
  /// In en, this message translates to:
  /// **'Printing'**
  String get printStatusPrinting;

  /// Per-print card text shown just as a print begins, before progress can be estimated.
  ///
  /// In en, this message translates to:
  /// **'Printing started'**
  String get printNotifStarted;

  /// Per-print card label for a completed print; followed by the finish time, e.g. 'Finished 3:45 PM'.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get printNotifFinished;

  /// Action button on the finished-print card; clearing it resets the print so the dashboard and roster return to Ready.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get notifClearAction;

  /// Pop-up alert when a print begins.
  ///
  /// In en, this message translates to:
  /// **'Started printing'**
  String get printAlertStarted;

  /// Pop-up alert when a paused print resumes.
  ///
  /// In en, this message translates to:
  /// **'Resumed printing'**
  String get printAlertResumed;

  /// Pop-up alert when a print finishes.
  ///
  /// In en, this message translates to:
  /// **'Print complete'**
  String get printAlertComplete;

  /// Pop-up alert when a print is cancelled.
  ///
  /// In en, this message translates to:
  /// **'Print cancelled'**
  String get printAlertCancelled;

  /// Tooltip for the folder button on a ready printer tile; opens the stored-G-code browser.
  ///
  /// In en, this message translates to:
  /// **'Print a file'**
  String get tileOpenFiles;

  /// Title of the bottom sheet listing G-code files stored on the printer.
  ///
  /// In en, this message translates to:
  /// **'Start a print'**
  String get gcodeSheetTitle;

  /// Shown while the printer's file list is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading files…'**
  String get gcodeLoading;

  /// Shown when the printer has no G-code files stored.
  ///
  /// In en, this message translates to:
  /// **'No G-code files on this printer'**
  String get gcodeEmpty;

  /// Shown when the printer's file list could not be fetched.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load files'**
  String get gcodeError;

  /// Button at the bottom of the file sheet that starts the selected file.
  ///
  /// In en, this message translates to:
  /// **'Start print'**
  String get gcodeStartButton;

  /// Confirm-dialog button that actually starts the print.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get gcodeStartAction;

  /// Title of the confirm-before-printing dialog.
  ///
  /// In en, this message translates to:
  /// **'Start print?'**
  String get gcodeConfirmTitle;

  /// Confirm-dialog body before starting a print. {file} is the file name.
  ///
  /// In en, this message translates to:
  /// **'Start printing {file}?'**
  String gcodeConfirmBody(String file);

  /// Snackbar after a print is started. {file} is the file name.
  ///
  /// In en, this message translates to:
  /// **'Started printing {file}'**
  String gcodeStarted(String file);

  /// Snackbar when starting the print failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the print'**
  String get gcodeStartFailed;

  /// Tooltip for the layers button on a G-code row; opens the 3D layer viewer.
  ///
  /// In en, this message translates to:
  /// **'View layers'**
  String get gcodeViewTooltip;

  /// Viewer: shown while the G-code file is downloading from the printer.
  ///
  /// In en, this message translates to:
  /// **'Downloading file…'**
  String get gcodeViewerDownloading;

  /// Viewer: shown while the downloaded file is being turned into layers.
  ///
  /// In en, this message translates to:
  /// **'Building layers…'**
  String get gcodeViewerParsing;

  /// Viewer: the file could not be downloaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this file'**
  String get gcodeViewerError;

  /// Viewer: the file parsed but contained no extrusion moves.
  ///
  /// In en, this message translates to:
  /// **'No printable moves found in this file'**
  String get gcodeViewerNoLayers;

  /// Viewer: asks before downloading a big file over the internet. {size} is like '85 MB'.
  ///
  /// In en, this message translates to:
  /// **'This file is {size}. Download it over the internet?'**
  String gcodeViewerLargeFile(String size);

  /// Viewer: button that starts the big-file download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get gcodeViewerDownload;

  /// Viewer heat-map mode: hotend target temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get gcodeViewerModeTemp;

  /// Viewer heat-map mode: volumetric flow rate (mm³/s).
  ///
  /// In en, this message translates to:
  /// **'Flow rate'**
  String get gcodeViewerModeFlow;

  /// Viewer heat-map mode: estimated time per layer.
  ///
  /// In en, this message translates to:
  /// **'Layer time'**
  String get gcodeViewerModeTime;

  /// Viewer heat-map mode: print speed (mm/s).
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get gcodeViewerModeSpeed;

  /// Viewer heat-map mode: part-cooling fan speed.
  ///
  /// In en, this message translates to:
  /// **'Fan speed'**
  String get gcodeViewerModeFan;

  /// Viewer: legend note when the file never sets a hotend temperature (a macro does it).
  ///
  /// In en, this message translates to:
  /// **'Not set in this file (a macro sets it)'**
  String get gcodeViewerTempUnset;

  /// Viewer: current layer readout. {n} is the layer number, {total} the layer count.
  ///
  /// In en, this message translates to:
  /// **'Layer {n} / {total}'**
  String gcodeViewerLayer(int n, int total);

  /// Viewer header: layer count. {count} is a number.
  ///
  /// In en, this message translates to:
  /// **'{count} layers'**
  String gcodeViewerLayers(int count);

  /// Viewer: toggle that hides every layer below the current one.
  ///
  /// In en, this message translates to:
  /// **'Only this layer'**
  String get gcodeViewerOnlyLayer;

  /// Viewer: toggle that looks straight down at the current layer.
  ///
  /// In en, this message translates to:
  /// **'Straight down'**
  String get gcodeViewerTopDown;

  /// Viewer: tooltip of the layer-up button (hold to repeat).
  ///
  /// In en, this message translates to:
  /// **'Layer up'**
  String get gcodeViewerLayerUp;

  /// Viewer: tooltip of the layer-down button (hold to repeat).
  ///
  /// In en, this message translates to:
  /// **'Layer down'**
  String get gcodeViewerLayerDown;

  /// Viewer view: every line in the filament colour it was printed with (the key lists one swatch per tool).
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get gcodeViewerModeColour;

  /// Viewer: title of the menu that picks which view the viewer opens with.
  ///
  /// In en, this message translates to:
  /// **'Opens with'**
  String get gcodeViewerOpensWith;

  /// Viewer opens-with choice: let the app decide from the file.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get gcodeViewerOpenAuto;

  /// Viewer: hint under the Auto choice. Keep the two view names the same as gcodeViewerModeColour / gcodeViewerModeFan.
  ///
  /// In en, this message translates to:
  /// **'Colour for multi-material files, else Fan speed'**
  String get gcodeViewerOpenAutoHint;

  /// Viewer opens-with choice: the view used last time.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get gcodeViewerOpenLast;

  /// Viewer key note: the file gave no filament colours, so the swatches are the app's own palette.
  ///
  /// In en, this message translates to:
  /// **'Colours chosen by the app (none in the file)'**
  String get gcodeViewerKeyNoColours;

  /// Viewer key note: the file gave every tool the same colour (one preset in every slot), so the swatches are the app's own palette.
  ///
  /// In en, this message translates to:
  /// **'Colours chosen by the app (the file\'s are all the same)'**
  String get gcodeViewerKeySameColours;

  /// Tooltip of the download button on a file row of Start a print, the viewer's menu row, and the title of the system save dialog.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get gcodeSaveToPhone;

  /// Snackbar after a G-code file was saved to the phone. {name} is the file name.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String gcodeSaved(String name);

  /// Snackbar when the download for Save to phone failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the file'**
  String get gcodeSaveFailed;

  /// Viewer key switch: paint with the colours the slicer wrote into the file.
  ///
  /// In en, this message translates to:
  /// **'Sliced'**
  String get gcodeViewerKeySliced;

  /// Viewer key switch: paint with the colours the printer reports loaded in its MMU gates / tool lanes.
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get gcodeViewerKeyLoaded;

  /// Viewer key, Loaded: the gate / lane for this tool holds no filament (shown after the tool number).
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get gcodeViewerKeyEmpty;

  /// Viewer key note under the rows in Loaded.
  ///
  /// In en, this message translates to:
  /// **'What the printer says is loaded now. A dot shows the sliced colour where it differs.'**
  String get gcodeViewerKeyLoadedNote;

  /// File-info dialog when the slicer embedded no thumbnail.
  ///
  /// In en, this message translates to:
  /// **'No preview picture in this file'**
  String get gcodeInfoNoThumb;

  /// Accessibility hint of a file row's thumbnail: a long-press shows the picture enlarged.
  ///
  /// In en, this message translates to:
  /// **'Hold to enlarge the picture'**
  String get gcodeInfoTooltip;

  /// Tooltip for the macro button on an online printer tile; opens the macro list.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get tileMacros;

  /// Title of the bottom sheet listing the printer's Klipper macros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get macrosSheetTitle;

  /// Shown while the printer's macro list is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading macros…'**
  String get macrosLoading;

  /// Shown when the macro list couldn't be fetched.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load macros'**
  String get macrosError;

  /// Shown when the printer defines no user macros.
  ///
  /// In en, this message translates to:
  /// **'No macros on this printer'**
  String get macrosEmpty;

  /// Tooltip on the star of a non-favourited macro row; pins it to the top of the list.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get macroFavourite;

  /// Tooltip on the star of a favourited macro row; removes it from the pinned top.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get macroUnfavourite;

  /// Title of the confirm-before-running-a-macro dialog.
  ///
  /// In en, this message translates to:
  /// **'Run macro?'**
  String get macroConfirmTitle;

  /// Confirm-dialog body before running a macro. {macro} is the macro name.
  ///
  /// In en, this message translates to:
  /// **'Run {macro} on this printer?'**
  String macroConfirmBody(String macro);

  /// Confirm-dialog button that actually runs the macro.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get macroRunAction;

  /// Snackbar after a macro is sent. {macro} is the macro name.
  ///
  /// In en, this message translates to:
  /// **'Sent {macro}'**
  String macroSent(String macro);

  /// Snackbar when sending the macro failed. {macro} is the macro name.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send {macro}'**
  String macroFailed(String macro);

  /// No description provided for @macroControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'My controls'**
  String get macroControlsTitle;

  /// No description provided for @macroControlCreate.
  ///
  /// In en, this message translates to:
  /// **'Create control'**
  String get macroControlCreate;

  /// No description provided for @macroControlEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit control'**
  String get macroControlEdit;

  /// No description provided for @macroControlLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get macroControlLabel;

  /// No description provided for @macroControlIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get macroControlIcon;

  /// No description provided for @macroControlColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get macroControlColor;

  /// No description provided for @macroControlConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ask before running'**
  String get macroControlConfirm;

  /// No description provided for @macroControlParameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get macroControlParameters;

  /// No description provided for @macroControlAddParameter.
  ///
  /// In en, this message translates to:
  /// **'Add parameter'**
  String get macroControlAddParameter;

  /// No description provided for @macroControlEditParameter.
  ///
  /// In en, this message translates to:
  /// **'Edit parameter'**
  String get macroControlEditParameter;

  /// No description provided for @macroControlParameterName.
  ///
  /// In en, this message translates to:
  /// **'Macro parameter name'**
  String get macroControlParameterName;

  /// No description provided for @macroControlParameterLabel.
  ///
  /// In en, this message translates to:
  /// **'Display label'**
  String get macroControlParameterLabel;

  /// No description provided for @macroControlParameterType.
  ///
  /// In en, this message translates to:
  /// **'Input type'**
  String get macroControlParameterType;

  /// No description provided for @macroControlTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get macroControlTypeNumber;

  /// No description provided for @macroControlTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get macroControlTypeText;

  /// No description provided for @macroControlTypeToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get macroControlTypeToggle;

  /// No description provided for @macroControlDefaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default value'**
  String get macroControlDefaultValue;

  /// No description provided for @macroControlParameterInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a unique name containing letters, numbers or underscores'**
  String get macroControlParameterInvalid;

  /// No description provided for @macroControlPreview.
  ///
  /// In en, this message translates to:
  /// **'Command preview'**
  String get macroControlPreview;

  /// No description provided for @macroControlDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete control?'**
  String get macroControlDeleteTitle;

  /// No description provided for @macroControlDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {label} from your macro controls?'**
  String macroControlDeleteBody(String label);

  /// No description provided for @macroControlParameterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 parameter} other{{count} parameters}}'**
  String macroControlParameterCount(int count);

  /// No description provided for @controlPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Control panel'**
  String get controlPanelTitle;

  /// No description provided for @controlPanelCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customise'**
  String get controlPanelCustomize;

  /// No description provided for @controlPanelPresets.
  ///
  /// In en, this message translates to:
  /// **'Panel presets'**
  String get controlPanelPresets;

  /// No description provided for @controlPanelPresetEssential.
  ///
  /// In en, this message translates to:
  /// **'Essentials: temperatures, motion and macros'**
  String get controlPanelPresetEssential;

  /// No description provided for @controlPanelPresetMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion and temperatures'**
  String get controlPanelPresetMotion;

  /// No description provided for @controlPanelPresetMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros only'**
  String get controlPanelPresetMacros;

  /// No description provided for @controlPanelEditModule.
  ///
  /// In en, this message translates to:
  /// **'Edit module'**
  String get controlPanelEditModule;

  /// No description provided for @controlPanelAddModule.
  ///
  /// In en, this message translates to:
  /// **'Add module'**
  String get controlPanelAddModule;

  /// No description provided for @controlPanelTemperatures.
  ///
  /// In en, this message translates to:
  /// **'Temperatures'**
  String get controlPanelTemperatures;

  /// No description provided for @controlPanelMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get controlPanelMotion;

  /// No description provided for @controlPanelHeatersOff.
  ///
  /// In en, this message translates to:
  /// **'Turn heaters off'**
  String get controlPanelHeatersOff;

  /// No description provided for @controlPanelHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get controlPanelHome;

  /// No description provided for @controlPanelCommandSent.
  ///
  /// In en, this message translates to:
  /// **'Command sent'**
  String get controlPanelCommandSent;

  /// Snackbar when a control-panel command fails: the printer refused it (not homed, cold extrude, move past a limit) or could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The printer couldn\'t run that command'**
  String get controlPanelCommandFailed;

  /// No description provided for @controlPanelHomed.
  ///
  /// In en, this message translates to:
  /// **'Homed'**
  String get controlPanelHomed;

  /// No description provided for @controlPanelNotHomed.
  ///
  /// In en, this message translates to:
  /// **'Not homed'**
  String get controlPanelNotHomed;

  /// No description provided for @controlPanelPositionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Position unknown'**
  String get controlPanelPositionUnknown;

  /// No description provided for @controlPanelSetPosition.
  ///
  /// In en, this message translates to:
  /// **'Set position to zero'**
  String get controlPanelSetPosition;

  /// No description provided for @controlPanelSetPositionConfirm.
  ///
  /// In en, this message translates to:
  /// **'This tells Klipper the current X, Y and Z position is zero without moving the printer. Continue?'**
  String get controlPanelSetPositionConfirm;

  /// No description provided for @controlPanelExtruder.
  ///
  /// In en, this message translates to:
  /// **'Extruder'**
  String get controlPanelExtruder;

  /// No description provided for @controlPanelExtrude.
  ///
  /// In en, this message translates to:
  /// **'Extrude'**
  String get controlPanelExtrude;

  /// No description provided for @controlPanelRetract.
  ///
  /// In en, this message translates to:
  /// **'Retract'**
  String get controlPanelRetract;

  /// No description provided for @controlPanelNoMacroControls.
  ///
  /// In en, this message translates to:
  /// **'Create macro controls to place them here.'**
  String get controlPanelNoMacroControls;

  /// No description provided for @controlPanelManageMacros.
  ///
  /// In en, this message translates to:
  /// **'Manage macro controls'**
  String get controlPanelManageMacros;

  /// Label of the console button in a tile's tools row; opens the G-code console sheet.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get tileConsole;

  /// Title of the G-code console bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get consoleSheetTitle;

  /// Shown while the console history is first being fetched.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the printer…'**
  String get consoleLoading;

  /// Shown when the console history couldn't be fetched at all.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the printer\'s console'**
  String get consoleError;

  /// Shown when the fetched console history is empty.
  ///
  /// In en, this message translates to:
  /// **'No console output yet'**
  String get consoleEmpty;

  /// Hint text in the console's command input field.
  ///
  /// In en, this message translates to:
  /// **'G-code command'**
  String get consoleInputHint;

  /// Tooltip of the console's send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get consoleSend;

  /// Injected as an error line in the console transcript when a command couldn't be delivered.
  ///
  /// In en, this message translates to:
  /// **'Command didn\'t reach the printer'**
  String get consoleSendFailed;

  /// Label of the file-system button in a tile's tools row; opens the config file browser.
  ///
  /// In en, this message translates to:
  /// **'File System'**
  String get tileFileSystem;

  /// Title of the config file browser bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'File System'**
  String get fsSheetTitle;

  /// Shown while the config file list is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading files…'**
  String get fsLoading;

  /// Shown when the config file list couldn't be fetched.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the file list'**
  String get fsError;

  /// Shown when the config root has no files.
  ///
  /// In en, this message translates to:
  /// **'No config files found'**
  String get fsEmpty;

  /// Checkbox above the file list: hides Klipper SAVE_CONFIG snapshots, .bak-style backup files and dotfiles/dot-folders.
  ///
  /// In en, this message translates to:
  /// **'Hide backups & hidden files'**
  String get fsHideBackups;

  /// Shown when a config file couldn't be downloaded into the editor.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file'**
  String get fsEditorLoadError;

  /// Chip on options the structured editor can't edit (multi-line values like gcode blocks).
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get fsViewOnly;

  /// Locked card for Klipper's auto-generated SAVE_CONFIG block at the end of printer.cfg.
  ///
  /// In en, this message translates to:
  /// **'Klipper autosave (SAVE_CONFIG) - view only'**
  String get fsAutosaveBlock;

  /// Helper line in the editor's save bar while nothing is edited yet.
  ///
  /// In en, this message translates to:
  /// **'A backup copy is saved on the printer before your first change'**
  String get fsBackupNote;

  /// Save-bar label while edited values haven't been saved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get fsUnsavedChanges;

  /// Editor button: save the file without restarting Klipper.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get fsSave;

  /// Editor button: save the file, then restart Klipper so the config applies.
  ///
  /// In en, this message translates to:
  /// **'Save and restart'**
  String get fsSaveRestart;

  /// Snackbar after the file saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get fsSaved;

  /// Snackbar when writing the file to the printer failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file'**
  String get fsSaveFailed;

  /// Progress label while waiting for Klipper to come back after a restart.
  ///
  /// In en, this message translates to:
  /// **'Restarting Klipper…'**
  String get fsRestartSent;

  /// Snackbar when Klipper reports ready after the restart.
  ///
  /// In en, this message translates to:
  /// **'Klipper restarted'**
  String get fsRestartOk;

  /// Banner when Klipper reports error/shutdown (or stays silent) after the restart.
  ///
  /// In en, this message translates to:
  /// **'Klipper didn\'t come back up'**
  String get fsRestartFailedBanner;

  /// Banner action: write the pre-edit backup back and restart again.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get fsRestoreBackup;

  /// Snackbar after the backup copy was written back.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get fsRestored;

  /// Title of the confirm dialog when closing the editor with unsaved edits.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get fsDiscardTitle;

  /// Body of the discard-changes confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Unsaved edits to this file will be lost.'**
  String get fsDiscardBody;

  /// Confirm button of the discard-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get fsDiscard;

  /// Config editor action to add a documented Klipper section.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get fsAddSection;

  /// Tooltip on the button that opens the multiline G-code macro editor.
  ///
  /// In en, this message translates to:
  /// **'Edit macro'**
  String get fsEditMacro;

  /// Config editor action to add a documented field to a section.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get fsAddField;

  /// Config editor action to include another config file.
  ///
  /// In en, this message translates to:
  /// **'Add include'**
  String get fsAddInclude;

  /// Shown when a config file changed remotely during editing.
  ///
  /// In en, this message translates to:
  /// **'File changed on the printer. Reload before saving.'**
  String get fsFileChanged;

  /// Validation message for an invalid integer config value.
  ///
  /// In en, this message translates to:
  /// **'Expected an integer'**
  String get fsExpectedInteger;

  /// Validation message for an invalid numeric config value.
  ///
  /// In en, this message translates to:
  /// **'Expected a number'**
  String get fsExpectedNumber;

  /// Validation message for an invalid boolean config value.
  ///
  /// In en, this message translates to:
  /// **'Use true/false, yes/no, on/off, or 1/0'**
  String get fsUseBoolean;

  /// Validation hint for a value below its documented minimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum {value}'**
  String fsMinimumValue(num value);

  /// Validation hint for a value above its documented maximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum {value}'**
  String fsMaximumValue(num value);

  /// Validation hint listing documented choices.
  ///
  /// In en, this message translates to:
  /// **'Choose: {values}'**
  String fsChooseValue(String values);

  /// Title of the bottom sheet for setting hotend/bed target temperatures and a heat-soak timer, opened by long-pressing a tile's temperatures.
  ///
  /// In en, this message translates to:
  /// **'Preheat'**
  String get preheatTitle;

  /// Label for the hotend temperature field in the preheat sheet; also used in the confirmation snackbar.
  ///
  /// In en, this message translates to:
  /// **'Hotend'**
  String get preheatHotend;

  /// Label for the bed temperature field in the preheat sheet; also used in the confirmation snackbar.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get preheatBed;

  /// Helper text under the hotend/bed fields in the preheat sheet.
  ///
  /// In en, this message translates to:
  /// **'Leave a box empty to keep that heater unchanged.'**
  String get preheatHint;

  /// Label for the minutes field under the heat-soak switch: how long every set temperature must hold after being reached before the alert fires.
  ///
  /// In en, this message translates to:
  /// **'Soak time after reaching temperature'**
  String get preheatSoakLabel;

  /// Helper text under the soak-time field in the preheat sheet.
  ///
  /// In en, this message translates to:
  /// **'0 = alert as soon as everything is at temperature.'**
  String get preheatSoakHelp;

  /// Suffix on the heat-soak timer field: the abbreviation for minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get preheatMinutes;

  /// Button that applies the entered temperatures and arms the heat-soak timer.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get preheatSet;

  /// Warning shown when a heat-soak timer or the at-temperature alert is set but the print-notification service is off, so the alert can't fire.
  ///
  /// In en, this message translates to:
  /// **'Heat alerts need print notifications switched on.'**
  String get preheatNotifWarning;

  /// Button in the preheat sheet's warning that switches print notifications on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get preheatNotifEnable;

  /// Confirmation snackbar after applying temperatures. {summary} is e.g. 'Hotend 200 deg, Bed 60 deg'.
  ///
  /// In en, this message translates to:
  /// **'Set {summary}'**
  String preheatSetConfirm(String summary);

  /// Appended to the confirmation snackbar when a heat-soak alert with a soak time is armed. {minutes} is the whole-minute soak time.
  ///
  /// In en, this message translates to:
  /// **'heat-soak alert {minutes} min after reaching temperature'**
  String preheatSoakIn(int minutes);

  /// Snackbar shown when the SET_HEATER_TEMPERATURE command could not reach the printer.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set the temperatures'**
  String get preheatFailed;

  /// Title of the notification fired when every temperature set in the preheat sheet has held for the soak time.
  ///
  /// In en, this message translates to:
  /// **'Heat-soak complete'**
  String get heatsoakDoneTitle;

  /// Label for the chamber temperature field in the preheat sheet (shown only when the printer reports a chamber sensor); also used in the alert body.
  ///
  /// In en, this message translates to:
  /// **'Chamber'**
  String get preheatChamber;

  /// Helper text under the chamber field in the preheat sheet.
  ///
  /// In en, this message translates to:
  /// **'Wait until the chamber reads this. The bed heats the chamber, so set a bed temperature too.'**
  String get preheatChamberHelp;

  /// Error shown under the chamber field when a chamber temperature is entered without a bed temperature; the Set button stays disabled until one is.
  ///
  /// In en, this message translates to:
  /// **'Set a bed temperature as well: the bed is what heats the chamber.'**
  String get preheatChamberNeedsBed;

  /// Switch in the preheat sheet that arms the heat-soak alert for the temperatures being set.
  ///
  /// In en, this message translates to:
  /// **'Heat-soak alert'**
  String get preheatSoakSwitch;

  /// Subtitle under the heat-soak alert switch in the preheat sheet.
  ///
  /// In en, this message translates to:
  /// **'Alerts once every temperature set here is reached, or after the soak time below.'**
  String get preheatSoakSwitchHelp;

  /// Body of the heat-soak-complete notification. {printer} is the printer name, {targets} a summary like 'Bed 100° · Chamber 45°', {minutes} the soak time that held.
  ///
  /// In en, this message translates to:
  /// **'{printer}: {targets} · soaked {minutes} min'**
  String heatsoakDoneSummary(String printer, String targets, int minutes);

  /// Appended to the confirmation snackbar when the at-temperature alert is armed.
  ///
  /// In en, this message translates to:
  /// **'at-temperature alert on'**
  String get preheatAtTempArmed;

  /// Note shown in the preheat sheet on iOS in place of the heat-soak alert controls.
  ///
  /// In en, this message translates to:
  /// **'Heat-soak alerts run in the Android print-notification service, so they\'re not available on iPhone yet.'**
  String get preheatAlertsAndroidOnly;

  /// Title of the notification fired when the heaters set in the preheat sheet reach their targets.
  ///
  /// In en, this message translates to:
  /// **'At temperature'**
  String get atTempTitle;

  /// Body of the at-temperature notification. {printer} is the printer name, {targets} a summary like 'Hotend 210° · Bed 60°'.
  ///
  /// In en, this message translates to:
  /// **'{printer}: {targets}'**
  String atTempBody(String printer, String targets);

  /// Title of the first-run popup offering the in-app tutorial.
  ///
  /// In en, this message translates to:
  /// **'Take a quick tour?'**
  String get tutorialOfferTitle;

  /// Body of the first-run tutorial offer popup.
  ///
  /// In en, this message translates to:
  /// **'Would you like a quick walkthrough of how Moongate works?'**
  String get tutorialOfferBody;

  /// Checkbox on the tutorial offer popup that suppresses future offers.
  ///
  /// In en, this message translates to:
  /// **'Don\'t remind me again'**
  String get tutorialOfferDontRemind;

  /// Button that declines the tutorial offer.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get tutorialOfferNo;

  /// Button that starts the walkthrough from the offer popup.
  ///
  /// In en, this message translates to:
  /// **'Start tutorial'**
  String get tutorialOfferStart;

  /// Drawer menu entry that launches the walkthrough on demand.
  ///
  /// In en, this message translates to:
  /// **'App tutorial'**
  String get tutorialMenuTitle;

  /// Button that advances to the next tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// Button that finishes the tutorial on the last step.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tutorialDone;

  /// Button that ends the tutorial early.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get tutorialSkip;

  /// Button that steps the tutorial back one step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tutorialBack;

  /// Tutorial step explaining the green local-mode connection bar on a printer tile.
  ///
  /// In en, this message translates to:
  /// **'The colour bar shows how Moongate is reaching this printer. Green with a Wi-Fi icon means you are on the same network, a fast, direct local connection.'**
  String get tutorialLocalBar;

  /// Tutorial step explaining the orange tunnel-mode connection bar.
  ///
  /// In en, this message translates to:
  /// **'Orange with a cloud icon means you are away from home, connected securely over the internet through your printer\'s tunnel. Moongate switches between the two automatically.'**
  String get tutorialTunnelBar;

  /// Tutorial step explaining the tunnel-status pip while remote access is still being set up after pairing.
  ///
  /// In en, this message translates to:
  /// **'When you first pair a printer, remote access isn\'t instant. This little cloud marker means the secure tunnel is still building in the background. Once it turns into a green cloud tick, you can reach this printer from anywhere.'**
  String get tutorialRemoteBuilding;

  /// Tutorial step pointing at the hotend temperature chip.
  ///
  /// In en, this message translates to:
  /// **'This is your hotend, the nozzle temperature.'**
  String get tutorialHotend;

  /// Tutorial step pointing at the bed temperature chip.
  ///
  /// In en, this message translates to:
  /// **'And this is the heated bed.'**
  String get tutorialBed;

  /// Tutorial step pointing at the chamber temperature chip.
  ///
  /// In en, this message translates to:
  /// **'If your printer has a chamber sensor, its temperature shows here too.'**
  String get tutorialChamber;

  /// Tutorial step spotlighting the hotend, bed and chamber temperature chips together in one popup.
  ///
  /// In en, this message translates to:
  /// **'These are the live temperatures: the hotend (nozzle), the heated bed, and - if your printer has a chamber sensor - the chamber.'**
  String get tutorialTemps;

  /// Tutorial step pointing at the E-STOP button and explaining the double-tap-to-fire safety.
  ///
  /// In en, this message translates to:
  /// **'This is the emergency stop. It needs a double tap to fire, so it can\'t be triggered by accident, and it halts the printer immediately.'**
  String get tutorialEstop;

  /// Tutorial step pointing at the tools row (Console + File System buttons) under a tile's temperatures.
  ///
  /// In en, this message translates to:
  /// **'Console opens this printer\'s live G-code console. File System browses its configuration files - printer.cfg opens in a safe editor with automatic backup. Both work at home and over the tunnel.'**
  String get tutorialTools;

  /// Tutorial step pointing at the tile webcam square.
  ///
  /// In en, this message translates to:
  /// **'Tapping the camera view opens the full printer interface, the live Klipper screen.'**
  String get tutorialWebcam;

  /// Tutorial step that highlights the long-press area used to open preheat.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a printer\'s name or its temperatures to display the preheat panel.'**
  String get tutorialPreheatPress;

  /// Tutorial step shown while the preheat sheet is open, explaining the hotend / bed / heat-soak fields.
  ///
  /// In en, this message translates to:
  /// **'Here you can set hotend and bed targets and an optional heat-soak time.'**
  String get tutorialPreheatSheet;

  /// Tutorial step pointing at the add-printer button on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Tap the plus button any time to add another printer and pair it.'**
  String get tutorialAddPrinter;

  /// Tutorial step pointing at the hamburger menu button before the drawer opens.
  ///
  /// In en, this message translates to:
  /// **'This is the menu. You can open it any time from here.'**
  String get tutorialMenuIcon;

  /// Menu tutorial step for the add / remove printer entries.
  ///
  /// In en, this message translates to:
  /// **'Add another printer, or remove one you no longer use.'**
  String get tutorialMenuPrinters;

  /// Menu tutorial step for the backup / restore config entries.
  ///
  /// In en, this message translates to:
  /// **'Back up your setup to a file, or restore it on another device.'**
  String get tutorialMenuBackup;

  /// Menu tutorial step pointing at the Theme selector in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Choose a light, dark, or fully custom colour theme.'**
  String get tutorialMenuTheme;

  /// Menu tutorial step pointing at the display-size slider.
  ///
  /// In en, this message translates to:
  /// **'Drag this to make everything bigger or smaller to suit your eyes.'**
  String get tutorialMenuDisplaySize;

  /// Menu tutorial step pointing at the dashboard column-count picker.
  ///
  /// In en, this message translates to:
  /// **'Lay your printers out in one, two, or three columns.'**
  String get tutorialMenuColumns;

  /// Menu tutorial step pointing at the camera-feeds / webcams entries.
  ///
  /// In en, this message translates to:
  /// **'Set how often the webcam feeds refresh, and turn each printer\'s camera on or off.'**
  String get tutorialMenuCameras;

  /// Menu tutorial step pointing at the About section.
  ///
  /// In en, this message translates to:
  /// **'What\'s new, how pairing works, an icon guide, and where to report a problem all live here.'**
  String get tutorialMenuAbout;

  /// Menu tutorial step pointing at the buy-me-a-coffee support entry.
  ///
  /// In en, this message translates to:
  /// **'Buying me a coffee helps keep Moongate free for everyone.'**
  String get tutorialMenuSupport;

  /// Menu tutorial step pointing at the Settings entry, which holds remove-all-printers and delete-my-data.
  ///
  /// In en, this message translates to:
  /// **'Settings has two options inside: clear all your printers, or delete all your data and start completely fresh.'**
  String get tutorialMenuSettings;

  /// Final menu tutorial step pointing at the language entry.
  ///
  /// In en, this message translates to:
  /// **'And you can switch the app\'s language here - Moongate speaks nine. That\'s the tour, enjoy!'**
  String get tutorialMenuLanguage;

  /// Tooltip on the app bar pause button that suspends the print-notification service.
  ///
  /// In en, this message translates to:
  /// **'Pause monitoring'**
  String get notifPauseTooltip;

  /// Tooltip on the app bar play button that resumes the print-notification service.
  ///
  /// In en, this message translates to:
  /// **'Resume monitoring'**
  String get notifResumeTooltip;

  /// Snackbar confirming the print-notification service was paused from the app bar.
  ///
  /// In en, this message translates to:
  /// **'Print monitoring paused'**
  String get notifPausedSnack;

  /// Snackbar confirming the print-notification service was resumed from the app bar.
  ///
  /// In en, this message translates to:
  /// **'Print monitoring resumed'**
  String get notifResumedSnack;

  /// One-off hint spotlighting the app bar pause/play button the first time notifications are enabled.
  ///
  /// In en, this message translates to:
  /// **'This pauses print monitoring. When your printers will be off for a while, tap it to stop the background checks and save battery, then tap again to resume.'**
  String get tutorialPauseButton;

  /// Switch in the Start-print dialog: preheat the bed (and chamber) and hold a soak before the print starts by itself. Needs plugin 0.6.27+.
  ///
  /// In en, this message translates to:
  /// **'Preheat and soak first'**
  String get gcodeSoakSwitch;

  /// Helper text under the preheat-and-soak row.
  ///
  /// In en, this message translates to:
  /// **'Heats the bed first, waits for the soak time, then starts the print by itself. Cancel from the printer tile.'**
  String get gcodeSoakHelp;

  /// Label of the soak-minutes field in the Start-print dialog.
  ///
  /// In en, this message translates to:
  /// **'Soak (min)'**
  String get gcodeSoakMinutes;

  /// Helper line naming the slicer's first-layer bed temperature read from the file's metadata. {bed} is a whole number of degrees.
  ///
  /// In en, this message translates to:
  /// **'From the file: bed {bed}°'**
  String gcodeSoakFromFile(int bed);

  /// Error under the preheat row when the soak switch is on but no bed temperature was entered; Start stays disabled.
  ///
  /// In en, this message translates to:
  /// **'Enter a bed temperature to preheat.'**
  String get gcodeSoakNeedsBed;

  /// Switch in the Start-print dialog: alert once the print has finished and the bed and chamber have cooled back down.
  ///
  /// In en, this message translates to:
  /// **'Tell me when it\'s cool enough to remove'**
  String get gcodeCoolSwitch;

  /// Helper text under the cool-down switch on a printer with a chamber sensor. {delta} is the margin in degrees, {bed} and {chamber} the temperatures the alert will wait for.
  ///
  /// In en, this message translates to:
  /// **'Alerts once the bed and chamber are back within {delta}° of now (about {bed}° and {chamber}°).'**
  String gcodeCoolHelp(int delta, int bed, int chamber);

  /// Helper text under the cool-down switch on a printer without a chamber sensor.
  ///
  /// In en, this message translates to:
  /// **'Alerts once the bed is back within {delta}° of now (about {bed}°).'**
  String gcodeCoolHelpBed(int delta, int bed);

  /// Shown in the Start-print dialog in place of the two optional rows when the printer's plugin is too old.
  ///
  /// In en, this message translates to:
  /// **'Update the printer\'s Moongate plugin to 0.6.27 or later for preheat-and-soak and cool-down alerts.'**
  String get gcodeNeedsPlugin;

  /// Snackbar after the preheat-and-soak was armed. {printer} is the printer name, {file} the file name.
  ///
  /// In en, this message translates to:
  /// **'Preheating {printer} · {file} starts after the soak'**
  String gcodeSoakArmed(String printer, String file);

  /// Snackbar when arming the preheat-and-soak failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t arm the preheat on the printer'**
  String get gcodeSoakArmFailed;

  /// Appended to the start snackbar when the cool-down alert was armed too.
  ///
  /// In en, this message translates to:
  /// **'cool-down alert armed'**
  String get gcodeCoolArmed;

  /// Appended to the start snackbar when arming the cool-down alert failed.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t arm the cool-down alert'**
  String get gcodeCoolArmFailed;

  /// Alert text sent to the printer when the preheat-and-soak is armed; the printer fills {bed} and {chamber} with the live readings when it fires. {minutes} is the soak time.
  ///
  /// In en, this message translates to:
  /// **'Heat-soak complete: Bed {bed} · Chamber {chamber} · soaked {minutes} min'**
  String tempWatchSoakDoneMsg(String bed, String chamber, int minutes);

  /// As tempWatchSoakDoneMsg, on a printer without a chamber sensor.
  ///
  /// In en, this message translates to:
  /// **'Heat-soak complete: Bed {bed} · soaked {minutes} min'**
  String tempWatchSoakDoneMsgBed(String bed, int minutes);

  /// Alert text for a preheat with no soak time; the printer fills {bed} and {chamber}.
  ///
  /// In en, this message translates to:
  /// **'At temperature: Bed {bed} · Chamber {chamber}'**
  String tempWatchAtTempMsg(String bed, String chamber);

  /// As tempWatchAtTempMsg, without a chamber sensor.
  ///
  /// In en, this message translates to:
  /// **'At temperature: Bed {bed}'**
  String tempWatchAtTempMsgBed(String bed);

  /// Alert text for the cool-down watch; the printer fills {bed}, {chamber} and {mins} (minutes since the print ended). {file} is the file name.
  ///
  /// In en, this message translates to:
  /// **'Ready to remove: Bed {bed} · Chamber {chamber} · {file} cooled in {mins} min'**
  String tempWatchCoolMsg(String bed, String chamber, String file, String mins);

  /// As tempWatchCoolMsg, without a chamber sensor.
  ///
  /// In en, this message translates to:
  /// **'Ready to remove: Bed {bed} · {file} cooled in {mins} min'**
  String tempWatchCoolMsgBed(String bed, String file, String mins);

  /// Tile line while a heat soak's clock runs - just the minutes left, the hourglass icon says what it is (Paul: it must fit the tile). {minutes} is the whole minutes left.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 min left} other{{minutes} mins left}}'**
  String tileSoaking(int minutes);

  /// Tile line while a temperature watch waits for the heaters to get there. Short on purpose - it must fit beside the tile's icons.
  ///
  /// In en, this message translates to:
  /// **'Waiting for temp'**
  String get tileWaitingTemp;

  /// Tile line while a cool-down (ready to remove) alert is armed.
  ///
  /// In en, this message translates to:
  /// **'Cool-down alert armed'**
  String get tileCoolArmed;

  /// Title of the dialog offered when the tile's temperature-watch line is tapped.
  ///
  /// In en, this message translates to:
  /// **'Cancel this?'**
  String get tileWatchCancelTitle;

  /// Body of the cancel dialog for a preheat that would start a print. {file} is the file name.
  ///
  /// In en, this message translates to:
  /// **'The heat soak stops and {file} will not start.'**
  String tileWatchCancelSoak(String file);

  /// Body of the cancel dialog for a plain temperature alert (no print queued).
  ///
  /// In en, this message translates to:
  /// **'You won\'t be told when the temperatures are reached.'**
  String get tileWatchCancelWait;

  /// Body of the cancel dialog for the cool-down alert.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be told when the printer has cooled down.'**
  String get tileWatchCancelCool;

  /// Confirming button of the cancel dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel it'**
  String get tileWatchCancelAction;

  /// Dismissing button of the cancel dialog: keep the watch.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get tileWatchKeep;

  /// Menu checkbox (Dashboard layout section) that switches the dashboard to one printer full screen.
  ///
  /// In en, this message translates to:
  /// **'Single-printer dashboard'**
  String get dashboardSingleMode;

  /// Subtitle of the Single-printer dashboard checkbox while it is ticked.
  ///
  /// In en, this message translates to:
  /// **'One printer at a time, full screen'**
  String get dashboardSingleModeOn;

  /// Subtitle of the Single-printer dashboard checkbox while it is unticked (the tile grid is showing).
  ///
  /// In en, this message translates to:
  /// **'Off: showing the Multi-printer dashboard'**
  String get dashboardSingleModeOff;

  /// Title of the first-run question that picks the dashboard style.
  ///
  /// In en, this message translates to:
  /// **'One printer or several?'**
  String get dashboardStyleTitle;

  /// Intro line of the first-run dashboard-style question.
  ///
  /// In en, this message translates to:
  /// **'Pick the dashboard that suits how you print.'**
  String get dashboardStyleBody;

  /// First-run question option: the Single-printer dashboard.
  ///
  /// In en, this message translates to:
  /// **'Just one printer'**
  String get dashboardStyleSingleTitle;

  /// Explains the Single-printer dashboard option in the first-run question.
  ///
  /// In en, this message translates to:
  /// **'Single-printer dashboard: one printer full screen with its camera, controls and X Y Z position.'**
  String get dashboardStyleSingleBody;

  /// First-run question option: the Multi-printer dashboard (tile grid).
  ///
  /// In en, this message translates to:
  /// **'Several printers'**
  String get dashboardStyleMultiTitle;

  /// Explains the Multi-printer dashboard option in the first-run question.
  ///
  /// In en, this message translates to:
  /// **'Multi-printer dashboard: all your printers side by side as tiles.'**
  String get dashboardStyleMultiBody;

  /// Tooltip of the app-bar arrow that shows the previous printer on the Single-printer dashboard.
  ///
  /// In en, this message translates to:
  /// **'Previous printer'**
  String get singlePreviousPrinter;

  /// Tooltip of the app-bar arrow that shows the next printer on the Single-printer dashboard.
  ///
  /// In en, this message translates to:
  /// **'Next printer'**
  String get singleNextPrinter;

  /// Which printer of how many is showing on the Single-printer dashboard, e.g. '2 of 4'.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String singlePrinterPosition(int index, int count);

  /// Title of the printer list opened by tapping the printer name on the Single-printer dashboard.
  ///
  /// In en, this message translates to:
  /// **'Choose a printer'**
  String get singleChoosePrinter;

  /// Current and total layer of the running print, when the slicer reports them.
  ///
  /// In en, this message translates to:
  /// **'Layer {current} / {total}'**
  String singleLayer(int current, int total);

  /// Heading of the toolhead X Y Z position card on the Single-printer dashboard.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get singlePosition;

  /// Button that opens the Control panel (jog controls) from the position card.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get singleMove;

  /// Big button that opens the printer's G-code file list to start a print.
  ///
  /// In en, this message translates to:
  /// **'Print files'**
  String get singlePrintFiles;

  /// Button that opens the printer's own web page when its type (Mainsail / Fluidd) isn't known yet.
  ///
  /// In en, this message translates to:
  /// **'Web interface'**
  String get singleWebInterface;

  /// Home-screen widget (Android): shown when the app has never written a status snapshot. The widget is fed by the print-notification service.
  ///
  /// In en, this message translates to:
  /// **'Turn on print notifications in Moongate to feed this widget'**
  String get widgetNoData;

  /// Home-screen widget: the snapshot exists but lists no printers.
  ///
  /// In en, this message translates to:
  /// **'No printers paired yet'**
  String get widgetNoPrinters;

  /// Home-screen widget: when the shown status was last fetched, shown while monitoring is off. {n} is a clock time (today) or date and time, filled in by the widget - keep the literal {n}.
  ///
  /// In en, this message translates to:
  /// **'Updated {n}'**
  String widgetUpdatedAt(String n);

  /// Home-screen widget only: the state word for a printer the phone cannot reach at all (its Pi is switched off). The dashboard tiles keep saying Offline.
  ///
  /// In en, this message translates to:
  /// **'Powered off'**
  String get widgetPoweredOff;

  /// Home-screen widget: the label in a printing printer’s top line, rendered as "Name | Status: Printing". A short noun.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get widgetStatus;

  /// Small label above an announcement dialog's title for an ordinary message from the developer.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get announcementTagNews;

  /// Small label above an announcement dialog's title for a message the user should not miss.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get announcementTagImportant;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'pl',
        'pt',
        'ru',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
