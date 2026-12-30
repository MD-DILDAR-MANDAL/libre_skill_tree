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
          final bgColor =
              state.oledMode ? Colors.black : AppColors.appBackground;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Inter',
              scaffoldBackgroundColor: bgColor,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentOrange,
                brightness: Brightness.dark,
                surface: bgColor,
              ),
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

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      SkillTreeScreen(repository: widget.repository),
    ];
    return BlocListener<SkillTreeBloc, SkillTreeState>(
      listenWhen: (previous, current) =>
          current.message != null && current.revision != previous.revision,
      listener: (context, state) {
        final message = state.message;
        if (message == null) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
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
      child: Scaffold(
        body: screens[currentPageIndex],
        bottomNavigationBar: NavigationBar(
          backgroundColor: AppColors.appBackground,
          indicatorColor: Colors.deepOrangeAccent,
          selectedIndex: currentPageIndex,
          onDestinationSelected: (index) =>
              setState(() => currentPageIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.blueGrey),
              selectedIcon: Icon(Icons.home, color: Colors.white),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_tree_outlined, color: Colors.blueGrey),
              selectedIcon: Icon(Icons.account_tree, color: Colors.white),
              label: 'Skill tree',
            ),
          ],
          labelTextStyle: const WidgetStateProperty<TextStyle>.fromMap(
            <WidgetStatesConstraint, TextStyle>{
              WidgetState.selected: TextStyle(
                color: Colors.deepOrangeAccent,
                fontWeight: FontWeight.bold,
              ),
              WidgetState.any: TextStyle(
                color: Colors.blueGrey,
                fontWeight: FontWeight.bold,
              ),
            },
          ),
        ),
      ),
    );
  }
}
