import 'package:flutter/material.dart';

import 'package:binamarket/core/services/app_state.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/projects/logic/trackProjectLogic.dart';

class TrackProjectScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onCreateProject;
  final VoidCallback onOpenCalculator;
  final VoidCallback onOpenMarket;

  const TrackProjectScreen({
    super.key,
    required this.appState,
    required this.onCreateProject,
    required this.onOpenCalculator,
    required this.onOpenMarket,
  });

  @override
  State<TrackProjectScreen> createState() => _TrackProjectScreenState();
}

class _TrackProjectScreenState extends State<TrackProjectScreen> {
  late final TrackProjectLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = TrackProjectLogic();
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _showAddExpenseDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Structural Work');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Site Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'e.g. Steel Rebar 12mm',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (DA)',
                hintText: 'e.g. 65000',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: catCtrl,
              decoration: const InputDecoration(labelText: 'Phase / Category'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final amount = int.tryParse(amountCtrl.text.trim()) ?? 0;
              if (title.isNotEmpty && amount > 0) {
                widget.appState.addExpenseToActiveProject(
                  title: title,
                  category: catCtrl.text.trim(),
                  amountDa: amount,
                );
                Navigator.pop(ctx);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.terracotta,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.appState, _logic]),
        builder: (context, _) {
          final project = widget.appState.activeProject;
          if (project == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceLow,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.architecture,
                          size: 30,
                          color: AppColors.casbah,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Projects Yet',
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your first construction project to track your budget, phases, and material expenses.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: widget.onCreateProject,
                          icon: const Icon(Icons.add),
                          label: const Text('Create First Project'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.terracotta,
                            foregroundColor: AppColors.white,
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          final spentPct = (project.spentRatio * 100).round();
          final remainingPct = 100 - spentPct;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Wilaya & Lot context bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.casbah,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Wilaya ${project.wilayaCode} – ${project.wilayaName}',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        project.lotLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Triple Stat Cards
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        textTheme,
                        label: 'BUDGET',
                        value: _logic.formatMillions(project.totalBudgetDa),
                        sub: 'DA',
                        barFraction: 1.0,
                        barColor: AppColors.primary,
                        valueColor: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        textTheme,
                        label: 'SPENT',
                        value: _logic.formatMillions(project.totalSpentDa),
                        sub: 'DA ($spentPct%)',
                        barFraction: project.spentRatio,
                        barColor: AppColors.terracottaDeep,
                        valueColor: AppColors.terracotta,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        textTheme,
                        label: 'REMAINING',
                        value: _logic.formatMillions(project.remainingDa),
                        sub: 'DA ($remainingPct%)',
                        barFraction: 1 - project.spentRatio,
                        barColor: const Color(0xFF825422),
                        valueColor: const Color(0xFF825422),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Segmented Control
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      _segmentBtn(textTheme, 0, 'Budget'),
                      _segmentBtn(textTheme, 1, 'Roadmap'),
                      _segmentBtn(textTheme, 2, 'Tracking'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (_logic.selectedSegment == 0)
                  _buildBudgetView(textTheme, project)
                else if (_logic.selectedSegment == 1)
                  _buildRoadmapView(textTheme, project)
                else
                  _buildTrackingView(textTheme, project, spentPct),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
    TextTheme textTheme, {
    required String label,
    required String value,
    required String sub,
    required double barFraction,
    required Color barColor,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          Text(
            sub,
            style: textTheme.labelSmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: barFraction,
              minHeight: 4,
              backgroundColor: AppColors.surfaceContainer,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentBtn(TextTheme textTheme, int index, String label) {
    final selected = _logic.selectedSegment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _logic.selectSegment(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? AppColors.onSurface : AppColors.muted,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetView(TextTheme textTheme, AppProjectModel project) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cost Range Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FORECAST RANGE',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_logic.formatDa((project.totalBudgetDa * 0.94).round())} – ${_logic.formatDa(project.totalBudgetDa)} DA',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.oliveTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 14,
                          color: AppColors.olive,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'On Budget',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.olive,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Color(0xFF825422),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Indicative estimate based on ${project.wilayaName} market rates.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Phase Allocations
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Phase Breakdown',
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 17,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    '${project.phases.length} key stages',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...project.phases.map((ph) {
                final isDone = ph.status == 'completed';
                final isActive = ph.status == 'in_progress';
                final progress = ph.allocatedDa > 0
                    ? (ph.spentDa / ph.allocatedDa).clamp(0.0, 1.0)
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: isActive
                        ? const EdgeInsets.all(10)
                        : EdgeInsets.zero,
                    decoration: isActive
                        ? BoxDecoration(
                            color: AppColors.surfaceLow,
                            borderRadius: BorderRadius.circular(12),
                          )
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      ph.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: isActive
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isActive
                                            ? AppColors.terracotta
                                            : AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${ph.percent}%',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${_logic.formatDa(ph.allocatedDa)} DA',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isActive
                                    ? AppColors.terracotta
                                    : AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: isDone ? 1.0 : progress,
                            minHeight: 6,
                            backgroundColor: AppColors.surfaceContainer,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDone
                                  ? const Color(0xFF825422)
                                  : isActive
                                      ? AppColors.terracottaDeep
                                      : AppColors.outline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: widget.onOpenCalculator,
            icon: const Icon(Icons.calculate, size: 20),
            label: const Text('Calculate Material Needs'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primary,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoadmapView(TextTheme textTheme, AppProjectModel project) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Site Roadmap',
              style: textTheme.headlineSmall?.copyWith(
                fontSize: 17,
                color: AppColors.onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.ochreFixed,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${project.phases.where((p) => p.status == 'completed').length} of ${project.phases.length} done',
                style: textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF2C1600),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(project.phases.length, (i) {
          final ph = project.phases[i];
          final isDone = ph.status == 'completed';
          final isActive = ph.status == 'in_progress';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isActive ? AppColors.white : AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: isDone
                            ? AppColors.oliveTint
                            : isActive
                                ? AppColors.terracottaDeep
                                : AppColors.surfaceContainer,
                        child: isDone
                            ? const Icon(
                                Icons.check,
                                size: 15,
                                color: AppColors.olive,
                              )
                            : Text(
                                '${i + 1}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: isActive
                                      ? AppColors.white
                                      : AppColors.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${i + 1}. ${ph.name}',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDone
                              ? AppColors.oliveTint
                              : isActive
                                  ? const Color(0xFFFFDBCD)
                                  : AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isDone
                              ? 'Completed'
                              : isActive
                                  ? 'In Progress'
                                  : 'Upcoming',
                          style: textTheme.labelSmall?.copyWith(
                            color: isDone
                                ? AppColors.olive
                                : isActive
                                    ? AppColors.terracotta
                                    : AppColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.appState.completeActivePhase,
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Mark as Completed'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.terracottaDeep,
                          foregroundColor: AppColors.white,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: TextButton.icon(
                        onPressed: widget.onOpenMarket,
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: const Text('View materials for this stage'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTrackingView(
    TextTheme textTheme,
    AppProjectModel project,
    int spentPct,
  ) {
    final warningPhases = project.phases.where(
      (ph) =>
          ph.status == 'in_progress' &&
          ph.allocatedDa > 0 &&
          (ph.spentDa / ph.allocatedDa) >= 0.9,
    );
    final warningPhase = warningPhases.isNotEmpty ? warningPhases.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Overall site progress
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Overall Site Progress',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    '$spentPct%',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: project.spentRatio,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceContainer,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.terracottaDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Budget Warning Banner (only shown when active phase reaches >= 90%)
        if (warningPhase != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning, color: AppColors.brick, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phase Budget Alert',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.brick,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${warningPhase.name} is at ${(warningPhase.spentDa * 100 / warningPhase.allocatedDa).round()}% of its allocated budget.',
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF93000A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Recent Expenses Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Expenses',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            FilledButton.icon(
              onPressed: _showAddExpenseDialog,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracottaDeep,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: project.expenses.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No expenses recorded yet.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                )
              : Column(
                  children: project.expenses.map((e) {
                    return ListTile(
                      title: Text(
                        e.title,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      subtitle: Text('${e.dateLabel} • ${e.category}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${_logic.formatDa(e.amountDa)} DA',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: e.source == 'Market'
                                  ? AppColors.surfaceHigh
                                  : AppColors.ochreFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              e.source,
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
