import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../auth/bloc/auth_bloc.dart';
import '../home/screens/home_screen.dart';
import '../places/bloc/places_bloc.dart';
import '../places/screens/places_screen.dart';
import '../profile/bloc/profile_bloc.dart';
import '../profile/screens/profile_screen.dart';
import '../ratings/screens/ratings_screen.dart';

/// Каркас авторизованої частини: вкладки «Головна», «Заклади», «Оцінки»,
/// «Профіль» і нижня панель навігації.
///
/// Під час появи (тобто після входу) запускає завантаження закладів і
/// профілю поточного користувача, а після виходу — очищає їх.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _homeTab = 0;
  static const _placesTab = 1;
  static const _screenNames = ['home', 'places', 'ratings', 'profile'];

  // Вибрана вкладка — ефемерний стан: setState у StatefulWidget.
  int _index = _homeTab;

  late final PlacesBloc _placesBloc;
  late final ProfileBloc _profileBloc;

  @override
  void initState() {
    super.initState();
    _placesBloc = context.read<PlacesBloc>();
    _profileBloc = context.read<ProfileBloc>();

    final user = context.read<AuthBloc>().state.user!;
    _placesBloc.add(PlacesSubscriptionRequested(user.uid));
    _profileBloc.add(ProfileLoadRequested(user));
    AppServices.analytics.logScreen(_screenNames[_index]);
  }

  @override
  void dispose() {
    if (!_placesBloc.isClosed) _placesBloc.add(const PlacesCleared());
    if (!_profileBloc.isClosed) _profileBloc.add(const ProfileCleared());
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    // Вкладки не є маршрутами Navigator, тому screen_view реєструємо вручну.
    AppServices.analytics.logScreen(_screenNames[index]);
  }

  Future<void> _addPlace() async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await AppRoutes.editPlace(context);
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text('${saved.name} додано.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Firebase оновив дані користувача → оновити профіль.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) => b.user != null && a.user != b.user,
          listener: (context, state) =>
              _profileBloc.add(ProfileUserUpdated(state.user!)),
        ),
        // Одноразові повідомлення про видалення чи помилки списку.
        BlocListener<PlacesBloc, PlacesState>(
          listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
          listener: (context, state) {
            final notice = state.notice!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notice.text),
                backgroundColor: notice.isError ? AppColors.primary : null,
              ),
            );
          },
        ),
      ],
      child: Scaffold(
        // IndexedStack зберігає стан вкладок під час перемикання.
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenPlaces: () => _select(_placesTab)),
            const PlacesScreen(),
            const RatingsScreen(),
            const ProfileScreen(),
          ],
        ),
        floatingActionButton: _index <= _placesTab
            ? FloatingActionButton(
                onPressed: _addPlace,
                tooltip: 'Додати заклад',
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.add, size: 26),
              )
            : null,
        bottomNavigationBar: AppBottomNav(currentIndex: _index, onTap: _select),
      ),
    );
  }
}
