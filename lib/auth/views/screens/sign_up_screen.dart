import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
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
  Widget build(BuildContext context) {
    return AuroraScaffold(
      bottomNavigationBar: BottomAppBar(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.authenticated) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            } else if (state.error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error ?? "")));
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Password miss-match")),
                    );
                  }
                }
              },
            );
          },
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16),
        physics: BouncingScrollPhysics(),
        child: Form(
          key: _signUpKey,
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              customTextField(
                context: context,
                label: "Name",
                icon: Icon(Icons.person_4),
                controller: name,
                currentFocus: nameFocus,
                nextFocus: numberFocus,
              ),
              customTextField(
                context: context,
                label: "Mobile Number",
                icon: Icon(Icons.phone_android),
                controller: number,
                currentFocus: numberFocus,
                nextFocus: emailFocus,
                isMobileNumber: true,
              ),
              customTextField(
                context: context,
                label: "Email",
                icon: Icon(Icons.email),
                controller: email,
                currentFocus: emailFocus,
                nextFocus: passwordFocus,
                isEmail: true,
              ),
              customTextField(
                context: context,
                label: "Password",
                icon: Icon(Icons.password),
                controller: password,
                currentFocus: passwordFocus,
                nextFocus: confirmPasswordFocus,
              ),
              customTextField(
                context: context,
                label: "Conform Password",
                icon: Icon(Icons.password_sharp),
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
