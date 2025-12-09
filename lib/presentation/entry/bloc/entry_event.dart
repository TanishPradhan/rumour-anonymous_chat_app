import 'package:equatable/equatable.dart';

abstract class EntryEvent extends Equatable {
  const EntryEvent();
}

class CodeEntered extends EntryEvent {
  final String code;

  const CodeEntered({required this.code});

  @override
  List<Object> get props => [code];
}