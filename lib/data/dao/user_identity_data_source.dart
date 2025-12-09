import 'package:hive/hive.dart';
import 'package:rumour/data/model/user_model_local.dart';
import 'package:rumour/data/model/user_identity_model.dart';

class UserIdentityDataSource {
  static const String boxName = 'userIdentities';

  Future<void> init() async {
    Hive.registerAdapter(UserModelLocalAdapter());
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<UserModelLocal>(boxName);
    }
  }

  Box<UserModelLocal> get _box => Hive.box<UserModelLocal>(boxName);

  UserIdentityModel? getRoomIdentity(String roomId) {
    if (_box.containsKey(roomId)) {
      return _box.get(roomId)?.toEntity();
    }
    return null;
  }

  Future<void> saveRoomIdentity(UserIdentityModel identity) async {
    final model = UserModelLocal.fromEntity(identity);
    await _box.put(identity.roomId, model);
  }
}