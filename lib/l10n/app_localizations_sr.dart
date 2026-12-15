// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appTitle => 'RealMesh';

  @override
  String get scanForDevices => 'Скенирај Уређаје';

  @override
  String get stopScan => 'Заустави Скен';

  @override
  String get connecting => 'Повезивање...';

  @override
  String get connected => 'Повезан';

  @override
  String get disconnected => 'Дисконектован';

  @override
  String get connectionFailed => 'Повезивање Неуспешно';

  @override
  String get deviceName => 'Име Уређаја';

  @override
  String get deviceAddress => 'Адреса Уређаја';

  @override
  String get rssi => 'Јачина Сигнала';

  @override
  String get connect => 'Повежи се';

  @override
  String get disconnect => 'Дисконектуј се';

  @override
  String get settings => 'Подешавања';

  @override
  String get nodeSettings => 'Подешавања Чвора';

  @override
  String get nodeStatus => 'Статус Чвора';

  @override
  String get nodeInformation => 'Информације о Чвору';

  @override
  String get networkStatistics => 'Мрежне Статистике';

  @override
  String get messagesSent => 'Послате Поруке';

  @override
  String get messagesReceived => 'Примљене Поруке';

  @override
  String get messagesDropped => 'Изгубљене Поруке';

  @override
  String get knownNodes => 'Познати Чворови';

  @override
  String get uptime => 'Време Рада';

  @override
  String get sendMessage => 'Пошаљи Поруку';

  @override
  String get message => 'Порука';

  @override
  String get targetAddress => 'Циљна Адреса';

  @override
  String get send => 'Пошаљи';

  @override
  String get bluetoothNotAvailable => 'Блутут није доступан';

  @override
  String get bluetoothNotEnabled => 'Блутут није укључен';

  @override
  String get permissionDenied => 'Дозвола одбачена';

  @override
  String get noDevicesFound => 'Нема пронађених уређаја';

  @override
  String get scanning => 'Скенирање...';

  @override
  String get refresh => 'Освежи';

  @override
  String get cancel => 'Откажи';

  @override
  String get ok => 'У реду';

  @override
  String get error => 'Грешка';

  @override
  String get success => 'Успех';

  @override
  String get language => 'Језик';

  @override
  String get english => 'Енглески';

  @override
  String get serbian => 'Српски';

  @override
  String get lookingForRealMeshDevices => 'Тражим RealMesh уређаје...';

  @override
  String get makeSureDeviceIsPowered =>
      'Уверите се да је ваш RealMesh уређај укључен и у близини';

  @override
  String get connectToViewStatus =>
      'Повежите се са RealMesh чвором да бисте видели његов статус';

  @override
  String get about => 'О апликацији';

  @override
  String get version => 'Верзија';

  @override
  String get aboutAppDescription =>
      'Flutter апликација за повезивање и управљање RealMesh чворовима преко Bluetooth-а.';

  @override
  String get aboutTechDescription =>
      'Направљена са Flutter-ом и подржава српску ћирилицу и енглески језик.';

  @override
  String get kosovoJeSrbija => 'Косово је Србија! 🇷🇸';

  @override
  String get messages => 'Поруке';

  @override
  String get home => 'Почетна';

  @override
  String get readyToScan => 'Спреман за скенирање';

  @override
  String get lookingForRealMeshNodes => 'Тражим RealMesh чворове';

  @override
  String get tapScanToFindNodes => 'Тапни скенирај да пронађеш чворове';

  @override
  String get scan => 'Скенирај';

  @override
  String get searchingForDevices => 'Претражујем уређаје...';

  @override
  String get makeSureNodeIsPowered =>
      'Провери да ли је твој RealMesh чвор укључен';

  @override
  String get signal => 'Сигнал';

  @override
  String connectedTo(String name) {
    return 'Повезан са $name';
  }

  @override
  String get nodeIdentity => 'Идентитет Чвора';

  @override
  String get domain => 'Домен';

  @override
  String get type => 'Тип';

  @override
  String get stationary => 'Стационаран';

  @override
  String get mobile => 'Мобилан';

  @override
  String get network => 'Мрежа';

  @override
  String get battery => 'Батерија';

  @override
  String get radio => 'Радио';

  @override
  String get frequency => 'Фреквенција';

  @override
  String get bandwidth => 'Пропусност';

  @override
  String get spreadingFactor => 'Фактор Ширења';

  @override
  String get txPower => 'TX Снага';

  @override
  String get sent => 'Послато';

  @override
  String get received => 'Примљено';

  @override
  String get errors => 'Грешке';

  @override
  String get notConnected => 'Није Повезан';

  @override
  String get connectToSendMessages =>
      'Повежи се са чвором да шаљеш и примаш поруке';

  @override
  String get noMessagesYet => 'Још нема порука';

  @override
  String get broadcastToSvet => 'Емитуј на \"свет\" да стигне свима';

  @override
  String get broadcastToSvetHint => 'Емитуј на свет...';

  @override
  String get noDirectMessages => 'Нема директних порука';

  @override
  String get sendMessageToNode => 'Пошаљи поруку одређеном чвору';

  @override
  String get messageToNode => 'Порука чвору...';

  @override
  String get selectRecipient => 'Изабери Примаоца';

  @override
  String get svet => 'Свет';

  @override
  String get direct => 'Директне';

  @override
  String get you => 'Ти';

  @override
  String get searchNodes => 'Претражи чворове...';

  @override
  String get recentConversations => 'Недавне Конверзације';

  @override
  String get availableNodes => 'Доступни Чворови';

  @override
  String get noNodesAvailable => 'Нема доступних чворова';

  @override
  String get waitForNodeDiscovery =>
      'Сачекај да мрежа пронађе чворове у близини';

  @override
  String get directMessage => 'Директна Порука';

  @override
  String get startConversation => 'Почни конверзацију';

  @override
  String get typeMessage => 'Напиши поруку...';

  @override
  String get failedToSendMessage => 'Слање поруке неуспешно';

  @override
  String get messageQueued => 'Шаље се…';

  @override
  String get messageDelivered => 'Испоручено';

  @override
  String get messageFailed => 'Није испоручено';

  @override
  String get emergency => 'ХИТНО';

  @override
  String get nearby => 'У домету';

  @override
  String get hopsAway => 'скока';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'Послати SOS?';

  @override
  String get sosBody =>
      'Сви у мрежи добијају хитну поруку са положајем твог телефона. Шаље се 3 пута, на 30 секунди.';

  @override
  String get sosSend => 'Пошаљи SOS';

  @override
  String get sosSent => 'SOS је послат';

  @override
  String get sosSentNoPosition =>
      'SOS је послат без положаја: локација телефона није доступна';

  @override
  String get sosFailed => 'SOS није послат';

  @override
  String get sosHint => 'Без телефона: држи дугме на чвору 3 секунде.';

  @override
  String get openMap => 'Отвори мапу';

  @override
  String get nodeSettingsNotConnected =>
      'Повежи се са чвором да би мењао његова подешавања.';

  @override
  String get nodeName => 'Име';

  @override
  String get nodeSubdomain => 'Поддомен';

  @override
  String get saveName => 'Сачувај име';

  @override
  String get nameRebootHint => 'Ново име важи после рестарта.';

  @override
  String get roleStationary => 'Магистрални чвор';

  @override
  String get roleStationaryHint =>
      'Увек укључен и на струји, на сталном месту (кров, кућа). Преноси поруке за друге, па клијентски чворови у близини штеде батерију. Искључено: клијентски чвор.';

  @override
  String get transmitPower => 'Снага предајника';

  @override
  String get transmitPowerHint =>
      'Мања снага штеди батерију, већа даље досеже.';

  @override
  String get radioProfile => 'Радио профил';

  @override
  String get profileLong => 'Највећи домет (SF12)';

  @override
  String get profileMedium => 'Средње (SF10)';

  @override
  String get profileFast => 'Брзо (SF9)';

  @override
  String get profileLongHint => 'Најдаље стиже, најспорије.';

  @override
  String get profileMediumHint => 'Око 4 пута брже, мало мањи домет.';

  @override
  String get profileFastHint => 'Око 8 пута брже, мањи домет.';

  @override
  String get profileWarning =>
      'Сви чворови у мрежи морају да користе исти профил, иначе се неће чути. Промена важи после рестарта.';

  @override
  String get restartNode => 'Рестартуј чвор';

  @override
  String get restartRequired =>
      'Рестартуј чвор да би нова подешавања почела да важе.';

  @override
  String get settingsSaved => 'Сачувано';

  @override
  String get nodeRestarting =>
      'Чвор се рестартује. Повежи се поново за неколико секунди.';

  @override
  String get openNodeSettings => 'Име, улога, снага и радио повезаног чвора';

  @override
  String get batteryUsb => 'USB напајање, нема батерије';

  @override
  String get batteryLowTitle => 'Батерија чвора је слаба';

  @override
  String get batteryCriticalTitle => 'Батерија чвора је скоро празна';

  @override
  String get batteryChargeHint =>
      'Напуни чвор да би наставио да преноси поруке.';

  @override
  String get networkTab => 'Мрежа';

  @override
  String get networkNotConnected => 'Повежи се са чвором да видиш кога чује.';

  @override
  String get networkEmpty =>
      'Чвор још никога није чуо. Чворови се појављују када нешто пошаљу или пренесу поруку.';

  @override
  String get directNeighbours => 'У директном домету';

  @override
  String get hopsGroup => 'Преко других чворова';

  @override
  String get traceRoute => 'Провери путању';

  @override
  String get tracing => 'Тражим путању...';

  @override
  String get traceNoAnswer =>
      'Нема одговора. Чвор је можда искључен или ван домета.';

  @override
  String get traceThere => 'Путања до чвора';

  @override
  String get traceBack => 'Путања назад';

  @override
  String get traceWeakest => 'Најслабија веза';

  @override
  String get heardAgo => 'чуо пре';

  @override
  String get hopsCount => 'скока';

  @override
  String get firmwareUpdate => 'Ажурирање фирмвера';

  @override
  String get firmwareCurrent => 'Инсталирана верзија';

  @override
  String get firmwareUpdateHint =>
      'Изабери realmesh-ota.bin. Чвор задржава име и подешавања, проверава фајл и рестартује се у нову верзију.';

  @override
  String get firmwareChoose => 'Изабери фајл и ажурирај';

  @override
  String get firmwareConfirmTitle => 'Ажурирати чвор?';

  @override
  String get firmwareConfirmBody =>
      'Држи телефон близу чвора док се не заврши. Сви чворови у мрежи треба да имају исту верзију.';

  @override
  String get firmwareUpdateStart => 'Ажурирај';

  @override
  String get firmwareSending => 'Шаљем фирмвер';

  @override
  String get firmwareDone =>
      'Фирмвер је послат и проверен. Чвор се рестартује у нову верзију.';

  @override
  String get firmwareNotSupported =>
      'Фирмвер овог чвора је престар за ажурирање преко Bluetooth-а. Једном инсталирај 0.3.0 или новији преко USB-а.';

  @override
  String get firmwareNotApp =>
      'Ово није слика апликације. Изабери realmesh-ota.bin, а не realmesh-full.bin.';

  @override
  String get save => 'Сачувај';

  @override
  String get pairingHint =>
      'Први пут телефон тражи PIN. Види га на инфо екрану чвора (притисни дугме USR).';

  @override
  String get pairingFailed =>
      'Упаривање није успело. Провери PIN на инфо екрану чвора и пробај поново.';

  @override
  String get pairingResetHint =>
      'Ако је чвор поново флешован или је заборавио овај телефон, обриши га у Bluetooth подешавањима телефона и повежи се поново.';

  @override
  String get blePinTitle => 'PIN за упаривање';

  @override
  String get blePinHelp =>
      'Нови телефон мора једном да унесе овај PIN. Већ упарени телефони раде и кад га промениш.';

  @override
  String get changePin => 'Промени PIN';

  @override
  String get newPin => 'Нови PIN';

  @override
  String get pinRules => '6 цифара, прва није 0';

  @override
  String get forgetPhones => 'Заборави упарене телефоне';

  @override
  String get forgetPhonesConfirm =>
      'Сваки упарени телефон, и овај, мораће поново да унесе PIN.';

  @override
  String get forgetPhonesDone =>
      'Готово. Телефони морају поново да се упаре са PIN-ом.';

  @override
  String get rangeTest => 'Проба домета';

  @override
  String get rangeTestHelp =>
      'Твој чвор шаље пробе овом чвору и броји одговоре. Остави други чвор на месту, а носи телефон и свој чвор.';

  @override
  String get rangeProbes => 'Проба';

  @override
  String get rangeInterval => 'Сваких';

  @override
  String get rangeAirtimeHint =>
      'Свака проба заузима етер који деле сви, зато нека пробе буду кратке.';

  @override
  String get rangeStart => 'Почни';

  @override
  String get rangeStop => 'Заустави';

  @override
  String get rangeRunning => 'У току';

  @override
  String get rangeDone => 'Завршено';

  @override
  String get rangeStopped => 'Заустављено';

  @override
  String get rangeAnswered => 'Одговорено';

  @override
  String get rangeLoss => 'Изгубљено';

  @override
  String get rangeAverage => 'просек';

  @override
  String get rangeLost => 'Нема одговора';

  @override
  String get rangeCopyCsv => 'Копирај као CSV';

  @override
  String get rangeCsvCopied => 'Копирано. Налепи у табелу.';

  @override
  String get close => 'Затвори';

  @override
  String get tryAgain => 'Покушај поново';

  @override
  String get encrypted => 'Шифровано';

  @override
  String get encryptDirect => 'Шифруј директне поруке';

  @override
  String get encryptDirectHint =>
      'Само други чвор може да их прочита. Јавне поруке на svet остају отворене.';

  @override
  String get ownKeyFingerprint => 'Кључ овог чвора';

  @override
  String get securityCode => 'Безбедносни код';

  @override
  String get securityCodeHelp =>
      'Упореди овај код са другом особом, уживо или телефоном. Ако оба телефона показују исти код, нико не чита између.';

  @override
  String get noKeyYet =>
      'Чвор још нема кључ овог чвора. Тражи га уз прву поруку.';

  @override
  String get requestKey => 'Тражи кључ';

  @override
  String get forgetKey => 'Заборави кључ';

  @override
  String get acceptNewKey => 'Прихвати нови кључ';

  @override
  String get keyChangedWarning =>
      'Кључ овог чвора се променио. Његове поруке су блокиране док не упоредиш безбедносни код и прихватиш нови кључ.';

  @override
  String get checkSecurityCode => 'Провери код';

  @override
  String get keyNoAnswer =>
      'Други чвор није послао свој кључ, па шифроване поруке још не могу да оду.';

  @override
  String get waitingForKey =>
      'Шифровано. Прва порука иде мало дуже док чворови размене кључеве.';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Не';

  @override
  String get nodeRole => 'Улога';

  @override
  String get roleBackbone => 'Магистрални';

  @override
  String get roleClient => 'Клијент';

  @override
  String get backboneNearby => 'Магистрални чвор у близини';

  @override
  String get notifications => 'Обавештења';

  @override
  String get notificationsHint =>
      'Нове поруке док је апликација у позадини. SOS увек стиже.';

  @override
  String get notifyPublic => 'И јавне поруке (svet)';

  @override
  String get powerSave => 'Штеди батерију';

  @override
  String get powerSaveHint =>
      'Спорији процесор, Bluetooth се ређе оглашава, ЛЕД не трепери. Поруке стижу као и пре.';

  @override
  String get powerSaveBackbone =>
      'Магистрални чвор увек ради пуном снагом. Ово важи кад је клијентски чвор.';

  @override
  String get messageRelayed => 'Прослеђено';

  @override
  String get resendMessage => 'Пошаљи поново';

  @override
  String get radioRegion => 'Регион радија';

  @override
  String get radioRegionHint =>
      'Фреквенција и ограничења твоје земље. Сви чворови у мрежи морају имати исти регион; важи после поновног покретања.';

  @override
  String regionLimits(int power, int percent) {
    return 'До $power dBm, $percent% сваког сата у етру';
  }

  @override
  String get channels => 'Канали';

  @override
  String get noChannels => 'Нема приватних канала';

  @override
  String get channelsHint =>
      'Приватни канал је групни разговор који читају само они који имају његов кључ. Направи канал и подели кључ, или се придружи кључем који си добио.';

  @override
  String get addChannel => 'Додај канал';

  @override
  String get channelName => 'Име канала';

  @override
  String get channelKey => 'Кључ (празно = нови канал)';

  @override
  String get channelKeyHint => '22 знака које си добио од члана';

  @override
  String get channelNameRules => '2-16 малих латиничних слова, цифара, _ или -';

  @override
  String get channelKeyRules => 'Кључ има 22 знака';

  @override
  String get privateChannel => 'Приватни канал';

  @override
  String get leaveChannel => 'Напусти канал';

  @override
  String leaveChannelText(String channel) {
    return 'Чвор престаје да чита $channel. Можеш се вратити помоћу кључа.';
  }

  @override
  String get channelEmpty =>
      'Још нема порука. Оно што овде напишеш читају само чворови са кључем овог канала.';

  @override
  String get copy => 'Копирај';

  @override
  String get copied => 'Копирано';

  @override
  String shareChannel(String channel) {
    return 'Подели $channel';
  }

  @override
  String get shareChannelWarning =>
      'Ко има овај код или кључ може да чита и пише у каналу.';

  @override
  String get shareQr => 'Подели (QR)';

  @override
  String get myQr => 'Мој QR код';

  @override
  String get scanQr => 'Скенирај QR код';

  @override
  String get scanQrHint =>
      'Усмери камеру на RealMesh QR код канала или контакта.';

  @override
  String get notRealMeshQr => 'Ово није RealMesh код.';

  @override
  String get cameraUnavailable =>
      'Камера није доступна. Дозволи приступ камери у подешавањима телефона.';

  @override
  String get remoteAdmin => 'Даљинско управљање';

  @override
  String remoteAdminHint(String address) {
    return 'Други чвор прима команде само ако је $address на његовој листи администратора. На том чвору: admin add $address (или у апликацији: Подешавања чвора, Администратори).';
  }

  @override
  String get remoteStatus => 'Стање';

  @override
  String get remoteSettings => 'Подешавања';

  @override
  String get remoteReboot => 'Поново покрени';

  @override
  String remoteRebootText(String address) {
    return 'Да поново покренем $address? Биће ван мреже око минут.';
  }

  @override
  String get remoteChange => 'Промени подешавање';

  @override
  String get remoteApply => 'Примени';

  @override
  String remoteWaiting(String command) {
    return 'Чекам одговор на „$command“…';
  }

  @override
  String get remoteTimeout =>
      'Нема одговора за 2 минута. Чвор је можда ван домета.';

  @override
  String get remoteNotAllowed =>
      'Одбијено: овај чвор није на његовој листи администратора.';

  @override
  String get remoteRebooting => 'Чвор се поново покреће за 20 секунди.';

  @override
  String get remoteDone => 'Урађено.';

  @override
  String get remotePowerFull => 'Пуна';

  @override
  String get remotePowerSave => 'Штедња';

  @override
  String get adminQueue => 'Чека слање';

  @override
  String get adminAirtime => 'Искоришћено време емитовања';

  @override
  String get admins => 'Администратори';

  @override
  String get adminsHint =>
      'Ови чворови могу кроз мрежу да читају и мењају овај чвор. Команде су шифроване.';

  @override
  String get noAdmins => 'Још нико.';

  @override
  String get addAdmin => 'Додај администратора';

  @override
  String get adminAddress => 'Адреса (име@поддомен)';

  @override
  String get adminHeld => 'Чува за чворове ван домета';

  @override
  String get saved => 'Сачувано';

  @override
  String get mqttTitle => 'Home Assistant (MQTT)';

  @override
  String get mqttTile => 'Home Assistant и MQTT';

  @override
  String get mqttTileHint => 'Повежи чвор на кућни Wi-Fi и MQTT сервер';

  @override
  String get mqttHint =>
      'Чвор се повезује на твој Wi-Fi, шаље сваку примљену поруку MQTT серверу и сам приказује сензоре батерије и мреже у Home Assistant-у. Поруке објављене на send тему иду у мрежу.';

  @override
  String get mqttNotSupported =>
      'Фирмвер овог чвора нема MQTT мост. Ажурирај га на 0.5.0 или новији.';

  @override
  String get mqttEnabled => 'Мост укључен';

  @override
  String get mqttWifi => 'Wi-Fi';

  @override
  String get mqttWifiName => 'Назив Wi-Fi мреже';

  @override
  String get mqttWifiPassword => 'Wi-Fi лозинка';

  @override
  String get mqttServer => 'MQTT сервер';

  @override
  String get mqttHost => 'Адреса';

  @override
  String get mqttPort => 'Порт';

  @override
  String get mqttUser => 'Корисник (није обавезно)';

  @override
  String get mqttPassword => 'Лозинка (није обавезно)';

  @override
  String get mqttPrefix => 'Префикс тема';

  @override
  String get mqttPasswordKept => 'Сачувана. Остави празно да остане иста.';

  @override
  String get mqttBadPort => 'Порт мора бити број од 1 до 65535';

  @override
  String get mqttBadPrefix =>
      'Префикс не сме бити празан нити садржати # + / или размаке';

  @override
  String get mqttNeedsWifiAndServer =>
      'Да би укључио мост, унеси назив Wi-Fi мреже и адресу сервера';

  @override
  String get mqttStateOff => 'Искључен';

  @override
  String get mqttStateWifi => 'Повезује се на Wi-Fi…';

  @override
  String get mqttStateBroker => 'На Wi-Fi-ју, повезује се на сервер…';

  @override
  String get mqttStateOnline => 'Повезан са сервером';

  @override
  String get mqttPowerNote =>
      'Wi-Fi троши много више струје од LoRa, па мост користи на чвору који је на напајању.';

  @override
  String get mapTitle => 'Мапа';

  @override
  String get mapAnnounce => 'Пошаљи сада батерију и положај';

  @override
  String get mapAnnounced => 'Послато чворовима у близини';

  @override
  String get mapNotSupported =>
      'Фирмвер овог чвора нема мапу. Ажурирај га на 0.5.0 или новији.';

  @override
  String get mapNobodyPlaced =>
      'Још ниједан чвор не дели положај. Укључи то у подешавањима чвора, под Мапа.';

  @override
  String get mapHint =>
      'Чворови шаљу батерију, температуру и, ако власник дозволи, положај кад се укључе и затим на сваких 6 сати. Чују се само чворови до 2 скока далеко.';

  @override
  String get mapNoPosition => 'без положаја';

  @override
  String get mapOnlyYouSee => 'само ти видиш овај положај';

  @override
  String get mapThisNode => 'овај чвор';

  @override
  String mapHeardAgo(String age) {
    return 'чуто пре $age';
  }

  @override
  String get mapChipTemperature =>
      'Температура долази са чипа чвора, па показује неколико степени више од ваздуха.';

  @override
  String get mapOpen => 'Мапа';

  @override
  String get mapCard => 'Мапа';

  @override
  String get mapShare => 'Прикажи овај чвор на мапи';

  @override
  String get mapShareHint =>
      'Чворови у близини ће видети положај сачуван на овом чвору. Корисно за фиксне чворове; на чвору који носиш показује где си.';

  @override
  String get mapSetHere => 'Постави положај на место где сам';

  @override
  String get mapPositionSet => 'Положај сачуван на чвору';

  @override
  String get mapNoPhonePosition => 'Не могу да добијем положај телефона';

  @override
  String get mapNoStoredPosition => 'Чвор још нема положај';

  @override
  String nodeSensors(int percent) {
    return 'батерија $percent%';
  }

  @override
  String missedEarlier(int minutes) {
    return 'пропуштено, пре $minutes мин';
  }

  @override
  String get missedMessages => 'Пропуштене поруке';

  @override
  String get missedAsked =>
      'Магистрални чвор је упитан; пропуштене поруке ће се појавити овде';

  @override
  String get missedAskFailed =>
      'Нема магистралног чвора у близини, или је питано пре мање од 30 с';

  @override
  String get blockedNodes => 'Блокирани чворови';

  @override
  String get blockedHint =>
      'Њихове поруке се не приказују. Твој чвор и даље преноси њихове пакете другима, а СОС увек пролази.';

  @override
  String get noBlocked => 'Нико није блокиран';

  @override
  String get blockNode => 'Блокирај';

  @override
  String get unblockNode => 'Одблокирај';

  @override
  String blockConfirm(String address) {
    return 'Блокирати $address? Његове поруке се више неће приказивати на овом чвору.';
  }

  @override
  String blockedCount(int count) {
    return '$count порука сакривено од покретања чвора';
  }

  @override
  String get nodeBlocked => 'Блокиран';

  @override
  String get remoteAir => 'Етер';

  @override
  String get adminNoise => 'Ниво шума';

  @override
  String get adminRssi => 'Просечан сигнал';

  @override
  String get adminReceived => 'Примљено пакета';

  @override
  String get adminRxErrors => 'Грешке при пријему';

  @override
  String get adminBusy => 'Етер заузет';

  @override
  String get adminSent => 'Послато пакета';

  @override
  String get adminSendErrors => 'Грешке при слању';

  @override
  String get adminAirtimeHour => 'Време у етеру, последњи сат';

  @override
  String get adminForwarded => 'Пренето даље';

  @override
  String get adminSkipped => 'Прескочено (други пренели)';

  @override
  String get adminAgain => 'Поново послато по скоку';

  @override
  String get adminDuplicates => 'Дупликати';

  @override
  String get noisyHere =>
      'Позадина је овде гласна; можда нешто у близини омета';

  @override
  String get probeTitle => 'Ко ме чује?';

  @override
  String get probeHint =>
      'Суседи на један скок одговарају колико добро чују овај чвор. Траје до око три минута.';

  @override
  String get probeWaiting => 'Чекам одговоре…';

  @override
  String probeWaitingUntil(String time) {
    return 'Чекам одговоре, готово до $time';
  }

  @override
  String get probeNone => 'Још није питано.';

  @override
  String get probeNobody =>
      'Нико није одговорио. Чвор можда не досеже друге, или суседи имају старији фирмвер.';

  @override
  String probeSummary(int count, int backbones) {
    return 'Чује га $count, од тога магистралних $backbones';
  }

  @override
  String get probeAsk => 'Питај';

  @override
  String get probeAskAgain => 'Питај поново';

  @override
  String probeHearsUs(int rssi, String snr) {
    return 'Чује нас: $rssi dBm, SNR $snr dB';
  }

  @override
  String probeWeHear(int rssi, String snr) {
    return 'Ми чујемо њега: $rssi dBm, SNR $snr dB';
  }

  @override
  String get probeLopsided =>
      'Један смер је много слабији: провери антену или снагу слања';

  @override
  String get linkGood => 'добро';

  @override
  String get linkFair => 'средње';

  @override
  String get linkWeak => 'слабо';

  @override
  String get probeTooltip => 'Ко ме чује?';

  @override
  String nameTakenTitle(String address) {
    return 'Име $address је заузето';
  }

  @override
  String get nameTakenBody =>
      'Други чвор користи ово име, па би поруке залутале. Док не изабереш друго име може да се шаље само СОС.';

  @override
  String nameTakenToldBy(String node) {
    return 'Јавио $node';
  }

  @override
  String nameTakenFreeIn(int hours) {
    return 'Ако тај чвор ћути, име се ослобађа за око $hours h';
  }

  @override
  String get nameTakenRename => 'Промени име';

  @override
  String nameTakenNotification(String address) {
    return 'Име $address користи други чвор';
  }

  @override
  String get staticRoutes => 'Статичке руте';

  @override
  String get staticRoutesHint =>
      'Куда да шаље поруке кад чвор још не зна руту, нпр. све преко магистралног чвора на брду. Научене руте имају предност.';

  @override
  String get noStaticRoutes => 'Нема статичких рута.';

  @override
  String routeVia(String node) {
    return 'преко $node';
  }

  @override
  String get routeEverything => 'Све остало';

  @override
  String routeSubdomain(String sub) {
    return 'Сви у @$sub';
  }

  @override
  String get removeRoute => 'Уклони руту';

  @override
  String get addRoute => 'Додај руту';

  @override
  String staticRoutedCount(int count) {
    return '$count порука послато овим путем од покретања';
  }

  @override
  String get routePatternLabel => 'За';

  @override
  String get routePatternHelp => '* (све), @подмрежа или име@подмрежа';

  @override
  String get routeViaLabel => 'Преко суседа';

  @override
  String get statsStaticRouted => 'Послато статичком рутом';

  @override
  String get statsNameConflicts => 'Обавештено да им је име заузето';

  @override
  String get remoteProbe => 'Ко га чује?';

  @override
  String get remoteHeard => 'Одговори';

  @override
  String get remoteRoutes => 'Руте';

  @override
  String get importantLabel => 'Важно';

  @override
  String get importantOn => 'Важно: укључено (иде испред других порука)';

  @override
  String get importantOff => 'Означи као важно';

  @override
  String get statsRoutesLost => 'Пријављени нестали релеји (послато / чуто)';

  @override
  String get statsPrioritiesCapped => 'Смањен приоритет другим поддоменима';

  @override
  String get statsRoutesBack => 'Руте враћене (јављено / чуто)';

  @override
  String get prioritiesTitle => 'Приоритети порука';

  @override
  String get prioritiesTile => 'Приоритети порука';

  @override
  String get prioritiesTileHint => 'Које поруке овај чвор шаље прве';

  @override
  String prioritiesHint(int important) {
    return 'Већи број иде први. Од $important навише је за важне поруке и СОС.';
  }

  @override
  String get priorityPublic => 'Јавне (svet)';

  @override
  String get priorityChannel => 'Приватни канали';

  @override
  String get priorityDirect => 'Директне поруке';

  @override
  String get priorityAnnounce => 'Објаве чворова';

  @override
  String get priorityGlobalCap => 'Граница за друге подмреже';

  @override
  String get priorityGlobalCapHint =>
      'Као магистрални чвор, овај чвор спушта поруке других подмрежа на ову вредност';

  @override
  String priorityRange(int min, int max) {
    return 'Између $min и $max';
  }

  @override
  String prioritiesCappedCount(int count) {
    return 'До сада спуштено за друге подмреже: $count';
  }

  @override
  String get prioritiesReset => 'Врати подразумеване';

  @override
  String get prioritiesSaved => 'Приоритети су сачувани на чвору';

  @override
  String get prioritiesNeedNewFirmware =>
      'Овај чвор још не може да мења приоритете. Ажурирај га на фирмвер 0.9.0 или новији.';

  @override
  String reachableAgain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порука раније није стигло.',
      few: '$count поруке раније нису стигле.',
      one: '1 порука раније није стигла.',
    );
    return 'Овај чвор је поново доступан. $_temp0';
  }

  @override
  String get resendFailed => 'Пошаљи поново';

  @override
  String get notNow => 'Не сада';

  @override
  String resentCount(int count) {
    return 'Поново послато: $count';
  }

  @override
  String routeBackNotice(String address) {
    return '$address је поново доступан';
  }

  @override
  String get statsFiltered => 'Филтрирано (блокирани / врсте)';

  @override
  String get filterTile => 'Магистрални филтер';

  @override
  String get filterTileHint => 'Шта овај чвор не преноси између поддомена';

  @override
  String get filterTitle => 'Магистрални филтер';

  @override
  String get filterNeedNewFirmware =>
      'За магистрални филтер чвору треба фирмвер 0.10.0 или новији.';

  @override
  String get filterInactive =>
      'Овај чвор је клијент, па чува ова подешавања али их користи тек кад постане магистрални.';

  @override
  String get filterHint =>
      'Поруке унутар твог поддомена и SOS увек пролазе. Ови прекидачи заустављају саобраћај других поддомена кроз овај чвор.';

  @override
  String get filterPublic => 'Заустави јавни канал из других поддомена';

  @override
  String get filterChannels => 'Заустави приватне канале из других поддомена';

  @override
  String get filterTraces => 'Заустави тестове руте из других поддомена';

  @override
  String get filterAnnounces => 'Заустави објаве из других поддомена';

  @override
  String get filterBlockedTitle => 'Блокирани пошиљаоци';

  @override
  String get filterBlockedHint =>
      'Овај чвор неће преносити ништа што они шаљу другим поддоменима или свима.';

  @override
  String get filterPatternLabel => 'Чвор или поддомен';

  @override
  String get filterBadPattern =>
      'Упиши име@поддомен или @поддомен, са a-z, 0-9, _ и -';

  @override
  String get filterAlreadyBlocked => 'Већ је на листи';

  @override
  String filterListFull(int max) {
    return 'Листа је пуна (највише $max)';
  }

  @override
  String filterKept(int senders, int types) {
    return 'Задржано до сада: $senders од блокираних, $types по врсти';
  }

  @override
  String get filterClear => 'Уклони сво филтрирање';

  @override
  String get boardTitle => 'Огласна табла';

  @override
  String get boardTile => 'Огласна табла';

  @override
  String get boardTileHint => 'Објаве које други читају кратким порукама';

  @override
  String get boardNeedNewFirmware =>
      'За огласну таблу чвору треба фирмвер 0.11.0 или новији.';

  @override
  String get boardEnabled => 'Огласна табла на овом чвору';

  @override
  String get boardHint =>
      'Свако може да пошаље овом чвору команду, на пример листа или објави, и чвор одговара.';

  @override
  String get boardLanguage => 'Језик одговора';

  @override
  String get boardKeepPosts => 'Чувај објаве';

  @override
  String get boardKeepUntilFull => 'Док се табла не напуни';

  @override
  String boardKeepDays(int days) {
    return '$days дана';
  }

  @override
  String boardHowTo(String list, String post) {
    return 'Људи шаљу „$list“ за читање и „$post текст“ за објаву.';
  }

  @override
  String boardAnswered(int answered, int refused) {
    return 'Одговорено на $answered команди, задржано $refused преко ограничења.';
  }

  @override
  String boardPosts(int count, int max) {
    return 'Објаве: $count од $max';
  }

  @override
  String get boardEmpty => 'Још нема објава.';

  @override
  String boardPartly(int shown, int count) {
    return 'Приказано $shown од $count објава.';
  }

  @override
  String get boardDelete => 'Обриши објаву';

  @override
  String get boardClear => 'Обриши све објаве';

  @override
  String boardClearConfirm(int count) {
    return 'Обрисати свих $count објава са табле?';
  }

  @override
  String boardAgeMinutes(int n) {
    return 'пре $n мин';
  }

  @override
  String boardAgeHours(int n) {
    return 'пре $n ч';
  }

  @override
  String boardAgeDays(int n) {
    return 'пре $n дана';
  }

  @override
  String get boardBadge => 'огласна табла';

  @override
  String get boardHostedHere => 'Овај чвор има огласну таблу';

  @override
  String get archiveTitle => 'Архива';

  @override
  String get archiveTile => 'Архива јавног канала';

  @override
  String get archiveTileHint => 'Чува јавни канал; свако може да га претражује';

  @override
  String get archiveNeedNewFirmware =>
      'За архиву чвору треба фирмвер 0.12.0 или новији.';

  @override
  String get archiveEnabled => 'Чувај архиву јавног канала';

  @override
  String get archiveHint =>
      'Поруке са јавног канала чувају се у флешу чвора, и свако може да их тражи директном поруком.';

  @override
  String get archiveKeeps => 'Чувај поруке';

  @override
  String get archiveOwnSubdomain => 'Своје подмреже';

  @override
  String get archiveEverything => 'Све што чује';

  @override
  String archiveHowTo(String archive, String find, String from) {
    return 'Људи шаљу „$archive“, „$find речи“ или „$from име“.';
  }

  @override
  String archiveUsage(int count, String used, String max) {
    return '$count порука, $used од $max';
  }

  @override
  String archiveWriteErrors(int count) {
    return '$count порука није могло да се упише у флеш.';
  }

  @override
  String get archiveSearchWords => 'Тражи речи';

  @override
  String get archiveSearchSender => 'Пошиљалац (име или име@подмрежа)';

  @override
  String get archiveBySender => 'Тражи по пошиљаоцу';

  @override
  String archiveFound(int count) {
    return 'Нађено: $count';
  }

  @override
  String get archiveNewest => 'Најновије поруке';

  @override
  String get archiveEmpty => 'Архива је празна.';

  @override
  String get archiveNothingFound => 'Ништа није нађено.';

  @override
  String get archiveOwn => 'послато одавде';

  @override
  String archiveMore(int shown, int total) {
    return 'Учитај још ($shown од $total)';
  }

  @override
  String get archiveClear => 'Обриши целу архиву';

  @override
  String archiveClearConfirm(int count) {
    return 'Обрисати свих $count порука из архиве?';
  }

  @override
  String get archiveBadge => 'архива';

  @override
  String get archiveHostedHere => 'Овај чвор чува архиву јавног канала';

  @override
  String get timeTitle => 'Време чвора';

  @override
  String get timeUnsupported => 'Овај фирмвер нема сат (треба 0.13.0)';

  @override
  String get timeUnknown => 'Чвор још не зна време';

  @override
  String get timeSourcePhone => 'телефон';

  @override
  String get timeSourceMesh => 'мрежа';

  @override
  String get timeSourceManual => 'конзола';

  @override
  String get timeSourceNone => 'непознато';

  @override
  String timeSourceLine(String source, int stratum, int age) {
    return 'Извор: $source · стратум $stratum · подешено пре $age мин';
  }

  @override
  String timeOffBy(int minutes) {
    return '$minutes мин разлике од телефона';
  }

  @override
  String timeCounters(int phone, int mesh, int refused, int answers) {
    return 'Са телефона $phone, из мреже $mesh, одбијено $refused, одговорио $answers';
  }

  @override
  String timeCaughtUp(int minutes) {
    return 'Табла и архива надокнадиле $minutes мин после рестарта';
  }

  @override
  String get timeSetFromPhone => 'Подеси са телефона';

  @override
  String get timeSetDone => 'Време чвора подешено';

  @override
  String timeBadge(int stratum) {
    return 'време (стратум $stratum)';
  }

  @override
  String get quickTile => 'Брзе поруке';

  @override
  String get quickTileHint =>
      'Готови текстови које чвор шаље дугметом, без телефона';

  @override
  String get quickTitle => 'Брзе поруке';

  @override
  String get quickNeedNewFirmware =>
      'За брзе поруке чвор треба да има фирмвер 0.14.0 или новији.';

  @override
  String get quickHint =>
      'На екрану брзе поруке на чвору кратак притисак дугмета показује следећи текст, а дуг притисак га шаље свима. Екран пише латиницом без квачица, па Ђорђе пише као Djordje.';

  @override
  String quickTextLabel(int number) {
    return 'Текст $number';
  }

  @override
  String quickBytesLeft(int count) {
    return 'Још $count бајтова';
  }

  @override
  String quickTooLong(int max) {
    return 'Највише $max бајтова (ћирилично слово заузима два)';
  }

  @override
  String get quickEmpty => 'Упиши нешто или уклони овај текст';

  @override
  String get quickLineBreak => 'Само један ред, без табулатора';

  @override
  String get quickMoveUp => 'Помери горе';

  @override
  String get quickRemove => 'Уклони';

  @override
  String get quickAdd => 'Додај текст';

  @override
  String quickFull(int max) {
    return 'Највише $max текстова';
  }

  @override
  String get quickReset => 'Врати текстове чвора';

  @override
  String get quickSaved => 'Брзе поруке су сачуване на чвору';

  @override
  String get waypointNoName => 'Тачка мора да има име';

  @override
  String waypointNameTooLong(int max) {
    return 'Име је дуже од $max бајтова';
  }

  @override
  String get waypointSemicolon => 'Име не сме да садржи ;';

  @override
  String waypointNoteTooLong(int max) {
    return 'Белешка је дужа од $max бајтова';
  }

  @override
  String get waypointControlCharacter =>
      'Нови редови и табулатори нису дозвољени';

  @override
  String get waypointBadPosition => 'Ово није исправан положај';

  @override
  String get waypointNewTitle => 'Подели ово место';

  @override
  String get waypointMoveTitle => 'Помери тачку овде';

  @override
  String get waypointName => 'Име';

  @override
  String get waypointNote => 'Белешка (није обавезна)';

  @override
  String waypointBytesLeft(int left) {
    return 'Остало још $left бајтова';
  }

  @override
  String get waypointOnlyOneNode => 'Само једном чвору';

  @override
  String get waypointOnlyOneNodeHint => 'Добија је само тај чвор';

  @override
  String get waypointToEveryone => 'Види је свако на svet';

  @override
  String get waypointTo => 'Адреса';

  @override
  String get waypointBadAddress => 'Унеси име@поддомен';

  @override
  String get waypointShare => 'Подели';

  @override
  String get waypointMove => 'Помери';

  @override
  String get waypointDelete => 'Обриши';

  @override
  String get waypointShared => 'Тачка је послата';

  @override
  String get waypointDeleted => 'Тачка је обрисана';

  @override
  String get waypointMoveHint => 'Дуго притисни на мапи где треба да буде';

  @override
  String get waypointAddHint => 'Дуго притисни на мапи да поделиш место';

  @override
  String waypointsTitle(int count) {
    return 'Тачке ($count)';
  }

  @override
  String get waypointByYou => 'Поделио си ти';

  @override
  String waypointBy(String author) {
    return 'Поделио $author';
  }

  @override
  String waypointSentDirect(String address) {
    return 'Послата само за $address';
  }

  @override
  String waypointSentChannel(String name) {
    return 'Послата на канал $name';
  }

  @override
  String get waypointSentSvet => 'Послата на svet';

  @override
  String waypointUntil(String date) {
    return 'Видљива до $date';
  }

  @override
  String waypointNoticeTitle(String author) {
    return 'Нова тачка од $author';
  }

  @override
  String neighboursNone(String address) {
    return '$address не чује директно ниједан чвор';
  }

  @override
  String neighboursOf(String address) {
    return 'Чворови које $address чује директно';
  }

  @override
  String neighbourSignal(String snr, int rssi, int minutes) {
    return 'SNR $snr dB · $rssi dBm · пре $minutes мин';
  }

  @override
  String get neighboursAsk => 'Питај кога чује';

  @override
  String neighboursAsked(String address) {
    return 'Питао сам $address; одговор ће бити овде и као линије на мапи';
  }

  @override
  String get neighbourInfoTile => 'Реци другима кога овај чвор чује';

  @override
  String neighbourInfoTileHint(int count, int answered, int refused) {
    return 'Директно чује $count чворова · одговорио $answered, одбио $refused';
  }

  @override
  String get packetLogTile => 'Дневник пакета';

  @override
  String get packetLogTileHint => 'Шта је чвор чуо, послао и одбацио';

  @override
  String get packetLogTitle => 'Дневник пакета';

  @override
  String get packetLogUnsupported =>
      'Фирмвер овог чвора нема дневник пакета (треба 0.16.0).';

  @override
  String get packetLogOn => 'Води дневник';

  @override
  String packetLogOnHint(int capacity) {
    return 'Последњих $capacity пакета, у меморији чвора до рестарта';
  }

  @override
  String packetLogCounters(int received, int sent, int dropped) {
    return 'Примљено $received · послато $sent · одбачено $dropped';
  }

  @override
  String packetLogLost(int count) {
    return '$count уноса је преписано пре него што их је телефон прочитао';
  }

  @override
  String get packetLogAll => 'Сви';

  @override
  String get packetLogReceived => 'Примљени';

  @override
  String get packetLogSent => 'Послати';

  @override
  String get packetLogDropped => 'Одбачени';

  @override
  String get packetLogHideControl => 'Сакриј ACK и контролне';

  @override
  String get packetLogEmpty => 'Још ништа није забележено';

  @override
  String get packetLogPause => 'Паузирај';

  @override
  String get packetLogResume => 'Настави';

  @override
  String get packetLogClear => 'Обриши дневник';

  @override
  String get packetLogClearConfirm =>
      'Да обришем дневник пакета на чвору? Бројачи остају.';

  @override
  String packetLogHops(int hops, int max) {
    return 'скок $hops/$max';
  }

  @override
  String packetLogPart(int part) {
    return 'део $part';
  }

  @override
  String packetLogAgeSeconds(int n) {
    return 'пре $n s';
  }

  @override
  String packetLogAgeMinutes(int n) {
    return 'пре $n min';
  }

  @override
  String packetLogAgeHours(int n) {
    return 'пре $n h';
  }

  @override
  String get packetLogDropDuplicate => 'дупликат';

  @override
  String get packetLogDropOwnEcho => 'сопствени одјек';

  @override
  String get packetLogDropInvalid => 'неисправан';

  @override
  String get packetLogDropBlocked => 'блокиран пошиљалац';

  @override
  String get packetLogDropFiltered => 'филтриран';

  @override
  String get packetLogDropQueueFull => 'пун ред';

  @override
  String get packetLogDropSendFailed => 'није послат';
}
