import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../models/task_dto.dart';

class TaskRemoteDataSource {
  final http.Client client;

  const TaskRemoteDataSource({required this.client});

  Future<List<TaskDto>> fetchSeedTasks() async {
    final uri = Uri.parse(
      '${AppConstants.jsonPlaceholderBase}/todos?_limit=20',
    );
    final response = await client.get(uri).timeout(
      const Duration(seconds: 10),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch seed tasks: ${response.statusCode}');
    }

    final List<dynamic> json = jsonDecode(response.body) as List;
    return json
        .map((e) => TaskDto.fromJsonPlaceholder(e as Map<String, dynamic>))
        .toList();
  }

  /// Simulates syncing a task to the remote server.
  Future<void> syncTask(TaskDto dto) async {
    await Future.delayed(
      const Duration(milliseconds: AppConstants.syncDelayMs),
    );
  }
}
