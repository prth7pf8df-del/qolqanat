import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/catalog/presentation/category_services_screen.dart';
import '../../features/providers/presentation/provider_detail_screen.dart';
import '../../features/orders/presentation/create_order_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/payments/presentation/payment_screen.dart';
import '../../features/reviews/presentation/create_review_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/providers/presentation/provider_profile_edit_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final initialized = auth.initialized;
      final loggedIn = auth.isAuthenticated;
      final loc = state.matchedLocation;
      final goingAuth = loc == '/login' || loc == '/register';
      final goingSplash = loc == '/splash';

      if (!initialized) return '/splash';
      if (!loggedIn && !goingAuth) return '/login';
      if (loggedIn && (goingAuth || goingSplash)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, __) => const AppShell()),
      GoRoute(path: '/category/:slug', builder: (_, s) => CategoryServicesScreen(slug: s.pathParameters['slug']!, name: s.uri.queryParameters['name'] ?? 'Категория')),
      GoRoute(path: '/provider/:id', builder: (_, s) => ProviderDetailScreen(providerId: int.parse(s.pathParameters['id']!))),
      GoRoute(path: '/create-order', builder: (_, s) => CreateOrderScreen(
        providerId: int.parse(s.uri.queryParameters['providerId']!),
        serviceId: int.tryParse(s.uri.queryParameters['serviceId'] ?? ''),
      )),
      GoRoute(path: '/order/:id', builder: (_, s) => OrderDetailScreen(orderId: int.parse(s.pathParameters['id']!))),
      GoRoute(path: '/chat/:id', builder: (_, s) => ChatScreen(conversationId: int.parse(s.pathParameters['id']!), title: s.uri.queryParameters['title'] ?? 'Чат')),
      GoRoute(path: '/payment/:orderId', builder: (_, s) => PaymentScreen(orderId: int.parse(s.pathParameters['orderId']!))),
      GoRoute(path: '/review/:orderId', builder: (_, s) => CreateReviewScreen(orderId: int.parse(s.pathParameters['orderId']!), providerId: int.parse(s.uri.queryParameters['providerId']!))),
      GoRoute(path: '/edit-profile', builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: '/edit-provider-profile', builder: (_, __) => const ProviderProfileEditScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
    ],
  );
});
