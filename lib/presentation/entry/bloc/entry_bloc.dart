import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:rumour/domain/usecase/room_setup_use_case.dart';
import 'package:rumour/presentation/entry/bloc/entry_event.dart';
import 'package:rumour/presentation/entry/bloc/entry_state.dart';

class EntryBloc extends Bloc<EntryEvent, EntryState> {
  final RoomSetupUseCase roomSetupUseCase;

  EntryBloc({required this.roomSetupUseCase})
    : super(EntryInitialState()) {
    on<CodeEntered>((event, emit) async {
      try {
        final roomCode = await roomSetupUseCase.execute(
          roomCode: event.code,
        );
        if (roomCode != null) {
          emit(NeutralState());
          emit(NavigateToChatRoom(roomCode: roomCode));
        }
      } on SocketException {
        emit(NeutralState());
        emit(NoInternetAvailable());
      } on ClientException catch (e) {
        if (e.message.contains("Failed host lookup")) {
          emit(NeutralState());
          emit(NoInternetAvailable());
        }
      }
    });
  }
}
