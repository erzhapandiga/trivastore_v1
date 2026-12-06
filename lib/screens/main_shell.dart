import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/main_bottom_nav.dart';
import 'account/account_screen.dart';
import 'cart/cart_screen.dart';
import 'catalog/catalog_screen.dart';
import 'home/home_screen.dart';
import 'notifications/notifications_screen.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final screens = [
          HomeScreen(appState: appState),
          CatalogScreen(appState: appState),
          CartScreen(appState: appState),
          NotificationsScreen(appState: appState),
          AccountScreen(appState: appState),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: appState.currentTabIndex,
            children: screens,
          ),
          bottomNavigationBar: MainBottomNav(
            currentIndex: appState.currentTabIndex,
            cartCount: appState.totalCartBadgeCount,
            unreadNotifications: appState.unreadNotificationCount,
            onTap: appState.setTabIndex,
          ),
        );
      },
    );
  }
}
