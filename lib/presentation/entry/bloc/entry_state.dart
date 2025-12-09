import 'package:equatable/equatable.dart';

class EntryState extends Equatable {
  const EntryState();

  @override
  List<Object?> get props => [];
}

class EntryInitialState extends EntryState {
  const EntryInitialState();
}

class NavigateToChatRoom extends EntryState {
  final String roomCode;

  const NavigateToChatRoom({required this.roomCode});

  @override
  List<Object?> get props => [];
}

class NoInternetAvailable extends EntryState {
  const NoInternetAvailable();
}

class EncounteredError extends EntryState {
  const EncounteredError();
}

class NeutralState extends EntryState {
  const NeutralState();
}