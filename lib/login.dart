import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'helpers/auth_background.dart';

class LoginScreen extends StatelessWidget {
  static const routeName = '/login';

  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                        children: [
                          const TextSpan(
                              text: 'Login ',
                              style: TextStyle(color: Colors.red)),
                          TextSpan(
                              text: 'To Your Account',
                              style:
                              TextStyle(color: colorScheme.onSurface)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.only(
                          right:
                          MediaQuery.of(context).size.width * 0.29),
                      child: Text(
                        'Enter given detail to login to your account',
                        style: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 70),
                    Text('Phone number',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: authProvider.emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: colorScheme.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Example23@gmail.com',
                        hintStyle: TextStyle(
                            color:
                            colorScheme.onSurface.withOpacity(0.5)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: colorScheme.outline),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Password',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: authProvider.passwordController,
                      obscureText: authProvider.obscurePassword,
                      style: TextStyle(color: colorScheme.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(
                            color:
                            colorScheme.onSurface.withOpacity(0.5)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: colorScheme.outline),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        suffixIcon: IconButton(
                          icon: Icon(
                              authProvider.obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: colorScheme.onSurface),
                          onPressed:
                          authProvider.togglePasswordVisibility,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: Text('Forgot Password?',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                                decoration: TextDecoration.underline)),
                      ),
                    ),
                    const SizedBox(height: 33),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: authProvider.isLoading
                            ? null
                            : () async {
                          final email = authProvider
                              .emailController.text
                              .trim();
                          final password =
                              authProvider.passwordController.text;

                          if (email.isEmpty) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                content: Text(
                                    "Email is required")));
                            return;
                          }
                          if (!email.contains("@") ||
                              !email.contains(".")) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                content: Text(
                                    "Enter a valid email")));
                            return;
                          }
                          if (password.isEmpty) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                content: Text(
                                    "Password is required")));
                            return;
                          }
                          if (password.length < 6) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                content: Text(
                                    "Password must be at least 6 characters")));
                            return;
                          }
                          await authProvider.login(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCF3232),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: authProvider.isLoading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                            : const Text('Login',
                            style: TextStyle(
                                color: Colors.white, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 55),
                    Center(
                        child: Text("OR",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface))),
                    const SizedBox(height: 43),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed:
                        authProvider.isLoading ? null : () {},
                        icon: Image.network(
                            'https://www.google.com/favicon.ico',
                            width: 24,
                            height: 24),
                        label: Text('Continue with google',
                            style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurface
                                    .withOpacity(0.6))),
                        style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(8))),
                      ),
                    ),
                    const SizedBox(height: 85),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 13),
                          children: [
                            TextSpan(
                                text: "Don't have an account? ",
                                style: TextStyle(
                                    color: colorScheme.onSurface
                                        .withOpacity(0.6))),
                            TextSpan(
                              text: "Create Account",
                              style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () =>
                                    Navigator.pushReplacementNamed(
                                        context, '/create'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}