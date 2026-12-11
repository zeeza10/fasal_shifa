import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'profile_screen.dart';
import 'scan_screen.dart';

class MainShell extends StatefulWidget {
  final AppState appState;

  const MainShell({super.key, required this.appState});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  CropType? _preselectedCrop;

  void _openScan(CropType? crop) {
    setState(() {
      _preselectedCrop = crop;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isUrdu: widget.appState.isUrdu);

    final pages = [
      HomeScreen(
        appState: widget.appState,
        onOpenScan: _openScan,
        onOpenHistory: () => setState(() => _tabIndex = 2),
      ),
      ScanScreen(
        appState: widget.appState,
        initialCrop: _preselectedCrop,
      ),
      HistoryScreen(appState: widget.appState),
      LibraryScreen(appState: widget.appState),
      ProfileScreen(appState: widget.appState),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        indicatorColor: AppColors.softYellow,
        backgroundColor: Colors.white,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded,
                color: AppColors.primaryGreen),
            label: s.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.camera_alt_outlined,
                color: AppColors.harvestOrange),
            selectedIcon: const Icon(Icons.camera_alt_rounded,
                color: AppColors.harvestOrange),
            label: s.navScan,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: widget.appState.pendingSyncCount > 0,
              backgroundColor: AppColors.alertRed,
              label: Text('${widget.appState.pendingSyncCount}'),
              child: const Icon(Icons.history_rounded),
            ),
            selectedIcon: const Icon(Icons.history_rounded,
                color: AppColors.primaryGreen),
            label: s.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded,
                color: AppColors.primaryGreen),
            label: s.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded,
                color: AppColors.primaryGreen),
            label: s.navProfile,
          ),
        ],
      ),
    );
  }
}
