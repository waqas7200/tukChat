import 'package:flutter/material.dart';

/// ============================================
/// APP EXCEPTIONS — ChatApp
/// All custom exceptions for the entire app
/// ============================================

// ─────────────────────────────────────────────
// BASE EXCEPTION
// ─────────────────────────────────────────────
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

// ─────────────────────────────────────────────
// AUTH EXCEPTIONS
// ─────────────────────────────────────────────
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

class InvalidEmailException extends AuthException {
  const InvalidEmailException()
      : super('Please enter a valid email address.', code: 'invalid_email');
}

class WrongPasswordException extends AuthException {
  const WrongPasswordException()
      : super('Incorrect password. Please try again.', code: 'wrong_password');
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException()
      : super('No account found with this email.', code: 'user_not_found');
}

class EmailAlreadyInUseException extends AuthException {
  const EmailAlreadyInUseException()
      : super('This email is already registered. Please login.', code: 'email_in_use');
}

class WeakPasswordException extends AuthException {
  const WeakPasswordException()
      : super('Password must be at least 6 characters.', code: 'weak_password');
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException()
      : super('Your session has expired. Please login again.', code: 'session_expired');
}

class NotAuthenticatedException extends AuthException {
  const NotAuthenticatedException()
      : super('You are not logged in. Please login first.', code: 'not_authenticated');
}

class LogoutException extends AuthException {
  const LogoutException()
      : super('Failed to logout. Please try again.', code: 'logout_failed');
}

// ─────────────────────────────────────────────
// PROFILE EXCEPTIONS
// ─────────────────────────────────────────────
class ProfileException extends AppException {
  const ProfileException(super.message, {super.code});
}

class ProfileNotFoundException extends ProfileException {
  const ProfileNotFoundException()
      : super('Profile not found.', code: 'profile_not_found');
}

class ProfileUpdateException extends ProfileException {
  const ProfileUpdateException()
      : super('Failed to update profile. Please try again.', code: 'profile_update_failed');
}

class ProfileIncompleteException extends ProfileException {
  const ProfileIncompleteException()
      : super('Please complete your profile first.', code: 'profile_incomplete');
}

class InvalidNameException extends ProfileException {
  const InvalidNameException()
      : super('Please enter a valid full name.', code: 'invalid_name');
}

class InvalidDateOfBirthException extends ProfileException {
  const InvalidDateOfBirthException()
      : super('Please select your date of birth.', code: 'invalid_dob');
}

class InvalidGenderException extends ProfileException {
  const InvalidGenderException()
      : super('Please select your gender.', code: 'invalid_gender');
}

// ─────────────────────────────────────────────
// STORAGE / IMAGE EXCEPTIONS
// ─────────────────────────────────────────────
class StorageException extends AppException {
  const StorageException(super.message, {super.code});
}

class AvatarUploadException extends StorageException {
  const AvatarUploadException()
      : super('Failed to upload profile picture. Please try again.', code: 'avatar_upload_failed');
}

class ChatImageUploadException extends StorageException {
  const ChatImageUploadException()
      : super('Failed to send image. Please try again.', code: 'chat_image_upload_failed');
}

class ImagePickException extends StorageException {
  const ImagePickException()
      : super('Could not pick image from gallery.', code: 'image_pick_failed');
}

class FileTooLargeException extends StorageException {
  const FileTooLargeException()
      : super('Image is too large. Please select an image under 5MB.', code: 'file_too_large');
}

class InvalidFileTypeException extends StorageException {
  const InvalidFileTypeException()
      : super('Invalid file type. Only images are allowed.', code: 'invalid_file_type');
}

// ─────────────────────────────────────────────
// CHAT / MESSAGE EXCEPTIONS
// ─────────────────────────────────────────────
class ChatException extends AppException {
  const ChatException(super.message, {super.code});
}

class MessageSendException extends ChatException {
  const MessageSendException()
      : super('Failed to send message. Please try again.', code: 'message_send_failed');
}

class MessageLoadException extends ChatException {
  const MessageLoadException()
      : super('Failed to load messages. Please try again.', code: 'message_load_failed');
}

class ConversationCreateException extends ChatException {
  const ConversationCreateException()
      : super('Failed to start conversation. Please try again.', code: 'conversation_create_failed');
}

class ConversationLoadException extends ChatException {
  const ConversationLoadException()
      : super('Failed to load conversations. Please try again.', code: 'conversation_load_failed');
}

class EmptyMessageException extends ChatException {
  const EmptyMessageException()
      : super('Message cannot be empty.', code: 'empty_message');
}

class RealtimeSubscriptionException extends ChatException {
  const RealtimeSubscriptionException()
      : super('Real-time connection failed. Messages may be delayed.', code: 'realtime_failed');
}

class MarkReadException extends ChatException {
  const MarkReadException()
      : super('Failed to mark messages as read.', code: 'mark_read_failed');
}

// ─────────────────────────────────────────────
// NETWORK EXCEPTIONS
// ─────────────────────────────────────────────
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

class NoInternetException extends NetworkException {
  const NoInternetException()
      : super('No internet connection. Please check your network.', code: 'no_internet');
}

class RequestTimeoutException extends NetworkException {
  const RequestTimeoutException()
      : super('Request timed out. Please try again.', code: 'timeout');
}

class ServerException extends NetworkException {
  const ServerException()
      : super('Server error. Please try again later.', code: 'server_error');
}

// ─────────────────────────────────────────────
// HELPER — Parse Supabase errors automatically
// ─────────────────────────────────────────────
class ExceptionHandler {
  /// Call this in every catch block
  /// Usage: throw ExceptionHandler.handle(e);
  static AppException handle(dynamic error) {
    final msg = error.toString().toLowerCase();

    // Auth errors
    if (msg.contains('invalid login credentials') || msg.contains('wrong password')) {
      return const WrongPasswordException();
    }
    if (msg.contains('user already registered') || msg.contains('email already')) {
      return const EmailAlreadyInUseException();
    }
    if (msg.contains('user not found') || msg.contains('no user')) {
      return const UserNotFoundException();
    }
    if (msg.contains('invalid email')) {
      return const InvalidEmailException();
    }
    if (msg.contains('password') && msg.contains('weak')) {
      return const WeakPasswordException();
    }
    if (msg.contains('jwt expired') || msg.contains('session')) {
      return const SessionExpiredException();
    }
    if (msg.contains('not authenticated') || msg.contains('not authorized') || msg.contains('unauthorized')) {
      return const NotAuthenticatedException();
    }

    // Storage errors
    if (msg.contains('storage') || msg.contains('bucket')) {
      return const AvatarUploadException();
    }
    if (msg.contains('too large') || msg.contains('payload')) {
      return const FileTooLargeException();
    }

    // Network errors
    if (msg.contains('socket') || msg.contains('network') || msg.contains('connection')) {
      return const NoInternetException();
    }
    if (msg.contains('timeout')) {
      return const RequestTimeoutException();
    }
    if (msg.contains('500') || msg.contains('server')) {
      return const ServerException();
    }

    // Default fallback
    return AppException(error.toString());
  }
}