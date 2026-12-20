import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/catalog/presentation/category_services_screen.dart';
import '../../features/catalog/presentation/service_detail_screen.dart';
import '../../features/providers/presentation/provider_detail_screen.dart';
import '../../features/orders/presentation/create_order_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/payments/presentation/cards_screen.dart';
import '../../features/payments/presentation/payment_screen.dart';
import '../../features/reviews/presentation/create_review_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/providers/presentation/provider_profile_edit_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/ai/presentation/assistant_screen.dart';
import '../../features/ai/presentation/vision_screen.dart';
import '../../features/location/presentation/pick_location_screen.dart';
import '../../features/ai/presentation/price_estimate_screen.dart';
import '../../features/home/presentation/my_home_screen.dart';
import '../../features/location/presentation/address_select_screen.dart';
import '../../features/catalog/presentation/categories_screen.dart';
import '../../features/onboarding/data/onboarding_controller.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../l10n/l10n.dart';

/// Screens a guest can open without an account: discovery only. Everything
/// else needs an identifiable customer and sends the guest to sign in,
/// then back to where they were.
const _publicPrefixes = [
  '/home',
  '/categories',
  '/category/',
  '/service/',
  '/provider/',
  '/address-select',
];

bool isPublicLocation(String location) =>
    _publicPrefixes.any((p) => location == p || location.startsWith(p));

/// Pure redirect rules, kept separate from GoRouter so they can be tested.
String? resolveRedirect({
  required bool initialized,
  required bool loggedIn,
  required bool onboarded,
  required String location,
  required String fullUri,
  String? from,
}) {
  final goingAuth = location == '/login' || location == '/register';
  final goingSplash = location == '/splash';
  final goingWelcome = location == '/welcome';

  if (!initialized) return goingSplash ? null : '/splash';
  if (loggedIn) {
    if (goingAuth || goingSplash || goingWelcome) {
      return (from != null && from.startsWith('/')) ? from : '/home';
    }
    return null;
  }
  if (!onboarded && !goingWelcome && !goingAuth) return '/welcome';
  if (onboarded && (goingSplash || goingWelcome)) return '/home';
  if (goingAuth || goingWelcome || isPublicLocation(location)) return null;
  return Uri(path: '/login', queryParameters: {'from': fullUri}).toString();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier();
  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (previous?.initialized != next.initialized ||
        previous?.isAuthenticated != next.isAuthenticated) {
      refresh.bump();
    }
  });
  ref.listen<bool>(onboardingControllerProvider, (_, _) => refresh.bump());
  final router = GoRouter(
    refreshListenable: refresh,
    initialLocation: '/splash',
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      return resolveRedirect(
        initialized: auth.initialized,
        loggedIn: auth.isAuthenticated,
        onboarded: ref.read(onboardingControllerProvider),
        location: state.matchedLocation,
        fullUri: state.uri.toString(),
        from: state.uri.queryParameters['from'],
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/login',
        builder: (_, s) => LoginScreen(from: s.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/register',
        builder: (_, s) => RegisterScreen(
          from: s.uri.queryParameters['from'],
          initialRole: s.uri.queryParameters['role'],
        ),
      ),
      GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: '/home', builder: (_, _) => const AppShell()),
      GoRoute(path: '/address-select', builder: (_, _) => const AddressSelectScreen()),
      GoRoute(
        path: '/category/:slug',
        builder: (context, s) => CategoryServicesScreen(
          slug: s.pathParameters['slug']!,
          name:
              s.uri.queryParameters['name'] ??
              (s.extra is String ? s.extra as String : context.l10n.category),
        ),
      ),
      GoRoute(
        path: '/service/:id',
        builder: (_, state) => ServiceDetailScreen(
          serviceId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/provider/:id',
        builder: (_, s) => ProviderDetailScreen(
          providerId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/create-order',
        builder: (_, s) => CreateOrderScreen(
          providerId: int.parse(s.uri.queryParameters['providerId']!),
          serviceId: int.tryParse(s.uri.queryParameters['serviceId'] ?? ''),
          initialDescription: s.uri.queryParameters['description'],
          analysisId: int.tryParse(s.uri.queryParameters['analysisId'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/order/:id',
        builder: (_, s) =>
            OrderDetailScreen(orderId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, s) => ChatScreen(
          conversationId: int.parse(s.pathParameters['id']!),
          title: s.uri.queryParameters['title'] ?? context.l10n.chat,
        ),
      ),
      GoRoute(
        path: '/payment/:orderId',
        builder: (_, s) =>
            PaymentScreen(orderId: int.parse(s.pathParameters['orderId']!)),
      ),
      GoRoute(
        path: '/review/:orderId',
        builder: (_, s) => CreateReviewScreen(
          orderId: int.parse(s.pathParameters['orderId']!),
          providerId: int.parse(s.uri.queryParameters['providerId']!),
        ),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/edit-provider-profile',
        builder: (_, _) => const ProviderProfileEditScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/assistant',
        builder: (_, s) => AssistantScreen(conversationId: int.tryParse(s.uri.queryParameters['id'] ?? '')),
      ),
      GoRoute(path: '/vision', builder: (_, _) => const VisionScreen()),
      GoRoute(
        path: '/pick-location',
        builder: (_, s) => PickLocationScreen(
          lat: double.tryParse(s.uri.queryParameters['lat'] ?? ''),
          lng: double.tryParse(s.uri.queryParameters['lng'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/price-estimate',
        builder: (_, _) => const PriceEstimateScreen(),
      ),
      GoRoute(path: '/my-home', builder: (_, _) => const MyHomeScreen()),
      GoRoute(path: '/cards', builder: (_, _) => const CardsScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void bump() => notifyListeners();
}
