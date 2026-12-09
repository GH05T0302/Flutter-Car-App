import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:ggt_assignment/features/auth/sign_up_screen.dart';
import 'package:ggt_assignment/core/widgets/container_widget.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/custom_text_style.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isSigning = false;
  final AuthService _auth = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Supabase restores the saved session itself; skip login if one exists.
    if (db.auth.currentSession != null) {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => Navigator.pushReplacementNamed(context, "/Dashboard"));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = getCustomTextStyle(context);
    final buttonTextStyle = TextStyle(color: Theme.of(context).colorScheme.onPrimary);
    final buttonBackgroundColor = Theme.of(context).colorScheme.primary;
    final linkTextStyle = TextStyle(color: Theme.of(context).colorScheme.primary);
    final titleTextStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.onSurface);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Login"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Login",
                style: titleTextStyle,
              ),
              const SizedBox(
                height: 30,
              ),
              FormContainerWidget(
                controller: _emailController,
                hintText: "Email",
                isPasswordField: false,
              ),
              const SizedBox(
                height: 10,
              ),
              FormContainerWidget(
                controller: _passwordController,
                hintText: "Password",
                isPasswordField: true,
              ),
              const SizedBox(
                height: 10,
              ),
              const SizedBox(
                height: 10,
              ),
              GestureDetector(
                onTap: () {
                  _signIn();
                },
                child: Container(
                  width: double.infinity,
                  height: 45,
                  decoration: BoxDecoration(
                    color: buttonBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: _isSigning
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            "Login",
                            style: buttonTextStyle,
                          ),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              TextButton(
                onPressed: _showForgotPasswordDialog,
                child: Text(
                  "Forgot Password?",
                  style: linkTextStyle,
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?", style: textStyle),
                  const SizedBox(
                    width: 5,
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignUpPage(),
                        ),
                        (route) => false,
                      );
                    },
                    child: Text(
                      "Sign Up",
                      style: linkTextStyle.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _signIn({bool shouldShowLoading = true}) async {
    if (shouldShowLoading) {
      setState(() {
        _isSigning = true;
      });
    }

    String email = _emailController.text;
    String password = _passwordController.text;

    User? user = await _auth.signInWithEmailAndPassword(email, password);

    if (shouldShowLoading) {
      setState(() {
        _isSigning = false;
      });
    }

    if (user != null) {
      showToast(message: "User is successfully signed in");
      Navigator.pushNamed(context, "/Dashboard");
    } else {
      showToast(message: "Some error occurred");
    }
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController emailController = TextEditingController();
        return AlertDialog(
          title: Text("Forgot Password"),
          content: TextField(
            controller: emailController,
            decoration: InputDecoration(hintText: "Enter your email"),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (emailController.text.isNotEmpty) {
                  await _auth.sendPasswordResetEmail(emailController.text);
                  Navigator.of(context).pop();
                } else {
                  showToast(message: "Please enter an email address.");
                }
              },
              child: Text("Send"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
          ],
        );
      },
    );
  }
}
