import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DashboardTab {
  overview,
  aiAnalytics,
  reports,
}

class NavigationNotifier extends Notifier<DashboardTab> {
  @override
  DashboardTab build() => DashboardTab.overview;

  void setTab(DashboardTab tab) {
    state = tab;
  }
}

final navigationProvider = NotifierProvider<NavigationNotifier, DashboardTab>(() {
  return NavigationNotifier();
});
