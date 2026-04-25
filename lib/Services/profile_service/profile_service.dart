import '../../model/user_Model/user_Model.dart';
import '../../view/utils/constants/app_exceptions/app_exceptions.dart';
import '../supabse_service/supabase_service.dart';


class ProfileService {
  final _client = SupabaseService.client;

  Future<UserModel?> getProfile(String userId) async {
    try {
      // ✅ Pehle try karo, agar row nahi hai to empty UserModel return karo
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle(); // <-- single() ki jagah maybeSingle()

      if (response == null) return UserModel(id: userId); // naya user, empty model
      return UserModel.fromJson(response);
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }
  // Future<UserModel?> getProfile(String userId) async {
  //   try {
  //     final response = await _client.from('profiles').select().eq('id', userId).single();
  //     return UserModel.fromJson(response);
  //   } catch (e) {
  //     throw ExceptionHandler.handle(e);  // ✅ ADD THIS
  //   }
  // }

  // Future<UserModel?> getProfile(String userId) async {
  //   final response = await _client
  //       .from('profiles')
  //       .select()
  //       .eq('id', userId)
  //       .single();
  //   return UserModel.fromJson(response);
  // }
  Future<List<UserModel>> getAllUsers() async {

    try {
      final currentId = SupabaseService.currentUserId;
      final response = await _client.from('profiles').select().neq('id', currentId!);
      return (response as List).map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      throw ExceptionHandler.handle(e);  // ✅ ADD THIS
    }
  }

  // Future<List<UserModel>> getAllUsers() async {
  //   final currentId = SupabaseService.currentUserId;
  //   final response = await _client
  //       .from('profiles')
  //       .select()
  //       .neq('id', currentId!);
  //   return (response as List).map((e) => UserModel.fromJson(e)).toList();
  // }


  Future<void> updateProfile(UserModel user) async {
    try {
      await _client.from('profiles').upsert(user.toJson());
    } catch (e) {
      throw const ProfileUpdateException();
    }
  }

  // Future<void> updateProfile(UserModel user) async {
  //   await _client
  //       .from('profiles')
  //       .update(user.toJson())
  //       .eq('id', user.id);
  // }

  Future<bool> isProfileComplete(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select('full_name')
          .eq('id', userId)
          .maybeSingle();
      if (response == null) return false;
      return response['full_name'] != null && response['full_name'].toString().isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}