import 'package:bloc_examples/auth/bloc/auth_bloc.dart';
import 'package:bloc_examples/auth/bloc/auth_event.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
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
  Widget build(BuildContext context) {
    return AuroraScaffold(
      bottomNavigationBar: BottomAppBar(
        child: BlocConsumer<AuthBloc, AuthState>(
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
                context.read<AuthBloc>().add(
                  AuthLoginRequested(email.text, password.text),
                );
              },
            );
          },
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16),
        physics: BouncingScrollPhysics(),
        child: Form(
          key: _loginKey,
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              customTextField(
                context: context,
                label: "Email",
                icon: Icon(Icons.email),
                controller: email,
                currentFocus: emailFocus,
                nextFocus: passwordFocus,
              ),
              customTextField(
                context: context,
                label: "Password",
                icon: Icon(Icons.password),
                controller: password,
                currentFocus: passwordFocus,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
