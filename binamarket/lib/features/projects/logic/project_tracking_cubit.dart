import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/projects/data/models/project_expense_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/project_tracking_state.dart';

class ProjectTrackingCubit extends Cubit<ProjectTrackingState> {
  final ProjectsRepository _projectsRepository;
  final int projectId;

  ProjectTrackingCubit({
    required this._projectsRepository,
    required this.projectId,
  }) : super(const ProjectTrackingState());

  Future<void> loadTracking() async {
    emit(
      state.copyWith(status: ProjectTrackingStatus.loading, clearError: true),
    );
    try {
      final project = await _projectsRepository.getById(projectId);
      if (project == null) {
        throw StateError('Project $projectId not found');
      }
      final phases = await _projectsRepository.getPhasesByProject(projectId);
      final expenses = await _projectsRepository.getExpensesByProject(
        projectId,
      );
      final spentByPhase = await _projectsRepository.getSpentByPhase(projectId);
      final remaining = await _projectsRepository.getRemainingBudget(projectId);

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.success,
          project: project,
          phases: phases,
          expenses: expenses,
          spentByPhase: spentByPhase,
          remainingBudget: remaining,
        ),
      );
    } catch (e) {
      debugPrint('ProjectTrackingCubit.loadTracking failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.failure,
          errorCode: ProjectTrackingErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> addExpense({
    required double amount,
    required String description,
    int? phaseId,
  }) async {
    emit(
      state.copyWith(status: ProjectTrackingStatus.loading, clearError: true),
    );
    try {
      final targetPhaseId = phaseId ?? state.activePhase?.id;
      final expense = ProjectExpenseModel(
        projectId: projectId,
        phaseId: targetPhaseId,
        amount: amount,
        description: description.trim(),
        expenseDate: DateTime.now().toIso8601String(),
      );
      final id = await _projectsRepository.insertExpense(expense);
      if (id <= 0) {
        throw StateError('Insert expense returned invalid id $id');
      }
      await _reloadExpensesAndBudget();
    } catch (e) {
      debugPrint('ProjectTrackingCubit.addExpense failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.failure,
          errorCode: ProjectTrackingErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> deleteExpense(int expenseId) async {
    emit(
      state.copyWith(status: ProjectTrackingStatus.loading, clearError: true),
    );
    try {
      final deleted = await _projectsRepository.deleteExpense(expenseId);
      if (deleted == 0) {
        throw StateError('Expense $expenseId not found');
      }
      await _reloadExpensesAndBudget();
    } catch (e) {
      debugPrint('ProjectTrackingCubit.deleteExpense failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.failure,
          errorCode: ProjectTrackingErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> completeActivePhase() async {
    emit(
      state.copyWith(status: ProjectTrackingStatus.loading, clearError: true),
    );
    try {
      await _projectsRepository.completeActivePhase(projectId);
      final phases = await _projectsRepository.getPhasesByProject(projectId);
      if (isClosed) return;
      emit(
        state.copyWith(status: ProjectTrackingStatus.success, phases: phases),
      );
    } catch (e) {
      debugPrint('ProjectTrackingCubit.completeActivePhase failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.failure,
          errorCode: ProjectTrackingErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> updatePhaseProgress({
    required int phaseId,
    required String status,
    required int progressPercent,
  }) async {
    emit(
      state.copyWith(status: ProjectTrackingStatus.loading, clearError: true),
    );
    try {
      final existing = await _projectsRepository.getPhaseById(phaseId);
      if (existing == null) {
        throw StateError('Phase $phaseId not found');
      }
      final updated = await _projectsRepository.updatePhase(
        existing.copyWith(status: status, progressPercent: progressPercent),
      );
      if (updated == 0) {
        throw StateError('Failed to update phase $phaseId');
      }
      final phases = await _projectsRepository.getPhasesByProject(projectId);
      if (isClosed) return;
      emit(
        state.copyWith(status: ProjectTrackingStatus.success, phases: phases),
      );
    } catch (e) {
      debugPrint('ProjectTrackingCubit.setPhaseStatus failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectTrackingStatus.failure,
          errorCode: ProjectTrackingErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> _reloadExpensesAndBudget() async {
    final expenses = await _projectsRepository.getExpensesByProject(projectId);
    final spentByPhase = await _projectsRepository.getSpentByPhase(projectId);
    final remaining = await _projectsRepository.getRemainingBudget(projectId);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: ProjectTrackingStatus.success,
        expenses: expenses,
        spentByPhase: spentByPhase,
        remainingBudget: remaining,
      ),
    );
  }
}
