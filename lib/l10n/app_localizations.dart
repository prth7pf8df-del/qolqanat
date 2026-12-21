import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @aboutApp.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutApp;

  /// No description provided for @aboutLegalese.
  ///
  /// In ru, this message translates to:
  /// **'Сервис поиска специалистов для дома в Казахстане.'**
  String get aboutLegalese;

  /// No description provided for @aboutMe.
  ///
  /// In ru, this message translates to:
  /// **'О себе'**
  String get aboutMe;

  /// No description provided for @aboutMeHint.
  ///
  /// In ru, this message translates to:
  /// **'Коротко: опыт, специализация, подход к работе'**
  String get aboutMeHint;

  /// No description provided for @aboutService.
  ///
  /// In ru, this message translates to:
  /// **'Об услуге'**
  String get aboutService;

  /// No description provided for @accept.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get accept;

  /// No description provided for @acceptOrder.
  ///
  /// In ru, this message translates to:
  /// **'Принять заказ'**
  String get acceptOrder;

  /// No description provided for @acceptingOrders.
  ///
  /// In ru, this message translates to:
  /// **'Принимает заказы'**
  String get acceptingOrders;

  /// No description provided for @acceptingOrdersOff.
  ///
  /// In ru, this message translates to:
  /// **'Вы временно скрыты из поиска по доступности'**
  String get acceptingOrdersOff;

  /// No description provided for @acceptingOrdersOn.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты могут отправлять заявки'**
  String get acceptingOrdersOn;

  /// No description provided for @acceptingOrdersToggle.
  ///
  /// In ru, this message translates to:
  /// **'Принимаю заказы'**
  String get acceptingOrdersToggle;

  /// No description provided for @account.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get account;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @addCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карту'**
  String get addCard;

  /// No description provided for @addEquipment.
  ///
  /// In ru, this message translates to:
  /// **'Добавить технику'**
  String get addEquipment;

  /// No description provided for @addFirstService.
  ///
  /// In ru, this message translates to:
  /// **'Добавить первую услугу'**
  String get addFirstService;

  /// No description provided for @addService.
  ///
  /// In ru, this message translates to:
  /// **'Добавить услугу'**
  String get addService;

  /// No description provided for @address.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get address;

  /// No description provided for @addressLandmark.
  ///
  /// In ru, this message translates to:
  /// **'Адрес или ориентир (необязательно)'**
  String get addressLandmark;

  /// No description provided for @addressLandmarkHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: ул. Абая, 10'**
  String get addressLandmarkHint;

  /// No description provided for @addressNotSpecified.
  ///
  /// In ru, this message translates to:
  /// **'Адрес не указан'**
  String get addressNotSpecified;

  /// No description provided for @aiAsk.
  ///
  /// In ru, this message translates to:
  /// **'Спросить AI'**
  String get aiAsk;

  /// No description provided for @aiAskNew.
  ///
  /// In ru, this message translates to:
  /// **'Спросить'**
  String get aiAskNew;

  /// No description provided for @aiAssistant.
  ///
  /// In ru, this message translates to:
  /// **'AI-помощник'**
  String get aiAssistant;

  /// No description provided for @aiChatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'AI-помощник'**
  String get aiChatsTitle;

  /// No description provided for @aiEntrySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Опишите проблему или пришлите фото. AI подскажет услугу и примерную цену.'**
  String get aiEntrySubtitle;

  /// No description provided for @aiEntryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не знаете, кого позвать?'**
  String get aiEntryTitle;

  /// No description provided for @aiExample1.
  ///
  /// In ru, this message translates to:
  /// **'Течёт кран на кухне, что делать?'**
  String get aiExample1;

  /// No description provided for @aiExample2.
  ///
  /// In ru, this message translates to:
  /// **'Сколько стоит генеральная уборка двушки?'**
  String get aiExample2;

  /// No description provided for @aiExample3.
  ///
  /// In ru, this message translates to:
  /// **'Кондиционер плохо охлаждает'**
  String get aiExample3;

  /// No description provided for @aiHistoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Опишите проблему или пришлите фото: AI определит, что сломалось, примерную цену и подберёт мастера.'**
  String get aiHistoryEmpty;

  /// No description provided for @aiPhotoHint.
  ///
  /// In ru, this message translates to:
  /// **'Сфотографируйте поломку, AI подскажет, кого вызвать'**
  String get aiPhotoHint;

  /// No description provided for @aiPhotoNew.
  ///
  /// In ru, this message translates to:
  /// **'По фото'**
  String get aiPhotoNew;

  /// No description provided for @aiThinking.
  ///
  /// In ru, this message translates to:
  /// **'Думаю…'**
  String get aiThinking;

  /// No description provided for @aiTryAsking.
  ///
  /// In ru, this message translates to:
  /// **'Например'**
  String get aiTryAsking;

  /// No description provided for @aiUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'AI-помощник сейчас недоступен. Попробуйте позже или выберите услугу в каталоге.'**
  String get aiUnavailable;

  /// No description provided for @allCategories.
  ///
  /// In ru, this message translates to:
  /// **'Все категории'**
  String get allCategories;

  /// No description provided for @allOrders.
  ///
  /// In ru, this message translates to:
  /// **'Все заказы'**
  String get allOrders;

  /// No description provided for @allServicesAdded.
  ///
  /// In ru, this message translates to:
  /// **'Все доступные услуги уже добавлены.'**
  String get allServicesAdded;

  /// No description provided for @amountDue.
  ///
  /// In ru, this message translates to:
  /// **'Сумма к оплате'**
  String get amountDue;

  /// No description provided for @analysisResult.
  ///
  /// In ru, this message translates to:
  /// **'Результат анализа'**
  String get analysisResult;

  /// No description provided for @analyze.
  ///
  /// In ru, this message translates to:
  /// **'Анализировать'**
  String get analyze;

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Qolqanat'**
  String get appTitle;

  /// No description provided for @approxPrice.
  ///
  /// In ru, this message translates to:
  /// **'Примерная цена'**
  String get approxPrice;

  /// No description provided for @areaSqm.
  ///
  /// In ru, this message translates to:
  /// **'Площадь (м²)'**
  String get areaSqm;

  /// No description provided for @areaSqmComma.
  ///
  /// In ru, this message translates to:
  /// **'Площадь, м²'**
  String get areaSqmComma;

  /// No description provided for @areaValue.
  ///
  /// In ru, this message translates to:
  /// **'{area} м²'**
  String areaValue(String area);

  /// No description provided for @available.
  ///
  /// In ru, this message translates to:
  /// **'Свободен'**
  String get available;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @bankOther.
  ///
  /// In ru, this message translates to:
  /// **'Другой банк'**
  String get bankOther;

  /// No description provided for @basedOnOffers.
  ///
  /// In ru, this message translates to:
  /// **'Основано на предложениях'**
  String get basedOnOffers;

  /// No description provided for @basedOnOrders.
  ///
  /// In ru, this message translates to:
  /// **'Основано на заказах'**
  String get basedOnOrders;

  /// No description provided for @basics.
  ///
  /// In ru, this message translates to:
  /// **'Основное'**
  String get basics;

  /// No description provided for @basicsHint.
  ///
  /// In ru, this message translates to:
  /// **'Это увидят клиенты в вашем профиле.'**
  String get basicsHint;

  /// No description provided for @bookNow.
  ///
  /// In ru, this message translates to:
  /// **'Заказать'**
  String get bookNow;

  /// No description provided for @brandModel.
  ///
  /// In ru, this message translates to:
  /// **'Бренд/модель'**
  String get brandModel;

  /// No description provided for @builtYear.
  ///
  /// In ru, this message translates to:
  /// **'Год постройки: {year}'**
  String builtYear(String year);

  /// No description provided for @calculate.
  ///
  /// In ru, this message translates to:
  /// **'Рассчитать'**
  String get calculate;

  /// No description provided for @call.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get call;

  /// No description provided for @callConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить: {name}?'**
  String callConfirmTitle(String name);

  /// No description provided for @callFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть звонок'**
  String get callFailed;

  /// No description provided for @camera.
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get camera;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @cancelAction.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get cancelAction;

  /// No description provided for @cancelOrder.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заказ'**
  String get cancelOrder;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заказ?'**
  String get cancelOrderConfirm;

  /// No description provided for @cancelReason.
  ///
  /// In ru, this message translates to:
  /// **'Причина отмены'**
  String get cancelReason;

  /// No description provided for @cardAdded.
  ///
  /// In ru, this message translates to:
  /// **'Карта добавлена'**
  String get cardAdded;

  /// No description provided for @cardDefault.
  ///
  /// In ru, this message translates to:
  /// **'Основная'**
  String get cardDefault;

  /// No description provided for @cardDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить карту'**
  String get cardDelete;

  /// No description provided for @cardDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить эту карту?'**
  String get cardDeleteConfirm;

  /// No description provided for @cardExpires.
  ///
  /// In ru, this message translates to:
  /// **'до {date}'**
  String cardExpires(String date);

  /// No description provided for @cardExpiry.
  ///
  /// In ru, this message translates to:
  /// **'Срок действия (ММ/ГГ)'**
  String get cardExpiry;

  /// No description provided for @cardExpiryInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте срок действия'**
  String get cardExpiryInvalid;

  /// No description provided for @cardMakeDefault.
  ///
  /// In ru, this message translates to:
  /// **'Сделать основной'**
  String get cardMakeDefault;

  /// No description provided for @cardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер карты'**
  String get cardNumber;

  /// No description provided for @cardNumberInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте номер карты'**
  String get cardNumberInvalid;

  /// No description provided for @cardsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Карт пока нет'**
  String get cardsEmpty;

  /// No description provided for @cardsEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте карту, чтобы оплачивать заказы в приложении.'**
  String get cardsEmptyHint;

  /// No description provided for @cardsTestBanner.
  ///
  /// In ru, this message translates to:
  /// **'Тестовый режим. Деньги не списываются. Номер карты не покидает телефон: сохраняются только банк и последние 4 цифры.'**
  String get cardsTestBanner;

  /// No description provided for @categories.
  ///
  /// In ru, this message translates to:
  /// **'Категории'**
  String get categories;

  /// No description provided for @categoriesLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить категории: {error}'**
  String categoriesLoadError(String error);

  /// No description provided for @categoriesNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Категории не найдены'**
  String get categoriesNotFound;

  /// No description provided for @category.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get category;

  /// No description provided for @categoryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Категория: {name}'**
  String categoryLabel(String name);

  /// No description provided for @changeLocation.
  ///
  /// In ru, this message translates to:
  /// **'Изменить город или адрес'**
  String get changeLocation;

  /// No description provided for @chat.
  ///
  /// In ru, this message translates to:
  /// **'Чат'**
  String get chat;

  /// No description provided for @chatEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Напишите первое сообщение.'**
  String get chatEmptySubtitle;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет сообщений'**
  String get chatEmptyTitle;

  /// No description provided for @chatUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Чат пока недоступен'**
  String get chatUnavailable;

  /// No description provided for @chooseBank.
  ///
  /// In ru, this message translates to:
  /// **'Ваш банк'**
  String get chooseBank;

  /// No description provided for @chooseBankError.
  ///
  /// In ru, this message translates to:
  /// **'Выберите банк'**
  String get chooseBankError;

  /// No description provided for @chooseCard.
  ///
  /// In ru, this message translates to:
  /// **'Выберите карту'**
  String get chooseCard;

  /// No description provided for @choosePhotoFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала выберите фото'**
  String get choosePhotoFirst;

  /// No description provided for @choosePro.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать специалиста'**
  String get choosePro;

  /// No description provided for @chooseService.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу'**
  String get chooseService;

  /// No description provided for @cityAlmaty.
  ///
  /// In ru, this message translates to:
  /// **'Алматы'**
  String get cityAlmaty;

  /// No description provided for @cityAstana.
  ///
  /// In ru, this message translates to:
  /// **'Астана'**
  String get cityAstana;

  /// No description provided for @cityKyzylorda.
  ///
  /// In ru, this message translates to:
  /// **'Кызылорда'**
  String get cityKyzylorda;

  /// No description provided for @cityNotSpecified.
  ///
  /// In ru, this message translates to:
  /// **'Город не указан'**
  String get cityNotSpecified;

  /// No description provided for @citySheetHint.
  ///
  /// In ru, this message translates to:
  /// **'Покажем специалистов, которые работают в этом городе.'**
  String get citySheetHint;

  /// No description provided for @comment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий'**
  String get comment;

  /// No description provided for @commentOptional.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий (необязательно)'**
  String get commentOptional;

  /// No description provided for @completeOrder.
  ///
  /// In ru, this message translates to:
  /// **'Завершить заказ'**
  String get completeOrder;

  /// No description provided for @confidence.
  ///
  /// In ru, this message translates to:
  /// **'Уверенность'**
  String get confidence;

  /// No description provided for @configure.
  ///
  /// In ru, this message translates to:
  /// **'Настроить'**
  String get configure;

  /// No description provided for @confirmOrder.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить заказ'**
  String get confirmOrder;

  /// No description provided for @continueAsGuest.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить без входа'**
  String get continueAsGuest;

  /// No description provided for @continueWithGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Google'**
  String get continueWithGoogle;

  /// No description provided for @conversationsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Сообщений пока нет'**
  String get conversationsEmpty;

  /// No description provided for @copyNumber.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать номер'**
  String get copyNumber;

  /// No description provided for @createAccount.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get createAccount;

  /// No description provided for @customerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Клиент: {name}'**
  String customerLabel(String name);

  /// No description provided for @customerOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы клиентов'**
  String get customerOrders;

  /// No description provided for @dashboardAccepting.
  ///
  /// In ru, this message translates to:
  /// **'Вы принимаете заказы'**
  String get dashboardAccepting;

  /// No description provided for @dashboardAcceptingHint.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты могут отправлять вам заявки.'**
  String get dashboardAcceptingHint;

  /// No description provided for @dashboardActive.
  ///
  /// In ru, this message translates to:
  /// **'Активные'**
  String get dashboardActive;

  /// No description provided for @dashboardCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершено'**
  String get dashboardCompleted;

  /// No description provided for @dashboardNew.
  ///
  /// In ru, this message translates to:
  /// **'Новые'**
  String get dashboardNew;

  /// No description provided for @dashboardNewRequests.
  ///
  /// In ru, this message translates to:
  /// **'Новые заявки'**
  String get dashboardNewRequests;

  /// No description provided for @dashboardNoRequests.
  ///
  /// In ru, this message translates to:
  /// **'Новых заявок пока нет. Когда клиент оформит заказ, он появится здесь.'**
  String get dashboardNoRequests;

  /// No description provided for @dashboardNotAccepting.
  ///
  /// In ru, this message translates to:
  /// **'Приём заказов выключен'**
  String get dashboardNotAccepting;

  /// No description provided for @dashboardNotAcceptingHint.
  ///
  /// In ru, this message translates to:
  /// **'Включите доступность в профиле, когда будете готовы.'**
  String get dashboardNotAcceptingHint;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Здесь — только то, что важно прямо сейчас.'**
  String get dashboardSubtitle;

  /// No description provided for @date.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get date;

  /// No description provided for @decline.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get decline;

  /// No description provided for @declineRequestConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить заявку?'**
  String get declineRequestConfirm;

  /// No description provided for @declineRequestHint.
  ///
  /// In ru, this message translates to:
  /// **'Клиент увидит, что заказ отменён.'**
  String get declineRequestHint;

  /// No description provided for @declinedByProvider.
  ///
  /// In ru, this message translates to:
  /// **'Отклонено специалистом'**
  String get declinedByProvider;

  /// No description provided for @defaultAddress.
  ///
  /// In ru, this message translates to:
  /// **'Адрес по умолчанию'**
  String get defaultAddress;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ru, this message translates to:
  /// **'Профиль, адреса, история AI и уведомления будут удалены, профиль специалиста скрыт. Заказы и переписка останутся у второй стороны без вашего имени и телефона. Отменить это нельзя.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountBodyCustomer.
  ///
  /// In ru, this message translates to:
  /// **'Профиль, адреса, история AI и уведомления будут удалены. Заказы и переписка останутся у специалистов без вашего имени и телефона. Отменить это нельзя.'**
  String get deleteAccountBodyCustomer;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Я понимаю, что аккаунт нельзя будет восстановить'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт удалён'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль для подтверждения'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт навсегда?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteOfferConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить предложение?'**
  String get deleteOfferConfirm;

  /// No description provided for @deleteOfferHint.
  ///
  /// In ru, this message translates to:
  /// **'Предложение нельзя удалить, пока по нему есть активный заказ.'**
  String get deleteOfferHint;

  /// No description provided for @deletePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото'**
  String get deletePhoto;

  /// No description provided for @demoLabel.
  ///
  /// In ru, this message translates to:
  /// **'Демо'**
  String get demoLabel;

  /// No description provided for @describeProblemHint.
  ///
  /// In ru, this message translates to:
  /// **'Опишите проблему...'**
  String get describeProblemHint;

  /// No description provided for @description.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get description;

  /// No description provided for @descriptionOptional.
  ///
  /// In ru, this message translates to:
  /// **'Описание (необязательно)'**
  String get descriptionOptional;

  /// No description provided for @detectedObject.
  ///
  /// In ru, this message translates to:
  /// **'Объект'**
  String get detectedObject;

  /// No description provided for @displayName.
  ///
  /// In ru, this message translates to:
  /// **'Имя или название'**
  String get displayName;

  /// No description provided for @dueDate.
  ///
  /// In ru, this message translates to:
  /// **'Срок: {date}'**
  String dueDate(String date);

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get edit;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @emailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emergencyWarning.
  ///
  /// In ru, this message translates to:
  /// **'⚠️ Возможна аварийная ситуация. Если есть опасность — обратитесь в аварийную службу.'**
  String get emergencyWarning;

  /// No description provided for @equipment.
  ///
  /// In ru, this message translates to:
  /// **'Техника'**
  String get equipment;

  /// No description provided for @equipmentAndWarranty.
  ///
  /// In ru, this message translates to:
  /// **'Техника и гарантии'**
  String get equipmentAndWarranty;

  /// No description provided for @equipmentCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} техника} other{{count} техники}}'**
  String equipmentCount(int count);

  /// No description provided for @equipmentNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название (напр. Кондиционер)'**
  String get equipmentNameHint;

  /// No description provided for @errorConnection.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером. Проверьте подключение к интернету.'**
  String get errorConnection;

  /// No description provided for @errorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить запрос. Попробуйте ещё раз.'**
  String get errorGeneric;

  /// No description provided for @errorGoogleFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти через Google. Попробуйте ещё раз.'**
  String get errorGoogleFailed;

  /// No description provided for @errorGoogleNoToken.
  ///
  /// In ru, this message translates to:
  /// **'Google не вернул токен входа.'**
  String get errorGoogleNoToken;

  /// No description provided for @errorGoogleNotConfigured.
  ///
  /// In ru, this message translates to:
  /// **'Вход через Google не настроен в этой сборке.'**
  String get errorGoogleNotConfigured;

  /// No description provided for @errorNoTokens.
  ///
  /// In ru, this message translates to:
  /// **'Сервер не вернул токены авторизации.'**
  String get errorNoTokens;

  /// No description provided for @errorPrefixed.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {error}'**
  String errorPrefixed(String error);

  /// No description provided for @errorServer.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сервера. Попробуйте чуть позже.'**
  String get errorServer;

  /// No description provided for @errorSessionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия завершена. Войдите снова.'**
  String get errorSessionExpired;

  /// No description provided for @errorTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер отвечает слишком долго. Проверьте интернет и попробуйте ещё раз.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In ru, this message translates to:
  /// **'Неверный email или пароль.'**
  String get errorUnauthorized;

  /// No description provided for @estimateDisclaimer.
  ///
  /// In ru, this message translates to:
  /// **'Это предварительная оценка, не оферта и не финальная цена.'**
  String get estimateDisclaimer;

  /// No description provided for @exactAddress.
  ///
  /// In ru, this message translates to:
  /// **'Точный адрес'**
  String get exactAddress;

  /// No description provided for @experienceYearsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Опыт (лет)'**
  String get experienceYearsLabel;

  /// No description provided for @extraCosts.
  ///
  /// In ru, this message translates to:
  /// **'Доп. расходы'**
  String get extraCosts;

  /// No description provided for @factors.
  ///
  /// In ru, this message translates to:
  /// **'Факторы:'**
  String get factors;

  /// No description provided for @filterAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждены'**
  String get filterAccepted;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменены'**
  String get filterCancelled;

  /// No description provided for @filterCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершены'**
  String get filterCompleted;

  /// No description provided for @filterInProgress.
  ///
  /// In ru, this message translates to:
  /// **'В работе'**
  String get filterInProgress;

  /// No description provided for @filterPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидают'**
  String get filterPending;

  /// No description provided for @findNearestHint.
  ///
  /// In ru, this message translates to:
  /// **'Определите, где вы, чтобы найти ближайшего специалиста'**
  String get findNearestHint;

  /// No description provided for @findOtherPros.
  ///
  /// In ru, this message translates to:
  /// **'Найти специалиста'**
  String get findOtherPros;

  /// No description provided for @findService.
  ///
  /// In ru, this message translates to:
  /// **'Найти услугу'**
  String get findService;

  /// No description provided for @findServiceInCategory.
  ///
  /// In ru, this message translates to:
  /// **'Найти услугу этой категории'**
  String get findServiceInCategory;

  /// No description provided for @firstName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstName;

  /// No description provided for @fromLabel.
  ///
  /// In ru, this message translates to:
  /// **'от'**
  String get fromLabel;

  /// No description provided for @gallery.
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get gallery;

  /// No description provided for @greetDay.
  ///
  /// In ru, this message translates to:
  /// **'Добрый день'**
  String get greetDay;

  /// No description provided for @greetEvening.
  ///
  /// In ru, this message translates to:
  /// **'Добрый вечер'**
  String get greetEvening;

  /// No description provided for @greetMorning.
  ///
  /// In ru, this message translates to:
  /// **'Доброе утро'**
  String get greetMorning;

  /// No description provided for @guestBecomeProvider.
  ///
  /// In ru, this message translates to:
  /// **'Я специалист: предложить услуги'**
  String get guestBecomeProvider;

  /// No description provided for @guestChatsMessage.
  ///
  /// In ru, this message translates to:
  /// **'Чат со специалистом открывается, когда вы оформляете заказ.'**
  String get guestChatsMessage;

  /// No description provided for @guestChatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переписка доступна после входа'**
  String get guestChatsTitle;

  /// No description provided for @guestOrdersMessage.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы оформить заказ и следить за его статусом, нужен аккаунт. Смотреть специалистов можно и без него.'**
  String get guestOrdersMessage;

  /// No description provided for @guestOrdersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заказы появятся после входа'**
  String get guestOrdersTitle;

  /// No description provided for @guestProfileMessage.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы заказывать услуги, переписываться со специалистами и оставлять отзывы.'**
  String get guestProfileMessage;

  /// No description provided for @guestProfileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вы смотрите как гость'**
  String get guestProfileTitle;

  /// No description provided for @haveAccount.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? '**
  String get haveAccount;

  /// No description provided for @helloFallback.
  ///
  /// In ru, this message translates to:
  /// **'специалист'**
  String get helloFallback;

  /// No description provided for @helloName.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}'**
  String helloName(String name);

  /// No description provided for @heroTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно сделать дома?'**
  String get heroTitle;

  /// No description provided for @homeHeadline.
  ///
  /// In ru, this message translates to:
  /// **'Домашние услуги\nв одном месте'**
  String get homeHeadline;

  /// No description provided for @homeSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти услугу или специалиста'**
  String get homeSearchHint;

  /// No description provided for @homeServicesPro.
  ///
  /// In ru, this message translates to:
  /// **'Специалист по дому'**
  String get homeServicesPro;

  /// No description provided for @homeSubheadline.
  ///
  /// In ru, this message translates to:
  /// **'Сравните специалистов по цене, отзывам и опыту.'**
  String get homeSubheadline;

  /// No description provided for @hoursOptional.
  ///
  /// In ru, this message translates to:
  /// **'Оценка часов (необязательно)'**
  String get hoursOptional;

  /// No description provided for @howItWorks.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get howItWorks;

  /// No description provided for @kmFromYou.
  ///
  /// In ru, this message translates to:
  /// **'{km} км от вас'**
  String kmFromYou(String km);

  /// No description provided for @labor.
  ///
  /// In ru, this message translates to:
  /// **'Работа'**
  String get labor;

  /// No description provided for @lastName.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastName;

  /// No description provided for @leaveReview.
  ///
  /// In ru, this message translates to:
  /// **'Оставить отзыв'**
  String get leaveReview;

  /// No description provided for @locationDetect.
  ///
  /// In ru, this message translates to:
  /// **'Определить моё местоположение'**
  String get locationDetect;

  /// No description provided for @locationDetectShort.
  ///
  /// In ru, this message translates to:
  /// **'Определить'**
  String get locationDetectShort;

  /// No description provided for @locationDetecting.
  ///
  /// In ru, this message translates to:
  /// **'Определяем...'**
  String get locationDetecting;

  /// No description provided for @locationErrorDenied.
  ///
  /// In ru, this message translates to:
  /// **'Доступ к геолокации не предоставлен. Можно искать по городу.'**
  String get locationErrorDenied;

  /// No description provided for @locationErrorDeniedForever.
  ///
  /// In ru, this message translates to:
  /// **'Доступ к геолокации запрещён в настройках телефона. Разрешите его там или ищите по городу.'**
  String get locationErrorDeniedForever;

  /// No description provided for @locationErrorFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось определить местоположение. Попробуйте ещё раз или ищите по городу.'**
  String get locationErrorFailed;

  /// No description provided for @locationErrorServiceDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Геолокация выключена на устройстве. Включите её или выберите город.'**
  String get locationErrorServiceDisabled;

  /// No description provided for @locationFound.
  ///
  /// In ru, this message translates to:
  /// **'Местоположение определено'**
  String get locationFound;

  /// No description provided for @locationMine.
  ///
  /// In ru, this message translates to:
  /// **'Моё местоположение'**
  String get locationMine;

  /// No description provided for @locationPickedPoint.
  ///
  /// In ru, this message translates to:
  /// **'Выбранная точка'**
  String get locationPickedPoint;

  /// No description provided for @locationPreciseHint.
  ///
  /// In ru, this message translates to:
  /// **'Определите местоположение, чтобы видеть специалистов по расстоянию. Без этого покажем всех специалистов выбранного города.'**
  String get locationPreciseHint;

  /// No description provided for @locationPreciseTitle.
  ///
  /// In ru, this message translates to:
  /// **'Искать рядом со мной'**
  String get locationPreciseTitle;

  /// No description provided for @locationReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get locationReset;

  /// No description provided for @locationScreenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Город и адрес'**
  String get locationScreenTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы оформлять заказы и переписываться со специалистами.'**
  String get loginSubtitle;

  /// No description provided for @loginSubtitleForAction.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы продолжить, войдите или создайте аккаунт. После входа вернём вас обратно.'**
  String get loginSubtitleForAction;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход в аккаунт'**
  String get loginTitle;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirm;

  /// No description provided for @maintenance.
  ///
  /// In ru, this message translates to:
  /// **'Обслуживание'**
  String get maintenance;

  /// No description provided for @maintenanceHistory.
  ///
  /// In ru, this message translates to:
  /// **'История обслуживания'**
  String get maintenanceHistory;

  /// No description provided for @maintenanceRecord.
  ///
  /// In ru, this message translates to:
  /// **'Запись обслуживания'**
  String get maintenanceRecord;

  /// No description provided for @maintenanceWorkHint.
  ///
  /// In ru, this message translates to:
  /// **'Работа (напр. Чистка кондиционера)'**
  String get maintenanceWorkHint;

  /// No description provided for @mapHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите специалиста в списке ниже, чтобы открыть профиль.'**
  String get mapHint;

  /// No description provided for @mapLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить карту: {error}'**
  String mapLoadError(String error);

  /// No description provided for @mapLoading.
  ///
  /// In ru, this message translates to:
  /// **'Загружаем карту...'**
  String get mapLoading;

  /// No description provided for @mapSdkMissing.
  ///
  /// In ru, this message translates to:
  /// **'Карта 2GIS не настроена в этой сборке. Список специалистов работает.'**
  String get mapSdkMissing;

  /// No description provided for @mapSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск специалиста...'**
  String get mapSearchHint;

  /// No description provided for @mapTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карта специалистов'**
  String get mapTitle;

  /// No description provided for @mapUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Карта временно недоступна'**
  String get mapUnavailable;

  /// No description provided for @markAllRead.
  ///
  /// In ru, this message translates to:
  /// **'Прочитать все'**
  String get markAllRead;

  /// No description provided for @matchingPros.
  ///
  /// In ru, this message translates to:
  /// **'Подходящие специалисты'**
  String get matchingPros;

  /// No description provided for @matchingProsColon.
  ///
  /// In ru, this message translates to:
  /// **'Подходящие специалисты:'**
  String get matchingProsColon;

  /// No description provided for @materials.
  ///
  /// In ru, this message translates to:
  /// **'Материалы'**
  String get materials;

  /// No description provided for @messageHint.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение...'**
  String get messageHint;

  /// No description provided for @messages.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения'**
  String get messages;

  /// No description provided for @myCards.
  ///
  /// In ru, this message translates to:
  /// **'Мои карты'**
  String get myCards;

  /// No description provided for @myOrders.
  ///
  /// In ru, this message translates to:
  /// **'Мои заказы'**
  String get myOrders;

  /// No description provided for @mySavedAddresses.
  ///
  /// In ru, this message translates to:
  /// **'Мои адреса'**
  String get mySavedAddresses;

  /// No description provided for @navChats.
  ///
  /// In ru, this message translates to:
  /// **'Чаты'**
  String get navChats;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @navSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get navSearch;

  /// No description provided for @navWorkspace.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет'**
  String get navWorkspace;

  /// No description provided for @nearestOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть профиль'**
  String get nearestOpen;

  /// No description provided for @nearestPro.
  ///
  /// In ru, this message translates to:
  /// **'Ближайший специалист'**
  String get nearestPro;

  /// No description provided for @needsInspection.
  ///
  /// In ru, this message translates to:
  /// **'Нужен осмотр'**
  String get needsInspection;

  /// No description provided for @newPro.
  ///
  /// In ru, this message translates to:
  /// **'Новый специалист'**
  String get newPro;

  /// No description provided for @newProperty.
  ///
  /// In ru, this message translates to:
  /// **'Новый объект'**
  String get newProperty;

  /// No description provided for @no.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get no;

  /// No description provided for @noAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? '**
  String get noAccount;

  /// No description provided for @noProperties.
  ///
  /// In ru, this message translates to:
  /// **'Нет объектов'**
  String get noProperties;

  /// No description provided for @noPropertiesHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте квартиру или дом, чтобы вести паспорт жилья, технику и напоминания.'**
  String get noPropertiesHint;

  /// No description provided for @noRatingYet.
  ///
  /// In ru, this message translates to:
  /// **'—'**
  String get noRatingYet;

  /// No description provided for @noReviews.
  ///
  /// In ru, this message translates to:
  /// **'Нет отзывов'**
  String get noReviews;

  /// No description provided for @notSpecifiedF.
  ///
  /// In ru, this message translates to:
  /// **'Не указана'**
  String get notSpecifiedF;

  /// No description provided for @notSpecifiedM.
  ///
  /// In ru, this message translates to:
  /// **'Не указан'**
  String get notSpecifiedM;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не нашлось'**
  String get nothingFound;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Уведомлений пока нет'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Здесь будут новости по заказам и сообщениям.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @offerDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание предложения'**
  String get offerDescription;

  /// No description provided for @onboardText1.
  ///
  /// In ru, this message translates to:
  /// **'Уборка, сантехника, электрика, ремонт техники и другое.'**
  String get onboardText1;

  /// No description provided for @onboardTitle1.
  ///
  /// In ru, this message translates to:
  /// **'Мастера для дома в вашем городе'**
  String get onboardTitle1;

  /// No description provided for @open.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get open;

  /// No description provided for @openInMap.
  ///
  /// In ru, this message translates to:
  /// **'Открыть на карте'**
  String get openInMap;

  /// No description provided for @orContinue.
  ///
  /// In ru, this message translates to:
  /// **'или'**
  String get orContinue;

  /// No description provided for @orderAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Город, улица, дом, квартира'**
  String get orderAddressHint;

  /// No description provided for @orderAddressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес заказа'**
  String get orderAddressLabel;

  /// No description provided for @orderAddressRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите адрес'**
  String get orderAddressRequired;

  /// No description provided for @orderAfterConfirm.
  ///
  /// In ru, this message translates to:
  /// **'После подтверждения заказ появится в разделе «Мои заказы».'**
  String get orderAfterConfirm;

  /// No description provided for @orderApartment.
  ///
  /// In ru, this message translates to:
  /// **'Квартира, подъезд, этаж'**
  String get orderApartment;

  /// No description provided for @orderCheckout.
  ///
  /// In ru, this message translates to:
  /// **'Оформление заказа'**
  String get orderCheckout;

  /// No description provided for @orderComment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий к заказу'**
  String get orderComment;

  /// No description provided for @orderCommentHint.
  ///
  /// In ru, this message translates to:
  /// **'Опишите задачу: что нужно сделать и когда удобно'**
  String get orderCommentHint;

  /// No description provided for @orderCreated.
  ///
  /// In ru, this message translates to:
  /// **'Заказ создан'**
  String get orderCreated;

  /// No description provided for @orderNumber.
  ///
  /// In ru, this message translates to:
  /// **'Заказ №{id}'**
  String orderNumber(int id);

  /// No description provided for @orderPointWhy.
  ///
  /// In ru, this message translates to:
  /// **'Специалист увидит точное место на карте'**
  String get orderPointWhy;

  /// No description provided for @orderService.
  ///
  /// In ru, this message translates to:
  /// **'Заказать услугу'**
  String get orderService;

  /// No description provided for @orderStatusUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Статус заказа обновлён'**
  String get orderStatusUpdated;

  /// No description provided for @ordersDone.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{нет заказов} one{{count} заказ} few{{count} заказа} many{{count} заказов} other{{count} заказа}}'**
  String ordersDone(int count);

  /// No description provided for @ordersEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Заказов пока нет'**
  String get ordersEmpty;

  /// No description provided for @ordersEmptyCustomer.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу и оформите первый заказ.'**
  String get ordersEmptyCustomer;

  /// No description provided for @ordersEmptyProvider.
  ///
  /// In ru, this message translates to:
  /// **'Когда клиент оформит заказ, он появится здесь.'**
  String get ordersEmptyProvider;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @passwordRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get passwordRepeat;

  /// No description provided for @payByCardNotice.
  ///
  /// In ru, this message translates to:
  /// **'Это тестовая оплата: настоящий платёжный сервис ещё не подключён, и деньги с карты не списываются.'**
  String get payByCardNotice;

  /// No description provided for @payByCardTest.
  ///
  /// In ru, this message translates to:
  /// **'Картой (тестовый режим)'**
  String get payByCardTest;

  /// No description provided for @payByCardTestHint.
  ///
  /// In ru, this message translates to:
  /// **'Проверка оплаты в приложении, деньги не списываются'**
  String get payByCardTestHint;

  /// No description provided for @payConfirmMethod.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить способ оплаты'**
  String get payConfirmMethod;

  /// No description provided for @payDirect.
  ///
  /// In ru, this message translates to:
  /// **'Специалисту напрямую'**
  String get payDirect;

  /// No description provided for @payDirectChosen.
  ///
  /// In ru, this message translates to:
  /// **'Оплата специалисту напрямую'**
  String get payDirectChosen;

  /// No description provided for @payDirectChosenHint.
  ///
  /// In ru, this message translates to:
  /// **'Рассчитайтесь, когда работа будет выполнена.'**
  String get payDirectChosenHint;

  /// No description provided for @payDirectHint.
  ///
  /// In ru, this message translates to:
  /// **'Наличными или переводом после работы'**
  String get payDirectHint;

  /// No description provided for @payDirectNotice.
  ///
  /// In ru, this message translates to:
  /// **'Оплата передаётся специалисту напрямую, когда работа выполнена и вы всё проверили. Qolqanat не списывает деньги с карты.'**
  String get payDirectNotice;

  /// No description provided for @payOnline.
  ///
  /// In ru, this message translates to:
  /// **'Картой в приложении'**
  String get payOnline;

  /// No description provided for @payOnlineSoon.
  ///
  /// In ru, this message translates to:
  /// **'Скоро появится'**
  String get payOnlineSoon;

  /// No description provided for @payPaid.
  ///
  /// In ru, this message translates to:
  /// **'Оплачено'**
  String get payPaid;

  /// No description provided for @payTest.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить (тест)'**
  String get payTest;

  /// No description provided for @payment.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get payment;

  /// No description provided for @paymentAwaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает оплаты'**
  String get paymentAwaiting;

  /// No description provided for @paymentCash.
  ///
  /// In ru, this message translates to:
  /// **'Наличными специалисту'**
  String get paymentCash;

  /// No description provided for @paymentCashHint.
  ///
  /// In ru, this message translates to:
  /// **'Оплата при выполнении'**
  String get paymentCashHint;

  /// No description provided for @paymentMethod.
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты'**
  String get paymentMethod;

  /// No description provided for @paymentMethodSaved.
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты сохранён'**
  String get paymentMethodSaved;

  /// No description provided for @paymentPaidTest.
  ///
  /// In ru, this message translates to:
  /// **'Оплачено (тест)'**
  String get paymentPaidTest;

  /// No description provided for @paymentPayTest.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить тестово'**
  String get paymentPayTest;

  /// No description provided for @paymentSaveMethod.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить способ оплаты'**
  String get paymentSaveMethod;

  /// No description provided for @paymentTestCard.
  ///
  /// In ru, this message translates to:
  /// **'Тестовая карта'**
  String get paymentTestCard;

  /// No description provided for @paymentTestCardHint.
  ///
  /// In ru, this message translates to:
  /// **'Симуляция успешной оплаты'**
  String get paymentTestCardHint;

  /// No description provided for @paymentTestDone.
  ///
  /// In ru, this message translates to:
  /// **'Тестовая оплата выполнена'**
  String get paymentTestDone;

  /// No description provided for @paymentTestNotice.
  ///
  /// In ru, this message translates to:
  /// **'Это тестовый платёжный модуль. Реальные банковские карты не принимаются и средства не списываются.'**
  String get paymentTestNotice;

  /// No description provided for @perHour.
  ///
  /// In ru, this message translates to:
  /// **'за час'**
  String get perHour;

  /// No description provided for @perHourTitle.
  ///
  /// In ru, this message translates to:
  /// **'За час'**
  String get perHourTitle;

  /// No description provided for @perService.
  ///
  /// In ru, this message translates to:
  /// **'за услугу'**
  String get perService;

  /// No description provided for @perServiceTitle.
  ///
  /// In ru, this message translates to:
  /// **'За услугу'**
  String get perServiceTitle;

  /// No description provided for @perSquareMeter.
  ///
  /// In ru, this message translates to:
  /// **'за м²'**
  String get perSquareMeter;

  /// No description provided for @perSquareMeterTitle.
  ///
  /// In ru, this message translates to:
  /// **'За м²'**
  String get perSquareMeterTitle;

  /// No description provided for @phone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phone;

  /// No description provided for @phoneCopied.
  ///
  /// In ru, this message translates to:
  /// **'Номер скопирован'**
  String get phoneCopied;

  /// No description provided for @photo.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get photo;

  /// No description provided for @photoAfter.
  ///
  /// In ru, this message translates to:
  /// **'После'**
  String get photoAfter;

  /// No description provided for @photoAnalysis.
  ///
  /// In ru, this message translates to:
  /// **'Фото-анализ'**
  String get photoAnalysis;

  /// No description provided for @photoBefore.
  ///
  /// In ru, this message translates to:
  /// **'До'**
  String get photoBefore;

  /// No description provided for @photoMessage.
  ///
  /// In ru, this message translates to:
  /// **'Фото проблемы'**
  String get photoMessage;

  /// No description provided for @photoProblemAnalysis.
  ///
  /// In ru, this message translates to:
  /// **'Фото-анализ проблемы'**
  String get photoProblemAnalysis;

  /// No description provided for @photosOptional.
  ///
  /// In ru, this message translates to:
  /// **'Фото (необязательно)'**
  String get photosOptional;

  /// No description provided for @pickOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Указать точку на карте'**
  String get pickOnMap;

  /// No description provided for @pickOnMapHint.
  ///
  /// In ru, this message translates to:
  /// **'Двигайте карту, чтобы метка встала на ваш адрес.'**
  String get pickOnMapHint;

  /// No description provided for @pickThisPoint.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать эту точку'**
  String get pickThisPoint;

  /// No description provided for @pointOnMapChange.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы изменить'**
  String get pointOnMapChange;

  /// No description provided for @pointOnMapSet.
  ///
  /// In ru, this message translates to:
  /// **'Точка на карте выбрана'**
  String get pointOnMapSet;

  /// No description provided for @pointOnMapWhy.
  ///
  /// In ru, this message translates to:
  /// **'Без точки вас не будет видно на карте'**
  String get pointOnMapWhy;

  /// No description provided for @popularServices.
  ///
  /// In ru, this message translates to:
  /// **'Популярные услуги'**
  String get popularServices;

  /// No description provided for @portfolio.
  ///
  /// In ru, this message translates to:
  /// **'Портфолио'**
  String get portfolio;

  /// No description provided for @portfolioEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Фотографий пока нет.'**
  String get portfolioEmpty;

  /// No description provided for @portfolioHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте фотографии выполненных работ.'**
  String get portfolioHint;

  /// No description provided for @portfolioLimit.
  ///
  /// In ru, this message translates to:
  /// **'В портфолио можно добавить до 12 фотографий.'**
  String get portfolioLimit;

  /// No description provided for @possibleCauses.
  ///
  /// In ru, this message translates to:
  /// **'Возможные причины:'**
  String get possibleCauses;

  /// No description provided for @possibleProblem.
  ///
  /// In ru, this message translates to:
  /// **'Возможная проблема'**
  String get possibleProblem;

  /// No description provided for @preferences.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get preferences;

  /// No description provided for @preliminaryEstimate.
  ///
  /// In ru, this message translates to:
  /// **'Предварительная оценка'**
  String get preliminaryEstimate;

  /// No description provided for @price.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость'**
  String get price;

  /// No description provided for @priceByAgreement.
  ///
  /// In ru, this message translates to:
  /// **'По договорённости'**
  String get priceByAgreement;

  /// No description provided for @priceByPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Узнать примерную цену по фото'**
  String get priceByPhoto;

  /// No description provided for @priceByPhotoHint.
  ///
  /// In ru, this message translates to:
  /// **'Сфотографируйте проблему: AI определит работу, а цену посчитаем по ценам мастеров'**
  String get priceByPhotoHint;

  /// No description provided for @priceCalculating.
  ///
  /// In ru, this message translates to:
  /// **'Считаем цену по ценам мастеров…'**
  String get priceCalculating;

  /// No description provided for @priceEstimate.
  ///
  /// In ru, this message translates to:
  /// **'Оценка стоимости'**
  String get priceEstimate;

  /// No description provided for @priceEstimateIntro.
  ///
  /// In ru, this message translates to:
  /// **'Предварительная оценка на основе данных маркетплейса и параметров задачи. Не является публичной офертой.'**
  String get priceEstimateIntro;

  /// No description provided for @priceFixed.
  ///
  /// In ru, this message translates to:
  /// **'Фиксированная цена'**
  String get priceFixed;

  /// No description provided for @priceFrom.
  ///
  /// In ru, this message translates to:
  /// **'от {price}'**
  String priceFrom(String price);

  /// No description provided for @priceNegotiable.
  ///
  /// In ru, this message translates to:
  /// **'Цена договорная'**
  String get priceNegotiable;

  /// No description provided for @priceOnRequest.
  ///
  /// In ru, this message translates to:
  /// **'Цена по запросу'**
  String get priceOnRequest;

  /// No description provided for @priceTenge.
  ///
  /// In ru, this message translates to:
  /// **'Цена (₸)'**
  String get priceTenge;

  /// No description provided for @priceUnit.
  ///
  /// In ru, this message translates to:
  /// **'Единица'**
  String get priceUnit;

  /// No description provided for @proBannerAction.
  ///
  /// In ru, this message translates to:
  /// **'Стать специалистом'**
  String get proBannerAction;

  /// No description provided for @proBannerSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Получайте заказы от клиентов в своём городе.'**
  String get proBannerSubtitle;

  /// No description provided for @proBannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вы мастер?'**
  String get proBannerTitle;

  /// No description provided for @proChatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чаты со специалистами'**
  String get proChatsTitle;

  /// No description provided for @profileAndServices.
  ///
  /// In ru, this message translates to:
  /// **'Профиль и услуги'**
  String get profileAndServices;

  /// No description provided for @profileAndServicesHint.
  ///
  /// In ru, this message translates to:
  /// **'Обновите описание, цены и доступность.'**
  String get profileAndServicesHint;

  /// No description provided for @profileAppMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим приложения'**
  String get profileAppMode;

  /// No description provided for @profileBecomeProvider.
  ///
  /// In ru, this message translates to:
  /// **'Стать специалистом'**
  String get profileBecomeProvider;

  /// No description provided for @profileMyHome.
  ///
  /// In ru, this message translates to:
  /// **'Мой дом'**
  String get profileMyHome;

  /// No description provided for @profilePersonalData.
  ///
  /// In ru, this message translates to:
  /// **'Личные данные'**
  String get profilePersonalData;

  /// No description provided for @profileProviderProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль специалиста'**
  String get profileProviderProfile;

  /// No description provided for @profileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Профиль сохранён'**
  String get profileSaved;

  /// No description provided for @profileSwitchToCustomer.
  ///
  /// In ru, this message translates to:
  /// **'Перейти в режим клиента'**
  String get profileSwitchToCustomer;

  /// No description provided for @promoBadge.
  ///
  /// In ru, this message translates to:
  /// **'Для дома'**
  String get promoBadge;

  /// No description provided for @promoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чистота и комфорт\nбез лишних забот'**
  String get promoTitle;

  /// No description provided for @property.
  ///
  /// In ru, this message translates to:
  /// **'Объект'**
  String get property;

  /// No description provided for @propertyNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название (напр. Моя квартира)'**
  String get propertyNameHint;

  /// No description provided for @prosCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{нет специалистов} one{{count} специалист} few{{count} специалиста} many{{count} специалистов} other{{count} специалиста}}'**
  String prosCount(int count);

  /// No description provided for @prosEmptyCategory.
  ///
  /// In ru, this message translates to:
  /// **'В вашем городе пока нет специалистов в этой категории.'**
  String get prosEmptyCategory;

  /// No description provided for @prosEmptyCityHint.
  ///
  /// In ru, this message translates to:
  /// **'В этом городе пока мало специалистов. Попробуйте другой город или зайдите позже.'**
  String get prosEmptyCityHint;

  /// No description provided for @prosEmptyNearbyHint.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте увеличить радиус или изменить адрес.'**
  String get prosEmptyNearbyHint;

  /// No description provided for @prosEmptyService.
  ///
  /// In ru, this message translates to:
  /// **'В вашем городе пока нет специалистов, которые оказывают эту услугу.'**
  String get prosEmptyService;

  /// No description provided for @prosEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Специалисты не найдены'**
  String get prosEmptyTitle;

  /// No description provided for @prosForService.
  ///
  /// In ru, this message translates to:
  /// **'Специалисты для этой услуги'**
  String get prosForService;

  /// No description provided for @prosInCategory.
  ///
  /// In ru, this message translates to:
  /// **'Специалисты в этой категории'**
  String get prosInCategory;

  /// No description provided for @prosInCity.
  ///
  /// In ru, this message translates to:
  /// **'Специалисты в вашем городе'**
  String get prosInCity;

  /// No description provided for @prosNearby.
  ///
  /// In ru, this message translates to:
  /// **'Специалисты рядом'**
  String get prosNearby;

  /// No description provided for @providerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Специалист: {name}'**
  String providerLabel(String name);

  /// No description provided for @providerNoServices.
  ///
  /// In ru, this message translates to:
  /// **'Специалист пока не добавил услуги.'**
  String get providerNoServices;

  /// No description provided for @providerServicesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Услуг пока нет. Добавьте первую услугу — это главный шаг, чтобы получать заказы.'**
  String get providerServicesEmpty;

  /// No description provided for @qolqanatPro.
  ///
  /// In ru, this message translates to:
  /// **'Специалист Qolqanat'**
  String get qolqanatPro;

  /// No description provided for @quantity.
  ///
  /// In ru, this message translates to:
  /// **'Кол-во'**
  String get quantity;

  /// No description provided for @radiusKm.
  ///
  /// In ru, this message translates to:
  /// **'{km} км'**
  String radiusKm(int km);

  /// No description provided for @rate1.
  ///
  /// In ru, this message translates to:
  /// **'Плохо'**
  String get rate1;

  /// No description provided for @rate2.
  ///
  /// In ru, this message translates to:
  /// **'Так себе'**
  String get rate2;

  /// No description provided for @rate3.
  ///
  /// In ru, this message translates to:
  /// **'Нормально'**
  String get rate3;

  /// No description provided for @rate4.
  ///
  /// In ru, this message translates to:
  /// **'Хорошо'**
  String get rate4;

  /// No description provided for @rate5.
  ///
  /// In ru, this message translates to:
  /// **'Отлично'**
  String get rate5;

  /// No description provided for @ratingOutOf5.
  ///
  /// In ru, this message translates to:
  /// **'{rating} из 5'**
  String ratingOutOf5(int rating);

  /// No description provided for @reasonOptional.
  ///
  /// In ru, this message translates to:
  /// **'Причина (необязательно)'**
  String get reasonOptional;

  /// No description provided for @record.
  ///
  /// In ru, this message translates to:
  /// **'Запись'**
  String get record;

  /// No description provided for @recordsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} запись} few{{count} записи} many{{count} записей} other{{count} записи}}'**
  String recordsCount(int count);

  /// No description provided for @register.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get register;

  /// No description provided for @registerIWant.
  ///
  /// In ru, this message translates to:
  /// **'Я хочу:'**
  String get registerIWant;

  /// No description provided for @registerRoleCustomer.
  ///
  /// In ru, this message translates to:
  /// **'Заказывать услуги'**
  String get registerRoleCustomer;

  /// No description provided for @registerRoleProvider.
  ///
  /// In ru, this message translates to:
  /// **'Предлагать услуги'**
  String get registerRoleProvider;

  /// No description provided for @registerSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите роль: заказывать услуги или принимать заказы.'**
  String get registerSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте аккаунт Qolqanat'**
  String get registerTitle;

  /// No description provided for @registration.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get registration;

  /// No description provided for @reminder.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание'**
  String get reminder;

  /// No description provided for @remindersCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} напоминание} few{{count} напоминания} many{{count} напоминаний} other{{count} напоминания}}'**
  String remindersCount(int count);

  /// No description provided for @requestHint.
  ///
  /// In ru, this message translates to:
  /// **'Опишите задачу. Специалист ответит в чате, уточнит детали и подтвердит заказ.'**
  String get requestHint;

  /// No description provided for @requestSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена'**
  String get requestSent;

  /// No description provided for @requestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заявка специалисту'**
  String get requestTitle;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @reviewCommentHint.
  ///
  /// In ru, this message translates to:
  /// **'Что понравилось или что можно улучшить?'**
  String get reviewCommentHint;

  /// No description provided for @reviewHelpsOthers.
  ///
  /// In ru, this message translates to:
  /// **'Ваша оценка поможет другим клиентам выбрать специалиста.'**
  String get reviewHelpsOthers;

  /// No description provided for @reviewHowWasIt.
  ///
  /// In ru, this message translates to:
  /// **'Как прошёл заказ?'**
  String get reviewHowWasIt;

  /// No description provided for @reviewNeedsOrderBody.
  ///
  /// In ru, this message translates to:
  /// **'Отзыв можно оставить, когда этот специалист выполнит ваш заказ. Так все отзывы в приложении настоящие.'**
  String get reviewNeedsOrderBody;

  /// No description provided for @reviewNeedsOrderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отзыв после заказа'**
  String get reviewNeedsOrderTitle;

  /// No description provided for @reviewPhotosHint.
  ///
  /// In ru, this message translates to:
  /// **'Покажите, как было и как стало. Так другим проще выбрать мастера'**
  String get reviewPhotosHint;

  /// No description provided for @reviewPhotosTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фото до и после'**
  String get reviewPhotosTitle;

  /// No description provided for @reviewSignInFirst.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы оставить отзыв'**
  String get reviewSignInFirst;

  /// No description provided for @reviewSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Отправить отзыв'**
  String get reviewSubmit;

  /// No description provided for @reviewThanks.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо за отзыв!'**
  String get reviewThanks;

  /// No description provided for @reviews.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get reviews;

  /// No description provided for @reviewsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{нет отзывов} one{{count} отзыв} few{{count} отзыва} many{{count} отзывов} other{{count} отзыва}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет отзывов.'**
  String get reviewsEmpty;

  /// No description provided for @reviewsLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить отзывы.'**
  String get reviewsLoadError;

  /// No description provided for @roleCustomer.
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get roleCustomer;

  /// No description provided for @roleProvider.
  ///
  /// In ru, this message translates to:
  /// **'Специалист'**
  String get roleProvider;

  /// No description provided for @roomsValue.
  ///
  /// In ru, this message translates to:
  /// **'{rooms} комн.'**
  String roomsValue(String rooms);

  /// No description provided for @safeActions.
  ///
  /// In ru, this message translates to:
  /// **'Безопасные действия:'**
  String get safeActions;

  /// No description provided for @safeFirstActions.
  ///
  /// In ru, this message translates to:
  /// **'Безопасные первые действия:'**
  String get safeFirstActions;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @searchByPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Найти по фото'**
  String get searchByPhoto;

  /// No description provided for @searchRadius.
  ///
  /// In ru, this message translates to:
  /// **'Радиус поиска'**
  String get searchRadius;

  /// No description provided for @searchServiceHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти услугу'**
  String get searchServiceHint;

  /// No description provided for @searchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get searchTitle;

  /// No description provided for @seeAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get seeAll;

  /// No description provided for @selectService.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу'**
  String get selectService;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @sendRequest.
  ///
  /// In ru, this message translates to:
  /// **'Отправить заявку'**
  String get sendRequest;

  /// No description provided for @service.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get service;

  /// No description provided for @serviceArea.
  ///
  /// In ru, this message translates to:
  /// **'Район выезда / адрес'**
  String get serviceArea;

  /// No description provided for @serviceExperience.
  ///
  /// In ru, this message translates to:
  /// **'{years, plural, one{Опыт по услуге: {years} год} few{Опыт по услуге: {years} года} many{Опыт по услуге: {years} лет} other{Опыт по услуге: {years} года}}'**
  String serviceExperience(int years);

  /// No description provided for @serviceExperienceOptional.
  ///
  /// In ru, this message translates to:
  /// **'Опыт этой услуги (лет, необязательно)'**
  String get serviceExperienceOptional;

  /// No description provided for @serviceHidden.
  ///
  /// In ru, this message translates to:
  /// **'Скрыта'**
  String get serviceHidden;

  /// No description provided for @serviceNoDescription.
  ///
  /// In ru, this message translates to:
  /// **'Подробности уточните у специалиста.'**
  String get serviceNoDescription;

  /// No description provided for @serviceOptional.
  ///
  /// In ru, this message translates to:
  /// **'Услуга (необязательно)'**
  String get serviceOptional;

  /// No description provided for @servicePriceDisclaimer.
  ///
  /// In ru, this message translates to:
  /// **'Цены указывают сами специалисты. Итоговую стоимость и способ оплаты вы согласуете со специалистом перед началом работы.'**
  String get servicePriceDisclaimer;

  /// No description provided for @serviceShown.
  ///
  /// In ru, this message translates to:
  /// **'Видна клиентам'**
  String get serviceShown;

  /// No description provided for @services.
  ///
  /// In ru, this message translates to:
  /// **'Услуги'**
  String get services;

  /// No description provided for @servicesAndPrices.
  ///
  /// In ru, this message translates to:
  /// **'Услуги и цены'**
  String get servicesAndPrices;

  /// No description provided for @servicesAndPricesHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте услуги, чтобы клиенты могли оформить заказ.'**
  String get servicesAndPricesHint;

  /// No description provided for @servicesCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{нет услуг} one{{count} услуга} few{{count} услуги} many{{count} услуг} other{{count} услуги}}'**
  String servicesCount(int count);

  /// No description provided for @servicesEmptyCategory.
  ///
  /// In ru, this message translates to:
  /// **'В этой категории пока нет активных услуг.'**
  String get servicesEmptyCategory;

  /// No description provided for @servicesEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Услуг пока нет'**
  String get servicesEmptyTitle;

  /// No description provided for @servicesNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Услуги не найдены'**
  String get servicesNotFound;

  /// No description provided for @settingsCity.
  ///
  /// In ru, this message translates to:
  /// **'Город'**
  String get settingsCity;

  /// No description provided for @settingsLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguage;

  /// No description provided for @showMyLocation.
  ///
  /// In ru, this message translates to:
  /// **'Показать, где я'**
  String get showMyLocation;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @signInToOrder.
  ///
  /// In ru, this message translates to:
  /// **'Войти и заказать'**
  String get signInToOrder;

  /// No description provided for @skillsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Навыки: {skills}'**
  String skillsLabel(String skills);

  /// No description provided for @smartPriceEstimate.
  ///
  /// In ru, this message translates to:
  /// **'Умная оценка цены'**
  String get smartPriceEstimate;

  /// No description provided for @sortDefault.
  ///
  /// In ru, this message translates to:
  /// **'По умолчанию'**
  String get sortDefault;

  /// No description provided for @sortRating.
  ///
  /// In ru, this message translates to:
  /// **'По рейтингу'**
  String get sortRating;

  /// No description provided for @sorting.
  ///
  /// In ru, this message translates to:
  /// **'Сортировка'**
  String get sorting;

  /// No description provided for @startWork.
  ///
  /// In ru, this message translates to:
  /// **'Начать работу'**
  String get startWork;

  /// No description provided for @statExperience.
  ///
  /// In ru, this message translates to:
  /// **'Опыт'**
  String get statExperience;

  /// No description provided for @statOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get statOrders;

  /// No description provided for @statRating.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг'**
  String get statRating;

  /// No description provided for @statReviews.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get statReviews;

  /// No description provided for @statusAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждён'**
  String get statusAccepted;

  /// No description provided for @statusCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменён'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершён'**
  String get statusCompleted;

  /// No description provided for @statusHistory.
  ///
  /// In ru, this message translates to:
  /// **'История статусов'**
  String get statusHistory;

  /// No description provided for @statusHistoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'История появится после изменений по заказу.'**
  String get statusHistoryEmpty;

  /// No description provided for @statusInProgress.
  ///
  /// In ru, this message translates to:
  /// **'В работе'**
  String get statusInProgress;

  /// No description provided for @statusPaid.
  ///
  /// In ru, this message translates to:
  /// **'Оплачен'**
  String get statusPaid;

  /// No description provided for @statusPaymentFailed.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка оплаты'**
  String get statusPaymentFailed;

  /// No description provided for @statusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает подтверждения'**
  String get statusPending;

  /// No description provided for @statusRefunded.
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get statusRefunded;

  /// No description provided for @step1.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу и специалиста'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In ru, this message translates to:
  /// **'Опишите задачу и адрес'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In ru, this message translates to:
  /// **'Специалист подтвердит заказ, детали обсудите в чате'**
  String get step3;

  /// No description provided for @subcategories.
  ///
  /// In ru, this message translates to:
  /// **'Подкатегории'**
  String get subcategories;

  /// No description provided for @subcategoriesError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить подкатегории: {error}'**
  String subcategoriesError(String error);

  /// No description provided for @taskDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание задачи'**
  String get taskDescription;

  /// No description provided for @temporarilyUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Временно недоступен'**
  String get temporarilyUnavailable;

  /// No description provided for @time.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get time;

  /// No description provided for @tools.
  ///
  /// In ru, this message translates to:
  /// **'Инструменты'**
  String get tools;

  /// No description provided for @trustChat.
  ///
  /// In ru, this message translates to:
  /// **'Чат с мастером'**
  String get trustChat;

  /// No description provided for @trustPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена известна заранее'**
  String get trustPrice;

  /// No description provided for @trustVerified.
  ///
  /// In ru, this message translates to:
  /// **'Проверенные профили'**
  String get trustVerified;

  /// No description provided for @upcomingReminders.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшие напоминания'**
  String get upcomingReminders;

  /// No description provided for @uploadProblemPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Загрузите фото проблемы'**
  String get uploadProblemPhoto;

  /// No description provided for @urgency.
  ///
  /// In ru, this message translates to:
  /// **'Срочность'**
  String get urgency;

  /// No description provided for @urgencyEmergency.
  ///
  /// In ru, this message translates to:
  /// **'срочно'**
  String get urgencyEmergency;

  /// No description provided for @urgencyHigh.
  ///
  /// In ru, this message translates to:
  /// **'высокая'**
  String get urgencyHigh;

  /// No description provided for @urgencyLow.
  ///
  /// In ru, this message translates to:
  /// **'низкая'**
  String get urgencyLow;

  /// No description provided for @urgencyNormal.
  ///
  /// In ru, this message translates to:
  /// **'обычная'**
  String get urgencyNormal;

  /// No description provided for @validationEmail.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный email'**
  String get validationEmail;

  /// No description provided for @validationFirstName.
  ///
  /// In ru, this message translates to:
  /// **'Введите имя'**
  String get validationFirstName;

  /// No description provided for @validationLastName.
  ///
  /// In ru, this message translates to:
  /// **'Введите фамилию'**
  String get validationLastName;

  /// No description provided for @validationPasswordMin6.
  ///
  /// In ru, this message translates to:
  /// **'Пароль должен быть не короче 6 символов'**
  String get validationPasswordMin6;

  /// No description provided for @validationPasswordMin8.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 символов'**
  String get validationPasswordMin8;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get validationPasswordsMismatch;

  /// No description provided for @validationPhone.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный номер телефона'**
  String get validationPhone;

  /// No description provided for @validationPrice.
  ///
  /// In ru, this message translates to:
  /// **'Укажите корректную цену'**
  String get validationPrice;

  /// No description provided for @verifiedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Проверен'**
  String get verifiedLabel;

  /// No description provided for @viewList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get viewList;

  /// No description provided for @viewMap.
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get viewMap;

  /// No description provided for @visionDescriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: течёт труба под раковиной'**
  String get visionDescriptionHint;

  /// No description provided for @visionIntro.
  ///
  /// In ru, this message translates to:
  /// **'AI определит возможную проблему и предложит специалиста. Результат предварительный.'**
  String get visionIntro;

  /// No description provided for @warrantyNotSpecified.
  ///
  /// In ru, this message translates to:
  /// **'Гарантия не указана'**
  String get warrantyNotSpecified;

  /// No description provided for @warrantyUntil.
  ///
  /// In ru, this message translates to:
  /// **'Гарантия до {date}'**
  String warrantyUntil(String date);

  /// No description provided for @welcomeChooseCity.
  ///
  /// In ru, this message translates to:
  /// **'Выберите город'**
  String get welcomeChooseCity;

  /// No description provided for @welcomeCity.
  ///
  /// In ru, this message translates to:
  /// **'Ваш город'**
  String get welcomeCity;

  /// No description provided for @welcomeCityHint.
  ///
  /// In ru, this message translates to:
  /// **'Город можно сменить в любой момент на главном экране.'**
  String get welcomeCityHint;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In ru, this message translates to:
  /// **'У меня уже есть аккаунт'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get welcomeLanguage;

  /// No description provided for @welcomeStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get welcomeStart;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Смотрите специалистов, цены и отзывы без регистрации. Аккаунт понадобится, только когда решите оформить заказ.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мастера для дома рядом с вами'**
  String get welcomeTitle;

  /// No description provided for @whatNeedsDoing.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно сделать?'**
  String get whatNeedsDoing;

  /// No description provided for @whatToDo.
  ///
  /// In ru, this message translates to:
  /// **'Что сделать'**
  String get whatToDo;

  /// No description provided for @whenConvenient.
  ///
  /// In ru, this message translates to:
  /// **'Когда удобно'**
  String get whenConvenient;

  /// No description provided for @workAddress.
  ///
  /// In ru, this message translates to:
  /// **'Где вы работаете'**
  String get workAddress;

  /// No description provided for @workAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Точный адрес и точка на карте: по ним клиенты видят вас на карте и расстояние до вас.'**
  String get workAddressHint;

  /// No description provided for @writeMessage.
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get writeMessage;

  /// No description provided for @writeToPro.
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get writeToPro;

  /// No description provided for @yearsExperience.
  ///
  /// In ru, this message translates to:
  /// **'{years, plural, one{{years} год опыта} few{{years} года опыта} many{{years} лет опыта} other{{years} года опыта}}'**
  String yearsExperience(int years);

  /// No description provided for @yearsShort.
  ///
  /// In ru, this message translates to:
  /// **'{years} г.'**
  String yearsShort(int years);

  /// No description provided for @yes.
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get yes;

  /// No description provided for @youAreHere.
  ///
  /// In ru, this message translates to:
  /// **'Вы здесь'**
  String get youAreHere;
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
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
