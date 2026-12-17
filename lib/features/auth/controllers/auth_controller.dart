import 'package:get/get.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/canteen_store.dart';

class AuthController extends GetxController {
  final CanteenStore _store;

  AuthController(this._store);

  UserModel? get currentUser => _store.currentUser.value;
  Rxn<UserModel> get currentUserRx => _store.currentUser;

  List<UserModel> get demoEmployees =>
      _store.users.where((u) => u.role == UserRole.employee).toList();

  List<UserModel> get demoAdmins =>
      _store.users.where((u) => u.role == UserRole.admin).toList();

  Future<ActionResult<UserModel>> signInWithUserId(String userId) {
    return _store.loginAsUser(userId);
  }

  Future<ActionResult<UserModel>> signInWithEmail(String email) {
    final normalized = email.trim().toLowerCase();
    final matched = _store.users.firstWhereOrNull(
      (u) => u.email.toLowerCase() == normalized,
    );
    if (matched == null) {
      return Future.value(
        ActionResult.fail('No account found for "$email". Try a demo account.'),
      );
    }
    return _store.loginAsUser(matched.id);
  }

  Future<void> signOut() => _store.logout();
}
