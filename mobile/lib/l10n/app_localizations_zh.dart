// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get iconColourTitle => '图标颜色';

  @override
  String get iconColourFollowTheme => '跟随主题';

  @override
  String get updateDownloading => '正在下载更新…';

  @override
  String get updateOpeningInstaller => '正在打开安装程序…';

  @override
  String get updateFailed => '无法自动完成更新。';

  @override
  String get updateOpenInBrowser => '在浏览器中打开';

  @override
  String get lightingTitle => '照明';

  @override
  String get lightingMenuSubtitle => '在仪表板上控制打印机的照明';

  @override
  String get lightingBanner =>
      '选择哪些打印机有可控制的灯。为每台打印机开启并设置“开 + 关”宏对，或单个“切换”宏。也可选择一个状态来源，让灯泡显示真实的开关状态。';

  @override
  String get lightingNoPrinters => '暂无可设置的打印机。';

  @override
  String get lightingShowOnTile => '在磁贴上显示';

  @override
  String get lightingNeedMacro => '设置“开 + 关”宏对或一个“切换”宏以启用。';

  @override
  String get lightingLoadFailed => '无法加载此打印机的宏（可能已离线）。请在下方手动输入名称。';

  @override
  String get lightingOnMacro => '开灯宏';

  @override
  String get lightingOffMacro => '关灯宏';

  @override
  String get lightingToggleMacro => '切换宏';

  @override
  String get lightingToggleSection => '可选 - 切换方式';

  @override
  String get lightingStatusSource => '灯光状态来源';

  @override
  String get lightingStatusSourceHelp =>
      '可选。一个 Klipper 对象（例如 output_pin caselight），其值会告诉 Moongate 灯是否已开启。留空则改为根据你的点按来跟踪状态。';

  @override
  String get lightingStatusHint => '示例：output_pin caselight';

  @override
  String get lightingNotSet => '未设置';

  @override
  String get lightingPickMacro => '选择一个宏';

  @override
  String get lightingPickStatusSource => '选择状态来源';

  @override
  String get lightingManualHint => '输入以筛选，或输入名称';

  @override
  String get lightingNoMatch => '没有匹配项';

  @override
  String get lightingClear => '清除';

  @override
  String get lightTurnOn => '开灯';

  @override
  String get lightTurnOff => '关灯';

  @override
  String get lightToggleFailed => '无法连接打印机';

  @override
  String get powerTurnOn => '开机';

  @override
  String get powerTurnOff => '关机';

  @override
  String powerConfirmOn(String name) {
    return '要开启 $name 吗？';
  }

  @override
  String powerConfirmOff(String name) {
    return '要关闭 $name 吗？';
  }

  @override
  String get powerToggleFailed => '无法切换电源';

  @override
  String get powerLockedWhilePrinting => '打印时无法关机';

  @override
  String get globalPowerButtonTitle => '全局电源按钮';

  @override
  String get globalPowerButtonSubtitle => '顶部栏中的一个按钮，用于开启或关闭你的整组打印机';

  @override
  String get globalPowerTooltip => '打开所有打印机电源';

  @override
  String get globalPowerSheetTitle => '打开所有打印机电源';

  @override
  String get globalPowerOnAll => '全部开启';

  @override
  String get globalPowerSlideOff => '滑动以关闭全部';

  @override
  String get globalPowerConfirmOnTitle => '要开启所有打印机吗？';

  @override
  String get globalPowerConfirmOnBody => '这将开启每一台可连接的打印机。';

  @override
  String get globalPowerPrintingNote => '正在打印的打印机将保持开启';

  @override
  String get globalPowerStateWillSwitchOff => '将关闭';

  @override
  String get globalPowerStateKeptPrinting => '正在打印，保持开启';

  @override
  String get globalPowerStateOffline => '离线，已跳过';

  @override
  String get globalPowerStateOnOff => '开 / 关';

  @override
  String get globalPowerStateOffOnly => '仅关';

  @override
  String get globalPowerStateOnOnly => '仅开';

  @override
  String get globalPowerStateToggleOnly => '仅切换';

  @override
  String get globalPowerNothing => '尚无打印机设置了电源控制';

  @override
  String globalPowerResultOn(int count, int total) {
    return '已开启 $total 台打印机中的 $count 台';
  }

  @override
  String globalPowerResultOff(int count, int total) {
    return '已关闭 $total 台打印机中的 $count 台';
  }

  @override
  String get powerScreenTitle => '高级电源开关';

  @override
  String get powerScreenBanner =>
      '适用于电源由 Klipper 宏（而非 Moonraker 电源设备）控制的打印机。开启后设置一个关机宏（常见情况）、一个开机宏、两者，或单个切换宏。磁贴的电源按钮会使用其中任意一个。';

  @override
  String get powerUseSwitch => '使用宏';

  @override
  String get powerNeedMacro => '至少设置一个宏：一个关机宏（或开机宏），或一个切换宏。';

  @override
  String get powerOnMacro => '开机宏';

  @override
  String get powerOffMacro => '关机宏';

  @override
  String get powerToggleSection => '或单个切换宏';

  @override
  String get powerToggleMacro => '电源切换宏';

  @override
  String get powerToggleBulkNote =>
      '切换宏可用于磁贴的电源按钮。若要使用“打开所有打印机电源”，请设置一个开机宏和/或关机宏。';

  @override
  String get powerMenuTitle => '高级电源开关';

  @override
  String get powerMenuSubtitle => '用宏控制打印机电源';

  @override
  String get powerMacroTooltip => '电源';

  @override
  String powerMacroToggleConfirm(String name) {
    return '切换 $name 的电源？';
  }

  @override
  String powerMacroChooseTitle(String name) {
    return '切换 $name 的电源';
  }

  @override
  String lightChooseTitle(String name) {
    return '切换 $name 的灯光';
  }

  @override
  String get tileOpacityTitle => '磁贴不透明度';

  @override
  String get tileOpacityDesc => '磁贴的透明程度（0-100），让背景透出。摄像头画面保持不透明。';

  @override
  String get dashboardShowWebcams => '摄像头';

  @override
  String get dashboardShowWebcamsSubtitle => '显示或隐藏每台打印机的摄像头';

  @override
  String get updateNotesUnavailable => '无法加载更新内容，请检查网络连接，或在 GitHub 上查看。';

  @override
  String get updateViewOnGithub => '在 GitHub 上查看';

  @override
  String get cameraConfigTooltip => '设置摄像头网址';

  @override
  String get cameraConfigTitle => '自定义摄像头';

  @override
  String get cameraConfigDescription =>
      '显示未连接到 Klipper 的摄像头，例如用作网络摄像头的旧手机。请输入 Mainsail 摄像头设置中显示的地址。';

  @override
  String get cameraConfigUrlLabel => '摄像头网址';

  @override
  String get cameraConfigRemoteNote =>
      '可在 Wi-Fi 下使用，也可通过打印机远程访问。远程时只能访问家庭网络中的摄像头（专用地址）。';

  @override
  String get cameraConfigInvalid =>
      '请输入完整地址，例如 http://192.168.0.107:8080/video';

  @override
  String get cameraConfigUseDefault => '使用 Klipper 摄像头';

  @override
  String get cameraConfigApply => '应用';

  @override
  String get dashboardShowCameraIcons => '摄像头配置图标';

  @override
  String get dashboardShowCameraIconsSubtitle => '在每个摄像头上显示齿轮以设置自定义网址';

  @override
  String get appTitle => 'Moongate';

  @override
  String get languagePickerTitle => '选择您的语言';

  @override
  String get languagePickerSubtitle => '您可以随时在菜单中更改。';

  @override
  String get languagePickerContinue => '继续';

  @override
  String get menuLanguage => '语言';

  @override
  String get languageSystemDefault => '跟随系统';

  @override
  String get commonCancel => '取消';

  @override
  String get commonOk => '确定';

  @override
  String get commonClose => '关闭';

  @override
  String get commonSave => '保存';

  @override
  String get commonDone => '完成';

  @override
  String get commonRetry => '重试';

  @override
  String get commonShowKeyboard => '显示键盘';

  @override
  String get dashboardSignInRetrying => '正在重新连接云端--登录繁忙，正在重试。您的打印机将自动恢复。';

  @override
  String get dashboardIdentityLost =>
      'Moongate 丢失了云端账户，因此之前配对的打印机显示为离线。请在每台打印机的控制台运行 MOONGATE_RESET_OWNER，然后用 + 按钮重新配对。';

  @override
  String get dashboardIdentityLostDismiss => '知道了';

  @override
  String get commonRemove => '移除';

  @override
  String get commonDelete => '删除';

  @override
  String get commonEnable => '启用';

  @override
  String get commonDisable => '禁用';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsRemoveAllTitle => '从此设备移除所有打印机';

  @override
  String get settingsRemoveAllSubtitle =>
      '清除本地打印机缓存。保留您的 Supabase 账户，以便重新配对时顺畅无阻。';

  @override
  String get settingsRemoveAllConfirmTitle => '移除所有打印机？';

  @override
  String get settingsRemoveAllConfirmBody =>
      '所有已配对的打印机都将从此设备移除。您可以在打印机上运行 MOONGATE_PAIR 重新添加它们。';

  @override
  String get settingsRemoveAllConfirmAction => '全部移除';

  @override
  String get dashboardAddPrinter => '添加打印机';

  @override
  String get dashboardRemovePrinter => '移除打印机';

  @override
  String get dashboardMenuTooltip => '菜单';

  @override
  String get dashboardRemovePrinterTitle => '移除打印机？';

  @override
  String dashboardRemovePrinterBody(String name) {
    return '要从 Moongate 移除“$name”吗？';
  }

  @override
  String get dashboardRemoveSupabaseUnreachable =>
      '已在本地移除，但无法连接 Supabase。如果重新配对失败，请在 Pi 上运行 MOONGATE_RESET_OWNER。';

  @override
  String get dashboardBackUpConfig => '备份配置';

  @override
  String get dashboardBackUpConfigSubtitle => '重新安装前保存到文件';

  @override
  String get dashboardRestoreConfig => '恢复配置';

  @override
  String get dashboardRestoreConfigSubtitle => '从备份文件加载';

  @override
  String get dashboardThemeHeading => '主题';

  @override
  String get dashboardThemeSystem => '手机配色';

  @override
  String get dashboardThemeDark => '深色';

  @override
  String get dashboardThemeLight => '浅色';

  @override
  String get dashboardThemeCustom => '自定义';

  @override
  String get dashboardFontHeading => '字体';

  @override
  String get fontStandard => '默认';

  @override
  String get fontRounded => '圆体';

  @override
  String get fontSerif => '衬线';

  @override
  String get fontReadable => '高易读性';

  @override
  String get dashboardCustomiseColours => '自定义配色';

  @override
  String get dashboardCustomiseColoursSubtitle => '编辑五个主题色槽 - HEX 或调色板';

  @override
  String get dashboardFontSizeHeading => '显示大小';

  @override
  String get dashboardLayoutHeading => '仪表盘布局';

  @override
  String dashboardColumnCount(int count) {
    return '$count 列';
  }

  @override
  String get dashboardRotateWithDevice => '随设备旋转';

  @override
  String get dashboardRotateWithDeviceSubtitle => '解锁横屏方向';

  @override
  String get dashboardAutoArrange => '按状态自动排列';

  @override
  String get dashboardAutoArrangeSubtitle => '按活动状态排序磁贴。关闭后可拖动磁贴自定义顺序。';

  @override
  String get dashboardShowButtons => '显示仪表板按钮';

  @override
  String get dashboardShowButtonsSubtitle => '在底部显示添加和重新排序按钮。隐藏时可从菜单添加打印机。';

  @override
  String get dashboardShowEta => '显示剩余时间';

  @override
  String get dashboardShowEtaSubtitle => '打印中的磁贴会在温度旁边显示剩余时间。';

  @override
  String get dashboardEtaFormatRemaining => '剩余时间';

  @override
  String get dashboardEtaFormatFinish => '完成时间';

  @override
  String get dashboardReorderHint => '按住并拖动磁贴即可重新排序';

  @override
  String get dashboardReorderStart => '重新排序';

  @override
  String get dashboardReorderDone => '完成';

  @override
  String get dashboardCameraFeedHeading => '仪表盘摄像头画面';

  @override
  String get dashboardCameraFeedSubtitle => '磁贴刷新摄像头的频率。频率越低，流量消耗越少。';

  @override
  String get cameraFeedsMenuTitle => '仪表板摄像头画面';

  @override
  String get cameraFeedsMenuSubtitle => '本地与隧道画面频率';

  @override
  String get cameraFeedsIntro =>
      '每个磁贴刷新摄像头画面的频率。只要连接 Wi-Fi（即使在外、通过隧道访问），都会使用“本地”速率；使用移动数据时则使用“隧道”速率--这样在 Wi-Fi 下更流畅，在移动网络下更省流量。';

  @override
  String get cameraFeedsLocalRate => '本地画面刷新频率';

  @override
  String get cameraFeedsTunnelRate => '隧道画面刷新频率';

  @override
  String get dashboardAboutHeading => '关于';

  @override
  String get dashboardWhatsNew => '更新内容';

  @override
  String get dashboardWhatsNewSubtitle => '一览最近的更改';

  @override
  String get dashboardHowPairingWorks => '配对原理';

  @override
  String get dashboardHowPairingWorksSubtitle => '配对、重新安装与恢复';

  @override
  String get dashboardReportProblem => '反馈问题';

  @override
  String get dashboardReportProblemSubtitle => '发送错误报告或反馈';

  @override
  String get dashboardAppLock => '应用锁';

  @override
  String get dashboardAppLockOn => '已开启 - 启动时需要解锁';

  @override
  String get dashboardAppLockOff => '已关闭';

  @override
  String get dashboardBuyMeCoffee => '请我喝杯咖啡';

  @override
  String get dashboardBuyMeCoffeeSubtitle => '通过 PayPal 给开发者打赏';

  @override
  String get dashboardDeleteData => '删除我的数据';

  @override
  String get dashboardDeleteDataSubtitle => '从云端抹除您的账户和打印机';

  @override
  String get deleteDataConfirmTitle => '删除我的数据？';

  @override
  String get deleteDataConfirmBody =>
      '此操作将永久删除您的匿名账户，并从云端移除您的打印机和通知设置。打印机需要重新配对。此操作无法撤销。';

  @override
  String get deleteDataDone => '您的数据已删除';

  @override
  String get deleteDataError => '无法删除您的数据，请重试。';

  @override
  String get donationPromptTitle => '喜欢 Moongate 吗？';

  @override
  String get donationPromptBody =>
      'Moongate 是我利用业余时间开发的免费项目。如果它对你有帮助，一点小小的打赏能帮助它继续发展--绝不强求，而且我只会问这一次。';

  @override
  String get donationPromptLater => '以后再说';

  @override
  String get dashboardSettings => '设置';

  @override
  String dashboardVersion(String version) {
    return 'Moongate v$version';
  }

  @override
  String get dashboardSaveBackupDialogTitle => '保存 Moongate 备份';

  @override
  String get dashboardBackupFailed => '备份失败 - 无法保存文件。';

  @override
  String dashboardBackupSuccess(int count) {
    return '已备份 $count 台打印机。此文件可在新安装时恢复它们 - 请妥善保管。';
  }

  @override
  String dashboardBackupSuccessListOnly(int count) {
    return '已备份 $count 台打印机（仅列表 - 无法连接云端获取恢复码）。';
  }

  @override
  String get dashboardInvalidBackupFile => '备份文件无效 - 请选择 Moongate 配置文件。';

  @override
  String dashboardRestoreReconnected(int added, int count) {
    return '已恢复 $added 台打印机 - $count 台已重新连接，正在恢复在线。';
  }

  @override
  String dashboardRestoreNoneReconnected(int added) {
    return '已恢复 $added 台打印机，但没有任何一台重新连接 - 备份的恢复码与任何打印机都不匹配（可能来自较旧的备份，或已被使用）。请重新配对以使它们恢复在线。';
  }

  @override
  String dashboardRestoreListOnly(int added) {
    return '已恢复 $added 台打印机（仅列表）。请重新配对每台打印机以使其恢复在线。';
  }

  @override
  String get dashboardRestoreApplied => '已恢复仪表板以匹配你的备份。';

  @override
  String get dashboardRestoreExtrasTitle => '保留当前的打印机？';

  @override
  String dashboardRestoreExtrasBody(String names) {
    return '以下打印机在此仪表板上，但不在备份中：$names。你可以将它们与恢复的打印机一起保留，也可以移除它们，使仪表板与备份完全一致。移除的打印机仍保持配对--你可以稍后重新添加或恢复。';
  }

  @override
  String get dashboardRestoreExtrasKeep => '保留';

  @override
  String get dashboardRestoreExtrasRemove => '移除';

  @override
  String get dashboardRemoveSheetTitle => '移除打印机';

  @override
  String dashboardPrinterIdShort(String id) {
    return 'ID $id…';
  }

  @override
  String get dashboardPairingHelpPluginTitle => '第一步：安装 Pi 插件';

  @override
  String get dashboardPairingHelpPluginBody =>
      '配对之前，Moongate 需要其插件在你的 Klipper 打印机上运行。安装完成后，运行 MOONGATE_PAIR 宏（或在 Mainsail/Fluidd 控制台中输入该命令），即可获取配对码或用于二维码配对的 URL。';

  @override
  String get dashboardPairingHelpPluginAction => '打开快速入门指南';

  @override
  String get pluginUpdateTooltip => '插件有可用更新';

  @override
  String get pluginUpdateTitle => '插件有可用更新';

  @override
  String pluginUpdateBody(String current, String latest) {
    return '这台打印机运行的是 Moongate 插件 $current，现已有 $latest 版本可用。';
  }

  @override
  String get pluginUpdateVersionUnknown => '旧版本';

  @override
  String get pluginUpdateNow => '立即更新';

  @override
  String get pluginUpdateManual =>
      '此插件版本暂不支持从应用内更新。请在打印机的网页界面操作：Mainsail（或 Fluidd）→ Software Updates → Moongate → Update。';

  @override
  String get pluginUpdateManualCopy =>
      '此插件是手动安装的，打印机无法自行更新。请按安装时的方式更新：将新的插件文件覆盖旧文件，然后重启 Moonraker。';

  @override
  String get pluginUpdateBusyPrinting => '这台打印机正在打印，请等打印完成后再更新。';

  @override
  String get pluginUpdateStarted => '更新已开始，将在打印机上后台运行 - 完成后该图标会自动消失（约一分钟）。';

  @override
  String get pluginUpdateFailed =>
      '无法启动更新。请使用打印机的网页界面：Software Updates → Moongate → Update。';

  @override
  String get dashboardPairingHelpPairOnceTitle => '只需配对一次';

  @override
  String get dashboardPairingHelpPairOnceBody =>
      '扫描二维码（或输入 GATE code）即可添加打印机 - 该连接会保存在此应用中。';

  @override
  String get dashboardPairingHelpUpdatesTitle => '应用更新不影响您的打印机';

  @override
  String get dashboardPairingHelpUpdatesBody => '更新 Moongate 无需重新配对。';

  @override
  String get dashboardPairingHelpReinstallTitle => '重新安装或更换新手机？';

  @override
  String get dashboardPairingHelpReinstallBody =>
      '请先备份（菜单 → 备份配置），然后“恢复”即可使您的打印机重新上线 - 无需重新配对。';

  @override
  String get dashboardPairingHelpNoBackupTitle => '没有备份？';

  @override
  String get dashboardPairingHelpNoBackupBody =>
      '在打印机的控制台运行 MOONGATE_RESET_OWNER，然后重新配对。';

  @override
  String get dashboardDontShowAgain => '不再显示';

  @override
  String dashboardUpdateAvailable(String version) {
    return '有可用更新 - v$version';
  }

  @override
  String get dashboardUpdateLater => '稍后';

  @override
  String get dashboardUpdate => '更新';

  @override
  String get dashboardEmptyTitle => '尚未添加打印机';

  @override
  String get dashboardEmptyBody => '点击下方按钮配对您的第一台打印机。';

  @override
  String get pairingTitle => '添加打印机';

  @override
  String get pairingIntro =>
      '在您的 Klipper 控制台运行 MOONGATE_PAIR - 扫描二维码或输入控制台上显示的 GATE code。';

  @override
  String get pairingNameLabel => '打印机名称';

  @override
  String get pairingNameHint => '例如 Voron 2.4';

  @override
  String get pairingScanButton => '扫描二维码';

  @override
  String get pairingScanRecommended => '推荐 - 即时连接';

  @override
  String get pairingOr => '或';

  @override
  String get pairingGateCodeLabel => 'GATE code';

  @override
  String get pairingGateCodeHint => '输入您的 Klipper 控制台中显示的 8 位代码。';

  @override
  String get pairingGateCodeValid => '代码有效 ✓';

  @override
  String get pairingGateCodeWarning =>
      '替代方法。不使用二维码时，打印机最多可能需要约一分钟才能连接--它正在等待安全隧道建立。请扫描上方的二维码以即时连接。';

  @override
  String get pairingCameraPermissionNeeded => '需要摄像头权限';

  @override
  String get pairingCameraUnavailable => '摄像头不可用';

  @override
  String get pairingCancelScan => '取消扫描';

  @override
  String pairingQrScanned(String code) {
    return '二维码已扫描 - 代码 $code';
  }

  @override
  String get pairingRescan => '重新扫描';

  @override
  String get pairingAdvancedTitle => '高级 - 打印机在自定义网络上？';

  @override
  String get pairingAdvancedBody =>
      '大多数人可以将此项留空。如果您的打印机位于反向代理（Traefik、Caddy、NPM）之后或在 Docker 中，请输入您在浏览器中打开其网页（Mainsail / Fluidd）所用的相同地址。';

  @override
  String get pairingAddressLabel => '打印机地址';

  @override
  String get pairingAddressHint => '192.168.1.50:7125';

  @override
  String get pairingPairButton => '配对打印机';

  @override
  String get pairingModeCloud => 'Moongate 云';

  @override
  String get pairingModeDirect => '直连 (LAN/VPN)';

  @override
  String get pairingDirectIntro =>
      '通过您的网络或自己的 VPN 直接连接打印机 - 无需云账户，可离线使用。打印机必须以仅局域网模式安装。';

  @override
  String get pairingDirectScanHint => '扫描 MOONGATE_PAIR 显示的二维码，或在下方输入地址';

  @override
  String get pairingDirectAddressHelper => '您在网络中打开 Mainsail / Fluidd 所用的地址';

  @override
  String get pairingAddButton => '添加打印机';

  @override
  String pairingLanScanned(String url) {
    return '已扫描局域网打印机 - $url';
  }

  @override
  String pairingNameHintCycled(String name) {
    return '例如：$name';
  }

  @override
  String get pairingNameHintExamples =>
      'Voron 2.4|RatRig 300|Wilma|2.4 V3309|Printy McPrintface';

  @override
  String get pairingErrorNoName => '请先为打印机命名 - 您将通过这个名字在仪表盘上识别它。';

  @override
  String get pairingDirectCaveatsTitle => '直连模式的限制';

  @override
  String get pairingDirectCaveats =>
      '• 打印通知将不可用\n• 离家时应用只能通过您自己的 VPN 连接\n• 手机所在网络（或 VPN 子网）必须在 Moonraker 的 trusted_clients 中\n• 请为打印机分配固定地址（DHCP 保留）- 应用会保存该地址';

  @override
  String get pairingErrorNoAddress => '请输入打印机地址，或扫描其二维码。';

  @override
  String get pairingRestoreHint => '正在重新安装？从备份文件恢复您保存的打印机。您仍需重新配对每一台以使其上线。';

  @override
  String get pairingImportButton => '从文件导入配置';

  @override
  String get pairingReportButton => '配对遇到问题？发送报告';

  @override
  String get pairingCameraPermissionTitle => '需要摄像头权限';

  @override
  String get pairingCameraPermissionBody =>
      'Moongate 需要摄像头访问权限来扫描二维码。\n\n打开 设置 → 应用 → Moongate → 权限 并启用摄像头，然后返回重试。';

  @override
  String get pairingOpenSettings => '打开设置';

  @override
  String get pairingErrorNotMoongateQr =>
      '这不是 Moongate 二维码。请在打印机上运行 MOONGATE_PAIR 生成一个。';

  @override
  String get pairingErrorOldQr => '此二维码来自较旧的 Moongate 版本。请先将 Pi 更新到 v0.3.0。';

  @override
  String get pairingErrorNoCode => '请扫描二维码，或输入打印机控制台中的 GATE code。';

  @override
  String get pairingErrorBadAddress => '该打印机地址似乎不正确 - 请尝试例如 192.168.1.50:7125';

  @override
  String pairingErrorFailed(String error) {
    return '配对失败：$error';
  }

  @override
  String get pairingImportInvalidFile => '备份文件无效 - 请选择 Moongate 配置文件。';

  @override
  String get pairingImportNoNewPrinters => '在该文件中未找到新的打印机。';

  @override
  String pairingImportRestoredReconnected(int count, int reconnected) {
    return '已恢复 $count 台打印机 - $reconnected 台已重新连接，正在恢复在线。';
  }

  @override
  String pairingImportRestoredRepair(int count) {
    return '已恢复 $count 台打印机 - 请重新配对每台 Pi 以使其上线。';
  }

  @override
  String get customThemeTitle => '自定义主题';

  @override
  String get customThemeResetTooltip => '恢复默认值';

  @override
  String get customThemeResetConfirmTitle => '重置自定义主题？';

  @override
  String get customThemeResetConfirmBody => '所有五个色槽都将恢复为默认的深色背景紫色配色。';

  @override
  String get customThemeReset => '重置';

  @override
  String get customThemePreview => '预览';

  @override
  String get customThemeAccent => '强调色';

  @override
  String get customThemeAccentDesc => '按钮、悬浮按钮、进度条、链接';

  @override
  String get customThemeBackground => '页面背景';

  @override
  String get customThemeBackgroundDesc => '位于每个屏幕之后';

  @override
  String get customThemeSurface => '卡片与磁贴';

  @override
  String get customThemeSurfaceDesc => '仪表盘磁贴、底部面板、抽屉';

  @override
  String get customThemeText => '文字';

  @override
  String get customThemeTextDesc => '界面上的正文和标题文字';

  @override
  String get customThemeError => '错误 / 停止';

  @override
  String get customThemeErrorDesc => '破坏性操作、错误浮层';

  @override
  String get customThemeEstop => '急停按钮';

  @override
  String get customThemeEstopDesc => '急停按钮的圆环和图标';

  @override
  String get customThemePresets => '预设';

  @override
  String get customThemeInvalidHex => '不是有效的十六进制颜色';

  @override
  String get customThemeSamplePrinter => '示例打印机';

  @override
  String get customThemePrinting => '正在打印';

  @override
  String get tilePauseFailed => '无法连接打印机 - 暂停失败';

  @override
  String get tileResumeFailed => '无法连接打印机 - 恢复失败';

  @override
  String get tileStopAgainToCancel => '再次按下停止以取消打印';

  @override
  String get tileLocal => '本地';

  @override
  String get tileTunnel => '隧道';

  @override
  String get tilePrinting => '正在打印';

  @override
  String get tilePaused => '已暂停';

  @override
  String get tileResume => '恢复';

  @override
  String get tilePause => '暂停';

  @override
  String get tileConfirmStop => '确认停止';

  @override
  String get tileStopPrint => '停止打印';

  @override
  String get tileFirmwareRestart => '固件重启';

  @override
  String get tileEmergencyStop => '紧急停止 · 双击';

  @override
  String get tileEmergencyStopFailed => '无法连接打印机 - 紧急停止失败';

  @override
  String get tilePrintComplete => '打印完成';

  @override
  String get tilePrintCancelled => '打印已取消';

  @override
  String get tilePrinterError => '打印机错误';

  @override
  String get tileKlipperStarting => 'Klipper 正在启动';

  @override
  String get tileReady => '就绪';

  @override
  String get tileOffline => '离线';

  @override
  String get tileStartingUp => '正在启动…';

  @override
  String get tileConnected => '已连接';

  @override
  String get tileConnecting => '正在连接…';

  @override
  String get tilePrinterUnreachable => '无法连接打印机';

  @override
  String get tileWaitingForHeartbeat => '正在等待首次心跳';

  @override
  String get tilePrinterIdle => '打印机空闲';

  @override
  String get tileReachingPrinter => '正在连接打印机';

  @override
  String get tileRemoteReady => '远程访问就绪';

  @override
  String get tileRemoteConnecting => '远程连接中…';

  @override
  String get tileIdle => '空闲';

  @override
  String get tileDone => '完成';

  @override
  String get tileCancelled => '已取消';

  @override
  String get tileClearJobTooltip => '清除并恢复为空闲';

  @override
  String get tileClearJobFailed => '无法重置打印机';

  @override
  String get dashboardBackgroundTitle => '仪表板背景';

  @override
  String get dashboardBackgroundNone => '无 - 主题颜色';

  @override
  String get dashboardBackgroundCustom => '自定义图片';

  @override
  String get dashboardBackgroundRemove => '移除背景';

  @override
  String get dashboardBackgroundSet => '背景已更新';

  @override
  String get uiGuideSectionTileButtons => '磁贴按钮';

  @override
  String get uiGuideFilesTitle => '打印文件';

  @override
  String get uiGuideFilesDesc => '浏览打印机中存储的 G-code 文件并开始打印。';

  @override
  String get uiGuideMacrosTitle => '宏';

  @override
  String get uiGuideMacrosDesc => '运行打印机的某个 Klipper 宏。';

  @override
  String get uiGuidePowerTitle => '电源';

  @override
  String get uiGuidePowerDesc => '在打印机配有电源设备时开关打印机。';

  @override
  String get uiGuideLightingTitle => '照明';

  @override
  String get uiGuideLightingDesc => '切换打印机灯光；灯泡亮起表示已开启。';

  @override
  String get uiGuideCameraViewTitle => '摄像头';

  @override
  String get uiGuideCameraViewDesc => '全屏打开实时摄像头。';

  @override
  String get uiGuideCameraSetupTitle => '摄像头设置';

  @override
  String get uiGuideCameraSetupDesc => '将磁贴指向未接入 Klipper 的摄像头。';

  @override
  String get uiGuideClearJobTitle => '清除已完成的打印';

  @override
  String get uiGuideClearJobDesc => '点按“完成”或“已取消”磁贴上的 × 即可将其恢复为空闲。';

  @override
  String get tileError => '错误';

  @override
  String get tileStarting => '正在启动';

  @override
  String get tileConnectingBadge => '正在连接';

  @override
  String get appLockTitle => '应用锁';

  @override
  String get appLockIntro =>
      '在打开 Moongate 前要求输入 PIN 码 - 也可选择使用指纹或面容。每次全新启动应用时都会显示该锁。';

  @override
  String get appLockSubtitle => '打开应用需要 PIN 码';

  @override
  String get appLockBiometricTitle => '生物识别解锁';

  @override
  String get appLockBiometricSubtitle => '使用指纹或面容 - PIN 码作为后备方式保留';

  @override
  String get appLockChangePin => '更改 PIN 码';

  @override
  String get appLockAutoLock => '自动锁定';

  @override
  String get appLockPinUpdated => 'PIN 码已更新';

  @override
  String get appLockChoosePinTitle => '设置 PIN 码';

  @override
  String get appLockChoosePinSubtitle => '输入 4-6 位数字';

  @override
  String get appLockConfirmPinTitle => '确认 PIN 码';

  @override
  String get appLockPinsDontMatch => 'PIN 码不一致';

  @override
  String get appLockEnterCurrentPin => '输入当前 PIN 码';

  @override
  String get appLockTimeoutImmediately => '立即';

  @override
  String get appLockTimeoutOneMinute => '1 分钟后';

  @override
  String get appLockTimeoutFiveMinutes => '5 分钟后';

  @override
  String get appLockTimeoutFifteenMinutes => '15 分钟后';

  @override
  String get appLockTimeoutColdLaunch => '仅在应用启动时';

  @override
  String get lockEnterPin => '输入您的 PIN 码';

  @override
  String get lockSubtitle => 'Moongate 已锁定';

  @override
  String lockTooManyAttempts(int seconds) {
    return '尝试次数过多。请在 $seconds 秒后重试';
  }

  @override
  String get lockWrongPin => 'PIN 码错误';

  @override
  String get lockUseBiometrics => '使用生物识别';

  @override
  String get lockForgotPin => '忘记 PIN 码？';

  @override
  String get lockBiometricReason => '解锁 Moongate';

  @override
  String get lockResetTitle => '重置 Moongate？';

  @override
  String get lockResetBody =>
      '此操作将移除应用锁并清除此设备上已配对的打印机，以便您重新开始。您的打印机不会被删除 - 在每台打印机上运行 MOONGATE_PAIR 即可重新配对。';

  @override
  String get lockResetConfirm => '重置';

  @override
  String get pinContinue => '继续';

  @override
  String printerStartingUpRetry(int seconds) {
    return '打印机正在启动。将在 $seconds 秒后重试…';
  }

  @override
  String printerCouldNotReach(String error) {
    return '无法连接打印机：$error';
  }

  @override
  String get printerDirectModeToggle => '直连模式 (LAN/VPN)';

  @override
  String get printerDirectModeSubtitle =>
      '仅通过您的网络或 VPN 与此打印机通信 - 不使用云。需要打印机地址，且打印机以仅局域网模式安装。';

  @override
  String get printerDirectModeNeedsAddress => '直连模式需要打印机地址';

  @override
  String get printerDirectModeOn => '直连模式已开启 - 此打印机现在仅通过您的网络连接';

  @override
  String get printerDirectModeOff => '直连模式已关闭 - 已恢复云连接';

  @override
  String get printerAddressCleared => '已清除自定义地址';

  @override
  String get printerAddressUpdated => '已更新打印机地址';

  @override
  String printerTunnelUnreachable(String description) {
    return '无法连接 Cloudflare 隧道。\n$description';
  }

  @override
  String printerLinkPrinterNetworkOnly(String host) {
    return '该链接位于打印机所在的本地网络（$host），从这里无法访问。请在同一网络下打开。';
  }

  @override
  String printerWebUiRetry(int seconds) {
    return '打印机的网页界面尚未响应。开机后一分钟左右属于正常现象。将在 $seconds 秒后重试…';
  }

  @override
  String get printerLocalOnlyNoLan => '远程访问已关闭（仅本地），且此打印机在你的网络中不可达。';

  @override
  String get localOnlyButtonTitle => '仅本地按钮';

  @override
  String get localOnlyButtonSubtitle => '在顶栏添加一个按钮，可关闭远程（隧道）连接，只连接本网络内的打印机';

  @override
  String get localOnlyTooltip => '仅本地';

  @override
  String get localOnlySnackOn => '已关闭远程连接 - 仅限本地网络';

  @override
  String get localOnlySnackOff => '已恢复远程连接';

  @override
  String get printerEdit => '编辑打印机';

  @override
  String get printerLocalNetwork => '本地网络';

  @override
  String get printerTunnelVia => '通过 Moongate 隧道';

  @override
  String get printerCameraTooltip => '摄像头';

  @override
  String get printerRotateTooltip => '旋转屏幕';

  @override
  String printerSwitchUiTooltip(String name) {
    return '切换到 $name';
  }

  @override
  String get printerOpenWith => '打开方式';

  @override
  String printerUiPort(int port) {
    return '端口 $port';
  }

  @override
  String get cameraConnecting => '正在连接摄像头…';

  @override
  String get cameraNoCamera => '未为此打印机配置摄像头。';

  @override
  String get cameraSwitchTooltip => '切换摄像头';

  @override
  String get cameraPickerTitle => '摄像头';

  @override
  String get cameraPickerIntro => '选择此打印机显示的摄像头。';

  @override
  String get cameraPickerHint => '摄像头在打印机的网页界面中管理。';

  @override
  String get chamberPickerTitle => '腔体传感器';

  @override
  String get chamberPickerIntro => '选择这台打印机的腔体温度使用哪个传感器。';

  @override
  String get chamberPickerAuto => '自动';

  @override
  String chamberPickerAutoUses(String name) {
    return '使用 $name';
  }

  @override
  String get chamberPickerAutoNone => '没有名为 chamber 的传感器';

  @override
  String get chamberPickerSectionChamber => '腔体传感器';

  @override
  String get chamberPickerSectionOther => '其他传感器';

  @override
  String get chamberPickerHint => '已为这台打印机保存。在每个仪表板、局域网和隧道模式下以及温度提醒中均生效。';

  @override
  String get chamberPickerEmpty => '未报告任何温度传感器。请在打印机在线时重试。';

  @override
  String get queueTitle => '打印队列';

  @override
  String get queueChip => '队列';

  @override
  String get queueStateReady => '就绪';

  @override
  String get queueStatePaused => '已暂停';

  @override
  String get queueStateLoading => '加载中';

  @override
  String get queueStateStarting => '启动中';

  @override
  String get queueIntroReady => '打印机空闲时将开始下一个任务。';

  @override
  String get queueIntroPaused => '已暂停。点击“启动队列”运行下一个任务。';

  @override
  String get queueEmpty => '队列为空。从“开始打印”添加文件，或点击下方的“添加文件”。';

  @override
  String get queueFailed => '打印机没有响应。请重试。';

  @override
  String get queueAddFiles => '添加文件';

  @override
  String get queueStart => '启动队列';

  @override
  String get queuePause => '暂停队列';

  @override
  String get queueClear => '清空队列';

  @override
  String get queueClearConfirm => '移除所有排队任务？正在进行的打印不受影响。';

  @override
  String get queueMoveToFront => '移至最前';

  @override
  String get queueRemove => '从队列移除';

  @override
  String get queueStartsWhenIdle => '打印机空闲时开始';

  @override
  String get queueUpNext => '下一个';

  @override
  String get queueNext => '下一个';

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个排队',
      one: '1 个排队',
    );
    return '$_temp0';
  }

  @override
  String get queueAddTooltip => '加入队列';

  @override
  String queueAddedToast(int count) {
    return '已加入队列，共 $count 个';
  }

  @override
  String get queueStartedToast => '队列已启动';

  @override
  String get queuePausedToast => '队列已暂停';

  @override
  String get queueMovedToast => '已移至最前';

  @override
  String get queueRemovedToast => '已从队列移除';

  @override
  String get queueHintManual =>
      '这台打印机每次启动只运行一个排队任务，然后暂停。要无人值守地运行整个队列，请在 moonraker.conf 中添加 [job_queue] 并设置 automatic_transition: True，然后重启 Moonraker。';

  @override
  String get queueHintAuto => '这台打印机会自动运行整个队列。';

  @override
  String get queueModeIntro => '点击文件将其加入队列。';

  @override
  String cameraFallbackName(int number) {
    return '摄像头 $number';
  }

  @override
  String get cameraHintBody => '网络摄像头在此处无法远程加载 - 打开 Moongate 摄像头。';

  @override
  String get cameraHintOpen => '打开';

  @override
  String get webcamWakingUp => '摄像头唤醒中…';

  @override
  String get webcamUnreachable => '无法连接摄像头，请检查其地址';

  @override
  String get webcamUnreachableOldPlugin => '无法连接摄像头。打印机插件已过时，更新插件可能可以修复。';

  @override
  String get customCameraDownNotice => '无法连接自定义摄像头';

  @override
  String get configuredCameraDownNotice => '无法连接已配置的摄像头';

  @override
  String get printerUnreachable => '无法连接打印机';

  @override
  String get printerUseTunnel => '使用隧道';

  @override
  String get printerAddressInvalid => '请尝试例如 192.168.1.50:7125';

  @override
  String get printerNameLabel => '打印机名称';

  @override
  String get printerAddressLabel => '打印机地址（高级）';

  @override
  String get printerAddressHint => '192.168.1.50:7125';

  @override
  String get printerAddressHelper => '仅适用于反向代理 / Docker 配置。留空则使用自动发现。';

  @override
  String get feedbackTitle => '反馈问题';

  @override
  String get feedbackTroublePairing => '配对遇到问题？';

  @override
  String get feedbackDescription =>
      '告诉我们发生了什么。您的应用版本、设备、网络和打印机信息会自动附上，以帮助我们排查问题。';

  @override
  String get feedbackPairingDescription =>
      '描述您尝试添加打印机时发生的情况。您的网络和发现信息会自动附上，以便我们了解它为何无法连接。';

  @override
  String get feedbackWhichPrinter => '哪台打印机？（可选）';

  @override
  String get feedbackGeneralOption => '通用 / 与具体打印机无关';

  @override
  String get feedbackCommentLabel => '出了什么问题？';

  @override
  String get feedbackCommentHint => '例如“打印机显示已连接 / 空闲，但实际上已就绪 - 点击磁贴后可正常打开。”';

  @override
  String get feedbackContactLabel => '邮箱或联系方式（可选）';

  @override
  String get feedbackContactHint => '仅当您希望收到回复时填写';

  @override
  String get feedbackSending => '正在发送…';

  @override
  String get feedbackSend => '发送报告';

  @override
  String get feedbackSuccess => '谢谢 - 您的报告已发送。';

  @override
  String get feedbackError => '无法发送 - 请检查您的网络连接后重试。';

  @override
  String get splashTagline => 'Klipper 远程控制';

  @override
  String get uiGuideTitle => '图标指南';

  @override
  String get uiGuideMenuSubtitle => '仪表盘图标的含义';

  @override
  String get uiGuideIntro => '快速了解您将在仪表盘上看到的图标。';

  @override
  String get uiGuideSectionConnection => '连接';

  @override
  String get uiGuideSectionTemperatures => '温度';

  @override
  String get uiGuideSectionControls => '打印控制';

  @override
  String get uiGuideSectionStatus => '状态';

  @override
  String get uiGuideSectionWebcam => '摄像头与连接';

  @override
  String get uiGuideLocalTitle => '本地网络';

  @override
  String get uiGuideLocalDesc => '通过您的 Wi-Fi 直接连接 - 最快的路径。';

  @override
  String get uiGuideTunnelTitle => '远程（隧道）';

  @override
  String get uiGuideTunnelDesc => '通过安全的 Cloudflare 隧道从任何地方连接。';

  @override
  String get uiGuideTunnelReadyTitle => '远程就绪';

  @override
  String get uiGuideTunnelReadyDesc => '隧道已建立，可使用远程访问。';

  @override
  String get uiGuideTunnelConnectingTitle => '远程连接中';

  @override
  String get uiGuideTunnelConnectingDesc => '远程隧道仍在建立中。';

  @override
  String get uiGuideHotendTitle => '热端 / 喷嘴';

  @override
  String get uiGuideHotendDesc => '当前喷嘴温度。';

  @override
  String get uiGuideBedTitle => '热床';

  @override
  String get uiGuideBedDesc => '当前热床温度。';

  @override
  String get uiGuideChamberTitle => '腔体';

  @override
  String get uiGuideChamberDesc => '腔体温度 - 仅当您的打印机上报时显示。';

  @override
  String get uiGuideResumeTitle => '恢复';

  @override
  String get uiGuideResumeDesc => '恢复已暂停的打印。';

  @override
  String get uiGuidePauseTitle => '暂停';

  @override
  String get uiGuidePauseDesc => '暂停当前打印。';

  @override
  String get uiGuideStopTitle => '停止';

  @override
  String get uiGuideStopDesc => '取消打印 - 点击两次以确认。';

  @override
  String get uiGuideEstopTitle => '急停';

  @override
  String get uiGuideEstopDesc => '双击红色三角形以立即停止打印机（Klipper M112）。';

  @override
  String get uiGuideFirmwareRestartTitle => '固件重启';

  @override
  String get uiGuideFirmwareRestartDesc => '在打印机空闲或出错时重启 Klipper。';

  @override
  String get uiGuideStatusReadyTitle => '就绪 / 完成';

  @override
  String get uiGuideStatusReadyDesc => '打印机处于空闲状态，或已完成上一次打印。';

  @override
  String get uiGuideStatusCancelledTitle => '已取消';

  @override
  String get uiGuideStatusCancelledDesc => '上一次打印已取消。';

  @override
  String get uiGuideStatusErrorTitle => '错误';

  @override
  String get uiGuideStatusErrorDesc => 'Klipper 报告了一个错误 - 打开打印机查看详情。';

  @override
  String get uiGuideStatusStartingTitle => '正在启动';

  @override
  String get uiGuideStatusStartingDesc => 'Klipper 正在启动；就绪后会显示控制按钮。';

  @override
  String get uiGuideOfflineTitle => '离线';

  @override
  String get uiGuideOfflineDesc => '目前无法连接到打印机。';

  @override
  String get uiGuideNoWebcamTitle => '无摄像头';

  @override
  String get uiGuideNoWebcamDesc => '此打印机没有可用的摄像头快照。';

  @override
  String get uiGuideBack => '返回仪表盘';

  @override
  String get printNotifTitle => '打印通知';

  @override
  String get printNotifSubtitle => '应用在后台时显示实时进度和状态';

  @override
  String get printNotifPermissionNeeded => '需要允许通知才能开启。';

  @override
  String get printNotifPromptTitle => '接收打印通知？';

  @override
  String get printNotifPromptBody =>
      '查看打印机的实时状态--进度、温度，以及打印开始、完成或出错时的提醒。你可以随时在菜单中更改。';

  @override
  String get printNotifPromptEnable => '开启';

  @override
  String get printNotifPromptNotNow => '暂不';

  @override
  String get printNotifWatching => '正在监控你的打印机…';

  @override
  String get printNotifWaitingActive => '正在等待打印机状态更新';

  @override
  String get printNotifNoPrinters => '没有打印机';

  @override
  String get printNotifNoneOnline => '没有在线打印机';

  @override
  String get notifOnlineOnlyTitle => '仅显示在线设备';

  @override
  String get notifOnlineOnlySubtitle => '在状态通知中隐藏离线设备';

  @override
  String get notifActiveOnlyTitle => '仅显示进行中的打印';

  @override
  String get notifActiveOnlySubtitle => '在状态通知中隐藏就绪和空闲的打印机';

  @override
  String get notifPollIntervalTitle => '更新频率';

  @override
  String get notifContentTitle => '通知内容';

  @override
  String get notifContentSubtitle => '选择并排序显示内容';

  @override
  String get notifRosterTitle => '所有打印机状态栏';

  @override
  String get notifRosterShownSubtitle => '显示中。点按可在手机的通知设置中仅隐藏此栏，打印卡片仍会照常显示。';

  @override
  String get notifRosterHiddenSubtitle => '已在手机的通知设置中隐藏。点按可重新显示。';

  @override
  String get notifContentIntro => '选择每个打印任务通知卡片上显示的信息，并拖动以排列顺序。';

  @override
  String get notifContentPreview => '预览';

  @override
  String get notifFieldProgress => '进度';

  @override
  String get notifFieldRemaining => '剩余时间';

  @override
  String get notifFieldEta => '完成时间';

  @override
  String get notifFieldHotend => '喷头温度';

  @override
  String get notifFieldBed => '热床温度';

  @override
  String get printAlertReady => '打印机就绪';

  @override
  String get printAlertPaused => '打印已暂停';

  @override
  String get printAlertFailed => '打印失败';

  @override
  String get printAlertError => '打印机错误';

  @override
  String get printAlertFinished => '打印完成';

  @override
  String get notifWatchSectionTitle => '完成与进度提醒';

  @override
  String get notifWatchSectionIntro =>
      '简短提醒也会送达已配对的手表。进行中的打印卡片只留在手机上：Android 从不把固定卡片转发到手表。';

  @override
  String get notifFinishedAlertTitle => '打印完成时振动';

  @override
  String get notifFinishedAlertSubtitle =>
      '在“Printer alerts”类别中发出响铃提醒，叠加在静音完成卡片之上';

  @override
  String get notifMilestonesTitle => '进度里程碑';

  @override
  String get notifMilestonesSubtitle => '每经过一个节点发出简短提醒，附剩余时间和完成时间';

  @override
  String get notifMilestoneOff => '关闭';

  @override
  String get notifMilestoneEvery25 => '每 25%';

  @override
  String get notifMilestoneEvery10 => '每 10%';

  @override
  String get notifMilestoneHourly => '每小时';

  @override
  String get printStatusReady => '就绪';

  @override
  String get printStatusHeating => '加热中';

  @override
  String get printStatusIdle => '空闲';

  @override
  String get printStatusOffline => '离线';

  @override
  String get printStatusPaused => '已暂停';

  @override
  String get printStatusComplete => '已完成';

  @override
  String get printStatusCancelled => '已取消';

  @override
  String get printStatusError => '错误';

  @override
  String get printStatusStartingUp => '正在启动…';

  @override
  String get printStatusPrinting => '打印中';

  @override
  String get printNotifStarted => '开始打印';

  @override
  String get printNotifFinished => '已完成';

  @override
  String get notifClearAction => '清除';

  @override
  String get printAlertStarted => '开始打印';

  @override
  String get printAlertResumed => '已恢复打印';

  @override
  String get printAlertComplete => '打印完成';

  @override
  String get printAlertCancelled => '打印已取消';

  @override
  String get tileOpenFiles => '打印文件';

  @override
  String get gcodeSheetTitle => '开始打印';

  @override
  String get gcodeLoading => '正在加载文件…';

  @override
  String get gcodeEmpty => '此打印机上没有 G-code 文件';

  @override
  String get gcodeError => '无法加载文件';

  @override
  String get gcodeStartButton => '开始打印';

  @override
  String get gcodeStartAction => '开始';

  @override
  String get gcodeConfirmTitle => '开始打印？';

  @override
  String gcodeConfirmBody(String file) {
    return '要打印 $file 吗？';
  }

  @override
  String gcodeStarted(String file) {
    return '已开始打印 $file';
  }

  @override
  String get gcodeStartFailed => '无法开始打印';

  @override
  String get gcodeViewTooltip => '查看层';

  @override
  String get gcodeViewerDownloading => '正在下载文件…';

  @override
  String get gcodeViewerParsing => '正在生成层…';

  @override
  String get gcodeViewerError => '无法加载此文件';

  @override
  String get gcodeViewerNoLayers => '此文件中没有可打印的移动';

  @override
  String gcodeViewerLargeFile(String size) {
    return '此文件大小为 $size，要通过互联网下载吗？';
  }

  @override
  String get gcodeViewerDownload => '下载';

  @override
  String get gcodeViewerModeTemp => '温度';

  @override
  String get gcodeViewerModeFlow => '流量';

  @override
  String get gcodeViewerModeTime => '层时间';

  @override
  String get gcodeViewerModeSpeed => '速度';

  @override
  String get gcodeViewerModeFan => '风扇';

  @override
  String get gcodeViewerTempUnset => '此文件未设置（由宏设置）';

  @override
  String gcodeViewerLayer(int n, int total) {
    return '第 $n / $total 层';
  }

  @override
  String gcodeViewerLayers(int count) {
    return '$count 层';
  }

  @override
  String get gcodeViewerOnlyLayer => '仅此层';

  @override
  String get gcodeViewerTopDown => '俯视';

  @override
  String get gcodeViewerLayerUp => '上一层';

  @override
  String get gcodeViewerLayerDown => '下一层';

  @override
  String get gcodeViewerModeColour => '颜色';

  @override
  String get gcodeViewerOpensWith => '默认视图';

  @override
  String get gcodeViewerOpenAuto => '自动';

  @override
  String get gcodeViewerOpenAutoHint => '多材料文件显示颜色，否则显示风扇';

  @override
  String get gcodeViewerOpenLast => '上次使用';

  @override
  String get gcodeViewerKeyNoColours => '颜色由应用选择（文件中没有）';

  @override
  String get gcodeViewerKeySameColours => '颜色由应用选择（文件中的颜色全部相同）';

  @override
  String get gcodeSaveToPhone => '保存到手机';

  @override
  String gcodeSaved(String name) {
    return '已保存 $name';
  }

  @override
  String get gcodeSaveFailed => '无法下载文件';

  @override
  String get gcodeViewerKeySliced => '切片';

  @override
  String get gcodeViewerKeyLoaded => '已装载';

  @override
  String get gcodeViewerKeyEmpty => '空';

  @override
  String get gcodeViewerKeyLoadedNote => '打印机当前报告已装载的耗材。颜色不同时以圆点显示切片颜色。';

  @override
  String get gcodeInfoNoThumb => '此文件没有预览图';

  @override
  String get gcodeInfoTooltip => '长按放大图片';

  @override
  String get tileMacros => '宏';

  @override
  String get macrosSheetTitle => '宏';

  @override
  String get macrosLoading => '正在加载宏…';

  @override
  String get macrosError => '无法加载宏';

  @override
  String get macrosEmpty => '此打印机上没有宏';

  @override
  String get macroFavourite => '置顶';

  @override
  String get macroUnfavourite => '取消置顶';

  @override
  String get macroConfirmTitle => '运行宏？';

  @override
  String macroConfirmBody(String macro) {
    return '在此打印机上运行 $macro？';
  }

  @override
  String get macroRunAction => '运行';

  @override
  String macroSent(String macro) {
    return '已发送 $macro';
  }

  @override
  String macroFailed(String macro) {
    return '无法发送 $macro';
  }

  @override
  String get macroControlsTitle => '我的控件';

  @override
  String get macroControlCreate => '创建控件';

  @override
  String get macroControlEdit => '编辑控件';

  @override
  String get macroControlLabel => '标签';

  @override
  String get macroControlIcon => '图标';

  @override
  String get macroControlColor => '颜色';

  @override
  String get macroControlConfirm => '运行前询问';

  @override
  String get macroControlParameters => '参数';

  @override
  String get macroControlAddParameter => '添加参数';

  @override
  String get macroControlEditParameter => '编辑参数';

  @override
  String get macroControlParameterName => '宏参数名称';

  @override
  String get macroControlParameterLabel => '显示标签';

  @override
  String get macroControlParameterType => '输入类型';

  @override
  String get macroControlTypeNumber => '数字';

  @override
  String get macroControlTypeText => '文本';

  @override
  String get macroControlTypeToggle => '开关';

  @override
  String get macroControlDefaultValue => '默认值';

  @override
  String get macroControlParameterInvalid => '请使用由字母、数字或下划线组成的唯一名称';

  @override
  String get macroControlPreview => '命令预览';

  @override
  String get macroControlDeleteTitle => '删除控件？';

  @override
  String macroControlDeleteBody(String label) {
    return '从宏控件中删除 $label？';
  }

  @override
  String macroControlParameterCount(int count) {
    return '$count 个参数';
  }

  @override
  String get controlPanelTitle => '控制面板';

  @override
  String get controlPanelCustomize => '自定义';

  @override
  String get controlPanelPresets => '面板预设';

  @override
  String get controlPanelPresetEssential => '基础：温度、运动和宏';

  @override
  String get controlPanelPresetMotion => '运动和温度';

  @override
  String get controlPanelPresetMacros => '仅宏';

  @override
  String get controlPanelEditModule => '编辑模块';

  @override
  String get controlPanelAddModule => '添加模块';

  @override
  String get controlPanelTemperatures => '温度';

  @override
  String get controlPanelMotion => '运动';

  @override
  String get controlPanelHeatersOff => '关闭加热器';

  @override
  String get controlPanelHome => '归零';

  @override
  String get controlPanelCommandSent => '命令已发送';

  @override
  String get controlPanelCommandFailed => '打印机无法执行该命令';

  @override
  String get controlPanelHomed => '已归位';

  @override
  String get controlPanelNotHomed => '未归位';

  @override
  String get controlPanelPositionUnknown => '位置未知';

  @override
  String get controlPanelSetPosition => '将位置设为零';

  @override
  String get controlPanelSetPositionConfirm =>
      '这会在不移动打印机的情况下告诉 Klipper 当前 X、Y、Z 位置为零。继续吗？';

  @override
  String get controlPanelExtruder => '挤出机';

  @override
  String get controlPanelExtrude => '挤出';

  @override
  String get controlPanelRetract => '回抽';

  @override
  String get controlPanelNoMacroControls => '创建宏控件后即可放置在此处。';

  @override
  String get controlPanelManageMacros => '管理宏控件';

  @override
  String get tileConsole => '控制台';

  @override
  String get consoleSheetTitle => '控制台';

  @override
  String get consoleLoading => '正在连接打印机…';

  @override
  String get consoleError => '无法连接打印机控制台';

  @override
  String get consoleEmpty => '暂无控制台输出';

  @override
  String get consoleInputHint => 'G-code 命令';

  @override
  String get consoleSend => '发送';

  @override
  String get consoleSendFailed => '命令未送达打印机';

  @override
  String get tileFileSystem => '文件系统';

  @override
  String get fsSheetTitle => '文件系统';

  @override
  String get fsLoading => '正在加载文件…';

  @override
  String get fsError => '无法加载文件列表';

  @override
  String get fsEmpty => '未找到配置文件';

  @override
  String get fsHideBackups => '隐藏备份和隐藏文件';

  @override
  String get fsEditorLoadError => '无法打开文件';

  @override
  String get fsViewOnly => '仅查看';

  @override
  String get fsAutosaveBlock => 'Klipper 自动保存 (SAVE_CONFIG) - 仅查看';

  @override
  String get fsBackupNote => '首次更改前会在打印机上保存备份副本';

  @override
  String get fsUnsavedChanges => '未保存的更改';

  @override
  String get fsSave => '保存';

  @override
  String get fsSaveRestart => '保存并重启';

  @override
  String get fsSaved => '已保存';

  @override
  String get fsSaveFailed => '无法保存文件';

  @override
  String get fsRestartSent => '正在重启 Klipper…';

  @override
  String get fsRestartOk => 'Klipper 已重启';

  @override
  String get fsRestartFailedBanner => 'Klipper 未能恢复运行';

  @override
  String get fsRestoreBackup => '恢复备份';

  @override
  String get fsRestored => '备份已恢复';

  @override
  String get fsDiscardTitle => '放弃更改？';

  @override
  String get fsDiscardBody => '此文件未保存的编辑将丢失。';

  @override
  String get fsDiscard => '放弃';

  @override
  String get fsAddSection => '添加配置节';

  @override
  String get fsEditMacro => '编辑宏';

  @override
  String get fsAddField => '添加字段';

  @override
  String get fsAddInclude => '添加包含文件';

  @override
  String get fsFileChanged => '打印机上的文件已更改。请重新加载后再保存。';

  @override
  String get fsExpectedInteger => '应为整数';

  @override
  String get fsExpectedNumber => '应为数字';

  @override
  String get fsUseBoolean => '请使用 true/false、yes/no、on/off 或 1/0';

  @override
  String fsMinimumValue(num value) {
    return '最小值 $value';
  }

  @override
  String fsMaximumValue(num value) {
    return '最大值 $value';
  }

  @override
  String fsChooseValue(String values) {
    return '请选择：$values';
  }

  @override
  String get preheatTitle => '预热';

  @override
  String get preheatHotend => '热端';

  @override
  String get preheatBed => '热床';

  @override
  String get preheatHint => '留空某个输入框即可保持该加热器不变。';

  @override
  String get preheatSoakLabel => '达到温度后的热浸时间';

  @override
  String get preheatSoakHelp => '0 = 一切达到温度后立即提醒。';

  @override
  String get preheatMinutes => '分钟';

  @override
  String get preheatSet => '设置';

  @override
  String get preheatNotifWarning => '热浸提醒需要开启打印通知。';

  @override
  String get preheatNotifEnable => '开启';

  @override
  String preheatSetConfirm(String summary) {
    return '已设置 $summary';
  }

  @override
  String preheatSoakIn(int minutes) {
    return '达到温度 $minutes 分钟后提醒热浸';
  }

  @override
  String get preheatFailed => '无法设置温度';

  @override
  String get heatsoakDoneTitle => '热浸完成';

  @override
  String get preheatChamber => '腔体';

  @override
  String get preheatChamberHelp => '等待腔体达到此温度。腔体由热床加热，所以也请设置热床温度。';

  @override
  String get preheatChamberNeedsBed => '请同时设置热床温度：腔体是由热床加热的。';

  @override
  String get preheatSoakSwitch => '热浸提醒';

  @override
  String get preheatSoakSwitchHelp => '此处设置的所有温度达到后提醒，或在下面的热浸时间之后提醒。';

  @override
  String heatsoakDoneSummary(String printer, String targets, int minutes) {
    return '$printer：$targets · 已热浸 $minutes 分钟';
  }

  @override
  String get preheatAtTempArmed => '已开启温度提醒';

  @override
  String get preheatAlertsAndroidOnly => '热浸提醒依赖 Android 打印通知服务，iPhone 暂不可用。';

  @override
  String get atTempTitle => '已达到温度';

  @override
  String atTempBody(String printer, String targets) {
    return '$printer：$targets';
  }

  @override
  String get tutorialOfferTitle => '来个快速导览？';

  @override
  String get tutorialOfferBody => '想快速了解一下 Moongate 的使用方法吗？';

  @override
  String get tutorialOfferDontRemind => '不再提醒我';

  @override
  String get tutorialOfferNo => '不用了，谢谢';

  @override
  String get tutorialOfferStart => '开始教程';

  @override
  String get tutorialMenuTitle => '应用教程';

  @override
  String get tutorialNext => '下一步';

  @override
  String get tutorialDone => '完成';

  @override
  String get tutorialSkip => '结束';

  @override
  String get tutorialBack => '上一步';

  @override
  String get tutorialLocalBar =>
      '颜色条显示 Moongate 是如何连接这台打印机的。绿色加 Wi-Fi 图标表示你在同一网络中，这是一种快速的直连本地连接。';

  @override
  String get tutorialTunnelBar =>
      '橙色加云朵图标表示你不在家中，正通过打印机的隧道经由互联网安全连接。Moongate 会自动在两者之间切换。';

  @override
  String get tutorialRemoteBuilding =>
      '首次配对打印机时，远程访问不会立即可用。这个小云朵标记表示安全隧道仍在后台建立。一旦它变成绿色云朵对勾，你就能从任何地方连接这台打印机了。';

  @override
  String get tutorialHotend => '这是你的热端，即喷嘴温度。';

  @override
  String get tutorialBed => '这是热床。';

  @override
  String get tutorialChamber => '如果你的打印机有腔体传感器，其温度也会显示在这里。';

  @override
  String get tutorialTemps => '这些是实时温度：热端（喷嘴）、热床，如果你的打印机有腔体传感器，还会显示腔体温度。';

  @override
  String get tutorialEstop => '这是紧急停止。它需要双击才会触发，以免误触，触发后会立即停止打印机。';

  @override
  String get tutorialTools =>
      '控制台可打开这台打印机的实时 G-code 控制台。文件系统可浏览其配置文件：printer.cfg 会在带自动备份的安全编辑器中打开。两者在家中和通过隧道都可用。';

  @override
  String get tutorialWebcam => '点击摄像头画面会打开完整的打印机界面，即实时的 Klipper 屏幕。';

  @override
  String get tutorialPreheatPress => '按住打印机的名称或温度即可显示预热面板。';

  @override
  String get tutorialPreheatSheet => '在这里你可以设置热端和热床的目标温度，以及可选的热浸时间。';

  @override
  String get tutorialAddPrinter => '随时点击加号按钮即可添加并配对另一台打印机。';

  @override
  String get tutorialMenuIcon => '这是菜单。你可以随时从这里打开它。';

  @override
  String get tutorialMenuPrinters => '添加另一台打印机，或移除你不再使用的打印机。';

  @override
  String get tutorialMenuBackup => '将你的配置备份到文件，或在另一台设备上恢复。';

  @override
  String get tutorialMenuTheme => '选择浅色、深色或完全自定义的配色主题。';

  @override
  String get tutorialMenuDisplaySize => '拖动这里可让一切变大或变小，以适应你的视觉。';

  @override
  String get tutorialMenuColumns => '将你的打印机排列成一列、两列或三列。';

  @override
  String get tutorialMenuCameras => '设置摄像头画面的刷新频率，并开启或关闭每台打印机的摄像头。';

  @override
  String get tutorialMenuAbout => '更新内容、配对原理、图标指南，以及在哪里反馈问题，都在这里。';

  @override
  String get tutorialMenuSupport => '请我喝杯咖啡，有助于让 Moongate 对所有人保持免费。';

  @override
  String get tutorialMenuSettings => '设置中有两个选项：清除所有打印机，或删除所有数据并完全重新开始。';

  @override
  String get tutorialMenuLanguage =>
      '你还可以在这里切换应用的语言，Moongate 支持九种语言。导览到此结束，祝你使用愉快！';

  @override
  String get notifPauseTooltip => '暂停监控';

  @override
  String get notifResumeTooltip => '恢复监控';

  @override
  String get notifPausedSnack => '已暂停打印监控';

  @override
  String get notifResumedSnack => '已恢复打印监控';

  @override
  String get tutorialPauseButton =>
      '这会暂停打印监控。当你的打印机将有一段时间关闭时，点按它可停止后台检查以省电，再次点按即可恢复。';

  @override
  String get gcodeSoakSwitch => '先预热并热浸';

  @override
  String get gcodeSoakHelp => '先加热热床，等待热浸时间，然后自动开始打印。可从打印机卡片取消。';

  @override
  String get gcodeSoakMinutes => '热浸（分钟）';

  @override
  String gcodeSoakFromFile(int bed) {
    return '来自文件：热床 $bed°';
  }

  @override
  String get gcodeSoakNeedsBed => '请输入要预热的热床温度。';

  @override
  String get gcodeCoolSwitch => '冷却到可以取件时通知我';

  @override
  String gcodeCoolHelp(int delta, int bed, int chamber) {
    return '当热床和腔体回落到当前温度 $delta° 以内时提醒（约 $bed° 和 $chamber°）。';
  }

  @override
  String gcodeCoolHelpBed(int delta, int bed) {
    return '当热床回落到当前温度 $delta° 以内时提醒（约 $bed°）。';
  }

  @override
  String get gcodeNeedsPlugin =>
      '请将打印机的 Moongate 插件更新到 0.6.27 或更高版本，以使用预热热浸和冷却提醒。';

  @override
  String gcodeSoakArmed(String printer, String file) {
    return '$printer 正在预热 · 热浸后将开始打印 $file';
  }

  @override
  String get gcodeSoakArmFailed => '无法在打印机上设置预热';

  @override
  String get gcodeCoolArmed => '已设置冷却提醒';

  @override
  String get gcodeCoolArmFailed => '无法设置冷却提醒';

  @override
  String tempWatchSoakDoneMsg(String bed, String chamber, int minutes) {
    return '热浸完成：热床 $bed · 腔体 $chamber · 已保持 $minutes 分钟';
  }

  @override
  String tempWatchSoakDoneMsgBed(String bed, int minutes) {
    return '热浸完成：热床 $bed · 已保持 $minutes 分钟';
  }

  @override
  String tempWatchAtTempMsg(String bed, String chamber) {
    return '已到温：热床 $bed · 腔体 $chamber';
  }

  @override
  String tempWatchAtTempMsgBed(String bed) {
    return '已到温：热床 $bed';
  }

  @override
  String tempWatchCoolMsg(
      String bed, String chamber, String file, String mins) {
    return '可以取件：热床 $bed · 腔体 $chamber · $file 在 $mins 分钟内冷却';
  }

  @override
  String tempWatchCoolMsgBed(String bed, String file, String mins) {
    return '可以取件：热床 $bed · $file 在 $mins 分钟内冷却';
  }

  @override
  String tileSoaking(int minutes) {
    return '剩余 $minutes 分钟';
  }

  @override
  String get tileWaitingTemp => '等待到温';

  @override
  String get tileCoolArmed => '已设置冷却提醒';

  @override
  String get tileWatchCancelTitle => '取消吗？';

  @override
  String tileWatchCancelSoak(String file) {
    return '热浸将停止，$file 不会开始打印。';
  }

  @override
  String get tileWatchCancelWait => '到温后将不会通知您。';

  @override
  String get tileWatchCancelCool => '打印机冷却后将不会通知您。';

  @override
  String get tileWatchCancelAction => '取消';

  @override
  String get tileWatchKeep => '保留';

  @override
  String get dashboardSingleMode => '单打印机仪表盘';

  @override
  String get dashboardSingleModeOn => '一次一台打印机，全屏显示';

  @override
  String get dashboardSingleModeOff => '关闭：显示多打印机仪表盘';

  @override
  String get dashboardStyleTitle => '一台打印机还是多台？';

  @override
  String get dashboardStyleBody => '选择适合您打印方式的仪表盘。';

  @override
  String get dashboardStyleSingleTitle => '只有一台打印机';

  @override
  String get dashboardStyleSingleBody => '单打印机仪表盘：全屏显示一台打印机及其摄像头、控制和 X Y Z 位置。';

  @override
  String get dashboardStyleMultiTitle => '多台打印机';

  @override
  String get dashboardStyleMultiBody => '多打印机仪表盘：所有打印机以卡片形式并排显示。';

  @override
  String get singlePreviousPrinter => '上一台打印机';

  @override
  String get singleNextPrinter => '下一台打印机';

  @override
  String singlePrinterPosition(int index, int count) {
    return '第 $index 台，共 $count 台';
  }

  @override
  String get singleChoosePrinter => '选择打印机';

  @override
  String singleLayer(int current, int total) {
    return '层 $current / $total';
  }

  @override
  String get singlePosition => '位置';

  @override
  String get singleMove => '移动';

  @override
  String get singlePrintFiles => '打印文件';

  @override
  String get singleWebInterface => '网页界面';

  @override
  String get widgetNoData => '在 Moongate 中开启打印通知，以便更新此小组件';

  @override
  String get widgetNoPrinters => '尚未配对打印机';

  @override
  String widgetUpdatedAt(String n) {
    return '更新于 $n';
  }

  @override
  String get widgetPoweredOff => '已关机';

  @override
  String get widgetStatus => '状态';

  @override
  String get announcementTagNews => '新消息';

  @override
  String get announcementTagImportant => '重要';
}
