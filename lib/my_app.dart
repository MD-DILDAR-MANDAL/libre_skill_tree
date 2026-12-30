import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/home/home_screen.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';

class MyApp extends StatefulWidget {
  final SkillTreeRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final SkillTreeRepository repository = widget.repository;
    return MultiBlocProvider(
      providers: [
        BlocProvider<SkillTreeBloc>(
          create: (BuildContext context) => SkillTreeBloc(repository),
        ),
      ],
      child: BlocBuilder<SkillTreeBloc, SkillTreeState>(
        buildWhen: (prev, curr) => prev.oledMode != curr.oledMode,
        builder: (context, state) {
          final palette = AppPalette.of(oledMode: state.oledMode);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Inter',
              brightness: Brightness.dark,
              scaffoldBackgroundColor: palette.background,
              appBarTheme: AppBarTheme(
                backgroundColor: palette.background,
                foregroundColor: palette.textPrimary,
                elevation: 0,
                scrolledUnderElevation: 0,
              ),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentOrange,
                brightness: Brightness.dark,
                surface: palette.surface,
              ),
              dividerColor: palette.border,
            ),
            home: AppNavigation(repository: repository),
          );
        },
      ),
    );
  }
}

class AppNavigation extends StatefulWidget {
  final SkillTreeRepository repository;
  const AppNavigation({super.key, required this.repository});

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation>
    with WidgetsBindingObserver {
  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Reload when resumed so background home-screen widget check-ins appear immediately.
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<SkillTreeBloc>().add(LoadInitialTreeData());
    }
  }

  void _openSkillTreeTab() {
    setState(() => currentPageIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onOpenCanvas: _openSkillTreeTab),
      SkillTreeScreen(repository: widget.repository),
    ];

    return BlocConsumer<SkillTreeBloc, SkillTreeState>(
      listenWhen: (previous, current) =>
          current.message != null && current.revision != previous.revision,
      listener: (context, state) {
        final message = state.message;
        if (message == null) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: state.isErrorMessage
                ? Colors.redAccent
                : AppColors.surfaceElevated,
            content: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
        context.read<SkillTreeBloc>().add(ClearNotification());
      },
      buildWhen: (prev, curr) => prev.oledMode != curr.oledMode,
      builder: (context, state) {
        final palette = AppPalette.of(oledMode: state.oledMode);
        return Scaffold(
          backgroundColor: palette.background,
          body: screens[currentPageIndex],
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.navBar,
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: NavigationBar(
              backgroundColor: palette.navBar,
              indicatorColor: AppColors.accentOrange.withValues(alpha: 0.22),
              selectedIndex: currentPageIndex,
              onDestinationSelected: (index) =>
                  setState(() => currentPageIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined, color: Color(0xFF7B87B8)),
                  selectedIcon: Icon(
                    Icons.dashboard_rounded,
                    color: AppColors.accentOrange,
                  ),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.account_tree_outlined,
                    color: Color(0xFF7B87B8),
                  ),
                  selectedIcon: Icon(
                    Icons.account_tree_rounded,
                    color: AppColors.accentOrange,
                  ),
                  label: 'Skill Tree',
                ),
              ],
              labelTextStyle: WidgetStateProperty<TextStyle>.fromMap(
                <WidgetStatesConstraint, TextStyle>{
                  WidgetState.selected: const TextStyle(
                    color: AppColors.accentOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  WidgetState.any: TextStyle(
                    color: palette.textMuted,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
