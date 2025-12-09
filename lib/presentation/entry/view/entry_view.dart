import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pinput/pinput.dart';
import 'package:rumour/injection/injection.dart';
import 'package:rumour/presentation/chat/view/chat_view.dart';
import 'package:rumour/presentation/entry/bloc/entry_bloc.dart';
import 'package:rumour/presentation/entry/bloc/entry_event.dart';
import 'package:rumour/presentation/entry/bloc/entry_state.dart';
import 'package:rumour/utils/colors.dart';

class EntryView extends StatefulWidget {
  const EntryView({super.key});

  @override
  State<EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<EntryView> {
  late EntryBloc entryBloc;
  TextEditingController pinController = TextEditingController();

  @override
  void initState() {
    entryBloc = EntryBloc(roomSetupUseCase: mainModule());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 40,
      height: 50,
      textStyle: const TextStyle(
        fontSize: 22,
        color: CustomColors.primaryTextColor,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 2, color: Colors.grey)),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: BlocProvider(
          create: (context) => entryBloc,
          child: BlocListener<EntryBloc, EntryState>(
            listener: (context, state) async {
              if (state is NavigateToChatRoom) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatView(roomCode: state.roomCode),
                  ),
                );
                pinController.clear();
              }

              if (state is NoInternetAvailable) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "No Internet Available",
                      style: TextStyle(
                        color: CustomColors.primaryTextColor,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    behavior: SnackBarBehavior.floating,
                    // padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                    margin: const EdgeInsets.all(20.0),
                    backgroundColor: CustomColors.errorColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 30.0,
                vertical: 60.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  AppLogo(),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Join A Room",
                          style: TextStyle(
                            color: CustomColors.primaryTextColor,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "Enter the code to join the anonymous chat room",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: CustomColors.secondaryTextColor,
                            fontSize: 16.0,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 30.0),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
                          decoration: BoxDecoration(
                            color: CustomColors.roomCodeFieldColor,
                            borderRadius: BorderRadius.circular(16.0)
                          ),
                          child: Pinput(
                            length: 6,
                            controller: pinController,
                            defaultPinTheme: defaultPinTheme,
                            onCompleted: (value) {
                              entryBloc.add(CodeEntered(code: value));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 36.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF27272A),
      ),
      child: SvgPicture.asset("assets/logo/logo.svg", height: 36, width: 36.0),
    );
  }
}
