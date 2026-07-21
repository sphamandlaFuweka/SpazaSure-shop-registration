import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:routemaster/routemaster.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final cellNoController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    cellNoController.dispose();
    addressController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).authStore(
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          cellNo: cellNoController.text.trim(),
          address: addressController.text.trim(),
          password: passwordController.text,
          context: context,
        );
  }

  InputDecoration _buildInputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: const Color(0xFFF0F0F0),
      contentPadding: const EdgeInsets.all(18),
      suffixIcon: Icon(icon, color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 50.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Column(
                  children: [
                    Text(
                      "Sign up",
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 26),
                    ),
                    Center(
                      child: Text(
                        "Create your account",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      // Full Name
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: fullNameController,
                          textInputAction: TextInputAction.next,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.grey),
                          decoration: _buildInputDecoration('Full Name', Icons.person_2_rounded),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Full name is required';
                            if (v.trim().length < 2) return 'Name is too short';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Email
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: emailController,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.grey),
                          decoration: _buildInputDecoration('Email Address', Icons.email_rounded),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                            if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email address';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Cell Number
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: cellNoController,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.phone,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.grey),
                          decoration: _buildInputDecoration('Cell Number', Icons.phone_android_rounded),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Cell number is required';
                            final digits = v.replaceAll(RegExp(r'\D'), '');
                            if (digits.length < 10) return 'Enter a valid phone number';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Address
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: addressController,
                          textInputAction: TextInputAction.next,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.grey),
                          decoration: _buildInputDecoration('Address', Icons.add_location_rounded),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Address is required';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Password
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: passwordController,
                          textInputAction: TextInputAction.done,
                          obscureText: _obscurePassword,
                          onFieldSubmitted: (_) => _submit(),
                          maxLines: 1,
                          style: const TextStyle(color: Colors.grey),
                          decoration: _buildInputDecoration('Password', Icons.lock_outline_rounded).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Password is required';
                            if (v.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "Register",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(child: Text("or")),
                const SizedBox(height: 5),
                Center(
                  child: GestureDetector(
                    onTap: () => Routemaster.of(context).push('/login'),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 14),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Already have an account?",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Sign in here",
                            style: TextStyle(
                              color: Color.fromARGB(255, 34, 190, 81),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
