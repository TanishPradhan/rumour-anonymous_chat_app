import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:rumour/data/dao/get_random_user.dart';
import 'package:rumour/data/dao/user_identity_data_source.dart';
import 'package:rumour/data/repository/chat_repository_impl.dart';
import 'package:rumour/data/repository/room_repository_impl.dart';
import 'package:rumour/domain/repository/chat_repository.dart';
import 'package:rumour/domain/repository/room_repository.dart';
import 'package:rumour/domain/usecase/room_setup_use_case.dart';

GetIt mainModule = GetIt.asNewInstance();

class Injection {
  void inject() {
    mainModule.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );

    mainModule.registerFactory<ChatRepository>(
      () => ChatRepositoryImpl(firestore: mainModule()),
    );

    mainModule.registerFactory<RoomRepository>(
      () => RoomRepositoryImpl(firestore: mainModule()),
    );

    mainModule.registerLazySingleton<UserIdentityDataSource>(() => UserIdentityDataSource());

    mainModule.registerFactory<GetRandomUser>(() => GetRandomUser());

    mainModule.registerLazySingleton<RoomSetupUseCase>(
      () => RoomSetupUseCase(
        roomRepository: mainModule(),
        roomLocalDb: mainModule(),
        getRandomUser: mainModule(),
      ),
    );
  }
}
