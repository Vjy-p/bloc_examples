import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<SignUpScreen> {
  final _signUpKey = GlobalKey<FormState>();

  final TextEditingController name = TextEditingController();
  FocusNode nameFocus = FocusNode();
  final TextEditingController number = TextEditingController();
  FocusNode numberFocus = FocusNode();

  final TextEditingController email = TextEditingController();
  FocusNode emailFocus = FocusNode();

  final TextEditingController password = TextEditingController();
  FocusNode passwordFocus = FocusNode();

  final TextEditingController confirmPassword = TextEditingController();
  FocusNode confirmPasswordFocus = FocusNode();

  @override
  void dispose() {
    name.dispose();
    number.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();

    nameFocus.dispose();
    numberFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      bottomNavigationBar: BottomAppBar(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.authenticated) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            } else if (state.error != null) {
              customToast(text: state.error ?? "");
            }
          },
          builder: (context, state) {
            return CustomButton(
              label: "Submit",
              onPressed: () {
                if (_signUpKey.currentState?.validate() == true) {
                  if (password.text.trim() == confirmPassword.text.trim()) {
                    context.read<AuthCubit>().signUp(
                      name: name.text,
                      number: number.text,
                      email: email.text,
                      password: password.text,
                    );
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
          key: _signUpKey,
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              customTextField(
                context: context,
                label: "Name",
                icon: const Icon(Icons.person_4),
                controller: name,
                currentFocus: nameFocus,
                nextFocus: numberFocus,
              ),
              customTextField(
                context: context,
                label: "Mobile Number",
                icon: const Icon(Icons.phone_android),
                controller: number,
                currentFocus: numberFocus,
                nextFocus: emailFocus,
                isMobileNumber: true,
              ),
              customTextField(
                context: context,
                label: "Email",
                icon: const Icon(Icons.email),
                controller: email,
                currentFocus: emailFocus,
                nextFocus: passwordFocus,
                isEmail: true,
              ),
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
            ],
          ),
        ),
      ),
    );
  }
}
