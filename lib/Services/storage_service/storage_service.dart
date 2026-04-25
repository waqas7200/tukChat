import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../view/utils/constants/app_exceptions/app_exceptions.dart';
import '../supabse_service/supabase_service.dart';


class StorageService {
  final _client = SupabaseService.client;
  Future<String?> uploadAvatar(String userId, File file) async {
    try {
      // file size check
      final bytes = await file.length();
      if (bytes > 5 * 1024 * 1024) throw const FileTooLargeException(); // ✅

      final ext = file.path.split('.').last;
      final path = 'avatars/$userId.$ext';
      await _client.storage.from('avatars').upload(path, file,
          fileOptions: const FileOptions(upsert: true));
      return _client.storage.from('avatars').getPublicUrl(path);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ExceptionHandler.handle(e); 
    }
  }

  Future<String?> uploadChatImage(String conversationId, File file) async {
    try {
      final bytes = await file.length();
      if (bytes > 5 * 1024 * 1024) throw const FileTooLargeException(); // ✅

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext = file.path.split('.').last;
      final path = 'chat-images/$conversationId/$timestamp.$ext';
      await _client.storage.from('chat-images').upload(path, file);
      return _client.storage.from('chat-images').getPublicUrl(path);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }

  //
  // Future<String?> uploadAvatar(String userId, File file) async {
  //   final ext = file.path.split('.').last;
  //   final path = 'avatars/$userId.$ext';
  //   await _client.storage.from('avatars').upload(path, file,
  //       fileOptions: const FileOptions(upsert: true));
  //   return _client.storage.from('avatars').getPublicUrl(path);
  // }
  //
  // Future<String?> uploadChatImage(String conversationId, File file) async {
  //   final timestamp = DateTime.now().millisecondsSinceEpoch;
  //   final ext = file.path.split('.').last;
  //   final path = 'chat-images/$conversationId/$timestamp.$ext';
  //   await _client.storage.from('chat-images').upload(path, file);
  //   return _client.storage.from('chat-images').getPublicUrl(path);
  // }
}