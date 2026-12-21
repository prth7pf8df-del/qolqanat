// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutApp => 'About the app';

  @override
  String get aboutLegalese => 'Find home service pros in Kazakhstan.';

  @override
  String get aboutMe => 'About me';

  @override
  String get aboutMeHint => 'In short: experience, specialty, how you work';

  @override
  String get aboutService => 'About this service';

  @override
  String get accept => 'Accept';

  @override
  String get acceptOrder => 'Accept order';

  @override
  String get acceptingOrders => 'Accepting orders';

  @override
  String get acceptingOrdersOff =>
      'You\'re temporarily hidden from availability search';

  @override
  String get acceptingOrdersOn => 'Customers can send you requests';

  @override
  String get acceptingOrdersToggle => 'Accepting orders';

  @override
  String get account => 'Account';

  @override
  String get add => 'Add';

  @override
  String get addCard => 'Add card';

  @override
  String get addEquipment => 'Add an appliance';

  @override
  String get addFirstService => 'Add your first service';

  @override
  String get addService => 'Add a service';

  @override
  String get address => 'Address';

  @override
  String get addressLandmark => 'Address or landmark (optional)';

  @override
  String get addressLandmarkHint => 'For example: 10 Abay St';

  @override
  String get addressNotSpecified => 'No address given';

  @override
  String get aiAsk => 'Ask AI';

  @override
  String get aiAskNew => 'Ask';

  @override
  String get aiAssistant => 'AI assistant';

  @override
  String get aiChatsTitle => 'AI assistant';

  @override
  String get aiEntrySubtitle =>
      'Describe the problem or send a photo. AI suggests the service and a rough price.';

  @override
  String get aiEntryTitle => 'Not sure who to call?';

  @override
  String get aiExample1 => 'The kitchen tap is leaking, what should I do?';

  @override
  String get aiExample2 => 'How much is a deep clean of a 2-room flat?';

  @override
  String get aiExample3 => 'The air conditioner barely cools';

  @override
  String get aiHistoryEmpty =>
      'Describe the problem or send a photo: AI finds what\'s wrong, a rough price and a pro.';

  @override
  String get aiPhotoHint => 'Snap the problem, AI tells you who to call';

  @override
  String get aiPhotoNew => 'By photo';

  @override
  String get aiThinking => 'Thinking…';

  @override
  String get aiTryAsking => 'For example';

  @override
  String get aiUnavailable =>
      'The AI assistant is unavailable right now. Try later or pick a service in the catalogue.';

  @override
  String get allCategories => 'All categories';

  @override
  String get allOrders => 'All orders';

  @override
  String get allServicesAdded => 'All available services are already added.';

  @override
  String get amountDue => 'Amount due';

  @override
  String get analysisResult => 'Analysis result';

  @override
  String get analyze => 'Analyze';

  @override
  String get appTitle => 'Qolqanat';

  @override
  String get approxPrice => 'Approximate price';

  @override
  String get areaSqm => 'Area (m²)';

  @override
  String get areaSqmComma => 'Area, m²';

  @override
  String areaValue(String area) {
    return '$area m²';
  }

  @override
  String get available => 'Available';

  @override
  String get back => 'Back';

  @override
  String get bankOther => 'Other bank';

  @override
  String get basedOnOffers => 'Based on offers';

  @override
  String get basedOnOrders => 'Based on orders';

  @override
  String get basics => 'Basics';

  @override
  String get basicsHint => 'Customers see this on your profile.';

  @override
  String get bookNow => 'Book';

  @override
  String get brandModel => 'Brand/model';

  @override
  String builtYear(String year) {
    return 'Built in $year';
  }

  @override
  String get calculate => 'Calculate';

  @override
  String get call => 'Call';

  @override
  String callConfirmTitle(String name) {
    return 'Call $name?';
  }

  @override
  String get callFailed => 'Couldn\'t start the call';

  @override
  String get camera => 'Camera';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelOrderConfirm => 'Cancel this order?';

  @override
  String get cancelReason => 'Cancellation reason';

  @override
  String get cardAdded => 'Card added';

  @override
  String get cardDefault => 'Default';

  @override
  String get cardDelete => 'Remove card';

  @override
  String get cardDeleteConfirm => 'Remove this card?';

  @override
  String cardExpires(String date) {
    return 'until $date';
  }

  @override
  String get cardExpiry => 'Expiry (MM/YY)';

  @override
  String get cardExpiryInvalid => 'Check the expiry date';

  @override
  String get cardMakeDefault => 'Make default';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cardNumberInvalid => 'Check the card number';

  @override
  String get cardsEmpty => 'No cards yet';

  @override
  String get cardsEmptyHint => 'Add a card to pay for orders in the app.';

  @override
  String get cardsTestBanner =>
      'Test mode. Nothing is charged. The card number never leaves your phone: only the bank and the last 4 digits are saved.';

  @override
  String get categories => 'Categories';

  @override
  String categoriesLoadError(String error) {
    return 'Couldn\'t load categories: $error';
  }

  @override
  String get categoriesNotFound => 'No categories found';

  @override
  String get category => 'Category';

  @override
  String categoryLabel(String name) {
    return 'Category: $name';
  }

  @override
  String get changeLocation => 'Change city or address';

  @override
  String get chat => 'Chat';

  @override
  String get chatEmptySubtitle => 'Send the first message.';

  @override
  String get chatEmptyTitle => 'No messages yet';

  @override
  String get chatUnavailable => 'Chat isn\'t available yet';

  @override
  String get chooseBank => 'Your bank';

  @override
  String get chooseBankError => 'Choose a bank';

  @override
  String get chooseCard => 'Choose a card';

  @override
  String get choosePhotoFirst => 'Choose a photo first';

  @override
  String get choosePro => 'Choose a pro';

  @override
  String get chooseService => 'Choose a service';

  @override
  String get cityAlmaty => 'Almaty';

  @override
  String get cityAstana => 'Astana';

  @override
  String get cityKyzylorda => 'Kyzylorda';

  @override
  String get cityNotSpecified => 'City not specified';

  @override
  String get citySheetHint => 'We\'ll show pros who work in this city.';

  @override
  String get comment => 'Notes';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get completeOrder => 'Complete order';

  @override
  String get confidence => 'Confidence';

  @override
  String get configure => 'Set up';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get conversationsEmpty => 'No messages yet';

  @override
  String get copyNumber => 'Copy number';

  @override
  String get createAccount => 'Create account';

  @override
  String customerLabel(String name) {
    return 'Customer: $name';
  }

  @override
  String get customerOrders => 'Customer orders';

  @override
  String get dashboardAccepting => 'You\'re accepting orders';

  @override
  String get dashboardAcceptingHint => 'Customers can send you requests.';

  @override
  String get dashboardActive => 'Active';

  @override
  String get dashboardCompleted => 'Completed';

  @override
  String get dashboardNew => 'New';

  @override
  String get dashboardNewRequests => 'New requests';

  @override
  String get dashboardNoRequests =>
      'No new requests yet. When a customer books you, it appears here.';

  @override
  String get dashboardNotAccepting => 'Order intake is off';

  @override
  String get dashboardNotAcceptingHint =>
      'Turn on availability in your profile when you\'re ready.';

  @override
  String get dashboardSubtitle => 'Just what matters right now.';

  @override
  String get date => 'Date';

  @override
  String get decline => 'Decline';

  @override
  String get declineRequestConfirm => 'Decline this request?';

  @override
  String get declineRequestHint =>
      'The customer will see that the order was cancelled.';

  @override
  String get declinedByProvider => 'Declined by the pro';

  @override
  String get defaultAddress => 'Default address';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your profile, addresses, AI history and notifications are deleted and your pro profile is hidden. Orders and chats stay with the other side without your name or phone. This can\'t be undone.';

  @override
  String get deleteAccountBodyCustomer =>
      'Your profile, addresses, AI history and notifications are deleted. Orders and chats stay with the pros without your name or phone. This can\'t be undone.';

  @override
  String get deleteAccountConfirm =>
      'I understand the account can\'t be restored';

  @override
  String get deleteAccountDone => 'Account deleted';

  @override
  String get deleteAccountPassword => 'Enter your password to confirm';

  @override
  String get deleteAccountTitle => 'Delete your account for good?';

  @override
  String get deleteAccountWrongPassword => 'Wrong password';

  @override
  String get deleteOfferConfirm => 'Delete this offer?';

  @override
  String get deleteOfferHint =>
      'An offer can\'t be deleted while it has an active order.';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get demoLabel => 'Demo';

  @override
  String get describeProblemHint => 'Describe the problem...';

  @override
  String get description => 'Description';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get detectedObject => 'Object';

  @override
  String get displayName => 'Name or business name';

  @override
  String dueDate(String date) {
    return 'Due: $date';
  }

  @override
  String get edit => 'Edit';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get emailLabel => 'Email';

  @override
  String get emergencyWarning =>
      '⚠️ This may be an emergency. If anyone is in danger, call emergency services.';

  @override
  String get equipment => 'Appliance';

  @override
  String get equipmentAndWarranty => 'Appliances and warranties';

  @override
  String equipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appliances',
      one: '$count appliance',
    );
    return '$_temp0';
  }

  @override
  String get equipmentNameHint => 'Name (e.g. Air conditioner)';

  @override
  String get errorConnection =>
      'Can\'t reach the server. Check your internet connection.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorGoogleFailed => 'Google Sign-In failed. Please try again.';

  @override
  String get errorGoogleNoToken => 'Google did not return a sign-in token.';

  @override
  String get errorGoogleNotConfigured =>
      'Google Sign-In is not configured for this build.';

  @override
  String get errorNoTokens => 'The server did not return sign-in tokens.';

  @override
  String errorPrefixed(String error) {
    return 'Error: $error';
  }

  @override
  String get errorServer => 'Server error. Please try again a bit later.';

  @override
  String get errorSessionExpired =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorTimeout =>
      'The server is taking too long. Check your connection and try again.';

  @override
  String get errorUnauthorized => 'Incorrect email or password.';

  @override
  String get estimateDisclaimer =>
      'This is a rough estimate, not an offer or a final price.';

  @override
  String get exactAddress => 'Exact address';

  @override
  String get experienceYearsLabel => 'Experience (years)';

  @override
  String get extraCosts => 'Extra costs';

  @override
  String get factors => 'Factors:';

  @override
  String get filterAccepted => 'Confirmed';

  @override
  String get filterAll => 'All';

  @override
  String get filterCancelled => 'Cancelled';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get filterInProgress => 'In progress';

  @override
  String get filterPending => 'Pending';

  @override
  String get findNearestHint => 'Share where you are to find the nearest pro';

  @override
  String get findOtherPros => 'Find a pro';

  @override
  String get findService => 'Find a service';

  @override
  String get findServiceInCategory => 'Find a service in this category';

  @override
  String get firstName => 'First name';

  @override
  String get fromLabel => 'from';

  @override
  String get gallery => 'Gallery';

  @override
  String get greetDay => 'Good afternoon';

  @override
  String get greetEvening => 'Good evening';

  @override
  String get greetMorning => 'Good morning';

  @override
  String get guestBecomeProvider => 'I\'m a pro: offer my services';

  @override
  String get guestChatsMessage =>
      'A chat with a pro opens when you place an order.';

  @override
  String get guestChatsTitle => 'Sign in to message pros';

  @override
  String get guestOrdersMessage =>
      'You need an account to book and track orders. You can browse pros without one.';

  @override
  String get guestOrdersTitle => 'Sign in to see your orders';

  @override
  String get guestProfileMessage =>
      'Sign in to book services, message pros and leave reviews.';

  @override
  String get guestProfileTitle => 'You\'re browsing as a guest';

  @override
  String get haveAccount => 'Already have an account? ';

  @override
  String get helloFallback => 'there';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get heroTitle => 'What needs doing at home?';

  @override
  String get homeHeadline => 'Home services,\nall in one place';

  @override
  String get homeSearchHint => 'Find a service or a pro';

  @override
  String get homeServicesPro => 'Home services pro';

  @override
  String get homeSubheadline =>
      'Compare pros by price, reviews and experience.';

  @override
  String get hoursOptional => 'Estimated hours (optional)';

  @override
  String get howItWorks => 'How it works';

  @override
  String kmFromYou(String km) {
    return '$km km away';
  }

  @override
  String get labor => 'Labour';

  @override
  String get lastName => 'Last name';

  @override
  String get leaveReview => 'Leave a review';

  @override
  String get locationDetect => 'Use my location';

  @override
  String get locationDetectShort => 'Locate';

  @override
  String get locationDetecting => 'Locating...';

  @override
  String get locationErrorDenied =>
      'Location access was not granted. You can still search by city.';

  @override
  String get locationErrorDeniedForever =>
      'Location access is blocked in your phone settings. Allow it there or search by city.';

  @override
  String get locationErrorFailed =>
      'Couldn\'t get your location. Try again or search by city.';

  @override
  String get locationErrorServiceDisabled =>
      'Location services are off. Turn them on or choose a city.';

  @override
  String get locationFound => 'Location found';

  @override
  String get locationMine => 'My location';

  @override
  String get locationPickedPoint => 'Selected point';

  @override
  String get locationPreciseHint =>
      'Share your location to sort pros by distance. Otherwise we show every pro in the selected city.';

  @override
  String get locationPreciseTitle => 'Search near me';

  @override
  String get locationReset => 'Reset';

  @override
  String get locationScreenTitle => 'City and address';

  @override
  String get loginSubtitle => 'Sign in to book services and message pros.';

  @override
  String get loginSubtitleForAction =>
      'Sign in or create an account to continue. We\'ll bring you right back.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirm => 'Sign out of your account?';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get maintenanceHistory => 'Maintenance history';

  @override
  String get maintenanceRecord => 'Maintenance record';

  @override
  String get maintenanceWorkHint => 'Work (e.g. AC cleaning)';

  @override
  String get mapHint => 'Pick a pro from the list below to open their profile.';

  @override
  String mapLoadError(String error) {
    return 'Couldn\'t load the map: $error';
  }

  @override
  String get mapLoading => 'Loading map...';

  @override
  String get mapSdkMissing =>
      'The 2GIS map isn\'t configured in this build. The list of pros still works.';

  @override
  String get mapSearchHint => 'Search pros...';

  @override
  String get mapTitle => 'Pros map';

  @override
  String get mapUnavailable => 'The map is temporarily unavailable';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get matchingPros => 'Matching pros';

  @override
  String get matchingProsColon => 'Matching pros:';

  @override
  String get materials => 'Materials';

  @override
  String get messageHint => 'Message...';

  @override
  String get messages => 'Messages';

  @override
  String get myCards => 'My cards';

  @override
  String get myOrders => 'My orders';

  @override
  String get mySavedAddresses => 'My addresses';

  @override
  String get navChats => 'Chats';

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSearch => 'Search';

  @override
  String get navWorkspace => 'Workspace';

  @override
  String get nearestOpen => 'Open profile';

  @override
  String get nearestPro => 'Nearest pro';

  @override
  String get needsInspection => 'Inspection needed';

  @override
  String get newPro => 'New pro';

  @override
  String get newProperty => 'New property';

  @override
  String get no => 'No';

  @override
  String get noAccount => 'No account? ';

  @override
  String get noProperties => 'No properties';

  @override
  String get noPropertiesHint =>
      'Add an apartment or house to keep its records, appliances and reminders.';

  @override
  String get noRatingYet => '—';

  @override
  String get noReviews => 'No reviews';

  @override
  String get notSpecifiedF => 'Not specified';

  @override
  String get notSpecifiedM => 'Not specified';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsEmptySubtitle =>
      'Updates about your orders and messages will appear here.';

  @override
  String get offerDescription => 'Offer description';

  @override
  String get onboardText1 =>
      'Cleaning, plumbing, electrics, appliance repair and more.';

  @override
  String get onboardTitle1 => 'Home pros in your city';

  @override
  String get open => 'Open';

  @override
  String get openInMap => 'Open in map';

  @override
  String get orContinue => 'or';

  @override
  String get orderAddressHint => 'City, street, building, apartment';

  @override
  String get orderAddressLabel => 'Order address';

  @override
  String get orderAddressRequired => 'Enter the address';

  @override
  String get orderAfterConfirm =>
      'Once confirmed, the order appears in My orders.';

  @override
  String get orderApartment => 'Apartment, entrance, floor';

  @override
  String get orderCheckout => 'Place an order';

  @override
  String get orderComment => 'Order notes';

  @override
  String get orderCommentHint =>
      'Describe the job: what needs doing and when suits you';

  @override
  String get orderCreated => 'Order created';

  @override
  String orderNumber(int id) {
    return 'Order #$id';
  }

  @override
  String get orderPointWhy => 'The pro sees the exact spot on the map';

  @override
  String get orderService => 'Book a service';

  @override
  String get orderStatusUpdated => 'Order status updated';

  @override
  String ordersDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '$count order',
      zero: 'no orders',
    );
    return '$_temp0';
  }

  @override
  String get ordersEmpty => 'No orders yet';

  @override
  String get ordersEmptyCustomer =>
      'Pick a service and place your first order.';

  @override
  String get ordersEmptyProvider =>
      'When a customer books you, the order appears here.';

  @override
  String get password => 'Password';

  @override
  String get passwordRepeat => 'Repeat password';

  @override
  String get payByCardNotice =>
      'This is a test payment: no real payment service is connected yet, and the card is not charged.';

  @override
  String get payByCardTest => 'By card (test mode)';

  @override
  String get payByCardTestHint => 'Try paying in the app, nothing is charged';

  @override
  String get payConfirmMethod => 'Confirm payment method';

  @override
  String get payDirect => 'Pay the pro directly';

  @override
  String get payDirectChosen => 'Paying the pro directly';

  @override
  String get payDirectChosenHint => 'Settle up once the job is done.';

  @override
  String get payDirectHint => 'Cash or transfer after the job';

  @override
  String get payDirectNotice =>
      'You pay the pro directly once the job is done and checked. Qolqanat does not charge your card.';

  @override
  String get payOnline => 'Card in the app';

  @override
  String get payOnlineSoon => 'Coming soon';

  @override
  String get payPaid => 'Paid';

  @override
  String get payTest => 'Pay (test)';

  @override
  String get payment => 'Payment';

  @override
  String get paymentAwaiting => 'Awaiting payment';

  @override
  String get paymentCash => 'Cash to the pro';

  @override
  String get paymentCashHint => 'Pay when the job is done';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentMethodSaved => 'Payment method saved';

  @override
  String get paymentPaidTest => 'Paid (test)';

  @override
  String get paymentPayTest => 'Make a test payment';

  @override
  String get paymentSaveMethod => 'Save payment method';

  @override
  String get paymentTestCard => 'Test card';

  @override
  String get paymentTestCardHint => 'Simulated successful payment';

  @override
  String get paymentTestDone => 'Test payment completed';

  @override
  String get paymentTestNotice =>
      'This is a test payment module. Real cards aren\'t accepted and no money is charged.';

  @override
  String get perHour => 'per hour';

  @override
  String get perHourTitle => 'Per hour';

  @override
  String get perService => 'per service';

  @override
  String get perServiceTitle => 'Per service';

  @override
  String get perSquareMeter => 'per m²';

  @override
  String get perSquareMeterTitle => 'Per m²';

  @override
  String get phone => 'Phone';

  @override
  String get phoneCopied => 'Number copied';

  @override
  String get photo => 'Photo';

  @override
  String get photoAfter => 'After';

  @override
  String get photoAnalysis => 'Photo analysis';

  @override
  String get photoBefore => 'Before';

  @override
  String get photoMessage => 'Problem photo';

  @override
  String get photoProblemAnalysis => 'Photo problem analysis';

  @override
  String get photosOptional => 'Photos (optional)';

  @override
  String get pickOnMap => 'Pick the point on the map';

  @override
  String get pickOnMapHint => 'Move the map so the pin sits on your address.';

  @override
  String get pickThisPoint => 'Use this point';

  @override
  String get pointOnMapChange => 'Tap to change';

  @override
  String get pointOnMapSet => 'Map point set';

  @override
  String get pointOnMapWhy => 'Without a point you won\'t show on the map';

  @override
  String get popularServices => 'Popular services';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get portfolioEmpty => 'No photos yet.';

  @override
  String get portfolioHint => 'Add photos of your completed work.';

  @override
  String get portfolioLimit => 'You can add up to 12 photos to your portfolio.';

  @override
  String get possibleCauses => 'Possible causes:';

  @override
  String get possibleProblem => 'Possible problem';

  @override
  String get preferences => 'Preferences';

  @override
  String get preliminaryEstimate => 'Rough estimate';

  @override
  String get price => 'Price';

  @override
  String get priceByAgreement => 'By agreement';

  @override
  String get priceByPhoto => 'Estimate the price from a photo';

  @override
  String get priceByPhotoHint =>
      'Snap the problem: AI identifies the job and we price it from pros\' rates';

  @override
  String get priceCalculating => 'Pricing from pros\' rates…';

  @override
  String get priceEstimate => 'Price estimate';

  @override
  String get priceEstimateIntro =>
      'A rough estimate based on marketplace data and your job details. It isn\'t a binding offer.';

  @override
  String get priceFixed => 'Fixed price';

  @override
  String priceFrom(String price) {
    return 'from $price';
  }

  @override
  String get priceNegotiable => 'Price negotiable';

  @override
  String get priceOnRequest => 'Price on request';

  @override
  String get priceTenge => 'Price (₸)';

  @override
  String get priceUnit => 'Unit';

  @override
  String get proBannerAction => 'Become a pro';

  @override
  String get proBannerSubtitle => 'Get orders from customers in your city.';

  @override
  String get proBannerTitle => 'Are you a pro?';

  @override
  String get proChatsTitle => 'Chats with pros';

  @override
  String get profileAndServices => 'Profile and services';

  @override
  String get profileAndServicesHint =>
      'Update your description, prices and availability.';

  @override
  String get profileAppMode => 'App mode';

  @override
  String get profileBecomeProvider => 'Become a pro';

  @override
  String get profileMyHome => 'My home';

  @override
  String get profilePersonalData => 'Personal details';

  @override
  String get profileProviderProfile => 'Pro profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileSwitchToCustomer => 'Switch to customer mode';

  @override
  String get promoBadge => 'For your home';

  @override
  String get promoTitle => 'A clean, comfortable\nhome without the hassle';

  @override
  String get property => 'Property';

  @override
  String get propertyNameHint => 'Name (e.g. My apartment)';

  @override
  String prosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pros',
      one: '$count pro',
      zero: 'no pros',
    );
    return '$_temp0';
  }

  @override
  String get prosEmptyCategory => 'No pros in this category in your city yet.';

  @override
  String get prosEmptyCityHint =>
      'There aren\'t many pros in this city yet. Try another city or check back later.';

  @override
  String get prosEmptyNearbyHint =>
      'Try a larger radius or a different address.';

  @override
  String get prosEmptyService => 'No pros offer this service in your city yet.';

  @override
  String get prosEmptyTitle => 'No pros found';

  @override
  String get prosForService => 'Pros for this service';

  @override
  String get prosInCategory => 'Pros in this category';

  @override
  String get prosInCity => 'Pros in your city';

  @override
  String get prosNearby => 'Pros near you';

  @override
  String providerLabel(String name) {
    return 'Pro: $name';
  }

  @override
  String get providerNoServices => 'This pro hasn\'t added services yet.';

  @override
  String get providerServicesEmpty =>
      'No services yet. Add your first one: it\'s the key step to getting orders.';

  @override
  String get qolqanatPro => 'Qolqanat pro';

  @override
  String get quantity => 'Quantity';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get rate1 => 'Poor';

  @override
  String get rate2 => 'Fair';

  @override
  String get rate3 => 'Good';

  @override
  String get rate4 => 'Very good';

  @override
  String get rate5 => 'Excellent';

  @override
  String ratingOutOf5(int rating) {
    return '$rating out of 5';
  }

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get record => 'Record';

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String get register => 'Sign up';

  @override
  String get registerIWant => 'I want to:';

  @override
  String get registerRoleCustomer => 'Book services';

  @override
  String get registerRoleProvider => 'Offer services';

  @override
  String get registerSubtitle => 'Choose a role: book services or take orders.';

  @override
  String get registerTitle => 'Create your Qolqanat account';

  @override
  String get registration => 'Sign up';

  @override
  String get reminder => 'Reminder';

  @override
  String remindersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '$count reminder',
    );
    return '$_temp0';
  }

  @override
  String get requestHint =>
      'Describe the job. The pro replies in chat, clarifies details and confirms the order.';

  @override
  String get requestSent => 'Request sent';

  @override
  String get requestTitle => 'Request to a pro';

  @override
  String get retry => 'Retry';

  @override
  String get reviewCommentHint => 'What did you like, or what could be better?';

  @override
  String get reviewHelpsOthers =>
      'Your rating helps other customers choose a pro.';

  @override
  String get reviewHowWasIt => 'How did it go?';

  @override
  String get reviewNeedsOrderBody =>
      'You can review this pro once they\'ve completed your order. That keeps every review in the app genuine.';

  @override
  String get reviewNeedsOrderTitle => 'Review after an order';

  @override
  String get reviewPhotosHint =>
      'Show how it was and how it turned out. It helps others choose a specialist';

  @override
  String get reviewPhotosTitle => 'Before and after photos';

  @override
  String get reviewSignInFirst => 'Sign in to leave a review';

  @override
  String get reviewSubmit => 'Submit review';

  @override
  String get reviewThanks => 'Thanks for your review!';

  @override
  String get reviews => 'Reviews';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '$count review',
      zero: 'no reviews',
    );
    return '$_temp0';
  }

  @override
  String get reviewsEmpty => 'No reviews yet.';

  @override
  String get reviewsLoadError => 'Couldn\'t load reviews.';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleProvider => 'Pro';

  @override
  String roomsValue(String rooms) {
    return '$rooms rooms';
  }

  @override
  String get safeActions => 'Safe steps:';

  @override
  String get safeFirstActions => 'Safe first steps:';

  @override
  String get save => 'Save';

  @override
  String get searchByPhoto => 'Search by photo';

  @override
  String get searchRadius => 'Search radius';

  @override
  String get searchServiceHint => 'Find a service';

  @override
  String get searchTitle => 'Search';

  @override
  String get seeAll => 'See all';

  @override
  String get selectService => 'Choose a service';

  @override
  String get send => 'Send';

  @override
  String get sendRequest => 'Send request';

  @override
  String get service => 'Service';

  @override
  String get serviceArea => 'Service area / address';

  @override
  String serviceExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Experience with this service: $years years',
      one: 'Experience with this service: $years year',
    );
    return '$_temp0';
  }

  @override
  String get serviceExperienceOptional =>
      'Experience with this service (years, optional)';

  @override
  String get serviceHidden => 'Hidden';

  @override
  String get serviceNoDescription => 'Ask the pro for details.';

  @override
  String get serviceOptional => 'Service (optional)';

  @override
  String get servicePriceDisclaimer =>
      'Prices are set by the pros. You agree on the final price and payment method with the pro before work starts.';

  @override
  String get serviceShown => 'Visible to clients';

  @override
  String get services => 'Services';

  @override
  String get servicesAndPrices => 'Services and prices';

  @override
  String get servicesAndPricesHint => 'Add services so customers can book you.';

  @override
  String servicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '$count service',
      zero: 'no services',
    );
    return '$_temp0';
  }

  @override
  String get servicesEmptyCategory =>
      'There are no active services in this category yet.';

  @override
  String get servicesEmptyTitle => 'No services yet';

  @override
  String get servicesNotFound => 'No services found';

  @override
  String get settingsCity => 'City';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get showMyLocation => 'Show where I am';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInToOrder => 'Sign in to book';

  @override
  String skillsLabel(String skills) {
    return 'Skills: $skills';
  }

  @override
  String get smartPriceEstimate => 'Smart price estimate';

  @override
  String get sortDefault => 'Default';

  @override
  String get sortRating => 'By rating';

  @override
  String get sorting => 'Sort';

  @override
  String get startWork => 'Start work';

  @override
  String get statExperience => 'Experience';

  @override
  String get statOrders => 'Orders';

  @override
  String get statRating => 'Rating';

  @override
  String get statReviews => 'Reviews';

  @override
  String get statusAccepted => 'Confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusHistory => 'Status history';

  @override
  String get statusHistoryEmpty => 'History appears once the order changes.';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPaymentFailed => 'Payment failed';

  @override
  String get statusPending => 'Awaiting confirmation';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get step1 => 'Pick a service and a pro';

  @override
  String get step2 => 'Describe the job and address';

  @override
  String get step3 => 'The pro confirms the order; sort out details in chat';

  @override
  String get subcategories => 'Subcategories';

  @override
  String subcategoriesError(String error) {
    return 'Couldn\'t load subcategories: $error';
  }

  @override
  String get taskDescription => 'Job description';

  @override
  String get temporarilyUnavailable => 'Temporarily unavailable';

  @override
  String get time => 'Time';

  @override
  String get tools => 'Tools';

  @override
  String get trustChat => 'Chat with the pro';

  @override
  String get trustPrice => 'Price agreed upfront';

  @override
  String get trustVerified => 'Verified profiles';

  @override
  String get upcomingReminders => 'Upcoming reminders';

  @override
  String get uploadProblemPhoto => 'Upload a photo of the problem';

  @override
  String get urgency => 'Urgency';

  @override
  String get urgencyEmergency => 'emergency';

  @override
  String get urgencyHigh => 'high';

  @override
  String get urgencyLow => 'low';

  @override
  String get urgencyNormal => 'normal';

  @override
  String get validationEmail => 'Enter a valid email';

  @override
  String get validationFirstName => 'Enter your first name';

  @override
  String get validationLastName => 'Enter your last name';

  @override
  String get validationPasswordMin6 => 'Password must be at least 6 characters';

  @override
  String get validationPasswordMin8 => 'At least 8 characters';

  @override
  String get validationPasswordsMismatch => 'Passwords don\'t match';

  @override
  String get validationPhone => 'Enter a valid phone number';

  @override
  String get validationPrice => 'Enter a valid price';

  @override
  String get verifiedLabel => 'Verified';

  @override
  String get viewList => 'List';

  @override
  String get viewMap => 'Map';

  @override
  String get visionDescriptionHint =>
      'For example: the pipe under the sink is leaking';

  @override
  String get visionIntro =>
      'AI will suggest what the problem might be and which pro can help. The result is preliminary.';

  @override
  String get warrantyNotSpecified => 'No warranty given';

  @override
  String warrantyUntil(String date) {
    return 'Warranty until $date';
  }

  @override
  String get welcomeChooseCity => 'Choose a city';

  @override
  String get welcomeCity => 'Your city';

  @override
  String get welcomeCityHint =>
      'You can change the city any time from the home screen.';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get welcomeLanguage => 'Language';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeSubtitle =>
      'Browse pros, prices and reviews without signing up. You\'ll only need an account when you\'re ready to book.';

  @override
  String get welcomeTitle => 'Home pros near you';

  @override
  String get whatNeedsDoing => 'What needs doing?';

  @override
  String get whatToDo => 'What to do';

  @override
  String get whenConvenient => 'When suits you';

  @override
  String get workAddress => 'Where you work';

  @override
  String get workAddressHint =>
      'Exact address and map point: clients see you on the map and how far you are.';

  @override
  String get writeMessage => 'Message';

  @override
  String get writeToPro => 'Message';

  @override
  String yearsExperience(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years of experience',
      one: '$years year of experience',
    );
    return '$_temp0';
  }

  @override
  String yearsShort(int years) {
    return '$years yr';
  }

  @override
  String get yes => 'Yes';

  @override
  String get youAreHere => 'You are here';
}
