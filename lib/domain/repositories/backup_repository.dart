import '../../data/dto/backup/backup_record_dto.dart';
import '../../data/dto/backup/backup_record_search_req.dart';
import '../../data/dto/common/page_result.dart';
import '../../data/dto/common/task_log_dto.dart';

abstract interface class BackupRepository {
  Future<PageResult<BackupRecordDto>> searchRecords(BackupRecordSearchReq req);

  Future<List<BackupRecordSizeDto>> recordSizes(BackupRecordSearchReq req);

  Future<void> deleteRecords(List<int> ids);

  Future<List<String>> searchRecordFiles(int recordId);
  Future<PageResult<BackupRecordDto>> searchRecordsByCronjob({
    required int cronjobId,
    int page,
    int pageSize,
  });
  Future<void> updateRecordDescription({
    required int id,
    required String description,
  });

  Future<BackupRecordDto?> backupApp({
    required String name,
    required String detailName,
    required String secret,
    required String taskID,
    required String description,
    bool isImmediate = false,
    Duration? timeout,
  });

  Future<void> backupContainer({
    required String name,
    required String detailName,
    required String secret,
    required String taskID,
    required String description,
    required bool stopBefore,
  });

  Future<void> backupCompose({
    required String name,
    required String secret,
    required String taskID,
    required String description,
    required bool stopBefore,
  });

  Future<void> recoverApp({
    required int downloadAccountID,
    required String name,
    required String detailName,
    required String file,
    required String secret,
    required String taskID,
    int backupRecordID = 0,
  });

  Future<void> recoverContainer({
    required int downloadAccountID,
    required String name,
    required String detailName,
    required String file,
    required String secret,
    required String taskID,
    required int backupRecordID,
    required int timeout,
  });

  Future<void> backupDatabase({
    required String type,
    required String name,
    required String detailName,
    required String secret,
    required String taskID,
    required String description,
    List<String> args,
  });

  Future<void> recoverDatabase({
    required int downloadAccountID,
    required String type,
    required String name,
    required String detailName,
    required String file,
    required String secret,
    required String taskID,
    int backupRecordID = 0,
    int timeout = 0,
  });

  Future<String> downloadRecord({
    required int downloadAccountID,
    required String fileDir,
    required String fileName,
    Duration? timeout,
  });

  Future<void> uploadForRecover({
    required String filePath,
    required String targetDir,
  });

  Future<void> recoverByUpload({
    required int downloadAccountID,
    required String type,
    required String name,
    required String detailName,
    required String file,
    required String secret,
    required String taskID,
    int timeout,
  });

  Future<TaskLogDto> readTaskLog(String taskID, {required bool latest});
}
