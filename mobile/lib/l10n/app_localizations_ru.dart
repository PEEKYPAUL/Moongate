// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get iconColourTitle => 'Цвет значков';

  @override
  String get iconColourFollowTheme => 'Как в теме';

  @override
  String get updateDownloading => 'Загрузка обновления…';

  @override
  String get updateOpeningInstaller => 'Открытие установщика…';

  @override
  String get updateFailed => 'Не удалось автоматически завершить обновление.';

  @override
  String get updateOpenInBrowser => 'Открыть в браузере';

  @override
  String get lightingTitle => 'Освещение';

  @override
  String get lightingMenuSubtitle => 'Управляйте подсветкой принтеров с панели';

  @override
  String get lightingBanner =>
      'Выберите, у каких принтеров есть управляемая подсветка. Для каждого включите её и задайте пару макросов «Вкл + Выкл» либо один макрос-переключатель. При желании укажите источник состояния, чтобы лампочка показывала реальное состояние.';

  @override
  String get lightingNoPrinters => 'Пока нет принтеров для настройки.';

  @override
  String get lightingShowOnTile => 'Показывать на плитке';

  @override
  String get lightingNeedMacro =>
      'Задайте пару «Вкл + Выкл» или макрос-переключатель, чтобы включить.';

  @override
  String get lightingLoadFailed =>
      'Не удалось загрузить макросы этого принтера (возможно, он не в сети). Введите имена вручную ниже.';

  @override
  String get lightingOnMacro => 'Макрос «Свет ВКЛ»';

  @override
  String get lightingOffMacro => 'Макрос «Свет ВЫКЛ»';

  @override
  String get lightingToggleMacro => 'Макрос-переключатель';

  @override
  String get lightingToggleSection => 'Необязательно - режим переключения';

  @override
  String get lightingStatusSource => 'Источник состояния света';

  @override
  String get lightingStatusSourceHelp =>
      'Необязательно. Объект Klipper (например, output_pin caselight), по значению которого Moongate определяет, включён ли свет. Оставьте пустым, чтобы отслеживать состояние по вашим нажатиям.';

  @override
  String get lightingStatusHint => 'Например: output_pin caselight';

  @override
  String get lightingNotSet => 'Не задано';

  @override
  String get lightingPickMacro => 'Выберите макрос';

  @override
  String get lightingPickStatusSource => 'Выберите источник состояния';

  @override
  String get lightingManualHint => 'Введите текст для фильтра или имя';

  @override
  String get lightingNoMatch => 'Совпадений нет';

  @override
  String get lightingClear => 'Очистить';

  @override
  String get lightTurnOn => 'Включить свет';

  @override
  String get lightTurnOff => 'Выключить свет';

  @override
  String get lightToggleFailed => 'Не удалось связаться с принтером';

  @override
  String get powerTurnOn => 'Включить';

  @override
  String get powerTurnOff => 'Выключить';

  @override
  String powerConfirmOn(String name) {
    return 'Включить $name?';
  }

  @override
  String powerConfirmOff(String name) {
    return 'Выключить $name?';
  }

  @override
  String get powerToggleFailed => 'Не удалось изменить питание';

  @override
  String get powerLockedWhilePrinting => 'Нельзя выключить во время печати';

  @override
  String get globalPowerButtonTitle => 'Глобальная кнопка питания';

  @override
  String get globalPowerButtonSubtitle =>
      'Кнопка в верхней панели для включения или выключения всего парка';

  @override
  String get globalPowerTooltip => 'Питание всех принтеров';

  @override
  String get globalPowerSheetTitle => 'Питание всех принтеров';

  @override
  String get globalPowerOnAll => 'Включить все';

  @override
  String get globalPowerSlideOff => 'проведите, чтобы выключить все';

  @override
  String get globalPowerConfirmOnTitle => 'Включить все принтеры?';

  @override
  String get globalPowerConfirmOnBody =>
      'Это включит каждую машину, до которой мы можем достучаться.';

  @override
  String get globalPowerPrintingNote =>
      'Печатающие принтеры остаются включёнными';

  @override
  String get globalPowerStateWillSwitchOff => 'будет выключен';

  @override
  String get globalPowerStateKeptPrinting => 'печатает, оставлен включённым';

  @override
  String get globalPowerStateOffline => 'не в сети, пропущен';

  @override
  String get globalPowerStateOnOff => 'вкл / выкл';

  @override
  String get globalPowerStateOffOnly => 'только выкл';

  @override
  String get globalPowerStateOnOnly => 'только вкл';

  @override
  String get globalPowerStateToggleOnly => 'только переключение';

  @override
  String get globalPowerNothing =>
      'Ни для одной машины ещё не настроено управление питанием';

  @override
  String globalPowerResultOn(int count, int total) {
    return 'Включено $count из $total принтеров';
  }

  @override
  String globalPowerResultOff(int count, int total) {
    return 'Выключено $count из $total принтеров';
  }

  @override
  String get powerScreenTitle => 'Расширенный выключатель питания';

  @override
  String get powerScreenBanner =>
      'Для принтеров, питание которых задаётся макросом Klipper, а не устройством питания Moonraker. Включите и задайте макрос выключения (частый случай), макрос включения, оба или один макрос переключения. Кнопка питания на плитке использует любой из них.';

  @override
  String get powerUseSwitch => 'Использовать макросы';

  @override
  String get powerNeedMacro =>
      'Задайте хотя бы один макрос: макрос выключения (или включения) либо макрос переключения.';

  @override
  String get powerOnMacro => 'Макрос включения';

  @override
  String get powerOffMacro => 'Макрос выключения';

  @override
  String get powerToggleSection => 'Или один макрос переключения';

  @override
  String get powerToggleMacro => 'Макрос переключения питания';

  @override
  String get powerToggleBulkNote =>
      'Макрос переключения управляет кнопкой питания на плитке. Для «Питание всех принтеров» задайте макрос включения и/или выключения.';

  @override
  String get powerMenuTitle => 'Расширенный выключатель питания';

  @override
  String get powerMenuSubtitle => 'Управление питанием принтера через макрос';

  @override
  String get powerMacroTooltip => 'Питание';

  @override
  String powerMacroToggleConfirm(String name) {
    return 'Переключить питание $name?';
  }

  @override
  String powerMacroChooseTitle(String name) {
    return 'Переключить питание $name';
  }

  @override
  String lightChooseTitle(String name) {
    return 'Переключить свет $name';
  }

  @override
  String get tileOpacityTitle => 'Непрозрачность плиток';

  @override
  String get tileOpacityDesc =>
      'Насколько прозрачны плитки (0-100), чтобы просвечивал фон. Изображение с камеры остаётся непрозрачным.';

  @override
  String get dashboardShowWebcams => 'Веб-камеры';

  @override
  String get dashboardShowWebcamsSubtitle =>
      'Показать или скрыть веб-камеру каждого принтера';

  @override
  String get updateNotesUnavailable =>
      'Не удалось загрузить список изменений - проверьте подключение или посмотрите на GitHub.';

  @override
  String get updateViewOnGithub => 'Посмотреть на GitHub';

  @override
  String get cameraConfigTooltip => 'Указать URL камеры';

  @override
  String get cameraConfigTitle => 'Своя камера';

  @override
  String get cameraConfigDescription =>
      'Показать камеру, не подключённую к Klipper, - например, старый телефон в роли веб-камеры. Введите адрес, указанный в настройках веб-камеры Mainsail.';

  @override
  String get cameraConfigUrlLabel => 'URL камеры';

  @override
  String get cameraConfigRemoteNote =>
      'Работает по Wi-Fi и удалённо через ваш принтер. Удалённо доступны только камеры в домашней сети (частные адреса).';

  @override
  String get cameraConfigInvalid =>
      'Введите полный адрес, например http://192.168.0.107:8080/video';

  @override
  String get cameraConfigUseDefault => 'Камера Klipper';

  @override
  String get cameraConfigApply => 'Применить';

  @override
  String get dashboardShowCameraIcons => 'Значки настройки камеры';

  @override
  String get dashboardShowCameraIconsSubtitle =>
      'Показывать шестерёнку на каждой камере для своего URL';

  @override
  String get appTitle => 'Moongate';

  @override
  String get languagePickerTitle => 'Выберите язык';

  @override
  String get languagePickerSubtitle =>
      'Вы можете изменить его в любой момент в меню.';

  @override
  String get languagePickerContinue => 'Продолжить';

  @override
  String get menuLanguage => 'Язык';

  @override
  String get languageSystemDefault => 'Системный язык';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonOk => 'ОК';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonShowKeyboard => 'Показать клавиатуру';

  @override
  String get dashboardSignInRetrying =>
      'Повторное подключение к облаку - вход занят, повтор. Принтеры вернутся автоматически.';

  @override
  String get dashboardIdentityLost =>
      'Moongate потерял свою облачную учётную запись, поэтому ранее сопряжённые принтеры показаны как офлайн. На каждом принтере выполните MOONGATE_RESET_OWNER в консоли, затем снова выполните сопряжение кнопкой +.';

  @override
  String get dashboardIdentityLostDismiss => 'Понятно';

  @override
  String get commonRemove => 'Удалить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonEnable => 'Включить';

  @override
  String get commonDisable => 'Выключить';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsRemoveAllTitle =>
      'Удалить все принтеры с этого устройства';

  @override
  String get settingsRemoveAllSubtitle =>
      'Очищает локальный кэш принтеров. Ваш аккаунт Supabase сохраняется, поэтому повторное сопряжение пройдёт без проблем.';

  @override
  String get settingsRemoveAllConfirmTitle => 'Удалить все принтеры?';

  @override
  String get settingsRemoveAllConfirmBody =>
      'Все сопряжённые принтеры будут удалены с этого устройства. Вы можете добавить их снова, выполнив MOONGATE_PAIR на принтере.';

  @override
  String get settingsRemoveAllConfirmAction => 'Удалить все';

  @override
  String get dashboardAddPrinter => 'Добавить принтер';

  @override
  String get dashboardRemovePrinter => 'Удалить принтер';

  @override
  String get dashboardMenuTooltip => 'Меню';

  @override
  String get dashboardRemovePrinterTitle => 'Удалить принтер?';

  @override
  String dashboardRemovePrinterBody(String name) {
    return 'Удалить «$name» из Moongate?';
  }

  @override
  String get dashboardRemoveSupabaseUnreachable =>
      'Удалено локально, но не удалось связаться с Supabase. Если повторное сопряжение не получится, выполните MOONGATE_RESET_OWNER на Pi.';

  @override
  String get dashboardBackUpConfig => 'Резервная копия';

  @override
  String get dashboardBackUpConfigSubtitle =>
      'Сохраните в файл перед переустановкой';

  @override
  String get dashboardRestoreConfig => 'Восстановить';

  @override
  String get dashboardRestoreConfigSubtitle =>
      'Загрузить из файла резервной копии';

  @override
  String get dashboardThemeHeading => 'Тема';

  @override
  String get dashboardThemeSystem => 'Цвета телефона';

  @override
  String get dashboardThemeDark => 'Тёмная';

  @override
  String get dashboardThemeLight => 'Светлая';

  @override
  String get dashboardThemeCustom => 'Своя';

  @override
  String get dashboardFontHeading => 'Шрифт';

  @override
  String get fontStandard => 'По умолчанию';

  @override
  String get fontRounded => 'Округлый';

  @override
  String get fontSerif => 'С засечками';

  @override
  String get fontReadable => 'Высокая читаемость';

  @override
  String get dashboardCustomiseColours => 'Настроить цвета';

  @override
  String get dashboardCustomiseColoursSubtitle =>
      'Измените пять цветов темы - HEX или палитра';

  @override
  String get dashboardFontSizeHeading => 'Размер интерфейса';

  @override
  String get dashboardLayoutHeading => 'Вид панели';

  @override
  String dashboardColumnCount(int count) {
    return '$count стлб.';
  }

  @override
  String get dashboardRotateWithDevice => 'Поворот с устройством';

  @override
  String get dashboardRotateWithDeviceSubtitle =>
      'Разблокирует альбомную ориентацию';

  @override
  String get dashboardAutoArrange => 'Автосортировка по статусу';

  @override
  String get dashboardAutoArrangeSubtitle =>
      'Сортировать плитки по активности. Выключите, чтобы перетаскивать их в своём порядке.';

  @override
  String get dashboardShowButtons => 'Показывать кнопки панели';

  @override
  String get dashboardShowButtonsSubtitle =>
      'Показывает кнопки добавления и изменения порядка внизу. Когда скрыты, добавляйте принтеры из меню.';

  @override
  String get dashboardShowEta => 'Показывать оставшееся время';

  @override
  String get dashboardShowEtaSubtitle =>
      'Плитки с идущей печатью показывают оставшееся время рядом с температурами.';

  @override
  String get dashboardEtaFormatRemaining => 'Осталось';

  @override
  String get dashboardEtaFormatFinish => 'Время окончания';

  @override
  String get dashboardReorderHint =>
      'Удерживайте и перетащите плитку, чтобы изменить порядок';

  @override
  String get dashboardReorderStart => 'Изменить порядок';

  @override
  String get dashboardReorderDone => 'Готово';

  @override
  String get dashboardCameraFeedHeading => 'Камера на панели';

  @override
  String get dashboardCameraFeedSubtitle =>
      'Как часто плитки обновляют камеру. Меньшая частота заметно экономит трафик.';

  @override
  String get cameraFeedsMenuTitle => 'Камеры на панели';

  @override
  String get cameraFeedsMenuSubtitle =>
      'Частоты локального и туннельного потоков';

  @override
  String get cameraFeedsIntro =>
      'Как часто каждая плитка обновляет изображение с камеры. Moongate использует локальную частоту, пока вы в Wi-Fi (даже вне дома), и тоннельную частоту при мобильном интернете - чтобы поток оставался быстрым по Wi-Fi и был экономнее по мобильным данным.';

  @override
  String get cameraFeedsLocalRate => 'Частота локального потока';

  @override
  String get cameraFeedsTunnelRate => 'Частота туннельного потока';

  @override
  String get dashboardAboutHeading => 'О приложении';

  @override
  String get dashboardWhatsNew => 'Что нового';

  @override
  String get dashboardWhatsNewSubtitle => 'Последние изменения вкратце';

  @override
  String get dashboardHowPairingWorks => 'Как работает сопряжение';

  @override
  String get dashboardHowPairingWorksSubtitle =>
      'Сопряжение, переустановка и восстановление';

  @override
  String get dashboardReportProblem => 'Сообщить о проблеме';

  @override
  String get dashboardReportProblemSubtitle =>
      'Отправить отчёт об ошибке или отзыв';

  @override
  String get dashboardAppLock => 'Блокировка приложения';

  @override
  String get dashboardAppLockOn => 'Вкл. - разблокировка нужна при запуске';

  @override
  String get dashboardAppLockOff => 'Выкл.';

  @override
  String get dashboardBuyMeCoffee => 'Купить мне кофе';

  @override
  String get dashboardBuyMeCoffeeSubtitle =>
      'Поддержать разработчика через PayPal';

  @override
  String get dashboardDeleteData => 'Удалить мои данные';

  @override
  String get dashboardDeleteDataSubtitle =>
      'Стереть ваш аккаунт и принтеры из облака';

  @override
  String get deleteDataConfirmTitle => 'Удалить мои данные?';

  @override
  String get deleteDataConfirmBody =>
      'Это навсегда удалит ваш анонимный аккаунт, а также уберёт принтеры и настройки уведомлений из облака. Принтеры придётся сопрячь заново. Это действие нельзя отменить.';

  @override
  String get deleteDataDone => 'Ваши данные удалены';

  @override
  String get deleteDataError =>
      'Не удалось удалить данные. Попробуйте ещё раз.';

  @override
  String get donationPromptTitle => 'Нравится Moongate?';

  @override
  String get donationPromptBody =>
      'Moongate - это бесплатный личный проект, который я делаю в свободное время. Если он вам полезен, небольшой донат помогает развивать его - без всякого давления, и я спрошу только один раз.';

  @override
  String get donationPromptLater => 'Может позже';

  @override
  String get dashboardSettings => 'Настройки';

  @override
  String dashboardVersion(String version) {
    return 'Moongate v$version';
  }

  @override
  String get dashboardSaveBackupDialogTitle =>
      'Сохранить резервную копию Moongate';

  @override
  String get dashboardBackupFailed =>
      'Не удалось создать резервную копию - файл не сохранён.';

  @override
  String dashboardBackupSuccess(int count) {
    return 'Создана резервная копия принтеров: $count. Этим файлом можно восстановить их после переустановки - храните его в тайне.';
  }

  @override
  String dashboardBackupSuccessListOnly(int count) {
    return 'Создана резервная копия принтеров: $count (только список - не удалось получить код восстановления из облака).';
  }

  @override
  String get dashboardInvalidBackupFile =>
      'Неверный файл резервной копии - выберите файл конфигурации Moongate.';

  @override
  String dashboardRestoreReconnected(int added, int count) {
    return 'Восстановлено принтеров: $added - $count переподключились и снова выходят на связь.';
  }

  @override
  String dashboardRestoreNoneReconnected(int added) {
    return 'Восстановлено принтеров: $added, но ни один не переподключился - код восстановления из резервной копии не подошёл ни к одному принтеру (возможно, он из более старой копии или уже использован). Выполните повторное сопряжение, чтобы вернуть их в сеть.';
  }

  @override
  String dashboardRestoreListOnly(int added) {
    return 'Восстановлено принтеров: $added (только список). Выполните повторное сопряжение каждого принтера, чтобы вернуть его в сеть.';
  }

  @override
  String get dashboardRestoreApplied =>
      'Панель восстановлена в соответствии с резервной копией.';

  @override
  String get dashboardRestoreExtrasTitle => 'Оставить текущие принтеры?';

  @override
  String dashboardRestoreExtrasBody(String names) {
    return 'Эти принтеры есть на этой панели, но отсутствуют в резервной копии: $names. Вы можете оставить их рядом с восстановленными принтерами или удалить, чтобы панель точно соответствовала копии. Удалённые принтеры останутся привязанными - вы сможете добавить или восстановить их позже.';
  }

  @override
  String get dashboardRestoreExtrasKeep => 'Оставить';

  @override
  String get dashboardRestoreExtrasRemove => 'Удалить';

  @override
  String get dashboardRemoveSheetTitle => 'Удалить принтер';

  @override
  String dashboardPrinterIdShort(String id) {
    return 'id $id…';
  }

  @override
  String get dashboardPairingHelpPluginTitle =>
      'Сначала: установите плагин для Pi';

  @override
  String get dashboardPairingHelpPluginBody =>
      'Moongate требует, чтобы его плагин работал на вашем принтере Klipper до сопряжения. После установки запустите макрос MOONGATE_PAIR (или введите его в консоли Mainsail/Fluidd), чтобы получить код сопряжения или URL для сопряжения по QR-коду.';

  @override
  String get dashboardPairingHelpPluginAction =>
      'Открыть руководство по быстрому старту';

  @override
  String get pluginUpdateTooltip => 'Доступно обновление плагина';

  @override
  String get pluginUpdateTitle => 'Доступно обновление плагина';

  @override
  String pluginUpdateBody(String current, String latest) {
    return 'На этом принтере работает плагин Moongate $current. Доступна версия $latest.';
  }

  @override
  String get pluginUpdateVersionUnknown => 'старая версия';

  @override
  String get pluginUpdateNow => 'Обновить сейчас';

  @override
  String get pluginUpdateManual =>
      'Эту версию плагина пока нельзя обновить из приложения. В веб-интерфейсе принтера: Mainsail (или Fluidd) → Software Updates → Moongate → Update.';

  @override
  String get pluginUpdateManualCopy =>
      'Этот плагин был установлен вручную, поэтому принтер не может обновить его сам. Обновите его так же, как устанавливали: скопируйте новый файл плагина поверх старого и перезапустите Moonraker.';

  @override
  String get pluginUpdateBusyPrinting =>
      'Принтер сейчас печатает. Обновите после завершения печати.';

  @override
  String get pluginUpdateStarted =>
      'Обновление запущено. Оно выполняется на принтере в фоне - значок исчезнет после завершения (около минуты).';

  @override
  String get pluginUpdateFailed =>
      'Не удалось запустить обновление. Используйте веб-интерфейс принтера: Software Updates → Moongate → Update.';

  @override
  String get dashboardPairingHelpPairOnceTitle => 'Сопряжение - один раз';

  @override
  String get dashboardPairingHelpPairOnceBody =>
      'Отсканируйте QR (или введите GATE code), чтобы добавить принтер - эта связь сохраняется в приложении.';

  @override
  String get dashboardPairingHelpUpdatesTitle =>
      'Обновления сохраняют ваши принтеры';

  @override
  String get dashboardPairingHelpUpdatesBody =>
      'Обновление Moongate никогда не требует повторного сопряжения.';

  @override
  String get dashboardPairingHelpReinstallTitle =>
      'Переустановка или новый телефон?';

  @override
  String get dashboardPairingHelpReinstallBody =>
      'Сначала создайте резервную копию (Меню → Резервная копия), затем «Восстановить» вернёт принтеры в сеть - без повторного сопряжения.';

  @override
  String get dashboardPairingHelpNoBackupTitle => 'Нет резервной копии?';

  @override
  String get dashboardPairingHelpNoBackupBody =>
      'Выполните MOONGATE_RESET_OWNER в консоли принтера, затем выполните сопряжение заново.';

  @override
  String get dashboardDontShowAgain => 'Больше не показывать';

  @override
  String dashboardUpdateAvailable(String version) {
    return 'Доступно обновление - v$version';
  }

  @override
  String get dashboardUpdateLater => 'Позже';

  @override
  String get dashboardUpdate => 'Обновить';

  @override
  String get dashboardEmptyTitle => 'Принтеры ещё не добавлены';

  @override
  String get dashboardEmptyBody =>
      'Нажмите кнопку ниже, чтобы выполнить сопряжение первого принтера.';

  @override
  String get pairingTitle => 'Добавить принтер';

  @override
  String get pairingIntro =>
      'Выполните MOONGATE_PAIR в консоли Klipper - отсканируйте QR или введите GATE code, показанный в консоли.';

  @override
  String get pairingNameLabel => 'Название принтера';

  @override
  String get pairingNameHint => 'например, Voron 2.4';

  @override
  String get pairingScanButton => 'Сканировать QR-код';

  @override
  String get pairingScanRecommended => 'Рекомендуется - подключается мгновенно';

  @override
  String get pairingOr => 'ИЛИ';

  @override
  String get pairingGateCodeLabel => 'GATE code';

  @override
  String get pairingGateCodeHint =>
      'Введите 8-значный код, показанный в консоли Klipper.';

  @override
  String get pairingGateCodeValid => 'Код выглядит верно ✓';

  @override
  String get pairingGateCodeWarning =>
      'Альтернативный способ. Без QR принтер может подключаться примерно до минуты - он ожидает установления защищённого туннеля. Для мгновенного подключения отсканируйте QR-код выше.';

  @override
  String get pairingCameraPermissionNeeded => 'Требуется доступ к камере';

  @override
  String get pairingCameraUnavailable => 'Камера недоступна';

  @override
  String get pairingCancelScan => 'Отменить сканирование';

  @override
  String pairingQrScanned(String code) {
    return 'QR отсканирован - код $code';
  }

  @override
  String get pairingRescan => 'Сканировать снова';

  @override
  String get pairingAdvancedTitle => 'Дополнительно - принтер в особой сети?';

  @override
  String get pairingAdvancedBody =>
      'Большинству можно оставить это поле пустым. Если ваш принтер за обратным прокси (Traefik, Caddy, NPM) или в Docker, введите тот же адрес, по которому открываете его веб-страницу (Mainsail / Fluidd) в браузере.';

  @override
  String get pairingAddressLabel => 'Адрес принтера';

  @override
  String get pairingAddressHint => '192.168.1.50:7125';

  @override
  String get pairingPairButton => 'Сопрячь принтер';

  @override
  String get pairingModeCloud => 'Облако Moongate';

  @override
  String get pairingModeDirect => 'Напрямую (LAN/VPN)';

  @override
  String get pairingDirectIntro =>
      'Подключается к принтеру напрямую через вашу сеть или собственный VPN - без облачного аккаунта, работает офлайн. Принтер должен быть установлен в режиме только LAN.';

  @override
  String get pairingDirectScanHint =>
      'Отсканируйте QR из MOONGATE_PAIR или введите адрес ниже';

  @override
  String get pairingDirectAddressHelper =>
      'Адрес, по которому вы открываете Mainsail / Fluidd в своей сети';

  @override
  String get pairingAddButton => 'Добавить принтер';

  @override
  String pairingLanScanned(String url) {
    return 'LAN-принтер отсканирован - $url';
  }

  @override
  String pairingNameHintCycled(String name) {
    return 'напр. $name';
  }

  @override
  String get pairingNameHintExamples =>
      'Voron 2.4|RatRig 300|Wilma|2.4 V3309|Printy McPrintface';

  @override
  String get pairingErrorNoName =>
      'Сначала дайте принтеру имя - по нему вы будете узнавать его на панели.';

  @override
  String get pairingDirectCaveatsTitle => 'Ограничения прямого режима';

  @override
  String get pairingDirectCaveats =>
      '• Уведомления о печати работать не будут\n• Вне дома приложение подключается только через ваш собственный VPN\n• Сеть телефона (или подсеть VPN) должна быть в trusted_clients Moonraker\n• Назначьте принтеру постоянный адрес (резервирование DHCP) - приложение его сохраняет';

  @override
  String get pairingErrorNoAddress =>
      'Введите адрес принтера или отсканируйте его QR-код.';

  @override
  String get pairingRestoreHint =>
      'Переустанавливаете? Восстановите сохранённые принтеры из файла резервной копии. Каждый из них всё равно потребуется сопрячь заново, чтобы вернуть в сеть.';

  @override
  String get pairingImportButton => 'Импортировать конфигурацию из файла';

  @override
  String get pairingReportButton => 'Проблемы с сопряжением? Отправить отчёт';

  @override
  String get pairingCameraPermissionTitle => 'Требуется доступ к камере';

  @override
  String get pairingCameraPermissionBody =>
      'Moongate нужен доступ к камере для сканирования QR-кодов.\n\nОткройте Настройки → Приложения → Moongate → Разрешения и включите Камеру, затем вернитесь и попробуйте снова.';

  @override
  String get pairingOpenSettings => 'Открыть настройки';

  @override
  String get pairingErrorNotMoongateQr =>
      'Это не QR-код Moongate. Выполните MOONGATE_PAIR на принтере, чтобы создать его.';

  @override
  String get pairingErrorOldQr =>
      'Этот QR-код от более старой версии Moongate. Сначала обновите Pi до v0.3.0.';

  @override
  String get pairingErrorNoCode =>
      'Отсканируйте QR-код или введите GATE code из консоли принтера.';

  @override
  String get pairingErrorBadAddress =>
      'Этот адрес принтера выглядит неверно - попробуйте, например, 192.168.1.50:7125';

  @override
  String pairingErrorFailed(String error) {
    return 'Сбой сопряжения: $error';
  }

  @override
  String get pairingImportInvalidFile =>
      'Неверный файл резервной копии - выберите файл конфигурации Moongate.';

  @override
  String get pairingImportNoNewPrinters =>
      'В этом файле не найдено новых принтеров.';

  @override
  String pairingImportRestoredReconnected(int count, int reconnected) {
    return 'Восстановлено принтеров: $count - $reconnected переподключились и выходят на связь.';
  }

  @override
  String pairingImportRestoredRepair(int count) {
    return 'Восстановлено принтеров: $count - выполните повторное сопряжение каждого Pi, чтобы вернуть его в сеть.';
  }

  @override
  String get customThemeTitle => 'Своя тема';

  @override
  String get customThemeResetTooltip => 'Сбросить к значениям по умолчанию';

  @override
  String get customThemeResetConfirmTitle => 'Сбросить свою тему?';

  @override
  String get customThemeResetConfirmBody =>
      'Все пять цветов будут возвращены к стандартной палитре «фиолетовый на тёмном».';

  @override
  String get customThemeReset => 'Сбросить';

  @override
  String get customThemePreview => 'Предпросмотр';

  @override
  String get customThemeAccent => 'Акцент';

  @override
  String get customThemeAccentDesc =>
      'Кнопки, FAB, индикаторы прогресса, ссылки';

  @override
  String get customThemeBackground => 'Фон страницы';

  @override
  String get customThemeBackgroundDesc => 'Позади каждого экрана';

  @override
  String get customThemeSurface => 'Карточки и плитки';

  @override
  String get customThemeSurfaceDesc => 'Плитки панели, шторки, боковое меню';

  @override
  String get customThemeText => 'Текст';

  @override
  String get customThemeTextDesc =>
      'Основной текст и заголовки на поверхностях';

  @override
  String get customThemeError => 'Ошибка / Стоп';

  @override
  String get customThemeErrorDesc => 'Необратимые действия, наложения ошибок';

  @override
  String get customThemeEstop => 'Кнопка аварийной остановки';

  @override
  String get customThemeEstopDesc => 'Кольцо и значок аварийной остановки';

  @override
  String get customThemePresets => 'Пресеты';

  @override
  String get customThemeInvalidHex => 'Недопустимый шестнадцатеричный цвет';

  @override
  String get customThemeSamplePrinter => 'Пример принтера';

  @override
  String get customThemePrinting => 'Печать';

  @override
  String get tilePauseFailed =>
      'Не удалось связаться с принтером - пауза не выполнена';

  @override
  String get tileResumeFailed =>
      'Не удалось связаться с принтером - возобновление не выполнено';

  @override
  String get tileStopAgainToCancel =>
      'Нажмите СТОП ещё раз, чтобы отменить печать';

  @override
  String get tileLocal => 'Локально';

  @override
  String get tileTunnel => 'Туннель';

  @override
  String get tilePrinting => 'Печать';

  @override
  String get tilePaused => 'Пауза';

  @override
  String get tileResume => 'Возобновить';

  @override
  String get tilePause => 'Пауза';

  @override
  String get tileConfirmStop => 'Подтвердить остановку';

  @override
  String get tileStopPrint => 'Остановить печать';

  @override
  String get tileFirmwareRestart => 'Перезапуск прошивки';

  @override
  String get tileEmergencyStop => 'Аварийная остановка · двойное нажатие';

  @override
  String get tileEmergencyStopFailed =>
      'Не удалось связаться с принтером - аварийная остановка не выполнена';

  @override
  String get tilePrintComplete => 'Печать завершена';

  @override
  String get tilePrintCancelled => 'Печать отменена';

  @override
  String get tilePrinterError => 'Ошибка принтера';

  @override
  String get tileKlipperStarting => 'Klipper запускается';

  @override
  String get tileReady => 'Готов';

  @override
  String get tileOffline => 'Не в сети';

  @override
  String get tileStartingUp => 'Запуск…';

  @override
  String get tileConnected => 'Подключено';

  @override
  String get tileConnecting => 'Подключение…';

  @override
  String get tilePrinterUnreachable => 'Принтер недоступен';

  @override
  String get tileWaitingForHeartbeat => 'Ожидание первого сигнала';

  @override
  String get tilePrinterIdle => 'Принтер бездействует';

  @override
  String get tileReachingPrinter => 'Связь с принтером';

  @override
  String get tileRemoteReady => 'Удалённый доступ готов';

  @override
  String get tileRemoteConnecting => 'Удалённое подключение…';

  @override
  String get tileIdle => 'Ожидание';

  @override
  String get tileDone => 'Готово';

  @override
  String get tileCancelled => 'Отменено';

  @override
  String get tileClearJobTooltip => 'Очистить и вернуть в ожидание';

  @override
  String get tileClearJobFailed => 'Не удалось сбросить принтер';

  @override
  String get dashboardBackgroundTitle => 'Фон панели';

  @override
  String get dashboardBackgroundNone => 'Нет - цвет темы';

  @override
  String get dashboardBackgroundCustom => 'Своё изображение';

  @override
  String get dashboardBackgroundRemove => 'Убрать фон';

  @override
  String get dashboardBackgroundSet => 'Фон обновлён';

  @override
  String get uiGuideSectionTileButtons => 'Кнопки плитки';

  @override
  String get uiGuideFilesTitle => 'Печать файла';

  @override
  String get uiGuideFilesDesc =>
      'Просмотрите файлы G-code на принтере и запустите один из них.';

  @override
  String get uiGuideMacrosTitle => 'Макросы';

  @override
  String get uiGuideMacrosDesc =>
      'Запустите один из макросов Klipper принтера.';

  @override
  String get uiGuidePowerTitle => 'Питание';

  @override
  String get uiGuidePowerDesc =>
      'Включите или выключите принтер, если у него есть устройство питания.';

  @override
  String get uiGuideLightingTitle => 'Освещение';

  @override
  String get uiGuideLightingDesc =>
      'Переключите подсветку принтера; лампочка горит, когда она включена.';

  @override
  String get uiGuideCameraViewTitle => 'Камера';

  @override
  String get uiGuideCameraViewDesc => 'Откройте камеру в полноэкранном режиме.';

  @override
  String get uiGuideCameraSetupTitle => 'Настройка камеры';

  @override
  String get uiGuideCameraSetupDesc =>
      'Направьте плитку на камеру, не подключённую к Klipper.';

  @override
  String get uiGuideClearJobTitle => 'Очистить завершённую печать';

  @override
  String get uiGuideClearJobDesc =>
      'Нажмите × на плитке «Готово» или «Отменено», чтобы вернуть её в ожидание.';

  @override
  String get tileError => 'Ошибка';

  @override
  String get tileStarting => 'Запуск';

  @override
  String get tileConnectingBadge => 'Подключение';

  @override
  String get appLockTitle => 'Блокировка приложения';

  @override
  String get appLockIntro =>
      'Требовать PIN-код - и при желании отпечаток пальца или лицо - перед открытием Moongate. Блокировка всегда появляется при новом запуске приложения.';

  @override
  String get appLockSubtitle => 'PIN-код нужен для открытия приложения';

  @override
  String get appLockBiometricTitle => 'Биометрическая разблокировка';

  @override
  String get appLockBiometricSubtitle =>
      'Используйте отпечаток или лицо - PIN-код остаётся запасным';

  @override
  String get appLockChangePin => 'Изменить PIN-код';

  @override
  String get appLockAutoLock => 'Автоблокировка';

  @override
  String get appLockPinUpdated => 'PIN-код обновлён';

  @override
  String get appLockChoosePinTitle => 'Задайте PIN-код';

  @override
  String get appLockChoosePinSubtitle => 'Введите 4-6 цифр';

  @override
  String get appLockConfirmPinTitle => 'Подтвердите PIN-код';

  @override
  String get appLockPinsDontMatch => 'PIN-коды не совпадают';

  @override
  String get appLockEnterCurrentPin => 'Введите текущий PIN-код';

  @override
  String get appLockTimeoutImmediately => 'Сразу';

  @override
  String get appLockTimeoutOneMinute => 'Через 1 минуту';

  @override
  String get appLockTimeoutFiveMinutes => 'Через 5 минут';

  @override
  String get appLockTimeoutFifteenMinutes => 'Через 15 минут';

  @override
  String get appLockTimeoutColdLaunch => 'Только при запуске приложения';

  @override
  String get lockEnterPin => 'Введите PIN-код';

  @override
  String get lockSubtitle => 'Moongate заблокирован';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Слишком много попыток. Повторите через $seconds с';
  }

  @override
  String get lockWrongPin => 'Неверный PIN-код';

  @override
  String get lockUseBiometrics => 'Использовать биометрию';

  @override
  String get lockForgotPin => 'Забыли PIN-код?';

  @override
  String get lockBiometricReason => 'Разблокировать Moongate';

  @override
  String get lockResetTitle => 'Сбросить Moongate?';

  @override
  String get lockResetBody =>
      'Это снимет блокировку приложения и удалит сопряжённые принтеры с этого устройства, чтобы начать заново. Ваши принтеры не удаляются - выполните их повторное сопряжение, запустив MOONGATE_PAIR на каждом.';

  @override
  String get lockResetConfirm => 'Сбросить';

  @override
  String get pinContinue => 'Продолжить';

  @override
  String printerStartingUpRetry(int seconds) {
    return 'Принтер запускается. Повтор через $seconds с…';
  }

  @override
  String printerCouldNotReach(String error) {
    return 'Не удалось связаться с принтером: $error';
  }

  @override
  String get printerDirectModeToggle => 'Прямой режим (LAN/VPN)';

  @override
  String get printerDirectModeSubtitle =>
      'Общаться с этим принтером только через вашу сеть или VPN - без облака. Нужен адрес принтера, установленного в режиме только LAN.';

  @override
  String get printerDirectModeNeedsAddress =>
      'Для прямого режима нужен адрес принтера';

  @override
  String get printerDirectModeOn =>
      'Прямой режим включён - принтер теперь подключается только через вашу сеть';

  @override
  String get printerDirectModeOff =>
      'Прямой режим выключен - облачное подключение восстановлено';

  @override
  String get printerAddressCleared => 'Свой адрес сброшен';

  @override
  String get printerAddressUpdated => 'Адрес принтера обновлён';

  @override
  String printerTunnelUnreachable(String description) {
    return 'Туннель Cloudflare недоступен.\n$description';
  }

  @override
  String printerLinkPrinterNetworkOnly(String host) {
    return 'Эта ссылка ведёт в сеть принтера ($host) и отсюда недоступна. Откройте её, когда будете в той же сети.';
  }

  @override
  String printerWebUiRetry(int seconds) {
    return 'Веб-интерфейс принтера пока не отвечает. В течение минуты после включения это нормально. Повтор через $seconds с…';
  }

  @override
  String get printerLocalOnlyNoLan =>
      'Удалённый доступ выключен (Только локально), и этот принтер недоступен в вашей сети.';

  @override
  String get localOnlyButtonTitle => 'Кнопка «Только локально»';

  @override
  String get localOnlyButtonSubtitle =>
      'Кнопка в верхней панели, отключающая удалённые подключения (туннель), чтобы подключались только принтеры в вашей сети';

  @override
  String get localOnlyTooltip => 'Только локально';

  @override
  String get localOnlySnackOn =>
      'Удалённые подключения выключены - только локальная сеть';

  @override
  String get localOnlySnackOff => 'Удалённые подключения снова включены';

  @override
  String get printerEdit => 'Изменить принтер';

  @override
  String get printerLocalNetwork => 'Локальная сеть';

  @override
  String get printerTunnelVia => 'Туннель через Moongate';

  @override
  String get printerCameraTooltip => 'Камера';

  @override
  String get printerRotateTooltip => 'Повернуть экран';

  @override
  String printerSwitchUiTooltip(String name) {
    return 'Переключиться на $name';
  }

  @override
  String get printerOpenWith => 'Открыть в';

  @override
  String printerUiPort(int port) {
    return 'порт $port';
  }

  @override
  String get cameraConnecting => 'Подключение к камере…';

  @override
  String get cameraNoCamera => 'Для этого принтера камера не настроена.';

  @override
  String get cameraSwitchTooltip => 'Сменить камеру';

  @override
  String get cameraPickerTitle => 'Камеры';

  @override
  String get cameraPickerIntro =>
      'Выберите, какую камеру показывать для этого принтера.';

  @override
  String get cameraPickerHint =>
      'Камеры настраиваются в веб-интерфейсе принтера.';

  @override
  String get chamberPickerTitle => 'Датчик камеры';

  @override
  String get chamberPickerIntro =>
      'Выберите, какой датчик показывает температуру камеры этого принтера.';

  @override
  String get chamberPickerAuto => 'Авто';

  @override
  String chamberPickerAutoUses(String name) {
    return 'использует $name';
  }

  @override
  String get chamberPickerAutoNone => 'нет датчика с именем chamber';

  @override
  String get chamberPickerSectionChamber => 'Датчики камеры';

  @override
  String get chamberPickerSectionOther => 'Другие датчики';

  @override
  String get chamberPickerHint =>
      'Сохранено для этого принтера. Действует на каждой панели, дома и через туннель, а также для температурных оповещений.';

  @override
  String get chamberPickerEmpty =>
      'Датчики температуры не найдены. Попробуйте снова, когда принтер будет в сети.';

  @override
  String get queueTitle => 'Очередь печати';

  @override
  String get queueChip => 'Очередь';

  @override
  String get queueStateReady => 'Готова';

  @override
  String get queueStatePaused => 'Пауза';

  @override
  String get queueStateLoading => 'Загрузка';

  @override
  String get queueStateStarting => 'Запуск';

  @override
  String get queueIntroReady =>
      'Следующее задание начнётся, когда принтер освободится.';

  @override
  String get queueIntroPaused =>
      'Пауза. Нажмите «Запустить очередь», чтобы начать следующее задание.';

  @override
  String get queueEmpty =>
      'Очередь пуста. Добавьте файлы из «Начать печать» или нажмите «Добавить файлы» ниже.';

  @override
  String get queueFailed => 'Принтер не ответил. Попробуйте снова.';

  @override
  String get queueAddFiles => 'Добавить файлы';

  @override
  String get queueStart => 'Запустить очередь';

  @override
  String get queuePause => 'Приостановить очередь';

  @override
  String get queueClear => 'Очистить очередь';

  @override
  String get queueClearConfirm =>
      'Удалить все задания из очереди? Текущая печать не пострадает.';

  @override
  String get queueMoveToFront => 'В начало очереди';

  @override
  String get queueRemove => 'Убрать из очереди';

  @override
  String get queueStartsWhenIdle => 'Начнётся, когда принтер освободится';

  @override
  String get queueUpNext => 'Далее';

  @override
  String get queueNext => 'Далее';

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в очереди',
      one: '1 в очереди',
    );
    return '$_temp0';
  }

  @override
  String get queueAddTooltip => 'Добавить в очередь';

  @override
  String queueAddedToast(int count) {
    return 'Добавлено, в очереди: $count';
  }

  @override
  String get queueStartedToast => 'Очередь запущена';

  @override
  String get queuePausedToast => 'Очередь приостановлена';

  @override
  String get queueMovedToast => 'Перемещено в начало';

  @override
  String get queueRemovedToast => 'Убрано из очереди';

  @override
  String get queueHintManual =>
      'Этот принтер выполняет одно задание из очереди за каждый запуск, затем ставит очередь на паузу. Чтобы пройти всю очередь без присмотра, добавьте [job_queue] с automatic_transition: True в moonraker.conf и перезапустите Moonraker.';

  @override
  String get queueHintAuto => 'Этот принтер сам проходит всю очередь.';

  @override
  String get queueModeIntro => 'Нажмите на файл, чтобы добавить его в очередь.';

  @override
  String cameraFallbackName(int number) {
    return 'Камера $number';
  }

  @override
  String get cameraHintBody =>
      'Веб-камера не загружается здесь удалённо - откройте камеру Moongate.';

  @override
  String get cameraHintOpen => 'Открыть';

  @override
  String get webcamWakingUp => 'Камера просыпается…';

  @override
  String get webcamUnreachable => 'Камера недоступна, проверьте её адрес';

  @override
  String get webcamUnreachableOldPlugin =>
      'Камера недоступна. Плагин принтера устарел, обновление может исправить камеру.';

  @override
  String get customCameraDownNotice => 'Пользовательская камера недоступна';

  @override
  String get configuredCameraDownNotice => 'Настроенная камера недоступна';

  @override
  String get printerUnreachable => 'Принтер недоступен';

  @override
  String get printerUseTunnel => 'Использовать туннель';

  @override
  String get printerAddressInvalid => 'Попробуйте, например, 192.168.1.50:7125';

  @override
  String get printerNameLabel => 'Название принтера';

  @override
  String get printerAddressLabel => 'Адрес принтера (дополнительно)';

  @override
  String get printerAddressHint => '192.168.1.50:7125';

  @override
  String get printerAddressHelper =>
      'Только для конфигураций с обратным прокси / Docker. Оставьте пустым, чтобы использовать автоматическое обнаружение.';

  @override
  String get feedbackTitle => 'Сообщить о проблеме';

  @override
  String get feedbackTroublePairing => 'Проблемы с сопряжением?';

  @override
  String get feedbackDescription =>
      'Расскажите, что происходит. Версия приложения, устройство, сеть и данные принтера прикрепляются автоматически, чтобы помочь нам разобраться.';

  @override
  String get feedbackPairingDescription =>
      'Опишите, что происходит при попытке добавить принтер. Данные о вашей сети и обнаружении прикрепляются автоматически, чтобы мы видели, почему он не подключается.';

  @override
  String get feedbackWhichPrinter => 'Какой принтер? (необязательно)';

  @override
  String get feedbackGeneralOption => 'Общее / не привязано к принтеру';

  @override
  String get feedbackCommentLabel => 'Что пошло не так?';

  @override
  String get feedbackCommentHint =>
      'например, «Принтер показывает Подключено / ожидание, но на самом деле он готов - открывается нормально при нажатии на плитку.»';

  @override
  String get feedbackContactLabel => 'Email или контакт (необязательно)';

  @override
  String get feedbackContactHint => 'Только если хотите получить ответ';

  @override
  String get feedbackSending => 'Отправка…';

  @override
  String get feedbackSend => 'Отправить отчёт';

  @override
  String get feedbackSuccess => 'Спасибо - ваш отчёт отправлен.';

  @override
  String get feedbackError =>
      'Не удалось отправить - проверьте подключение и попробуйте снова.';

  @override
  String get splashTagline => 'Удалённое управление Klipper';

  @override
  String get uiGuideTitle => 'Описание значков';

  @override
  String get uiGuideMenuSubtitle => 'Что означают значки на панели';

  @override
  String get uiGuideIntro =>
      'Краткое описание значков, которые вы увидите на панели.';

  @override
  String get uiGuideSectionConnection => 'Подключение';

  @override
  String get uiGuideSectionTemperatures => 'Температуры';

  @override
  String get uiGuideSectionControls => 'Управление печатью';

  @override
  String get uiGuideSectionStatus => 'Статус';

  @override
  String get uiGuideSectionWebcam => 'Камера и подключение';

  @override
  String get uiGuideLocalTitle => 'Локальная сеть';

  @override
  String get uiGuideLocalDesc =>
      'Подключено напрямую через вашу Wi-Fi - самый быстрый путь.';

  @override
  String get uiGuideTunnelTitle => 'Удалённо (туннель)';

  @override
  String get uiGuideTunnelDesc =>
      'Подключено откуда угодно через защищённый туннель Cloudflare.';

  @override
  String get uiGuideTunnelReadyTitle => 'Удалённый доступ готов';

  @override
  String get uiGuideTunnelReadyDesc =>
      'Туннель поднят, поэтому удалённый доступ доступен.';

  @override
  String get uiGuideTunnelConnectingTitle => 'Удалённое подключение';

  @override
  String get uiGuideTunnelConnectingDesc =>
      'Удалённый туннель ещё устанавливается.';

  @override
  String get uiGuideHotendTitle => 'Хотэнд / сопло';

  @override
  String get uiGuideHotendDesc => 'Текущая температура сопла.';

  @override
  String get uiGuideBedTitle => 'Подогреваемый стол';

  @override
  String get uiGuideBedDesc => 'Текущая температура стола.';

  @override
  String get uiGuideChamberTitle => 'Камера';

  @override
  String get uiGuideChamberDesc =>
      'Температура камеры - показывается, только если ваш принтер её сообщает.';

  @override
  String get uiGuideResumeTitle => 'Возобновить';

  @override
  String get uiGuideResumeDesc => 'Возобновить приостановленную печать.';

  @override
  String get uiGuidePauseTitle => 'Пауза';

  @override
  String get uiGuidePauseDesc => 'Приостановить текущую печать.';

  @override
  String get uiGuideStopTitle => 'Стоп';

  @override
  String get uiGuideStopDesc =>
      'Отменить печать - нажмите дважды для подтверждения.';

  @override
  String get uiGuideEstopTitle => 'Аварийная остановка';

  @override
  String get uiGuideEstopDesc =>
      'Дважды нажмите на красный треугольник, чтобы немедленно остановить принтер (Klipper M112).';

  @override
  String get uiGuideFirmwareRestartTitle => 'Перезапуск прошивки';

  @override
  String get uiGuideFirmwareRestartDesc =>
      'Перезапустить Klipper, когда принтер бездействует или в состоянии ошибки.';

  @override
  String get uiGuideStatusReadyTitle => 'Готов / завершено';

  @override
  String get uiGuideStatusReadyDesc =>
      'Принтер бездействует или завершил последнюю печать.';

  @override
  String get uiGuideStatusCancelledTitle => 'Отменено';

  @override
  String get uiGuideStatusCancelledDesc => 'Последняя печать была отменена.';

  @override
  String get uiGuideStatusErrorTitle => 'Ошибка';

  @override
  String get uiGuideStatusErrorDesc =>
      'Klipper сообщил об ошибке - откройте принтер для подробностей.';

  @override
  String get uiGuideStatusStartingTitle => 'Запуск';

  @override
  String get uiGuideStatusStartingDesc =>
      'Klipper запускается; элементы управления появятся, когда он будет готов.';

  @override
  String get uiGuideOfflineTitle => 'Не в сети';

  @override
  String get uiGuideOfflineDesc => 'Сейчас не удаётся связаться с принтером.';

  @override
  String get uiGuideNoWebcamTitle => 'Нет камеры';

  @override
  String get uiGuideNoWebcamDesc =>
      'Для этого принтера нет снимка с веб-камеры.';

  @override
  String get uiGuideBack => 'Назад к панели';

  @override
  String get printNotifTitle => 'Уведомления о печати';

  @override
  String get printNotifSubtitle =>
      'Прогресс и статус в реальном времени, когда приложение свёрнуто';

  @override
  String get printNotifPermissionNeeded =>
      'Разрешите уведомления, чтобы включить это.';

  @override
  String get printNotifPromptTitle => 'Получать уведомления о печати?';

  @override
  String get printNotifPromptBody =>
      'Смотрите статус принтеров в реальном времени - прогресс, температуры и оповещения о начале, завершении или ошибке печати. Это можно изменить в любой момент в меню.';

  @override
  String get printNotifPromptEnable => 'Включить';

  @override
  String get printNotifPromptNotNow => 'Не сейчас';

  @override
  String get printNotifWatching => 'Отслеживание принтеров…';

  @override
  String get printNotifWaitingActive =>
      'Ожидание обновления состояния принтеров';

  @override
  String get printNotifNoPrinters => 'Нет принтеров';

  @override
  String get printNotifNoneOnline => 'Нет принтеров в сети';

  @override
  String get notifOnlineOnlyTitle => 'Показывать только устройства в сети';

  @override
  String get notifOnlineOnlySubtitle =>
      'Скрыть офлайн-устройства из уведомления о статусе';

  @override
  String get notifActiveOnlyTitle => 'Показывать только активную печать';

  @override
  String get notifActiveOnlySubtitle =>
      'Скрыть принтеры в состоянии Готов или Простой из уведомления о состоянии';

  @override
  String get notifPollIntervalTitle => 'Частота обновления';

  @override
  String get notifContentTitle => 'Содержимое уведомления';

  @override
  String get notifContentSubtitle => 'Выберите и измените порядок';

  @override
  String get notifRosterTitle => 'Строка состояния всех принтеров';

  @override
  String get notifRosterShownSubtitle =>
      'Показана. Нажмите, чтобы скрыть только эту строку в настройках уведомлений телефона - карточки печати продолжат приходить.';

  @override
  String get notifRosterHiddenSubtitle =>
      'Скрыта в настройках уведомлений телефона. Нажмите, чтобы показать её снова.';

  @override
  String get notifContentIntro =>
      'Выберите, какие данные показывать на карточке уведомления каждой печати, и перетащите их в нужном порядке.';

  @override
  String get notifContentPreview => 'Предпросмотр';

  @override
  String get notifFieldProgress => 'Прогресс';

  @override
  String get notifFieldRemaining => 'Осталось времени';

  @override
  String get notifFieldEta => 'Время окончания';

  @override
  String get notifFieldHotend => 'Темп. сопла';

  @override
  String get notifFieldBed => 'Темп. стола';

  @override
  String get printAlertReady => 'Принтер готов';

  @override
  String get printAlertPaused => 'Печать приостановлена';

  @override
  String get printAlertFailed => 'Печать не удалась';

  @override
  String get printAlertError => 'Ошибка принтера';

  @override
  String get printAlertFinished => 'Печать завершена';

  @override
  String get notifWatchSectionTitle => 'Уведомления о завершении и прогрессе';

  @override
  String get notifWatchSectionIntro =>
      'Короткие уведомления, которые приходят и на сопряжённые часы. Карточка текущей печати остаётся на телефоне: Android никогда не передаёт закреплённую карточку на часы.';

  @override
  String get notifFinishedAlertTitle => 'Вибрация по завершении печати';

  @override
  String get notifFinishedAlertSubtitle =>
      'Громкое уведомление в категории «Printer alerts» в дополнение к тихой карточке завершения';

  @override
  String get notifMilestonesTitle => 'Этапы прогресса';

  @override
  String get notifMilestonesSubtitle =>
      'Короткое уведомление на каждом шаге с оставшимся временем и временем окончания';

  @override
  String get notifMilestoneOff => 'Выкл.';

  @override
  String get notifMilestoneEvery25 => 'Каждые 25 %';

  @override
  String get notifMilestoneEvery10 => 'Каждые 10 %';

  @override
  String get notifMilestoneHourly => 'Каждый час';

  @override
  String get printStatusReady => 'Готов';

  @override
  String get printStatusHeating => 'Нагрев';

  @override
  String get printStatusIdle => 'Ожидание';

  @override
  String get printStatusOffline => 'Офлайн';

  @override
  String get printStatusPaused => 'Пауза';

  @override
  String get printStatusComplete => 'Завершено';

  @override
  String get printStatusCancelled => 'Отменено';

  @override
  String get printStatusError => 'Ошибка';

  @override
  String get printStatusStartingUp => 'Запуск…';

  @override
  String get printStatusPrinting => 'Печать';

  @override
  String get printNotifStarted => 'Печать началась';

  @override
  String get printNotifFinished => 'Завершено';

  @override
  String get notifClearAction => 'Очистить';

  @override
  String get printAlertStarted => 'Печать начата';

  @override
  String get printAlertResumed => 'Печать возобновлена';

  @override
  String get printAlertComplete => 'Печать завершена';

  @override
  String get printAlertCancelled => 'Печать отменена';

  @override
  String get tileOpenFiles => 'Печать файла';

  @override
  String get gcodeSheetTitle => 'Начать печать';

  @override
  String get gcodeLoading => 'Загрузка файлов…';

  @override
  String get gcodeEmpty => 'На этом принтере нет файлов G-code';

  @override
  String get gcodeError => 'Не удалось загрузить файлы';

  @override
  String get gcodeStartButton => 'Начать печать';

  @override
  String get gcodeStartAction => 'Начать';

  @override
  String get gcodeConfirmTitle => 'Начать печать?';

  @override
  String gcodeConfirmBody(String file) {
    return 'Напечатать $file?';
  }

  @override
  String gcodeStarted(String file) {
    return 'Печать $file начата';
  }

  @override
  String get gcodeStartFailed => 'Не удалось начать печать';

  @override
  String get gcodeViewTooltip => 'Показать слои';

  @override
  String get gcodeViewerDownloading => 'Загрузка файла…';

  @override
  String get gcodeViewerParsing => 'Построение слоёв…';

  @override
  String get gcodeViewerError => 'Не удалось загрузить этот файл';

  @override
  String get gcodeViewerNoLayers => 'В этом файле нет печатающих перемещений';

  @override
  String gcodeViewerLargeFile(String size) {
    return 'Размер файла $size. Загрузить через интернет?';
  }

  @override
  String get gcodeViewerDownload => 'Загрузить';

  @override
  String get gcodeViewerModeTemp => 'Температура';

  @override
  String get gcodeViewerModeFlow => 'Поток';

  @override
  String get gcodeViewerModeTime => 'Время слоя';

  @override
  String get gcodeViewerModeSpeed => 'Скорость';

  @override
  String get gcodeViewerModeFan => 'Обдув';

  @override
  String get gcodeViewerTempUnset => 'В файле не задана (её задаёт макрос)';

  @override
  String gcodeViewerLayer(int n, int total) {
    return 'Слой $n / $total';
  }

  @override
  String gcodeViewerLayers(int count) {
    return 'Слоёв: $count';
  }

  @override
  String get gcodeViewerOnlyLayer => 'Только этот слой';

  @override
  String get gcodeViewerTopDown => 'Вид сверху';

  @override
  String get gcodeViewerLayerUp => 'Слой выше';

  @override
  String get gcodeViewerLayerDown => 'Слой ниже';

  @override
  String get gcodeViewerModeColour => 'Цвет';

  @override
  String get gcodeViewerOpensWith => 'Открывать с';

  @override
  String get gcodeViewerOpenAuto => 'Авто';

  @override
  String get gcodeViewerOpenAutoHint =>
      'Цвет для многоцветных файлов, иначе Обдув';

  @override
  String get gcodeViewerOpenLast => 'Последний';

  @override
  String get gcodeViewerKeyNoColours =>
      'Цвета выбраны приложением (в файле их нет)';

  @override
  String get gcodeViewerKeySameColours =>
      'Цвета выбраны приложением (в файле все одинаковые)';

  @override
  String get gcodeSaveToPhone => 'Сохранить на телефон';

  @override
  String gcodeSaved(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get gcodeSaveFailed => 'Не удалось скачать файл';

  @override
  String get gcodeViewerKeySliced => 'Слайсер';

  @override
  String get gcodeViewerKeyLoaded => 'Загружено';

  @override
  String get gcodeViewerKeyEmpty => 'пусто';

  @override
  String get gcodeViewerKeyLoadedNote =>
      'Что принтер сообщает загруженным сейчас. Точка показывает цвет из слайсера, если он отличается.';

  @override
  String get gcodeInfoNoThumb => 'В этом файле нет превью';

  @override
  String get gcodeInfoTooltip => 'Удерживайте, чтобы увеличить изображение';

  @override
  String get tileMacros => 'Макросы';

  @override
  String get macrosSheetTitle => 'Макросы';

  @override
  String get macrosLoading => 'Загрузка макросов…';

  @override
  String get macrosError => 'Не удалось загрузить макросы';

  @override
  String get macrosEmpty => 'На этом принтере нет макросов';

  @override
  String get macroFavourite => 'Закрепить вверху';

  @override
  String get macroUnfavourite => 'Открепить';

  @override
  String get macroConfirmTitle => 'Выполнить макрос?';

  @override
  String macroConfirmBody(String macro) {
    return 'Выполнить $macro на этом принтере?';
  }

  @override
  String get macroRunAction => 'Выполнить';

  @override
  String macroSent(String macro) {
    return '$macro отправлен';
  }

  @override
  String macroFailed(String macro) {
    return 'Не удалось отправить $macro';
  }

  @override
  String get macroControlsTitle => 'Мои элементы управления';

  @override
  String get macroControlCreate => 'Создать элемент управления';

  @override
  String get macroControlEdit => 'Изменить элемент управления';

  @override
  String get macroControlLabel => 'Название';

  @override
  String get macroControlIcon => 'Значок';

  @override
  String get macroControlColor => 'Цвет';

  @override
  String get macroControlConfirm => 'Спрашивать перед запуском';

  @override
  String get macroControlParameters => 'Параметры';

  @override
  String get macroControlAddParameter => 'Добавить параметр';

  @override
  String get macroControlEditParameter => 'Изменить параметр';

  @override
  String get macroControlParameterName => 'Имя параметра макроса';

  @override
  String get macroControlParameterLabel => 'Отображаемое название';

  @override
  String get macroControlParameterType => 'Тип ввода';

  @override
  String get macroControlTypeNumber => 'Число';

  @override
  String get macroControlTypeText => 'Текст';

  @override
  String get macroControlTypeToggle => 'Переключатель';

  @override
  String get macroControlDefaultValue => 'Значение по умолчанию';

  @override
  String get macroControlParameterInvalid =>
      'Используйте уникальное имя из букв, цифр или подчёркиваний';

  @override
  String get macroControlPreview => 'Предпросмотр команды';

  @override
  String get macroControlDeleteTitle => 'Удалить элемент управления?';

  @override
  String macroControlDeleteBody(String label) {
    return 'Удалить $label из элементов управления макросами?';
  }

  @override
  String macroControlParameterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count параметра',
      many: '$count параметров',
      few: '$count параметра',
      one: '$count параметр',
    );
    return '$_temp0';
  }

  @override
  String get controlPanelTitle => 'Панель управления';

  @override
  String get controlPanelCustomize => 'Настроить';

  @override
  String get controlPanelPresets => 'Шаблоны панели';

  @override
  String get controlPanelPresetEssential =>
      'Основное: температуры, движение и макросы';

  @override
  String get controlPanelPresetMotion => 'Движение и температуры';

  @override
  String get controlPanelPresetMacros => 'Только макросы';

  @override
  String get controlPanelEditModule => 'Изменить модуль';

  @override
  String get controlPanelAddModule => 'Добавить модуль';

  @override
  String get controlPanelTemperatures => 'Температуры';

  @override
  String get controlPanelMotion => 'Движение';

  @override
  String get controlPanelHeatersOff => 'Выключить нагреватели';

  @override
  String get controlPanelHome => 'Парковка';

  @override
  String get controlPanelCommandSent => 'Команда отправлена';

  @override
  String get controlPanelCommandFailed =>
      'Принтер не смог выполнить эту команду';

  @override
  String get controlPanelHomed => 'Откалиброван';

  @override
  String get controlPanelNotHomed => 'Не откалиброван';

  @override
  String get controlPanelPositionUnknown => 'Позиция неизвестна';

  @override
  String get controlPanelSetPosition => 'Установить позицию в ноль';

  @override
  String get controlPanelSetPositionConfirm =>
      'Klipper примет текущую позицию X, Y и Z за ноль без движения принтера. Продолжить?';

  @override
  String get controlPanelExtruder => 'Экструдер';

  @override
  String get controlPanelExtrude => 'Выдавить';

  @override
  String get controlPanelRetract => 'Втянуть';

  @override
  String get controlPanelNoMacroControls =>
      'Создайте элементы управления макросами, чтобы разместить их здесь.';

  @override
  String get controlPanelManageMacros => 'Управление макросами';

  @override
  String get tileConsole => 'Консоль';

  @override
  String get consoleSheetTitle => 'Консоль';

  @override
  String get consoleLoading => 'Подключение к принтеру…';

  @override
  String get consoleError => 'Консоль принтера недоступна';

  @override
  String get consoleEmpty => 'Вывода в консоли пока нет';

  @override
  String get consoleInputHint => 'Команда G-code';

  @override
  String get consoleSend => 'Отправить';

  @override
  String get consoleSendFailed => 'Команда не дошла до принтера';

  @override
  String get tileFileSystem => 'Файловая система';

  @override
  String get fsSheetTitle => 'Файловая система';

  @override
  String get fsLoading => 'Загрузка файлов…';

  @override
  String get fsError => 'Не удалось загрузить список файлов';

  @override
  String get fsEmpty => 'Файлы конфигурации не найдены';

  @override
  String get fsHideBackups => 'Скрывать резервные копии и скрытые файлы';

  @override
  String get fsEditorLoadError => 'Не удалось открыть файл';

  @override
  String get fsViewOnly => 'Только просмотр';

  @override
  String get fsAutosaveBlock =>
      'Автосохранение Klipper (SAVE_CONFIG) - только просмотр';

  @override
  String get fsBackupNote =>
      'Перед первым изменением на принтере сохраняется резервная копия';

  @override
  String get fsUnsavedChanges => 'Несохранённые изменения';

  @override
  String get fsSave => 'Сохранить';

  @override
  String get fsSaveRestart => 'Сохранить и перезапустить';

  @override
  String get fsSaved => 'Сохранено';

  @override
  String get fsSaveFailed => 'Не удалось сохранить файл';

  @override
  String get fsRestartSent => 'Перезапуск Klipper…';

  @override
  String get fsRestartOk => 'Klipper перезапущен';

  @override
  String get fsRestartFailedBanner => 'Klipper не запустился';

  @override
  String get fsRestoreBackup => 'Восстановить резервную копию';

  @override
  String get fsRestored => 'Резервная копия восстановлена';

  @override
  String get fsDiscardTitle => 'Отменить изменения?';

  @override
  String get fsDiscardBody =>
      'Несохранённые правки этого файла будут потеряны.';

  @override
  String get fsDiscard => 'Отменить';

  @override
  String get fsAddSection => 'Добавить раздел';

  @override
  String get fsEditMacro => 'Изменить макрос';

  @override
  String get fsAddField => 'Добавить поле';

  @override
  String get fsAddInclude => 'Добавить подключение файла';

  @override
  String get fsFileChanged =>
      'Файл изменён на принтере. Перезагрузите его перед сохранением.';

  @override
  String get fsExpectedInteger => 'Ожидается целое число';

  @override
  String get fsExpectedNumber => 'Ожидается число';

  @override
  String get fsUseBoolean => 'Используйте true/false, yes/no, on/off или 1/0';

  @override
  String fsMinimumValue(num value) {
    return 'Минимум $value';
  }

  @override
  String fsMaximumValue(num value) {
    return 'Максимум $value';
  }

  @override
  String fsChooseValue(String values) {
    return 'Выберите: $values';
  }

  @override
  String get preheatTitle => 'Прогрев';

  @override
  String get preheatHotend => 'Хотенд';

  @override
  String get preheatBed => 'Стол';

  @override
  String get preheatHint =>
      'Оставьте поле пустым, чтобы не менять этот нагреватель.';

  @override
  String get preheatSoakLabel => 'Время выдержки после достижения температуры';

  @override
  String get preheatSoakHelp => '0 = оповестить, как только всё прогреется.';

  @override
  String get preheatMinutes => 'мин';

  @override
  String get preheatSet => 'Задать';

  @override
  String get preheatNotifWarning =>
      'Для оповещений о прогреве нужно включить уведомления о печати.';

  @override
  String get preheatNotifEnable => 'Включить';

  @override
  String preheatSetConfirm(String summary) {
    return 'Задано: $summary';
  }

  @override
  String preheatSoakIn(int minutes) {
    return 'оповещение о прогреве через $minutes мин после достижения температуры';
  }

  @override
  String get preheatFailed => 'Не удалось задать температуры';

  @override
  String get heatsoakDoneTitle => 'Прогрев завершён';

  @override
  String get preheatChamber => 'Камера';

  @override
  String get preheatChamberHelp =>
      'Ждать, пока камера не прогреется до этого значения. Камеру греет стол, поэтому задайте и температуру стола.';

  @override
  String get preheatChamberNeedsBed =>
      'Задайте и температуру стола: именно стол греет камеру.';

  @override
  String get preheatSoakSwitch => 'Оповещение о прогреве';

  @override
  String get preheatSoakSwitchHelp =>
      'Оповестит, когда все заданные здесь температуры будут достигнуты, или по истечении времени выдержки ниже.';

  @override
  String heatsoakDoneSummary(String printer, String targets, int minutes) {
    return '$printer: $targets · выдержка $minutes мин';
  }

  @override
  String get preheatAtTempArmed => 'оповещение о температуре включено';

  @override
  String get preheatAlertsAndroidOnly =>
      'Оповещения о прогреве работают через службу уведомлений о печати Android, поэтому на iPhone пока недоступны.';

  @override
  String get atTempTitle => 'Температура достигнута';

  @override
  String atTempBody(String printer, String targets) {
    return '$printer: $targets';
  }

  @override
  String get tutorialOfferTitle => 'Хотите краткий обзор?';

  @override
  String get tutorialOfferBody =>
      'Показать краткое руководство по работе с Moongate?';

  @override
  String get tutorialOfferDontRemind => 'Больше не напоминать';

  @override
  String get tutorialOfferNo => 'Нет, спасибо';

  @override
  String get tutorialOfferStart => 'Начать обучение';

  @override
  String get tutorialMenuTitle => 'Обучение по приложению';

  @override
  String get tutorialNext => 'Далее';

  @override
  String get tutorialDone => 'Готово';

  @override
  String get tutorialSkip => 'Завершить';

  @override
  String get tutorialBack => 'Назад';

  @override
  String get tutorialLocalBar =>
      'Цветная полоса показывает, как Moongate подключается к этому принтеру. Зелёный цвет со значком Wi-Fi означает, что вы в одной сети - быстрое прямое локальное соединение.';

  @override
  String get tutorialTunnelBar =>
      'Оранжевый цвет со значком облака означает, что вы вне дома и подключены безопасно через интернет по туннелю принтера. Moongate переключается между ними автоматически.';

  @override
  String get tutorialRemoteBuilding =>
      'При первой привязке принтера удалённый доступ доступен не сразу. Этот значок облака означает, что безопасный туннель ещё создаётся в фоне. Когда он станет зелёным облаком с галочкой, вы сможете подключаться к этому принтеру откуда угодно.';

  @override
  String get tutorialHotend => 'Это ваш хотенд - температура сопла.';

  @override
  String get tutorialBed => 'А это нагреваемый стол.';

  @override
  String get tutorialChamber =>
      'Если у принтера есть датчик камеры, его температура тоже отображается здесь.';

  @override
  String get tutorialTemps =>
      'Это температуры в реальном времени: хотенд (сопло), нагреваемый стол и, если у принтера есть датчик камеры, камера.';

  @override
  String get tutorialEstop =>
      'Это аварийная остановка. Чтобы её включить, нужно двойное нажатие - так её не сработает случайно, и она немедленно останавливает принтер.';

  @override
  String get tutorialTools =>
      'Консоль открывает живую консоль G-code этого принтера. Файловая система просматривает его файлы конфигурации: printer.cfg открывается в безопасном редакторе с автоматической резервной копией. Оба работают дома и через туннель.';

  @override
  String get tutorialWebcam =>
      'Нажатие на изображение камеры открывает полный интерфейс принтера - живой экран Klipper.';

  @override
  String get tutorialPreheatPress =>
      'Нажмите и удерживайте имя принтера или его температуры, чтобы открыть панель прогрева.';

  @override
  String get tutorialPreheatSheet =>
      'Здесь можно задать целевые температуры хотенда и стола, а также необязательное время прогрева.';

  @override
  String get tutorialAddPrinter =>
      'Нажмите кнопку «плюс» в любой момент, чтобы добавить ещё один принтер и привязать его.';

  @override
  String get tutorialMenuIcon =>
      'Это меню. Вы можете открыть его отсюда в любой момент.';

  @override
  String get tutorialMenuPrinters =>
      'Добавьте ещё один принтер или удалите тот, который больше не используете.';

  @override
  String get tutorialMenuBackup =>
      'Сохраните настройки в файл или восстановите их на другом устройстве.';

  @override
  String get tutorialMenuTheme =>
      'Выберите светлую, тёмную или полностью свою цветовую тему.';

  @override
  String get tutorialMenuDisplaySize =>
      'Перетащите ползунок, чтобы сделать всё крупнее или мельче под ваше зрение.';

  @override
  String get tutorialMenuColumns =>
      'Разместите принтеры в один, два или три столбца.';

  @override
  String get tutorialMenuCameras =>
      'Задайте, как часто обновляются видеопотоки, и включайте или отключайте камеру каждого принтера.';

  @override
  String get tutorialMenuAbout =>
      'Что нового, как работает привязка, руководство по значкам и куда сообщить о проблеме - всё здесь.';

  @override
  String get tutorialMenuSupport =>
      'Чашка кофе для меня помогает сохранять Moongate бесплатным для всех.';

  @override
  String get tutorialMenuSettings =>
      'В настройках есть два пункта: очистить все принтеры или удалить все данные и начать полностью с нуля.';

  @override
  String get tutorialMenuLanguage =>
      'А здесь можно сменить язык приложения - Moongate говорит на девяти. На этом обзор завершён, приятного пользования!';

  @override
  String get notifPauseTooltip => 'Приостановить мониторинг';

  @override
  String get notifResumeTooltip => 'Возобновить мониторинг';

  @override
  String get notifPausedSnack => 'Мониторинг печати приостановлен';

  @override
  String get notifResumedSnack => 'Мониторинг печати возобновлён';

  @override
  String get tutorialPauseButton =>
      'Это приостанавливает мониторинг печати. Когда принтеры будут выключены надолго, нажмите, чтобы остановить фоновые проверки и сэкономить заряд батареи, затем нажмите снова, чтобы возобновить.';

  @override
  String get gcodeSoakSwitch => 'Сначала прогреть и выдержать';

  @override
  String get gcodeSoakHelp =>
      'Сначала греет стол, выжидает время прогрева, затем сам запускает печать. Отменить можно с плитки принтера.';

  @override
  String get gcodeSoakMinutes => 'Выдержка (мин)';

  @override
  String gcodeSoakFromFile(int bed) {
    return 'Из файла: стол $bed°';
  }

  @override
  String get gcodeSoakNeedsBed => 'Укажите температуру стола для прогрева.';

  @override
  String get gcodeCoolSwitch =>
      'Сообщить, когда остынет достаточно, чтобы снять деталь';

  @override
  String gcodeCoolHelp(int delta, int bed, int chamber) {
    return 'Уведомит, когда стол и камера вернутся в пределы $delta° от текущих (около $bed° и $chamber°).';
  }

  @override
  String gcodeCoolHelpBed(int delta, int bed) {
    return 'Уведомит, когда стол вернётся в пределы $delta° от текущего (около $bed°).';
  }

  @override
  String get gcodeNeedsPlugin =>
      'Обновите плагин Moongate на принтере до 0.6.27 или новее для прогрева с выдержкой и уведомлений об остывании.';

  @override
  String gcodeSoakArmed(String printer, String file) {
    return '$printer греется · $file запустится после выдержки';
  }

  @override
  String get gcodeSoakArmFailed => 'Не удалось включить прогрев на принтере';

  @override
  String get gcodeCoolArmed => 'уведомление об остывании включено';

  @override
  String get gcodeCoolArmFailed =>
      'не удалось включить уведомление об остывании';

  @override
  String tempWatchSoakDoneMsg(String bed, String chamber, int minutes) {
    return 'Прогрев завершён: стол $bed · камера $chamber · выдержка $minutes мин';
  }

  @override
  String tempWatchSoakDoneMsgBed(String bed, int minutes) {
    return 'Прогрев завершён: стол $bed · выдержка $minutes мин';
  }

  @override
  String tempWatchAtTempMsg(String bed, String chamber) {
    return 'Температура достигнута: стол $bed · камера $chamber';
  }

  @override
  String tempWatchAtTempMsgBed(String bed) {
    return 'Температура достигнута: стол $bed';
  }

  @override
  String tempWatchCoolMsg(
      String bed, String chamber, String file, String mins) {
    return 'Можно снимать: стол $bed · камера $chamber · $file остыл за $mins мин';
  }

  @override
  String tempWatchCoolMsgBed(String bed, String file, String mins) {
    return 'Можно снимать: стол $bed · $file остыл за $mins мин';
  }

  @override
  String tileSoaking(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'осталось $minutes мин',
      one: 'осталась 1 мин',
    );
    return '$_temp0';
  }

  @override
  String get tileWaitingTemp => 'Ожидание темп.';

  @override
  String get tileCoolArmed => 'Уведомление об остывании включено';

  @override
  String get tileWatchCancelTitle => 'Отменить?';

  @override
  String tileWatchCancelSoak(String file) {
    return 'Прогрев остановится, и $file не запустится.';
  }

  @override
  String get tileWatchCancelWait =>
      'Вы не получите уведомление, когда температуры будут достигнуты.';

  @override
  String get tileWatchCancelCool =>
      'Вы не получите уведомление, когда принтер остынет.';

  @override
  String get tileWatchCancelAction => 'Отменить';

  @override
  String get tileWatchKeep => 'Оставить';

  @override
  String get dashboardSingleMode => 'Панель одного принтера';

  @override
  String get dashboardSingleModeOn => 'По одному принтеру, на весь экран';

  @override
  String get dashboardSingleModeOff =>
      'Выкл.: показана панель нескольких принтеров';

  @override
  String get dashboardStyleTitle => 'Один принтер или несколько?';

  @override
  String get dashboardStyleBody =>
      'Выберите панель, которая подходит для вашей печати.';

  @override
  String get dashboardStyleSingleTitle => 'Только один принтер';

  @override
  String get dashboardStyleSingleBody =>
      'Панель одного принтера: один принтер на весь экран с камерой, управлением и положением X Y Z.';

  @override
  String get dashboardStyleMultiTitle => 'Несколько принтеров';

  @override
  String get dashboardStyleMultiBody =>
      'Панель нескольких принтеров: все ваши принтеры рядом в виде плиток.';

  @override
  String get singlePreviousPrinter => 'Предыдущий принтер';

  @override
  String get singleNextPrinter => 'Следующий принтер';

  @override
  String singlePrinterPosition(int index, int count) {
    return '$index из $count';
  }

  @override
  String get singleChoosePrinter => 'Выберите принтер';

  @override
  String singleLayer(int current, int total) {
    return 'Слой $current / $total';
  }

  @override
  String get singlePosition => 'Положение';

  @override
  String get singleMove => 'Перемещение';

  @override
  String get singlePrintFiles => 'Файлы печати';

  @override
  String get singleWebInterface => 'Веб-интерфейс';

  @override
  String get widgetNoData =>
      'Включите уведомления о печати в Moongate, чтобы виджет получал данные';

  @override
  String get widgetNoPrinters => 'Принтеры ещё не подключены';

  @override
  String widgetUpdatedAt(String n) {
    return 'Обновлено $n';
  }

  @override
  String get widgetPoweredOff => 'Выключен';

  @override
  String get widgetStatus => 'Статус';

  @override
  String get announcementTagNews => 'Новости';

  @override
  String get announcementTagImportant => 'Важно';
}
