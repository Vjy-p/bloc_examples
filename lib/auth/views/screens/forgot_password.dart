import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/main.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _forgotPasswordKey = GlobalKey<FormState>();

  final TextEditingController password = TextEditingController();
  FocusNode passwordFocus = FocusNode();

  final TextEditingController confirmPassword = TextEditingController();
  FocusNode confirmPasswordFocus = FocusNode();

  final TextEditingController otp = TextEditingController();
  FocusNode otpFocus = FocusNode();

  @override
  void dispose() {
    password.dispose();
    confirmPassword.dispose();
    otp.dispose();

    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    otpFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authBloc = context.watch<AuthCubit>().state;

    return AuroraScaffold(
      bottomNavigationBar: BottomAppBar(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.error != null) {
              customToast(text: state.error ?? "");
            }
          },
          builder: (context, state) {
            return CustomButton(
              label: "Submit",
              onPressed: () async {
                if (_forgotPasswordKey.currentState?.validate() == true) {
                  if (password.text.trim() == confirmPassword.text.trim()) {
                    bool resp = await context.read<AuthCubit>().resetPassword(
                      password: password.text,
                    );
                    if (resp && mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const SplashScreen(),
                        ),
                      );
                    }
                  } else {
                    customToast(text: "Password miss-match");
                  }
                }
              },
            );
          },
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _forgotPasswordKey,
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Email : ${authBloc.user?.email} "),
              customTextField(
                context: context,
                label: "Password",
                icon: const Icon(Icons.password),
                controller: password,
                currentFocus: passwordFocus,
                nextFocus: confirmPasswordFocus,
              ),
              customTextField(
                context: context,
                label: "Conform Password",
                icon: const Icon(Icons.password_sharp),
                controller: confirmPassword,
                currentFocus: confirmPasswordFocus,
              ),
              if (password.text.isNotEmpty && confirmPassword.text.isNotEmpty)
                Align(
                  alignment: AlignmentGeometry.centerEnd,
                  child: MaterialButton(
                    child: const Text("Send OTP"),
                    onPressed: () async {
                      await context.read<AuthCubit>().resetPassword(
                        password: password.text,
                      );
                    },
                  ),
                ),
              const SizedBox(height: 1),
              customTextField(
                context: context,
                label: "OTP",
                enable:
                    password.text.isNotEmpty && confirmPassword.text.isNotEmpty,
                icon: const Icon(Icons.phone_android),
                controller: otp,
                currentFocus: otpFocus,
                isPinCode: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
