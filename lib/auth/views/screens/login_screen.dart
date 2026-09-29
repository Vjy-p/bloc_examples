import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/auth/views/screens/forgot_password.dart';
import 'package:bloc_examples/auth/views/screens/security_settings.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<LoginScreen> {
  final _loginKey = GlobalKey<FormState>();

  final TextEditingController email = TextEditingController();
  FocusNode emailFocus = FocusNode();

  final TextEditingController password = TextEditingController();
  FocusNode passwordFocus = FocusNode();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      bottomNavigationBar: BottomAppBar(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.error != null) {
              customToast(text: state.error ?? "");
            } else if (state.authenticated) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          },
          builder: (context, state) {
            return CustomButton(
              label: "Submit",
              onPressed: () {
                if (_loginKey.currentState?.validate() == true) {
                  context.read<AuthCubit>().login(
                    email: email.text.trim(),
                    password: password.text.trim(),
                  );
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
          key: _loginKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomTextField(
                label: "Email",
                icon: const Icon(Icons.email),
                controller: email,
                currentFocus: emailFocus,
                nextFocus: passwordFocus,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 0),
                child: CustomTextField(
                  label: "Password",
                  icon: const Icon(Icons.password),
                  controller: password,
                  currentFocus: passwordFocus,
                  isPassword: true,
                ),
              ),
              Align(
                alignment: AlignmentGeometry.centerEnd,
                child: TextButton(
                  onPressed: () async {
                    // if (email.text.isNotEmpty &&
                    //     RegExp(
                    //       r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                    //     ).hasMatch(email.text.trim())) {
                    //   final resp = await context
                    //       .read<AuthCubit>()
                    //       .sendPasswordResetOtp(email.text.trim());
                    // }

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            ForgotPasswordScreen(email: email.text),
                      ),
                    );
                  },
                  child: const Text(
                    "Forgot password",
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.muted,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              const SecuritySettings(),
            ],
          ),
        ),
      ),
    );
  }
}
