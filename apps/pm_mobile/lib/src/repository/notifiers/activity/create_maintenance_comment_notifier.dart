import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:rentloop_manager/src/api/maintenance_request_api.dart';
import 'package:rentloop_manager/src/api/root.dart';
import 'package:rentloop_manager/src/architecture/current_workspace/current_workspace_notifier.dart';
import 'package:rentloop_manager/src/lib/api_error_messages.dart';
import 'package:rentloop_manager/src/repository/api_state.dart';
import 'package:rentloop_manager/src/repository/providers/activity/maintenance_detail_provider.dart';

part 'create_maintenance_comment_notifier.g.dart';

class CreateMaintenanceCommentState extends ApiState {
  CreateMaintenanceCommentState({super.status, super.errorMessage});
}

@riverpod
class CreateMaintenanceCommentNotifier
    extends _$CreateMaintenanceCommentNotifier {
  @override
  CreateMaintenanceCommentState build() => CreateMaintenanceCommentState();

  Future<bool> submit({
    required String requestId,
    required String? propertyIdHint,
    required String content,
  }) async {
    final clientId = ref.read(currentWorkspaceNotifierProvider)?.clientId;
    if (clientId == null) {
      state = CreateMaintenanceCommentState(
        status: ApiStatus.failed,
        errorMessage: translateApiErrorMessage(),
      );
      return false;
    }

    state = CreateMaintenanceCommentState(status: ApiStatus.pending);
    try {
      final propertyId = await ref.read(
        maintenanceRequestPropertyIdProvider(requestId, propertyIdHint).future,
      );
      await ref
          .read(maintenanceRequestApiProvider)
          .createComment(
            clientId: clientId,
            propertyId: propertyId,
            requestId: requestId,
            content: content,
          );
      ref.invalidate(
        maintenanceRequestCommentsProvider(requestId, propertyIdHint),
      );
      state = CreateMaintenanceCommentState(status: ApiStatus.success);
      return true;
    } on ApiException catch (e) {
      state = CreateMaintenanceCommentState(
        status: ApiStatus.failed,
        errorMessage: translateApiErrorMessage(errorMessage: e.message),
      );
      return false;
    } catch (_) {
      state = CreateMaintenanceCommentState(
        status: ApiStatus.failed,
        errorMessage: translateApiErrorMessage(),
      );
      return false;
    }
  }
}
