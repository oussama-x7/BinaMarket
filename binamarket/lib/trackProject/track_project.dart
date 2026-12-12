import 'package:flutter/material.dart';

import '../reusable/app_colors.dart';
import '../createProject/business_logic/models/create_project_model.dart';
import '../createProject/create_project.dart';
import '../reusable/app_header.dart';
import '../loginScreen/userData/local_user_store.dart';
import 'business_logic/project_tracking_controller.dart';
import 'business_logic/project_tracking_helpers.dart';
import 'data/mock_project_data.dart';
import 'widgets/add_expense_button.dart';
import 'widgets/budget_alert.dart';
import 'widgets/budget_distribution.dart';
import 'widgets/budget_summary.dart';
import 'widgets/material_orders.dart';
import 'widgets/project_empty_state.dart';
import 'widgets/project_information.dart';
import 'widgets/project_progress.dart';
import 'widgets/recent_expenses.dart';
import 'widgets/roadmap_section.dart';

enum _DashboardSection { budget, roadmap, tracking }

/// One scrollable project dashboard. The application controller owns all
/// project data and state; this widget only composes the UI and coordinates
/// navigation and presentation callbacks.
class TrackProject extends StatefulWidget {
  const TrackProject({
    super.key,
    required this.controller,
    this.profile,
    this.onLogout,
    this.onCalculateMaterials,
  });

  final ProjectTrackingController controller;
  final LocalUserProfile? profile;
  final ValueChanged<BuildContext>? onLogout;
  final ValueChanged<TrackedProject>? onCalculateMaterials;

  @override
  State<TrackProject> createState() => _TrackProjectState();
}

class _TrackProjectState extends State<TrackProject> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _budgetKey = GlobalKey();
  final GlobalKey _roadmapKey = GlobalKey();
  final GlobalKey _trackingKey = GlobalKey();
  _DashboardSection _selectedSection = _DashboardSection.budget;
  String? _observedProjectId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateSelectedSection);
    widget.controller.addListener(_handleProjectStateChanged);
    _observedProjectId = widget.controller.selectedProject?.id;
  }

  @override
  void didUpdateWidget(covariant TrackProject oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleProjectStateChanged);
      widget.controller.addListener(_handleProjectStateChanged);
      _observedProjectId = widget.controller.selectedProject?.id;
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateSelectedSection)
      ..dispose();
    widget.controller.removeListener(_handleProjectStateChanged);
    super.dispose();
  }

  void _handleProjectStateChanged() {
    final String? nextId = widget.controller.selectedProject?.id;
    if (nextId == _observedProjectId) return;
    _observedProjectId = nextId;
    if (!mounted) return;
    setState(() => _selectedSection = _DashboardSection.budget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _updateSelectedSection() {
    if (!_scrollController.hasClients) return;
    final double threshold =
        MediaQuery.paddingOf(context).top + AppHeader.height + 74;
    final List<(GlobalKey, _DashboardSection)> sections =
        <(GlobalKey, _DashboardSection)>[
          (_budgetKey, _DashboardSection.budget),
          (_roadmapKey, _DashboardSection.roadmap),
          (_trackingKey, _DashboardSection.tracking),
        ];
    _DashboardSection visible = _DashboardSection.budget;
    for (final (GlobalKey key, _DashboardSection section) in sections) {
      final BuildContext? targetContext = key.currentContext;
      final RenderObject? object = targetContext?.findRenderObject();
      if (object is RenderBox &&
          object.attached &&
          object.localToGlobal(Offset.zero).dy <= threshold) {
        visible = section;
      }
    }
    if (visible != _selectedSection && mounted) {
      setState(() => _selectedSection = visible);
    }
  }

  Future<void> _openCreateProject() async {
    final ProjectInformation? information = await Navigator.of(context)
        .push<ProjectInformation>(
          MaterialPageRoute<ProjectInformation>(
            builder: (BuildContext routeContext) => CreateProject(
              onBack: () => Navigator.of(routeContext).maybePop(),
              onProjectReady: (ProjectInformation ready) {
                Navigator.of(routeContext).pop<ProjectInformation>(ready);
              },
            ),
          ),
        );
    if (information != null) widget.controller.addCreatedProject(information);
  }

  void _selectProject(AppProject selected) {
    widget.controller.selectProject(selected.id);
  }

  Future<void> _scrollTo(_DashboardSection section) async {
    setState(() => _selectedSection = section);
    final GlobalKey key = switch (section) {
      _DashboardSection.budget => _budgetKey,
      _DashboardSection.roadmap => _roadmapKey,
      _DashboardSection.tracking => _trackingKey,
    };
    final BuildContext? target = key.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
      alignment: 0,
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (BuildContext context, Widget? child) {
      final TrackedProject? project = widget.controller.selectedProject;
      final List<AppProject> headerProjects = widget.controller.projects
          .map(
            (TrackedProject item) =>
                AppProject(id: item.id, name: item.name, badge: item.badge),
          )
          .toList(growable: false);
      final AppProject selectedHeaderProject = project == null
          ? const AppProject(id: '__empty__', name: 'No Projects Yet')
          : AppProject(
              id: project.id,
              name: project.name,
              badge: project.badge,
            );
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppHeader(
          projects: headerProjects,
          selectedProject: selectedHeaderProject,
          onProjectChanged: _selectProject,
          onCreateProjectTap: _openCreateProject,
          profile: widget.profile == null
              ? null
              : HeaderProfile(
                  fullName: widget.profile!.fullName,
                  identifier: widget.profile!.identifier,
                  wilaya: widget.profile!.wilaya,
                  commune: widget.profile!.commune,
                ),
          onLogoutTap: widget.onLogout == null
              ? null
              : () => widget.onLogout!(context),
          menuTitle: 'Your projects',
        ),
        body: project == null
            ? ProjectEmptyState(onCreateProject: _openCreateProject)
            : _buildDashboard(project),
      );
    },
  );

  Widget _buildDashboard(TrackedProject project) => CustomScrollView(
    controller: _scrollController,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      SliverToBoxAdapter(
        child: _contentWidth(
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 14),
            child: const Text(
              'Project overview',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      SliverPersistentHeader(
        pinned: true,
        delegate: _SegmentHeaderDelegate(
          selected: _selectedSection,
          onSelect: _scrollTo,
        ),
      ),
      SliverToBoxAdapter(
        child: _contentWidth(
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyedSubtree(
                  key: _budgetKey,
                  child: _buildBudgetSection(project),
                ),
                const SizedBox(height: 36),
                KeyedSubtree(
                  key: _roadmapKey,
                  child: _buildRoadmapSection(project),
                ),
                const SizedBox(height: 36),
                KeyedSubtree(
                  key: _trackingKey,
                  child: _buildTrackingSection(project),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildBudgetSection(TrackedProject project) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionHeading(
        title: 'Budget',
        subtitle:
            'A clear view of your project finances and phase allocations.',
      ),
      const SizedBox(height: 15),
      ProjectInformationCard(project: project),
      const SizedBox(height: 14),
      BudgetSummary(
        project: project,
        spent: widget.controller.totalSpent(project),
        spentPercent: widget.controller.spentPercent(project),
        remaining: widget.controller.remainingBudget(project),
        status: widget.controller.budgetStatus(project),
      ),
      const SizedBox(height: 25),
      const _SectionHeading(
        title: 'Budget Distribution',
        subtitle: 'Phase allocations compared with recorded spending.',
        compact: true,
      ),
      const SizedBox(height: 12),
      BudgetDistribution(
        phases: widget.controller.phaseBudgetSummaries(project),
        onCalculateMaterials: () => _calculateMaterials(project),
      ),
    ],
  );

  Widget _buildRoadmapSection(TrackedProject project) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionHeading(
        title: 'Construction Roadmap',
        subtitle: 'Follow each phase from planning through completion.',
      ),
      const SizedBox(height: 16),
      RoadmapSection(
        phases: widget.controller.phaseBudgetSummaries(project),
        onViewMaterials: _showPhaseMaterials,
        onMarkCompleted: (String phaseId) =>
            _markPhaseComplete(project, phaseId),
      ),
    ],
  );

  Widget _buildTrackingSection(TrackedProject project) {
    final progress = widget.controller.progressSummary(project);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          title: 'Project Tracking',
          subtitle: 'Monitor progress, deliveries and day-to-day spending.',
        ),
        const SizedBox(height: 15),
        ProjectProgress(summary: progress),
        const SizedBox(height: 13),
        BudgetAlert(alert: widget.controller.budgetAlert(project)),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth < 820) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOrders(project),
                  const SizedBox(height: 22),
                  _buildExpenses(project),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildOrders(project)),
                const SizedBox(width: 22),
                Expanded(child: _buildExpenses(project)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildOrders(TrackedProject project) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionHeading(
        title: 'Material Orders',
        subtitle: 'Recent deliveries and supplier orders.',
        compact: true,
      ),
      const SizedBox(height: 11),
      MaterialOrders(
        orders: project.materialOrders,
        onOrderTap: _showOrderDetails,
      ),
    ],
  );

  Widget _buildExpenses(TrackedProject project) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionHeading(
        title: 'Recent Expenses',
        subtitle: 'Project costs recorded by construction phase.',
        compact: true,
      ),
      const SizedBox(height: 11),
      RecentExpenses(
        expenses: widget.controller.recentExpenses(project),
        phaseNameForId: (String id) => widget.controller.phaseName(project, id),
      ),
      const SizedBox(height: 12),
      AddExpenseButton(onPressed: () => _addExpense(project)),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _showPdfFeedback,
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: const Text('Download Expense Report (PDF)'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    ],
  );

  Widget _contentWidth(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1080),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: child,
      ),
    ),
  );

  void _markPhaseComplete(TrackedProject project, String phaseId) {
    final bool updated = widget.controller.markPhaseCompleted(
      project.id,
      phaseId,
    );
    if (updated && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phase completed. The roadmap is updated.'),
        ),
      );
    }
  }

  void _showPhaseMaterials(ConstructionPhase phase) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${phase.name} Materials',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              phase.materials.isEmpty
                  ? 'No material list is available for this phase.'
                  : 'Suggested materials for this phase:',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            if (phase.materials.isEmpty)
              const SizedBox.shrink()
            else
              for (final String material in phase.materials)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.navy,
                  ),
                  title: Text(material),
                  minTileHeight: 44,
                ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetails(MaterialOrder order) {
    final String status = switch (order.status) {
      MaterialOrderStatus.pending => 'Pending',
      MaterialOrderStatus.confirmed => 'Confirmed',
      MaterialOrderStatus.inDelivery => 'In Delivery',
      MaterialOrderStatus.delivered => 'Delivered',
      MaterialOrderStatus.cancelled => 'Cancelled',
    };
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(order.materialName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailLine(label: 'Order ID', value: order.id),
            _DetailLine(label: 'Supplier', value: order.supplier),
            _DetailLine(label: 'Quantity', value: order.quantity),
            _DetailLine(
              label: 'Expected delivery',
              value: ProjectTrackingHelpers.formatDate(order.expectedDelivery),
            ),
            _DetailLine(label: 'Status', value: status),
            if (order.notes != null)
              _DetailLine(label: 'Notes', value: order.notes!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _addExpense(TrackedProject project) async {
    await showAddExpenseSheet(
      context: context,
      phases: project.phases,
      onSave:
          ({
            required String description,
            required int amountDa,
            required DateTime date,
            required String phaseId,
            required String category,
          }) => widget.controller.addExpense(
            projectId: project.id,
            description: description,
            amountDa: amountDa,
            date: date,
            phaseId: phaseId,
            category: category,
          ),
    );
  }

  void _calculateMaterials(TrackedProject project) {
    final ValueChanged<TrackedProject>? callback = widget.onCalculateMaterials;
    if (callback != null) {
      callback(project);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        icon: const Icon(Icons.calculate_outlined, color: AppColors.primary),
        title: const Text('Material calculator'),
        content: Text(
          project.surfaceAreaSquareMeters == null
              ? 'A material calculator is not connected yet. Add the project area when editing the project to prepare phase-specific quantities.'
              : 'A material calculator is not connected yet. This project has an area of ${project.surfaceAreaSquareMeters} m², ready for a future phase-specific estimate.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPdfFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'PDF export is not available yet because this app has no PDF generator configured.',
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: compact ? 17 : 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12.5,
          height: 1.4,
        ),
      ),
    ],
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 122,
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
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SegmentHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SegmentHeaderDelegate({required this.selected, required this.onSelect});

  final _DashboardSection selected;
  final ValueChanged<_DashboardSection> onSelect;

  @override
  double get minExtent => 62;

  @override
  double get maxExtent => 62;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: AppColors.background,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final _DashboardSection section
                      in _DashboardSection.values)
                    Expanded(
                      child: _SegmentButton(
                        label: switch (section) {
                          _DashboardSection.budget => 'Budget',
                          _DashboardSection.roadmap => 'Roadmap',
                          _DashboardSection.tracking => 'Tracking',
                        },
                        selected: selected == section,
                        onTap: () => onSelect(section),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  bool shouldRebuild(covariant _SegmentHeaderDelegate oldDelegate) =>
      selected != oldDelegate.selected || onSelect != oldDelegate.onSelect;
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.textLight : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
