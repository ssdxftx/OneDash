import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../api/backup_api.dart';
import '../api/file_api.dart';
import '../dto/backup/backup_record_dto.dart';
import '../dto/backup/backup_record_search_req.dart';

class MigrationTransferException implements Exception {
  const MigrationTransferException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared client-side transfer helpers for cross-panel migrations.
class MigrationTransfer {
  MigrationTransfer({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _tempDir = tempDir,
       _sourceBackupApi = BackupApi(sourceClient),
       _targetBackupApi = BackupApi(targetClient),
       _sourceFileApi = FileApi(sourceClient),
       _targetFileApi = FileApi(targetClient);

  final Directory _tempDir;
  final BackupApi _sourceBackupApi;
  final BackupApi _targetBackupApi;
  final FileApi _sourceFileApi;
  final FileApi _targetFileApi;

  static const transferTimeout = Duration(minutes: 10);
  static const _chunkSize = 5 * 1024 * 1024;
  static const _maxSingleFileSize = 10 * 1024 * 1024;
  static const _uuid = Uuid();

  Future<String> targetUploadDir(String runId) async {
    final localDir = await _targetBackupApi.getLocalDir();
    if (localDir.isEmpty) {
      throw const MigrationTransferException(
        'The target server has no local backup directory.',
      );
    }
    return '$localDir/onedash-migration/$runId';
  }

  Future<File> localFile(String fileName) async {
    final file = File('${_tempDir.path}/onedash-migration/$fileName');
    await file.parent.create(recursive: true);
    return file;
  }

  Future<BackupRecordDto> waitForBackupRecord({
    required String type,
    required String name,
    required String detailName,
    required String taskID,
    required String subject,
    Duration interval = const Duration(seconds: 2),
    int maxAttempts = 300,
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final page = await _sourceBackupApi.searchRecords(
        BackupRecordSearchReq(
          page: 1,
          pageSize: 50,
          type: type,
          name: name,
          detailName: detailName,
        ),
      );
      final record = page.items
          .where((item) => item.taskID == taskID)
          .firstOrNull;
      if (record != null) {
        final status = record.status.toLowerCase();
        if (status == 'success') return record;
        if (status == 'failed' || status == 'error') {
          throw MigrationTransferException(
            '$subject failed: ${record.message.isEmpty ? 'unknown error' : record.message}',
          );
        }
      }
      await Future<void>.delayed(interval);
    }
    throw MigrationTransferException('$subject timed out.');
  }

  Future<void> downloadRecord({
    required BackupRecordDto record,
    required File localFile,
  }) async {
    final remotePath = await _sourceBackupApi.downloadRecord(
      downloadAccountID: record.downloadAccountID <= 0
          ? 1
          : record.downloadAccountID,
      fileDir: record.fileDir,
      fileName: record.fileName,
      timeout: transferTimeout,
    );
    await _sourceFileApi.downloadFile(
      path: remotePath,
      savePath: localFile.path,
      options: Options(
        receiveTimeout: transferTimeout,
        sendTimeout: transferTimeout,
      ),
    );
  }

  Future<void> uploadFile({
    required File file,
    required String targetDir,
    required String fileName,
  }) async {
    final fileSize = await file.length();
    if (fileSize <= _maxSingleFileSize) {
      await _targetFileApi.uploadFiles(
        filePaths: [file.path],
        targetPath: targetDir,
        overwrite: true,
        options: Options(
          receiveTimeout: transferTimeout,
          sendTimeout: transferTimeout,
        ),
      );
      return;
    }
    final chunkCount = (fileSize / _chunkSize).ceil();
    final uploadId = _uuid.v4();
    try {
      for (var index = 0; index < chunkCount; index++) {
        final start = index * _chunkSize;
        final end = min(start + _chunkSize, fileSize);
        await _targetFileApi.uploadChunk(
          filePath: file.path,
          filename: fileName,
          targetPath: targetDir,
          chunkIndex: index,
          chunkCount: chunkCount,
          chunkStart: start,
          chunkEnd: end,
          uploadId: uploadId,
          fileSize: fileSize,
          overwrite: true,
          options: Options(
            receiveTimeout: transferTimeout,
            sendTimeout: transferTimeout,
          ),
        );
      }
    } catch (_) {
      try {
        await _targetFileApi.stopChunkUpload(uploadId);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> cleanup({
    required File localFile,
    required String targetFilePath,
    required String targetUploadDir,
  }) async {
    try {
      await _targetFileApi.deleteFile(
        path: targetFilePath,
        isDir: false,
        forceDelete: true,
      );
    } catch (_) {}
    try {
      await _targetFileApi.deleteFile(
        path: targetUploadDir,
        isDir: true,
        forceDelete: true,
      );
    } catch (_) {}
    try {
      if (await localFile.exists()) await localFile.delete();
    } catch (_) {}
  }

  static String safeFileName(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }
}
