import '../models/user.dart';
import '../services/api_service.dart';

class UserRepository {
  final ApiService apiService;

  UserRepository({required this.apiService});

  Future<List<User>> getUsers() async {
    return await apiService.getUsers();
  }

  // New method to get single user by ID
  Future<User> getUserById(int id) async {
    return await apiService.getUserById(id);
  }
}