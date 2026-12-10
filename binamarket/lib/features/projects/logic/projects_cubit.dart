import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_state.dart';

class ProjectsCubit extends Cubit<ProjectsState> {
  static const String selectedProjectPrefKey = 'selected_project_id';

  final ProjectsRepository _projectsRepository;
  final ProfileRepository _profileRepository;
  final Future<SharedPreferences> Function() _prefsProvider;

  ProjectsCubit({
    required this._projectsRepository,
    required ProfileRepository profileRepository,
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _profileRepository = profileRepository,
       _prefsProvider = prefsProvider ?? SharedPreferences.getInstance,
       super(const ProjectsState());

  Future<void> init() async {
    emit(state.copyWith(status: ProjectsStatus.loading, clearError: true));
    try {
      final user = await _profileRepository.getOrCreateDefaultUser();
      final userId = user.id!;
      final summaries = await _projectsRepository.getProjectSummaries(userId);
      final prefs = await _prefsProvider();
      final savedId = prefs.getInt(selectedProjectPrefKey);

      int? resolvedId;
      if (summaries.isNotEmpty) {
        final exists = summaries.any((s) => s.project.id == savedId);
        resolvedId = exists ? savedId : summaries.first.project.id;
      }
      if (resolvedId != null && resolvedId != savedId) {
        await prefs.setInt(selectedProjectPrefKey, resolvedId);
      } else if (resolvedId == null && savedId != null) {
        await prefs.remove(selectedProjectPrefKey);
      }

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.success,
          userId: userId,
          summaries: summaries,
          selectedProjectId: resolvedId,
          clearSelectedProjectId: resolvedId == null,
        ),
      );
    } catch (e) {
      debugPrint('ProjectsCubit.init failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.failure,
          errorCode: ProjectsErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> refreshProjects() async {
    final userId = state.userId;
    if (userId == null) {
      await init();
      return;
    }
    try {
      final summaries = await _projectsRepository.getProjectSummaries(userId);
      int? resolvedId = state.selectedProjectId;
      if (summaries.isEmpty) {
        resolvedId = null;
      } else if (!summaries.any((s) => s.project.id == resolvedId)) {
        resolvedId = summaries.first.project.id;
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.success,
          summaries: summaries,
          selectedProjectId: resolvedId,
          clearSelectedProjectId: resolvedId == null,
        ),
      );
    } catch (e) {
      debugPrint('ProjectsCubit.refreshProjects failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.failure,
          errorCode: ProjectsErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> selectProject(int projectId) async {
    if (state.selectedProjectId == projectId) return;
    emit(state.copyWith(selectedProjectId: projectId));
    try {
      final prefs = await _prefsProvider();
      await prefs.setInt(selectedProjectPrefKey, projectId);
    } catch (_) {
      // Non-fatal preference persistence failure
    }
  }

  Future<void> createProject({
    required String name,
    required String buildingTypeLabel,
    required int wilayaCode,
    required double areaM2,
    required double totalBudget,
  }) async {
    emit(
      state.copyWith(
        status: ProjectsStatus.loading,
        clearError: true,
        clearLastCreatedProjectId: true,
      ),
    );
    try {
      final userId =
          state.userId ??
          (await _profileRepository.getOrCreateDefaultUser()).id!;
      final project = ProjectModel(
        userId: userId,
        name: name.trim(),
        buildingType: BuildingType.fromLabel(buildingTypeLabel).dbValue,
        landAreaM2: areaM2,
        totalBudget: totalBudget,
        wilayaCode: wilayaCode,
        status: 'active',
        createdAt: DateTime.now().toIso8601String(),
      );

      final createdId = await _projectsRepository
          .createProjectWithDefaultPhases(project);
      if (createdId <= 0) {
        throw StateError('Insert returned invalid id $createdId');
      }

      final summaries = await _projectsRepository.getProjectSummaries(userId);
      final prefs = await _prefsProvider();
      await prefs.setInt(selectedProjectPrefKey, createdId);

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.success,
          userId: userId,
          summaries: summaries,
          selectedProjectId: createdId,
          lastCreatedProjectId: createdId,
        ),
      );
    } catch (e) {
      debugPrint('ProjectsCubit.createProject failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.failure,
          errorCode: ProjectsErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  void clearLastCreatedProjectId() {
    if (state.lastCreatedProjectId == null) return;
    emit(state.copyWith(clearLastCreatedProjectId: true));
  }

  Future<void> deleteProject(int projectId) async {
    emit(state.copyWith(status: ProjectsStatus.loading, clearError: true));
    try {
      final deletedCount = await _projectsRepository.delete(projectId);
      if (deletedCount == 0) {
        throw StateError('Project $projectId was not found');
      }

      final userId =
          state.userId ??
          (await _profileRepository.getOrCreateDefaultUser()).id!;
      final summaries = await _projectsRepository.getProjectSummaries(userId);

      int? nextSelectedId = state.selectedProjectId;
      if (nextSelectedId == projectId ||
          !summaries.any((s) => s.project.id == nextSelectedId)) {
        nextSelectedId = summaries.isNotEmpty
            ? summaries.first.project.id
            : null;
      }

      final prefs = await _prefsProvider();
      if (nextSelectedId != null) {
        await prefs.setInt(selectedProjectPrefKey, nextSelectedId);
      } else {
        await prefs.remove(selectedProjectPrefKey);
      }

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.success,
          userId: userId,
          summaries: summaries,
          selectedProjectId: nextSelectedId,
          clearSelectedProjectId: nextSelectedId == null,
        ),
      );
    } catch (e) {
      debugPrint('ProjectsCubit.deleteProject failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectsStatus.failure,
          errorCode: ProjectsErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }
}
