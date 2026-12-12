import '../../loginScreen/userData/local_user_store.dart';
import '../../trackProject/business_logic/project_tracking_controller.dart';
import '../../trackProject/data/mock_project_data.dart';

/// Holds app-level user and project state independently from navigation.
class AppController {
  final LocalUserStore userStore = LocalUserStore();
  final Map<String, ProjectTrackingController> _projectControllers =
      <String, ProjectTrackingController>{};

  ProjectTrackingController projectControllerFor(String profileId) =>
      _projectControllers.putIfAbsent(
        profileId,
        () => ProjectTrackingController(projects: <TrackedProject>[]),
      );

  void dispose() {
    for (final ProjectTrackingController controller
        in _projectControllers.values) {
      controller.dispose();
    }
  }
}
