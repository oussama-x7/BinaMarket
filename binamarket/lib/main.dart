import 'dart:async' show unawaited;
import 'dart:io' show File, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app.dart';

void main() {
  runApp(const BinaMarketApp());
}

class MainAppShell extends StatefulWidget {
  final VoidCallback onLogout;

  const MainAppShell({
    super.key,
    required this.onLogout,
  });

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentTab = 0;

  void _selectTab(int index) {
    if (_currentTab == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentTab = index);
  }

  void _openCreateProject() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => CreateProjectScreen(
          onProjectCreated: () {
            Navigator.of(ctx).pop();
            _selectTab(0);
          },
        ),
      ),
    );
  }

  void _openNotifications() {
    context.read<NotificationsCubit>().markAllAsRead();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.onSurface,
            elevation: 0,
          ),
          body: const NotificationScreen(),
        ),
      ),
    );
  }

  void _openCalculator() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => CalculatorScreen(
          onBrowseOffers: (categoryId, searchQuery) {
            context.read<MarketplaceCubit>().applyExternalFilter(
                  categoryId: categoryId,
                  searchQuery: searchQuery,
                );
            Navigator.of(ctx).pop();
            _selectTab(1);
          },
        ),
      ),
    );
  }

  void _openDelivery(BuildContext shellContext) {
    final hasProjects = shellContext.read<ProjectsCubit>().state.hasProjects;
    final ordersCubit = shellContext.read<OrdersCubit>();
    Navigator.of(shellContext).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => BlocProvider<OrdersCubit>.value(
          value: ordersCubit,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Cart & Delivery'),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.onSurface,
              elevation: 0,
            ),
            body: DeliveryScreen(
              hasActiveProject: hasProjects,
              onCreateProject: () {
                Navigator.of(ctx).pop();
                _openCreateProject();
              },
              onBrowseMaterials: () {
                Navigator.of(ctx).pop();
                _selectTab(1);
              },
              onViewProject: () {
                Navigator.of(ctx).pop();
                _selectTab(0);
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsCubit>().state;
    final unreadCount =
        context.select((NotificationsCubit c) => c.state.unreadCount);
    final profileImagePath = context.select(
      (ProfileCubit c) => c.state.user?.profileImagePath,
    );
    final profileImage = (profileImagePath != null && profileImagePath.isNotEmpty)
        ? File(profileImagePath)
        : null;

    return BlocProvider<OrdersCubit>(
      key: ValueKey(projectsState.selectedProjectId),
      create: (ctx) => OrdersCubit(
        deliveryRepository: ctx.read<DeliveryRepository>(),
        locationsRepository: ctx.read<LocationsRepository>(),
        projectId: projectsState.selectedProjectId,
      )..loadCart(
          defaultWilayaCode: projectsState.selectedProject?.wilayaCode,
        ),
      child: BlocListener<MarketplaceCubit, MarketplaceState>(
        listenWhen: (prev, curr) => prev.syncVersion != curr.syncVersion,
        listener: (shellContext, _) {
          shellContext.read<OrdersCubit>().loadCart(
                defaultWilayaCode: projectsState.selectedProject?.wilayaCode,
              );
        },
        child: Builder(
          builder: (shellContext) {
          final showHeader = _currentTab != 3; // Profile has its own header
          final selectedSummary = projectsState.selectedSummary;

          return Scaffold(
            backgroundColor: AppColors.surface,
            appBar: showHeader
                ? StitchAppHeader(
                    projects: projectsState.projects,
                    activeProject: projectsState.selectedProject,
                    onSelectProject: (id) =>
                        shellContext.read<ProjectsCubit>().selectProject(id),
                    onCreateProject: _openCreateProject,
                    onNotificationsTap: _openNotifications,
                    onProfileTap: () => _selectTab(3),
                    unreadCount: unreadCount,
                    profileImage: profileImage,
                  )
                : null,
            floatingActionButton: _currentTab == 1
                ? BlocSelector<OrdersCubit, OrdersState, int>(
                    selector: (s) => s.itemCount,
                    builder: (context, itemCount) =>
                        FloatingActionButton.extended(
                      onPressed: () => _openDelivery(shellContext),
                      backgroundColor: AppColors.casbah,
                      foregroundColor: AppColors.white,
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: Text(
                        itemCount > 0
                            ? 'Cart & Delivery ($itemCount)'
                            : 'Cart & Delivery',
                      ),
                    ),
                  )
                : null,
            body: IndexedStack(
              index: _currentTab,
              children: [
                TrackProjectScreen(
                  onCreateProject: _openCreateProject,
                  onOpenCalculator: _openCalculator,
                  onOpenMarket: () => _selectTab(1),
                ),
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: const StoreScreen(),
                ),
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: PremiumScreen(
                    onProjectTap: () => _selectTab(0),
                    onMarketTap: () => _selectTab(1),
                    onProfileTap: () => _selectTab(3),
                    onNotificationsTap: _openNotifications,
                  ),
                ),
                ProfileScreen(
                  activeProjectsCount: projectsState.projects.length,
                  activeProjectSummary: selectedSummary == null
                      ? 'No active project yet'
                      : '${selectedSummary.project.name} (${selectedSummary.activePhaseName ?? 'Active'})',
                  onMyProjects: () => _selectTab(0),
                  onNewProject: _openCreateProject,
                  onOrdersAndQuotes: () => _openDelivery(shellContext),
                  onLogout: widget.onLogout,
                ),
              ],
            ),
            bottomNavigationBar: StitchBottomNavBar(
              currentIndex: _currentTab,
              onTap: _selectTab,
            ),
          );
        },
      ),
    ),
  );
  }
}
