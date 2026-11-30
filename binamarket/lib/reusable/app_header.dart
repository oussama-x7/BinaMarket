import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_colors.dart';

/// A project that can be shown and switched from [AppHeader].
///
/// [badge] is free text (for example `35 W`). The header does not give it any
/// business meaning, it only displays it.
@immutable
class AppProject {
  const AppProject({required this.id, required this.name, this.badge});

  final String id;
  final String name;
  final String? badge;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is AppProject && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Optional account details for the personal information popover.
@immutable
class HeaderProfile {
  const HeaderProfile({
    required this.fullName,
    required this.identifier,
    required this.wilaya,
    required this.commune,
  });

  final String fullName;
  final String identifier;
  final String wilaya;
  final String commune;
}

/// Reusable application header: project switcher, notification bell and
/// profile button.
///
/// The header is fully controlled. The parent owns the project list, the
/// selected project and every navigation action:
///
/// ```dart
/// class _HomeScreenState extends State<HomeScreen> {
///   static const _projects = [
///     AppProject(id: 'villa-boumerdes', name: 'Villa - Boumerdès', badge: '35 W'),
///     AppProject(id: 'residence-alger', name: 'Résidence - Alger', badge: '12 W'),
///     AppProject(id: 'local-oran', name: 'Local commercial - Oran'),
///   ];
///
///   AppProject _selected = _projects.first;
///
///   @override
///   Widget build(BuildContext context) {
///     return Scaffold(
///       appBar: AppHeader(
///         projects: _projects,
///         selectedProject: _selected,
///         onProjectChanged: (project) => setState(() => _selected = project),
///         onNotificationTap: null, // connect your notification screen later
///         onProfileTap: null, // connect your personal information screen later
///       ),
///       body: ...,
///     );
///   }
/// }
/// ```
///
/// It can be used as `Scaffold.appBar` or as a normal widget at the top of a
/// `Column`. It adds the status bar padding itself (see [useSafeArea]).
///
/// Texts that the header itself displays ([notificationTooltip],
/// [profileTooltip], [menuTitle]) are parameters so the app can localize them.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    required this.projects,
    required this.selectedProject,
    required this.onProjectChanged,
    this.onCreateProjectTap,
    this.onNotificationTap,
    this.onProfileTap,
    this.onLogoutTap,
    this.profile,
    this.showNotificationIndicator = true,
    this.menuTitle,
    this.notificationTooltip = 'Notifications',
    this.profileTooltip = 'Profile',
    this.maxContentWidth = 840,
    this.useSafeArea = true,
  });

  /// Height of the header content, without the status bar inset.
  static const double height = 64;

  /// All projects the user can switch between.
  final List<AppProject> projects;

  /// The project currently shown in the header.
  final AppProject selectedProject;

  /// Called when the user picks a project different from [selectedProject].
  final ValueChanged<AppProject> onProjectChanged;

  /// Called from the final project menu option. When null, the option is hidden.
  final VoidCallback? onCreateProjectTap;

  /// Called when the bell is tapped. Does nothing when null.
  final VoidCallback? onNotificationTap;

  /// Called when the profile button is tapped. Does nothing when null.
  final VoidCallback? onProfileTap;

  /// Called after the user confirms log out in the profile popover.
  final VoidCallback? onLogoutTap;

  final HeaderProfile? profile;

  /// Shows the orange dot on the bell.
  final bool showNotificationIndicator;

  /// Optional small title shown at the top of the project dropdown.
  final String? menuTitle;

  final String notificationTooltip;
  final String profileTooltip;

  /// Maximum width of the header content. On wide screens the bar still fills
  /// the screen, but its content stays centered and does not stretch.
  final double maxContentWidth;

  /// Whether to add the top system inset (status bar / notch) inside the
  /// header background.
  final bool useSafeArea;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: SafeArea(
          top: useSafeArea,
          bottom: false,
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final metrics = _HeaderMetrics.forWidth(constraints.maxWidth);
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: metrics.horizontalPadding,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _ProjectSwitcher(
                                projects: projects,
                                selected: selectedProject,
                                onChanged: onProjectChanged,
                                onCreateProjectTap: onCreateProjectTap,
                                menuTitle: menuTitle,
                                metrics: metrics,
                              ),
                            ),
                          ),
                          SizedBox(width: metrics.gap),
                          _NotificationButton(
                            metrics: metrics,
                            tooltip: notificationTooltip,
                            showIndicator: showNotificationIndicator,
                            onTap: onNotificationTap,
                          ),
                          SizedBox(width: metrics.gap),
                          _ProfileButton(
                            metrics: metrics,
                            tooltip: profileTooltip,
                            onTap: onProfileTap,
                            profile: profile,
                            onLogout: onLogoutTap,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Size and spacing values that change between phone and tablet.
class _HeaderMetrics {
  const _HeaderMetrics._({
    required this.horizontalPadding,
    required this.gap,
    required this.controlSize,
    required this.iconSize,
    required this.nameFontSize,
    required this.radius,
  });

  static const double _tabletBreakpoint = 600;

  static const _HeaderMetrics _phone = _HeaderMetrics._(
    horizontalPadding: 16,
    gap: 8,
    controlSize: 44,
    iconSize: 22,
    nameFontSize: 15,
    radius: 14,
  );

  static const _HeaderMetrics _tablet = _HeaderMetrics._(
    horizontalPadding: 24,
    gap: 12,
    controlSize: 48,
    iconSize: 24,
    nameFontSize: 16,
    radius: 16,
  );

  factory _HeaderMetrics.forWidth(double width) =>
      width >= _tabletBreakpoint ? _tablet : _phone;

  final double horizontalPadding;
  final double gap;
  final double controlSize;
  final double iconSize;
  final double nameFontSize;
  final double radius;
}

// ---------------------------------------------------------------------------
// Project switcher
// ---------------------------------------------------------------------------

class _ProjectSwitcher extends StatefulWidget {
  const _ProjectSwitcher({
    required this.projects,
    required this.selected,
    required this.onChanged,
    required this.onCreateProjectTap,
    required this.menuTitle,
    required this.metrics,
  });

  final List<AppProject> projects;
  final AppProject selected;
  final ValueChanged<AppProject> onChanged;
  final VoidCallback? onCreateProjectTap;
  final String? menuTitle;
  final _HeaderMetrics metrics;

  @override
  State<_ProjectSwitcher> createState() => _ProjectSwitcherState();
}

class _ProjectSwitcherState extends State<_ProjectSwitcher>
    with SingleTickerProviderStateMixin {
  static const double _maxMenuWidth = 360;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 150),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.96,
    end: 1,
  ).animate(_progress);

  @override
  void didUpdateWidget(covariant _ProjectSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nothing left to pick from: make sure no menu stays on screen.
    if (widget.projects.isEmpty && _portal.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.value = 0;
        if (_portal.isShowing) _portal.hide();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_controller.isForwardOrCompleted) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    if (widget.projects.isEmpty && widget.onCreateProjectTap == null) return;
    _portal.show();
    _controller.forward();
  }

  Future<void> _close() async {
    if (!_portal.isShowing) return;
    await _controller.reverse();
    if (mounted) _portal.hide();
  }

  void _select(AppProject project) {
    _close();
    if (project.id != widget.selected.id) {
      widget.onChanged(project);
    }
  }

  @override
  Widget build(BuildContext context) {
    final badge = widget.selected.badge?.trim();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: OverlayPortal(
            controller: _portal,
            overlayChildBuilder: _buildMenu,
            child: CompositedTransformTarget(
              link: _link,
              child: _SelectorButton(
                name: widget.selected.name,
                metrics: widget.metrics,
                progress: _progress,
                onTap: _toggle,
              ),
            ),
          ),
        ),
        if (badge != null && badge.isNotEmpty) ...[
          SizedBox(width: widget.metrics.gap),
          _ProjectBadge(label: badge),
        ],
      ],
    );
  }

  Widget _buildMenu(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final menuWidth = math.min(
      screenWidth - 2 * widget.metrics.horizontalPadding,
      _maxMenuWidth,
    );
    final topAlignment = isRtl ? Alignment.topRight : Alignment.topLeft;

    return SizedBox.expand(
      child: Stack(
        children: [
          // Tapping anywhere outside the menu closes it.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: isRtl ? Alignment.bottomRight : Alignment.bottomLeft,
            followerAnchor: topAlignment,
            offset: const Offset(0, 8),
            child: SizedBox(
              width: menuWidth,
              child: FadeTransition(
                opacity: _progress,
                child: ScaleTransition(
                  scale: _scale,
                  alignment: topAlignment,
                  child: _ProjectMenu(
                    projects: widget.projects,
                    selectedId: widget.selected.id,
                    title: widget.menuTitle,
                    onSelected: _select,
                    onCreateProjectTap: widget.onCreateProjectTap == null
                        ? null
                        : () async {
                            await _close();
                            widget.onCreateProjectTap?.call();
                          },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorButton extends StatelessWidget {
  const _SelectorButton({
    required this.name,
    required this.metrics,
    required this.progress,
    required this.onTap,
  });

  final String name;
  final _HeaderMetrics metrics;
  final Animation<double> progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(metrics.radius);
    final iconBoxSize = metrics.controlSize - 14;

    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(AppColors.background, AppColors.surface, t),
            borderRadius: borderRadius,
            border: Border.all(
              color: Color.lerp(AppColors.divider, AppColors.primary, t)!,
            ),
          ),
          child: child,
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          splashColor: AppColors.primary.withValues(alpha: 0.12),
          highlightColor: AppColors.primary.withValues(alpha: 0.06),
          child: SizedBox(
            height: metrics.controlSize,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, end: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: iconBoxSize,
                    height: iconBoxSize,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(metrics.radius - 5),
                    ),
                    child: Icon(
                      Icons.apartment_rounded,
                      size: metrics.iconSize - 3,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: metrics.nameFontSize,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  RotationTransition(
                    turns: Tween<double>(begin: 0, end: 0.5).animate(progress),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectBadge extends StatelessWidget {
  const _ProjectBadge({required this.label, this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compact ? 80 : 96),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(compact ? 8 : 10),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 10,
            vertical: compact ? 2 : 5,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: compact ? 11 : 12.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dropdown menu
// ---------------------------------------------------------------------------

class _ProjectMenu extends StatelessWidget {
  const _ProjectMenu({
    required this.projects,
    required this.selectedId,
    required this.title,
    required this.onSelected,
    required this.onCreateProjectTap,
  });

  static const double _maxHeight = 340;

  final List<AppProject> projects;
  final String selectedId;
  final String? title;
  final ValueChanged<AppProject> onSelected;
  final VoidCallback? onCreateProjectTap;

  @override
  Widget build(BuildContext context) {
    final menuTitle = title;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        // The menu lives in the overlay, so it needs its own Material for
        // ink effects and default text styles.
        child: Material(
          type: MaterialType.transparency,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _maxHeight),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(8),
              children: [
                if (menuTitle != null && menuTitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 10, 8),
                    child: Text(
                      menuTitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                for (final project in projects)
                  _ProjectMenuItem(
                    project: project,
                    isSelected: project.id == selectedId,
                    onTap: () => onSelected(project),
                  ),
                if (onCreateProjectTap != null) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Divider(height: 12),
                  ),
                  _CreateProjectMenuItem(onTap: onCreateProjectTap!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateProjectMenuItem extends StatelessWidget {
  const _CreateProjectMenuItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 50),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.primary,
                ),
                SizedBox(width: 10),
                Text(
                  'Create New Project',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ProjectMenuItem extends StatelessWidget {
  const _ProjectMenuItem({
    required this.project,
    required this.isSelected,
    required this.onTap,
  });

  final AppProject project;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = project.badge?.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        selected: isSelected,
        child: Material(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.09)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: AppColors.primary.withValues(alpha: 0.12),
            highlightColor: AppColors.primary.withValues(alpha: 0.06),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.beige,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.apartment_rounded,
                        size: 18,
                        color: isSelected
                            ? AppColors.textLight
                            : AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        project.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (badge != null && badge.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _ProjectBadge(label: badge, compact: true),
                    ],
                    if (isSelected) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Right-side buttons
// ---------------------------------------------------------------------------

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.metrics,
    required this.tooltip,
    required this.showIndicator,
    required this.onTap,
  });

  final _HeaderMetrics metrics;
  final String tooltip;
  final bool showIndicator;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = metrics.controlSize;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.background,
        shape: const CircleBorder(side: BorderSide(color: AppColors.divider)),
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: AppColors.primary.withValues(alpha: 0.12),
          highlightColor: AppColors.primary.withValues(alpha: 0.06),
          onTap: () => onTap?.call(),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  size: metrics.iconSize + 2,
                  color: AppColors.navy,
                ),
                if (showIndicator)
                  PositionedDirectional(
                    top: size * 0.2,
                    end: size * 0.25,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileButton extends StatefulWidget {
  const _ProfileButton({
    required this.metrics,
    required this.tooltip,
    required this.onTap,
    required this.profile,
    required this.onLogout,
  });

  final _HeaderMetrics metrics;
  final String tooltip;
  final VoidCallback? onTap;
  final HeaderProfile? profile;
  final VoidCallback? onLogout;

  @override
  State<_ProfileButton> createState() => _ProfileButtonState();
}

class _ProfileButtonState extends State<_ProfileButton>
    with SingleTickerProviderStateMixin {
  static const double _maxMenuWidth = 310;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 130),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    widget.onTap?.call();
    if (widget.profile == null) return;
    if (_controller.isForwardOrCompleted) {
      _close();
    } else {
      _portal.show();
      _controller.forward(from: 0);
    }
  }

  Future<void> _close() async {
    if (!_portal.isShowing) return;
    await _controller.reverse();
    if (mounted && _portal.isShowing) _portal.hide();
  }

  Future<void> _logOut() async {
    await _close();
    await WidgetsBinding.instance.endOfFrame;
    widget.onLogout?.call();
  }

  Widget _buildPopover(BuildContext context) {
    final HeaderProfile? profile = widget.profile;
    if (profile == null) return const SizedBox.shrink();
    final double width = math.min(
      MediaQuery.sizeOf(context).width - 32,
      _maxMenuWidth,
    );

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomRight,
            followerAnchor: Alignment.topRight,
            offset: const Offset(0, 8),
            child: SizedBox(
              width: width,
              child: FadeTransition(
                opacity: _opacity,
                child: _PersonalInformationPopover(
                  profile: profile,
                  onLogout: _logOut,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double size = widget.metrics.controlSize;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _buildPopover,
      child: CompositedTransformTarget(
        link: _link,
        child: Tooltip(
          message: widget.tooltip,
          child: Material(
            color: AppColors.navy,
            shape: const CircleBorder(),
            elevation: 3,
            shadowColor: AppColors.navy.withValues(alpha: 0.4),
            child: InkWell(
              customBorder: const CircleBorder(),
              splashColor: AppColors.textLight.withValues(alpha: 0.25),
              highlightColor: AppColors.textLight.withValues(alpha: 0.1),
              onTap: _toggle,
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(
                  Icons.person_rounded,
                  size: widget.metrics.iconSize + 2,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonalInformationPopover extends StatelessWidget {
  const _PersonalInformationPopover({
    required this.profile,
    required this.onLogout,
  });

  final HeaderProfile profile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final String initial = profile.fullName.trim().isEmpty
        ? 'U'
        : profile.fullName.trim().substring(0, 1).toUpperCase();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Personal information',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.navy,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          profile.identifier,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Divider(height: 1),
              ),
              _ProfileDetail(label: 'Wilaya', value: profile.wilaya),
              const SizedBox(height: 8),
              _ProfileDetail(label: 'Commune', value: profile.commune),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: AppColors.primaryLight),
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 70,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    ],
  );
}
