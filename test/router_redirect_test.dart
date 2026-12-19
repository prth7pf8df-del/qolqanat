import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/router/app_router.dart';

String? redirect(
  String location, {
  bool initialized = true,
  bool loggedIn = false,
  bool onboarded = true,
  String? from,
}) => resolveRedirect(
  initialized: initialized,
  loggedIn: loggedIn,
  onboarded: onboarded,
  location: Uri.parse(location).path,
  fullUri: location,
  from: from ?? Uri.parse(location).queryParameters['from'],
);

void main() {
  group('guest', () {
    test('first launch goes to the welcome screen', () {
      expect(redirect('/home', onboarded: false), '/welcome');
      expect(redirect('/welcome', onboarded: false), isNull);
      expect(redirect('/login', onboarded: false), isNull);
    });

    test('can browse the catalogue and profiles', () {
      for (final path in [
        '/home',
        '/categories',
        '/category/plumbing?name=x',
        '/service/3',
        '/provider/7',
        '/address-select',
      ]) {
        expect(redirect(path), isNull, reason: path);
      }
    });

    test('is sent to sign in for actions that need an account', () {
      expect(
        redirect('/create-order?providerId=7&serviceId=2'),
        '/login?from=%2Fcreate-order%3FproviderId%3D7%26serviceId%3D2',
      );
      expect(redirect('/order/5'), '/login?from=%2Forder%2F5');
      expect(redirect('/chat/1'), startsWith('/login?from='));
      expect(redirect('/notifications'), startsWith('/login?from='));
      expect(redirect('/assistant'), startsWith('/login?from='));
    });

    test('splash and welcome lead home once onboarded', () {
      expect(redirect('/splash'), '/home');
      expect(redirect('/welcome'), '/home');
    });
  });

  group('signed in', () {
    test('returns to where the guest was going', () {
      expect(
        redirect(
          '/login?from=%2Fcreate-order%3FproviderId%3D7',
          loggedIn: true,
        ),
        '/create-order?providerId=7',
      );
    });

    test('leaves auth screens for home without a target', () {
      expect(redirect('/login', loggedIn: true), '/home');
      expect(redirect('/register', loggedIn: true), '/home');
      expect(redirect('/splash', loggedIn: true), '/home');
    });

    test('ignores a target that is not an app path', () {
      expect(
        redirect('/login', loggedIn: true, from: 'https://evil.example'),
        '/home',
      );
    });

    test('opens protected screens directly', () {
      expect(redirect('/order/5', loggedIn: true), isNull);
    });
  });

  test('waits on the splash screen until the session is read', () {
    expect(redirect('/home', initialized: false), '/splash');
    expect(redirect('/splash', initialized: false), isNull);
  });
}
