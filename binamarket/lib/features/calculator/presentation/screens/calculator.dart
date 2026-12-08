import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/calculator/logic/calculator_cubit.dart';
import 'package:binamarket/features/calculator/logic/calculator_state.dart';
import 'package:binamarket/features/calculator/logic/material_calculator.dart';
import 'package:binamarket/features/calculator/presentation/widgets/calculatorParamsCard.dart';
import 'package:binamarket/features/calculator/presentation/widgets/calculatorTotalCard.dart';
import 'package:binamarket/features/calculator/presentation/widgets/materialEstimatedCard.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';

class CalculatorScreen extends StatefulWidget {
  final void Function(String? categoryId, String? searchQuery)? onBrowseOffers;

  const CalculatorScreen({super.key, this.onBrowseOffers});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static final Map<int, String> _wilayaNameByCode = {
    for (final w in algeriaWilayas) int.parse(w.code): w.name,
  };

  late final TextEditingController _areaController;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(text: '180');
  }

  @override
  void dispose() {
    _areaController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text(message),
        ),
      );
  }

  void _showFormulaInfo() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('How Quantities Are Estimated'),
        content: const Text(
          'Material quantities are scaled from standard Algerian structural work ratios per built m², multiplied by the number of floors and your chosen waste & cutting margin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  (IconData, Color, Color) _styleForMaterial(String id) {
    return switch (id) {
      'cement' => (
          Icons.inventory_2,
          const Color(0xFF2C1600),
          AppColors.ochreFixed,
        ),
      'sand' => (
          Icons.landscape,
          AppColors.primary,
          AppColors.surfaceContainer,
        ),
      'gravel' => (
          Icons.grain,
          AppColors.primary,
          AppColors.surfaceContainer,
        ),
      'bricks' => (
          Icons.domain,
          const Color(0xFF360F00),
          const Color(0xFFFFDBCD),
        ),
      _ => (
          Icons.reorder,
          AppColors.primary,
          AppColors.surfaceHigh,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selectedProject =
        context.select((ProjectsCubit c) => c.state.selectedProject);

    final String projectSubtitle;
    if (selectedProject != null) {
      final wilayaName =
          _wilayaNameByCode[selectedProject.wilayaCode] ?? 'Algeria';
      projectSubtitle = '${selectedProject.name} – $wilayaName';
    } else {
      projectSubtitle = 'No active project';
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocProvider<CalculatorCubit>(
          key: ValueKey(selectedProject?.id),
          create: (ctx) => CalculatorCubit(
            calculatorRepository: ctx.read<CalculatorRepository>(),
            projectId: selectedProject?.id,
          )..loadEstimates(selectedProject?.id),
          child: BlocConsumer<CalculatorCubit, CalculatorState>(
            listenWhen: (prev, curr) {
              final saved = curr.lastSavedEstimateId != null &&
                  prev.lastSavedEstimateId != curr.lastSavedEstimateId;
              final loaded = prev.status == CalculatorStatus.loading &&
                  curr.status == CalculatorStatus.success &&
                  curr.lastSavedEstimateId == null;
              final failed = curr.status == CalculatorStatus.failure &&
                  curr.errorMessage != null &&
                  curr.errorMessage != prev.errorMessage;
              return saved || loaded || failed;
            },
            listener: (context, state) {
              if (state.lastSavedEstimateId != null) {
                context.read<CalculatorCubit>().clearLastSavedEstimateId();
                _showSnackBar('Material estimate saved to project.');
              } else if (state.status == CalculatorStatus.failure &&
                  state.errorMessage != null) {
                _showSnackBar(state.errorMessage!);
              } else if (state.status == CalculatorStatus.success) {
                final formattedArea = state.areaM2 == state.areaM2.roundToDouble()
                    ? state.areaM2.round().toString()
                    : state.areaM2.toString();
                if (_areaController.text != formattedArea) {
                  _areaController.text = formattedArea;
                }
              }
            },
            builder: (context, state) {
              final isLoading = state.status == CalculatorStatus.loading;
              final cubit = context.read<CalculatorCubit>();

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Contextual Sub-Header
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Material Calculator',
                                style: textTheme.headlineMedium?.copyWith(
                                  fontSize: 20,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF825422),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      projectSubtitle,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Section 1: Parameters Card
                    CalculatorParamsCard(
                      areaController: _areaController,
                      levelLabel: state.levelLabel,
                      canDecrementLevel: state.canDecrementLevel,
                      canIncrementLevel: state.canIncrementLevel,
                      onDecrementLevel: cubit.decrementLevel,
                      onIncrementLevel: cubit.incrementLevel,
                      lossPercentage: state.lossPercent,
                      canDecrementLoss: state.canDecrementLoss,
                      canIncrementLoss: state.canIncrementLoss,
                      onDecrementLoss: cubit.decrementLoss,
                      onIncrementLoss: cubit.incrementLoss,
                      isCalculating: isLoading,
                      onCalculate: () {
                        FocusScope.of(context).unfocus();
                        final parsed =
                            double.tryParse(_areaController.text.trim()) ??
                                180.0;
                        cubit.calculate(areaM2: parsed);
                      },
                      onInfoTap: _showFormulaInfo,
                    ),

                    // Section 2: Amazigh Diamond Divider
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: AppColors.outline.withValues(alpha: 0.25),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Opacity(
                              opacity: 0.6,
                              child: CustomPaint(
                                size: const Size(56, 12),
                                painter: const _AmazighDiamondPainter(
                                  color: Color(0xFF825422),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: AppColors.outline.withValues(alpha: 0.25),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Section 3: Estimation Results Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Needs Estimation',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontSize: 17,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              Text(
                                'Calibrated per built m²',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'STRUCTURAL & MASONRY',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Material Estimate Cards
                    ...state.result.materials.map((ComputedMaterial item) {
                      final (icon, iconColor, iconBgColor) =
                          _styleForMaterial(item.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MaterialEstimateCard(
                          icon: icon,
                          iconColor: iconColor,
                          iconBgColor: iconBgColor,
                          title: item.materialName,
                          subtitle: item.subtitle,
                          tagText: item.tagText,
                          quantityText: item.quantityText,
                          priceRangeText: item.priceRangeText,
                          onViewOffers: () {
                            if (widget.onBrowseOffers != null) {
                              final (catId, query) = switch (item.id) {
                                'cement' => ('cement', null),
                                'bricks' => ('bricks', null),
                                'rebar' => ('steel', null),
                                'sand' => (null, 'Sand'),
                                'gravel' => (null, 'Gravel'),
                                _ => (null, null),
                              };
                              widget.onBrowseOffers!(catId, query);
                            } else {
                              _showSnackBar(
                                'Viewing marketplace offers for ${item.materialName}',
                              );
                            }
                          },
                        ),
                      );
                    }),

                    const SizedBox(height: 10),

                    // Section 4 & 5: Total Budget & Bottom Actions
                    CalculatorTotalCard(
                      totalRangeText: state.result.totalRangeText,
                      isSaved: state.isSaved,
                      onSaveToProject: isLoading
                          ? null
                          : () {
                              if (selectedProject?.id == null) {
                                _showSnackBar(
                                  'Please create or select a project first.',
                                );
                                return;
                              }
                              final parsedArea =
                                  double.tryParse(_areaController.text.trim());
                              if (parsedArea != null &&
                                  parsedArea > 0 &&
                                  parsedArea != state.areaM2) {
                                cubit.calculate(areaM2: parsedArea);
                              }
                              cubit.saveEstimate(
                                projectId: selectedProject!.id!,
                                buildingType: selectedProject.buildingType,
                              );
                            },
                      onViewAllOffers: () {
                        if (widget.onBrowseOffers != null) {
                          widget.onBrowseOffers!(null, null);
                        } else {
                          _showSnackBar(
                            'Opening marketplace offers for this estimate',
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AmazighDiamondPainter extends CustomPainter {
  final Color color;

  const _AmazighDiamondPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const step = 14.0;
    final midY = size.height / 2;
    for (double x = 0; x + step <= size.width + 0.1; x += step) {
      final path = Path()
        ..moveTo(x, midY)
        ..lineTo(x + step / 2, 1)
        ..lineTo(x + step, midY)
        ..lineTo(x + step / 2, size.height - 1)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmazighDiamondPainter oldDelegate) =>
      oldDelegate.color != color;
}
