// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get aboutApp => 'О приложении';

  @override
  String get aboutLegalese =>
      'Сервис поиска специалистов для дома в Казахстане.';

  @override
  String get aboutMe => 'О себе';

  @override
  String get aboutMeHint => 'Коротко: опыт, специализация, подход к работе';

  @override
  String get aboutService => 'Об услуге';

  @override
  String get accept => 'Принять';

  @override
  String get acceptOrder => 'Принять заказ';

  @override
  String get acceptingOrders => 'Принимает заказы';

  @override
  String get acceptingOrdersOff =>
      'Вы временно скрыты из поиска по доступности';

  @override
  String get acceptingOrdersOn => 'Клиенты могут отправлять заявки';

  @override
  String get acceptingOrdersToggle => 'Принимаю заказы';

  @override
  String get account => 'Аккаунт';

  @override
  String get add => 'Добавить';

  @override
  String get addCard => 'Добавить карту';

  @override
  String get addEquipment => 'Добавить технику';

  @override
  String get addFirstService => 'Добавить первую услугу';

  @override
  String get addService => 'Добавить услугу';

  @override
  String get address => 'Адрес';

  @override
  String get addressLandmark => 'Адрес или ориентир (необязательно)';

  @override
  String get addressLandmarkHint => 'Например: ул. Абая, 10';

  @override
  String get addressNotSpecified => 'Адрес не указан';

  @override
  String get aiAsk => 'Спросить AI';

  @override
  String get aiAskNew => 'Спросить';

  @override
  String get aiAssistant => 'AI-помощник';

  @override
  String get aiChatsTitle => 'AI-помощник';

  @override
  String get aiEntrySubtitle =>
      'Опишите проблему или пришлите фото. AI подскажет услугу и примерную цену.';

  @override
  String get aiEntryTitle => 'Не знаете, кого позвать?';

  @override
  String get aiExample1 => 'Течёт кран на кухне, что делать?';

  @override
  String get aiExample2 => 'Сколько стоит генеральная уборка двушки?';

  @override
  String get aiExample3 => 'Кондиционер плохо охлаждает';

  @override
  String get aiHistoryEmpty =>
      'Опишите проблему или пришлите фото: AI определит, что сломалось, примерную цену и подберёт мастера.';

  @override
  String get aiPhotoHint =>
      'Сфотографируйте поломку, AI подскажет, кого вызвать';

  @override
  String get aiPhotoNew => 'По фото';

  @override
  String get aiThinking => 'Думаю…';

  @override
  String get aiTryAsking => 'Например';

  @override
  String get aiUnavailable =>
      'AI-помощник сейчас недоступен. Попробуйте позже или выберите услугу в каталоге.';

  @override
  String get allCategories => 'Все категории';

  @override
  String get allOrders => 'Все заказы';

  @override
  String get allServicesAdded => 'Все доступные услуги уже добавлены.';

  @override
  String get amountDue => 'Сумма к оплате';

  @override
  String get analysisResult => 'Результат анализа';

  @override
  String get analyze => 'Анализировать';

  @override
  String get appTitle => 'Qolqanat';

  @override
  String get approxPrice => 'Примерная цена';

  @override
  String get areaSqm => 'Площадь (м²)';

  @override
  String get areaSqmComma => 'Площадь, м²';

  @override
  String areaValue(String area) {
    return '$area м²';
  }

  @override
  String get available => 'Свободен';

  @override
  String get back => 'Назад';

  @override
  String get bankOther => 'Другой банк';

  @override
  String get basedOnOffers => 'Основано на предложениях';

  @override
  String get basedOnOrders => 'Основано на заказах';

  @override
  String get basics => 'Основное';

  @override
  String get basicsHint => 'Это увидят клиенты в вашем профиле.';

  @override
  String get bookNow => 'Заказать';

  @override
  String get brandModel => 'Бренд/модель';

  @override
  String builtYear(String year) {
    return 'Год постройки: $year';
  }

  @override
  String get calculate => 'Рассчитать';

  @override
  String get call => 'Позвонить';

  @override
  String callConfirmTitle(String name) {
    return 'Позвонить: $name?';
  }

  @override
  String get callFailed => 'Не удалось открыть звонок';

  @override
  String get camera => 'Камера';

  @override
  String get cancel => 'Отмена';

  @override
  String get cancelAction => 'Отменить';

  @override
  String get cancelOrder => 'Отменить заказ';

  @override
  String get cancelOrderConfirm => 'Отменить заказ?';

  @override
  String get cancelReason => 'Причина отмены';

  @override
  String get cardAdded => 'Карта добавлена';

  @override
  String get cardDefault => 'Основная';

  @override
  String get cardDelete => 'Удалить карту';

  @override
  String get cardDeleteConfirm => 'Удалить эту карту?';

  @override
  String cardExpires(String date) {
    return 'до $date';
  }

  @override
  String get cardExpiry => 'Срок действия (ММ/ГГ)';

  @override
  String get cardExpiryInvalid => 'Проверьте срок действия';

  @override
  String get cardMakeDefault => 'Сделать основной';

  @override
  String get cardNumber => 'Номер карты';

  @override
  String get cardNumberInvalid => 'Проверьте номер карты';

  @override
  String get cardsEmpty => 'Карт пока нет';

  @override
  String get cardsEmptyHint =>
      'Добавьте карту, чтобы оплачивать заказы в приложении.';

  @override
  String get cardsTestBanner =>
      'Тестовый режим. Деньги не списываются. Номер карты не покидает телефон: сохраняются только банк и последние 4 цифры.';

  @override
  String get categories => 'Категории';

  @override
  String categoriesLoadError(String error) {
    return 'Не удалось загрузить категории: $error';
  }

  @override
  String get categoriesNotFound => 'Категории не найдены';

  @override
  String get category => 'Категория';

  @override
  String categoryLabel(String name) {
    return 'Категория: $name';
  }

  @override
  String get changeLocation => 'Изменить город или адрес';

  @override
  String get chat => 'Чат';

  @override
  String get chatEmptySubtitle => 'Напишите первое сообщение.';

  @override
  String get chatEmptyTitle => 'Пока нет сообщений';

  @override
  String get chatUnavailable => 'Чат пока недоступен';

  @override
  String get chooseBank => 'Ваш банк';

  @override
  String get chooseBankError => 'Выберите банк';

  @override
  String get chooseCard => 'Выберите карту';

  @override
  String get choosePhotoFirst => 'Сначала выберите фото';

  @override
  String get choosePro => 'Выбрать специалиста';

  @override
  String get chooseService => 'Выберите услугу';

  @override
  String get cityAlmaty => 'Алматы';

  @override
  String get cityAstana => 'Астана';

  @override
  String get cityKyzylorda => 'Кызылорда';

  @override
  String get cityNotSpecified => 'Город не указан';

  @override
  String get citySheetHint =>
      'Покажем специалистов, которые работают в этом городе.';

  @override
  String get comment => 'Комментарий';

  @override
  String get commentOptional => 'Комментарий (необязательно)';

  @override
  String get completeOrder => 'Завершить заказ';

  @override
  String get confidence => 'Уверенность';

  @override
  String get configure => 'Настроить';

  @override
  String get confirmOrder => 'Подтвердить заказ';

  @override
  String get continueAsGuest => 'Продолжить без входа';

  @override
  String get continueWithGoogle => 'Войти через Google';

  @override
  String get conversationsEmpty => 'Сообщений пока нет';

  @override
  String get copyNumber => 'Скопировать номер';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String customerLabel(String name) {
    return 'Клиент: $name';
  }

  @override
  String get customerOrders => 'Заказы клиентов';

  @override
  String get dashboardAccepting => 'Вы принимаете заказы';

  @override
  String get dashboardAcceptingHint => 'Клиенты могут отправлять вам заявки.';

  @override
  String get dashboardActive => 'Активные';

  @override
  String get dashboardCompleted => 'Завершено';

  @override
  String get dashboardNew => 'Новые';

  @override
  String get dashboardNewRequests => 'Новые заявки';

  @override
  String get dashboardNoRequests =>
      'Новых заявок пока нет. Когда клиент оформит заказ, он появится здесь.';

  @override
  String get dashboardNotAccepting => 'Приём заказов выключен';

  @override
  String get dashboardNotAcceptingHint =>
      'Включите доступность в профиле, когда будете готовы.';

  @override
  String get dashboardSubtitle => 'Здесь — только то, что важно прямо сейчас.';

  @override
  String get date => 'Дата';

  @override
  String get decline => 'Отклонить';

  @override
  String get declineRequestConfirm => 'Отклонить заявку?';

  @override
  String get declineRequestHint => 'Клиент увидит, что заказ отменён.';

  @override
  String get declinedByProvider => 'Отклонено специалистом';

  @override
  String get defaultAddress => 'Адрес по умолчанию';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountBody =>
      'Профиль, адреса, история AI и уведомления будут удалены, профиль специалиста скрыт. Заказы и переписка останутся у второй стороны без вашего имени и телефона. Отменить это нельзя.';

  @override
  String get deleteAccountBodyCustomer =>
      'Профиль, адреса, история AI и уведомления будут удалены. Заказы и переписка останутся у специалистов без вашего имени и телефона. Отменить это нельзя.';

  @override
  String get deleteAccountConfirm =>
      'Я понимаю, что аккаунт нельзя будет восстановить';

  @override
  String get deleteAccountDone => 'Аккаунт удалён';

  @override
  String get deleteAccountPassword => 'Введите пароль для подтверждения';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт навсегда?';

  @override
  String get deleteAccountWrongPassword => 'Неверный пароль';

  @override
  String get deleteOfferConfirm => 'Удалить предложение?';

  @override
  String get deleteOfferHint =>
      'Предложение нельзя удалить, пока по нему есть активный заказ.';

  @override
  String get deletePhoto => 'Удалить фото';

  @override
  String get demoLabel => 'Демо';

  @override
  String get describeProblemHint => 'Опишите проблему...';

  @override
  String get description => 'Описание';

  @override
  String get descriptionOptional => 'Описание (необязательно)';

  @override
  String get detectedObject => 'Объект';

  @override
  String get displayName => 'Имя или название';

  @override
  String dueDate(String date) {
    return 'Срок: $date';
  }

  @override
  String get edit => 'Изменить';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get emailLabel => 'Email';

  @override
  String get emergencyWarning =>
      '⚠️ Возможна аварийная ситуация. Если есть опасность — обратитесь в аварийную службу.';

  @override
  String get equipment => 'Техника';

  @override
  String get equipmentAndWarranty => 'Техника и гарантии';

  @override
  String equipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count техники',
      one: '$count техника',
    );
    return '$_temp0';
  }

  @override
  String get equipmentNameHint => 'Название (напр. Кондиционер)';

  @override
  String get errorConnection =>
      'Нет связи с сервером. Проверьте подключение к интернету.';

  @override
  String get errorGeneric => 'Не удалось выполнить запрос. Попробуйте ещё раз.';

  @override
  String get errorGoogleFailed =>
      'Не удалось войти через Google. Попробуйте ещё раз.';

  @override
  String get errorGoogleNoToken => 'Google не вернул токен входа.';

  @override
  String get errorGoogleNotConfigured =>
      'Вход через Google не настроен в этой сборке.';

  @override
  String get errorNoTokens => 'Сервер не вернул токены авторизации.';

  @override
  String errorPrefixed(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get errorServer => 'Ошибка сервера. Попробуйте чуть позже.';

  @override
  String get errorSessionExpired => 'Сессия завершена. Войдите снова.';

  @override
  String get errorTimeout =>
      'Сервер отвечает слишком долго. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get errorUnauthorized => 'Неверный email или пароль.';

  @override
  String get estimateDisclaimer =>
      'Это предварительная оценка, не оферта и не финальная цена.';

  @override
  String get exactAddress => 'Точный адрес';

  @override
  String get experienceYearsLabel => 'Опыт (лет)';

  @override
  String get extraCosts => 'Доп. расходы';

  @override
  String get factors => 'Факторы:';

  @override
  String get filterAccepted => 'Подтверждены';

  @override
  String get filterAll => 'Все';

  @override
  String get filterCancelled => 'Отменены';

  @override
  String get filterCompleted => 'Завершены';

  @override
  String get filterInProgress => 'В работе';

  @override
  String get filterPending => 'Ожидают';

  @override
  String get findNearestHint =>
      'Определите, где вы, чтобы найти ближайшего специалиста';

  @override
  String get findOtherPros => 'Найти специалиста';

  @override
  String get findService => 'Найти услугу';

  @override
  String get findServiceInCategory => 'Найти услугу этой категории';

  @override
  String get firstName => 'Имя';

  @override
  String get fromLabel => 'от';

  @override
  String get gallery => 'Галерея';

  @override
  String get greetDay => 'Добрый день';

  @override
  String get greetEvening => 'Добрый вечер';

  @override
  String get greetMorning => 'Доброе утро';

  @override
  String get guestBecomeProvider => 'Я специалист: предложить услуги';

  @override
  String get guestChatsMessage =>
      'Чат со специалистом открывается, когда вы оформляете заказ.';

  @override
  String get guestChatsTitle => 'Переписка доступна после входа';

  @override
  String get guestOrdersMessage =>
      'Чтобы оформить заказ и следить за его статусом, нужен аккаунт. Смотреть специалистов можно и без него.';

  @override
  String get guestOrdersTitle => 'Заказы появятся после входа';

  @override
  String get guestProfileMessage =>
      'Войдите, чтобы заказывать услуги, переписываться со специалистами и оставлять отзывы.';

  @override
  String get guestProfileTitle => 'Вы смотрите как гость';

  @override
  String get haveAccount => 'Уже есть аккаунт? ';

  @override
  String get helloFallback => 'специалист';

  @override
  String helloName(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get heroTitle => 'Что нужно сделать дома?';

  @override
  String get homeHeadline => 'Домашние услуги\nв одном месте';

  @override
  String get homeSearchHint => 'Найти услугу или специалиста';

  @override
  String get homeServicesPro => 'Специалист по дому';

  @override
  String get homeSubheadline =>
      'Сравните специалистов по цене, отзывам и опыту.';

  @override
  String get hoursOptional => 'Оценка часов (необязательно)';

  @override
  String get howItWorks => 'Как это работает';

  @override
  String kmFromYou(String km) {
    return '$km км от вас';
  }

  @override
  String get labor => 'Работа';

  @override
  String get lastName => 'Фамилия';

  @override
  String get leaveReview => 'Оставить отзыв';

  @override
  String get locationDetect => 'Определить моё местоположение';

  @override
  String get locationDetectShort => 'Определить';

  @override
  String get locationDetecting => 'Определяем...';

  @override
  String get locationErrorDenied =>
      'Доступ к геолокации не предоставлен. Можно искать по городу.';

  @override
  String get locationErrorDeniedForever =>
      'Доступ к геолокации запрещён в настройках телефона. Разрешите его там или ищите по городу.';

  @override
  String get locationErrorFailed =>
      'Не удалось определить местоположение. Попробуйте ещё раз или ищите по городу.';

  @override
  String get locationErrorServiceDisabled =>
      'Геолокация выключена на устройстве. Включите её или выберите город.';

  @override
  String get locationFound => 'Местоположение определено';

  @override
  String get locationMine => 'Моё местоположение';

  @override
  String get locationPickedPoint => 'Выбранная точка';

  @override
  String get locationPreciseHint =>
      'Определите местоположение, чтобы видеть специалистов по расстоянию. Без этого покажем всех специалистов выбранного города.';

  @override
  String get locationPreciseTitle => 'Искать рядом со мной';

  @override
  String get locationReset => 'Сбросить';

  @override
  String get locationScreenTitle => 'Город и адрес';

  @override
  String get loginSubtitle =>
      'Войдите, чтобы оформлять заказы и переписываться со специалистами.';

  @override
  String get loginSubtitleForAction =>
      'Чтобы продолжить, войдите или создайте аккаунт. После входа вернём вас обратно.';

  @override
  String get loginTitle => 'Вход в аккаунт';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutConfirm => 'Выйти из аккаунта?';

  @override
  String get maintenance => 'Обслуживание';

  @override
  String get maintenanceHistory => 'История обслуживания';

  @override
  String get maintenanceRecord => 'Запись обслуживания';

  @override
  String get maintenanceWorkHint => 'Работа (напр. Чистка кондиционера)';

  @override
  String get mapHint =>
      'Выберите специалиста в списке ниже, чтобы открыть профиль.';

  @override
  String mapLoadError(String error) {
    return 'Не удалось загрузить карту: $error';
  }

  @override
  String get mapLoading => 'Загружаем карту...';

  @override
  String get mapSdkMissing =>
      'Карта 2GIS не настроена в этой сборке. Список специалистов работает.';

  @override
  String get mapSearchHint => 'Поиск специалиста...';

  @override
  String get mapTitle => 'Карта специалистов';

  @override
  String get mapUnavailable => 'Карта временно недоступна';

  @override
  String get markAllRead => 'Прочитать все';

  @override
  String get matchingPros => 'Подходящие специалисты';

  @override
  String get matchingProsColon => 'Подходящие специалисты:';

  @override
  String get materials => 'Материалы';

  @override
  String get messageHint => 'Сообщение...';

  @override
  String get messages => 'Сообщения';

  @override
  String get myCards => 'Мои карты';

  @override
  String get myOrders => 'Мои заказы';

  @override
  String get mySavedAddresses => 'Мои адреса';

  @override
  String get navChats => 'Чаты';

  @override
  String get navHome => 'Главная';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navWorkspace => 'Кабинет';

  @override
  String get nearestOpen => 'Открыть профиль';

  @override
  String get nearestPro => 'Ближайший специалист';

  @override
  String get needsInspection => 'Нужен осмотр';

  @override
  String get newPro => 'Новый специалист';

  @override
  String get newProperty => 'Новый объект';

  @override
  String get no => 'Нет';

  @override
  String get noAccount => 'Нет аккаунта? ';

  @override
  String get noProperties => 'Нет объектов';

  @override
  String get noPropertiesHint =>
      'Добавьте квартиру или дом, чтобы вести паспорт жилья, технику и напоминания.';

  @override
  String get noRatingYet => '—';

  @override
  String get noReviews => 'Нет отзывов';

  @override
  String get notSpecifiedF => 'Не указана';

  @override
  String get notSpecifiedM => 'Не указан';

  @override
  String get nothingFound => 'Ничего не нашлось';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsEmpty => 'Уведомлений пока нет';

  @override
  String get notificationsEmptySubtitle =>
      'Здесь будут новости по заказам и сообщениям.';

  @override
  String get offerDescription => 'Описание предложения';

  @override
  String get onboardText1 =>
      'Уборка, сантехника, электрика, ремонт техники и другое.';

  @override
  String get onboardTitle1 => 'Мастера для дома в вашем городе';

  @override
  String get open => 'Открыть';

  @override
  String get openInMap => 'Открыть на карте';

  @override
  String get orContinue => 'или';

  @override
  String get orderAddressHint => 'Город, улица, дом, квартира';

  @override
  String get orderAddressLabel => 'Адрес заказа';

  @override
  String get orderAddressRequired => 'Укажите адрес';

  @override
  String get orderAfterConfirm =>
      'После подтверждения заказ появится в разделе «Мои заказы».';

  @override
  String get orderApartment => 'Квартира, подъезд, этаж';

  @override
  String get orderCheckout => 'Оформление заказа';

  @override
  String get orderComment => 'Комментарий к заказу';

  @override
  String get orderCommentHint =>
      'Опишите задачу: что нужно сделать и когда удобно';

  @override
  String get orderCreated => 'Заказ создан';

  @override
  String orderNumber(int id) {
    return 'Заказ №$id';
  }

  @override
  String get orderPointWhy => 'Специалист увидит точное место на карте';

  @override
  String get orderService => 'Заказать услугу';

  @override
  String get orderStatusUpdated => 'Статус заказа обновлён';

  @override
  String ordersDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заказа',
      many: '$count заказов',
      few: '$count заказа',
      one: '$count заказ',
      zero: 'нет заказов',
    );
    return '$_temp0';
  }

  @override
  String get ordersEmpty => 'Заказов пока нет';

  @override
  String get ordersEmptyCustomer => 'Выберите услугу и оформите первый заказ.';

  @override
  String get ordersEmptyProvider =>
      'Когда клиент оформит заказ, он появится здесь.';

  @override
  String get password => 'Пароль';

  @override
  String get passwordRepeat => 'Повторите пароль';

  @override
  String get payByCardNotice =>
      'Это тестовая оплата: настоящий платёжный сервис ещё не подключён, и деньги с карты не списываются.';

  @override
  String get payByCardTest => 'Картой (тестовый режим)';

  @override
  String get payByCardTestHint =>
      'Проверка оплаты в приложении, деньги не списываются';

  @override
  String get payConfirmMethod => 'Подтвердить способ оплаты';

  @override
  String get payDirect => 'Специалисту напрямую';

  @override
  String get payDirectChosen => 'Оплата специалисту напрямую';

  @override
  String get payDirectChosenHint =>
      'Рассчитайтесь, когда работа будет выполнена.';

  @override
  String get payDirectHint => 'Наличными или переводом после работы';

  @override
  String get payDirectNotice =>
      'Оплата передаётся специалисту напрямую, когда работа выполнена и вы всё проверили. Qolqanat не списывает деньги с карты.';

  @override
  String get payOnline => 'Картой в приложении';

  @override
  String get payOnlineSoon => 'Скоро появится';

  @override
  String get payPaid => 'Оплачено';

  @override
  String get payTest => 'Оплатить (тест)';

  @override
  String get payment => 'Оплата';

  @override
  String get paymentAwaiting => 'Ожидает оплаты';

  @override
  String get paymentCash => 'Наличными специалисту';

  @override
  String get paymentCashHint => 'Оплата при выполнении';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get paymentMethodSaved => 'Способ оплаты сохранён';

  @override
  String get paymentPaidTest => 'Оплачено (тест)';

  @override
  String get paymentPayTest => 'Оплатить тестово';

  @override
  String get paymentSaveMethod => 'Сохранить способ оплаты';

  @override
  String get paymentTestCard => 'Тестовая карта';

  @override
  String get paymentTestCardHint => 'Симуляция успешной оплаты';

  @override
  String get paymentTestDone => 'Тестовая оплата выполнена';

  @override
  String get paymentTestNotice =>
      'Это тестовый платёжный модуль. Реальные банковские карты не принимаются и средства не списываются.';

  @override
  String get perHour => 'за час';

  @override
  String get perHourTitle => 'За час';

  @override
  String get perService => 'за услугу';

  @override
  String get perServiceTitle => 'За услугу';

  @override
  String get perSquareMeter => 'за м²';

  @override
  String get perSquareMeterTitle => 'За м²';

  @override
  String get phone => 'Телефон';

  @override
  String get phoneCopied => 'Номер скопирован';

  @override
  String get photo => 'Фото';

  @override
  String get photoAfter => 'После';

  @override
  String get photoAnalysis => 'Фото-анализ';

  @override
  String get photoBefore => 'До';

  @override
  String get photoMessage => 'Фото проблемы';

  @override
  String get photoProblemAnalysis => 'Фото-анализ проблемы';

  @override
  String get photosOptional => 'Фото (необязательно)';

  @override
  String get pickOnMap => 'Указать точку на карте';

  @override
  String get pickOnMapHint =>
      'Двигайте карту, чтобы метка встала на ваш адрес.';

  @override
  String get pickThisPoint => 'Выбрать эту точку';

  @override
  String get pointOnMapChange => 'Нажмите, чтобы изменить';

  @override
  String get pointOnMapSet => 'Точка на карте выбрана';

  @override
  String get pointOnMapWhy => 'Без точки вас не будет видно на карте';

  @override
  String get popularServices => 'Популярные услуги';

  @override
  String get portfolio => 'Портфолио';

  @override
  String get portfolioEmpty => 'Фотографий пока нет.';

  @override
  String get portfolioHint => 'Добавьте фотографии выполненных работ.';

  @override
  String get portfolioLimit => 'В портфолио можно добавить до 12 фотографий.';

  @override
  String get possibleCauses => 'Возможные причины:';

  @override
  String get possibleProblem => 'Возможная проблема';

  @override
  String get preferences => 'Настройки';

  @override
  String get preliminaryEstimate => 'Предварительная оценка';

  @override
  String get price => 'Стоимость';

  @override
  String get priceByAgreement => 'По договорённости';

  @override
  String get priceByPhoto => 'Узнать примерную цену по фото';

  @override
  String get priceByPhotoHint =>
      'Сфотографируйте проблему: AI определит работу, а цену посчитаем по ценам мастеров';

  @override
  String get priceCalculating => 'Считаем цену по ценам мастеров…';

  @override
  String get priceEstimate => 'Оценка стоимости';

  @override
  String get priceEstimateIntro =>
      'Предварительная оценка на основе данных маркетплейса и параметров задачи. Не является публичной офертой.';

  @override
  String get priceFixed => 'Фиксированная цена';

  @override
  String priceFrom(String price) {
    return 'от $price';
  }

  @override
  String get priceNegotiable => 'Цена договорная';

  @override
  String get priceOnRequest => 'Цена по запросу';

  @override
  String get priceTenge => 'Цена (₸)';

  @override
  String get priceUnit => 'Единица';

  @override
  String get proBannerAction => 'Стать специалистом';

  @override
  String get proBannerSubtitle =>
      'Получайте заказы от клиентов в своём городе.';

  @override
  String get proBannerTitle => 'Вы мастер?';

  @override
  String get proChatsTitle => 'Чаты со специалистами';

  @override
  String get profileAndServices => 'Профиль и услуги';

  @override
  String get profileAndServicesHint => 'Обновите описание, цены и доступность.';

  @override
  String get profileAppMode => 'Режим приложения';

  @override
  String get profileBecomeProvider => 'Стать специалистом';

  @override
  String get profileMyHome => 'Мой дом';

  @override
  String get profilePersonalData => 'Личные данные';

  @override
  String get profileProviderProfile => 'Профиль специалиста';

  @override
  String get profileSaved => 'Профиль сохранён';

  @override
  String get profileSwitchToCustomer => 'Перейти в режим клиента';

  @override
  String get promoBadge => 'Для дома';

  @override
  String get promoTitle => 'Чистота и комфорт\nбез лишних забот';

  @override
  String get property => 'Объект';

  @override
  String get propertyNameHint => 'Название (напр. Моя квартира)';

  @override
  String prosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count специалиста',
      many: '$count специалистов',
      few: '$count специалиста',
      one: '$count специалист',
      zero: 'нет специалистов',
    );
    return '$_temp0';
  }

  @override
  String get prosEmptyCategory =>
      'В вашем городе пока нет специалистов в этой категории.';

  @override
  String get prosEmptyCityHint =>
      'В этом городе пока мало специалистов. Попробуйте другой город или зайдите позже.';

  @override
  String get prosEmptyNearbyHint =>
      'Попробуйте увеличить радиус или изменить адрес.';

  @override
  String get prosEmptyService =>
      'В вашем городе пока нет специалистов, которые оказывают эту услугу.';

  @override
  String get prosEmptyTitle => 'Специалисты не найдены';

  @override
  String get prosForService => 'Специалисты для этой услуги';

  @override
  String get prosInCategory => 'Специалисты в этой категории';

  @override
  String get prosInCity => 'Специалисты в вашем городе';

  @override
  String get prosNearby => 'Специалисты рядом';

  @override
  String providerLabel(String name) {
    return 'Специалист: $name';
  }

  @override
  String get providerNoServices => 'Специалист пока не добавил услуги.';

  @override
  String get providerServicesEmpty =>
      'Услуг пока нет. Добавьте первую услугу — это главный шаг, чтобы получать заказы.';

  @override
  String get qolqanatPro => 'Специалист Qolqanat';

  @override
  String get quantity => 'Кол-во';

  @override
  String radiusKm(int km) {
    return '$km км';
  }

  @override
  String get rate1 => 'Плохо';

  @override
  String get rate2 => 'Так себе';

  @override
  String get rate3 => 'Нормально';

  @override
  String get rate4 => 'Хорошо';

  @override
  String get rate5 => 'Отлично';

  @override
  String ratingOutOf5(int rating) {
    return '$rating из 5';
  }

  @override
  String get reasonOptional => 'Причина (необязательно)';

  @override
  String get record => 'Запись';

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get register => 'Зарегистрироваться';

  @override
  String get registerIWant => 'Я хочу:';

  @override
  String get registerRoleCustomer => 'Заказывать услуги';

  @override
  String get registerRoleProvider => 'Предлагать услуги';

  @override
  String get registerSubtitle =>
      'Выберите роль: заказывать услуги или принимать заказы.';

  @override
  String get registerTitle => 'Создайте аккаунт Qolqanat';

  @override
  String get registration => 'Регистрация';

  @override
  String get reminder => 'Напоминание';

  @override
  String remindersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count напоминания',
      many: '$count напоминаний',
      few: '$count напоминания',
      one: '$count напоминание',
    );
    return '$_temp0';
  }

  @override
  String get requestHint =>
      'Опишите задачу. Специалист ответит в чате, уточнит детали и подтвердит заказ.';

  @override
  String get requestSent => 'Заявка отправлена';

  @override
  String get requestTitle => 'Заявка специалисту';

  @override
  String get retry => 'Повторить';

  @override
  String get reviewCommentHint => 'Что понравилось или что можно улучшить?';

  @override
  String get reviewHelpsOthers =>
      'Ваша оценка поможет другим клиентам выбрать специалиста.';

  @override
  String get reviewHowWasIt => 'Как прошёл заказ?';

  @override
  String get reviewNeedsOrderBody =>
      'Отзыв можно оставить, когда этот специалист выполнит ваш заказ. Так все отзывы в приложении настоящие.';

  @override
  String get reviewNeedsOrderTitle => 'Отзыв после заказа';

  @override
  String get reviewPhotosHint =>
      'Покажите, как было и как стало. Так другим проще выбрать мастера';

  @override
  String get reviewPhotosTitle => 'Фото до и после';

  @override
  String get reviewSignInFirst => 'Войдите, чтобы оставить отзыв';

  @override
  String get reviewSubmit => 'Отправить отзыв';

  @override
  String get reviewThanks => 'Спасибо за отзыв!';

  @override
  String get reviews => 'Отзывы';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзыва',
      many: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
      zero: 'нет отзывов',
    );
    return '$_temp0';
  }

  @override
  String get reviewsEmpty => 'Пока нет отзывов.';

  @override
  String get reviewsLoadError => 'Не удалось загрузить отзывы.';

  @override
  String get roleCustomer => 'Клиент';

  @override
  String get roleProvider => 'Специалист';

  @override
  String roomsValue(String rooms) {
    return '$rooms комн.';
  }

  @override
  String get safeActions => 'Безопасные действия:';

  @override
  String get safeFirstActions => 'Безопасные первые действия:';

  @override
  String get save => 'Сохранить';

  @override
  String get searchByPhoto => 'Найти по фото';

  @override
  String get searchRadius => 'Радиус поиска';

  @override
  String get searchServiceHint => 'Найти услугу';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get seeAll => 'Все';

  @override
  String get selectService => 'Выберите услугу';

  @override
  String get send => 'Отправить';

  @override
  String get sendRequest => 'Отправить заявку';

  @override
  String get service => 'Услуга';

  @override
  String get serviceArea => 'Район выезда / адрес';

  @override
  String serviceExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Опыт по услуге: $years года',
      many: 'Опыт по услуге: $years лет',
      few: 'Опыт по услуге: $years года',
      one: 'Опыт по услуге: $years год',
    );
    return '$_temp0';
  }

  @override
  String get serviceExperienceOptional =>
      'Опыт этой услуги (лет, необязательно)';

  @override
  String get serviceHidden => 'Скрыта';

  @override
  String get serviceNoDescription => 'Подробности уточните у специалиста.';

  @override
  String get serviceOptional => 'Услуга (необязательно)';

  @override
  String get servicePriceDisclaimer =>
      'Цены указывают сами специалисты. Итоговую стоимость и способ оплаты вы согласуете со специалистом перед началом работы.';

  @override
  String get serviceShown => 'Видна клиентам';

  @override
  String get services => 'Услуги';

  @override
  String get servicesAndPrices => 'Услуги и цены';

  @override
  String get servicesAndPricesHint =>
      'Добавьте услуги, чтобы клиенты могли оформить заказ.';

  @override
  String servicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count услуги',
      many: '$count услуг',
      few: '$count услуги',
      one: '$count услуга',
      zero: 'нет услуг',
    );
    return '$_temp0';
  }

  @override
  String get servicesEmptyCategory =>
      'В этой категории пока нет активных услуг.';

  @override
  String get servicesEmptyTitle => 'Услуг пока нет';

  @override
  String get servicesNotFound => 'Услуги не найдены';

  @override
  String get settingsCity => 'Город';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get showMyLocation => 'Показать, где я';

  @override
  String get signIn => 'Войти';

  @override
  String get signInToOrder => 'Войти и заказать';

  @override
  String skillsLabel(String skills) {
    return 'Навыки: $skills';
  }

  @override
  String get smartPriceEstimate => 'Умная оценка цены';

  @override
  String get sortDefault => 'По умолчанию';

  @override
  String get sortRating => 'По рейтингу';

  @override
  String get sorting => 'Сортировка';

  @override
  String get startWork => 'Начать работу';

  @override
  String get statExperience => 'Опыт';

  @override
  String get statOrders => 'Заказы';

  @override
  String get statRating => 'Рейтинг';

  @override
  String get statReviews => 'Отзывы';

  @override
  String get statusAccepted => 'Подтверждён';

  @override
  String get statusCancelled => 'Отменён';

  @override
  String get statusCompleted => 'Завершён';

  @override
  String get statusHistory => 'История статусов';

  @override
  String get statusHistoryEmpty =>
      'История появится после изменений по заказу.';

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusPaid => 'Оплачен';

  @override
  String get statusPaymentFailed => 'Ошибка оплаты';

  @override
  String get statusPending => 'Ожидает подтверждения';

  @override
  String get statusRefunded => 'Возврат';

  @override
  String get step1 => 'Выберите услугу и специалиста';

  @override
  String get step2 => 'Опишите задачу и адрес';

  @override
  String get step3 => 'Специалист подтвердит заказ, детали обсудите в чате';

  @override
  String get subcategories => 'Подкатегории';

  @override
  String subcategoriesError(String error) {
    return 'Не удалось загрузить подкатегории: $error';
  }

  @override
  String get taskDescription => 'Описание задачи';

  @override
  String get temporarilyUnavailable => 'Временно недоступен';

  @override
  String get time => 'Время';

  @override
  String get tools => 'Инструменты';

  @override
  String get trustChat => 'Чат с мастером';

  @override
  String get trustPrice => 'Цена известна заранее';

  @override
  String get trustVerified => 'Проверенные профили';

  @override
  String get upcomingReminders => 'Ближайшие напоминания';

  @override
  String get uploadProblemPhoto => 'Загрузите фото проблемы';

  @override
  String get urgency => 'Срочность';

  @override
  String get urgencyEmergency => 'срочно';

  @override
  String get urgencyHigh => 'высокая';

  @override
  String get urgencyLow => 'низкая';

  @override
  String get urgencyNormal => 'обычная';

  @override
  String get validationEmail => 'Введите корректный email';

  @override
  String get validationFirstName => 'Введите имя';

  @override
  String get validationLastName => 'Введите фамилию';

  @override
  String get validationPasswordMin6 =>
      'Пароль должен быть не короче 6 символов';

  @override
  String get validationPasswordMin8 => 'Минимум 8 символов';

  @override
  String get validationPasswordsMismatch => 'Пароли не совпадают';

  @override
  String get validationPhone => 'Введите корректный номер телефона';

  @override
  String get validationPrice => 'Укажите корректную цену';

  @override
  String get verifiedLabel => 'Проверен';

  @override
  String get viewList => 'Список';

  @override
  String get viewMap => 'Карта';

  @override
  String get visionDescriptionHint => 'Например: течёт труба под раковиной';

  @override
  String get visionIntro =>
      'AI определит возможную проблему и предложит специалиста. Результат предварительный.';

  @override
  String get warrantyNotSpecified => 'Гарантия не указана';

  @override
  String warrantyUntil(String date) {
    return 'Гарантия до $date';
  }

  @override
  String get welcomeChooseCity => 'Выберите город';

  @override
  String get welcomeCity => 'Ваш город';

  @override
  String get welcomeCityHint =>
      'Город можно сменить в любой момент на главном экране.';

  @override
  String get welcomeHaveAccount => 'У меня уже есть аккаунт';

  @override
  String get welcomeLanguage => 'Язык';

  @override
  String get welcomeStart => 'Начать';

  @override
  String get welcomeSubtitle =>
      'Смотрите специалистов, цены и отзывы без регистрации. Аккаунт понадобится, только когда решите оформить заказ.';

  @override
  String get welcomeTitle => 'Мастера для дома рядом с вами';

  @override
  String get whatNeedsDoing => 'Что нужно сделать?';

  @override
  String get whatToDo => 'Что сделать';

  @override
  String get whenConvenient => 'Когда удобно';

  @override
  String get workAddress => 'Где вы работаете';

  @override
  String get workAddressHint =>
      'Точный адрес и точка на карте: по ним клиенты видят вас на карте и расстояние до вас.';

  @override
  String get writeMessage => 'Написать';

  @override
  String get writeToPro => 'Написать';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years года опыта',
      many: '$years лет опыта',
      few: '$years года опыта',
      one: '$years год опыта',
    );
    return '$_temp0';
  }

  @override
  String yearsShort(int years) {
    return '$years г.';
  }

  @override
  String get yes => 'Да';

  @override
  String get youAreHere => 'Вы здесь';
}
