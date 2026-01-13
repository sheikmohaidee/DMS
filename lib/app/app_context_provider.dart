import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppContext { customer, salesman, admin }

final appContextProvider = StateProvider<String>((ref) {
  return AppContext.customer.name;
});

final appContextNotifier =
    StateNotifierProvider<AppContextNotifier, String>((ref) {
  return AppContextNotifier(ref.watch(appContextProvider));
});

class AppContextNotifier extends StateNotifier<String> {
  AppContextNotifier(String context) : super(AppContext.customer.name);

  void setContext(String context) {
    state = context;
  }
}

final appCurrentPageNotifier =
    StateNotifierProvider<AppCurrentPageNotifier, int>((ref) {
  return AppCurrentPageNotifier();
});

class AppCurrentPageNotifier extends StateNotifier<int> {
  AppCurrentPageNotifier() : super(0);

  void setPageIndex(int index) {
    state = index;
  }
}
