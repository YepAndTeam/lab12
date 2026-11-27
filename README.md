# LW12 · Campus Store

A three-screen Flutter application for Narxoz University's Advanced State Management lab.

Run `flutter pub get` and `flutter run`. Sign in with `student@narxoz.kz` and `123456`. Authentication is simulated locally. Add products more than once to increase the quantity. Each removal takes one unit out of the cart. Prices are in whole tenge.

## Verification

Run `flutter analyze` and `flutter test`. The widget test covers invalid credentials, loading, successful navigation, duplicate items, cart totals, removal, clearing, and badge updates after returning to the catalog.

## Defense

**When should you use BlocListener and BlocBuilder?** Use the listener for actions triggered by a state transition, such as showing a SnackBar or navigating after login. The builder returns widgets for the current state and can run again during a rebuild. BlocConsumer combines both in the login screen.

**What does Equatable do?** It compares states by the values listed in props. AuthSuccess includes the username and email. CartState includes an immutable list of products. Count and total come from that list, so they stay consistent with the displayed items.
