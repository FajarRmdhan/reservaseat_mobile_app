import 'package:flutter/material.dart';
import '../../core/api_client.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.api});
  final ApiClient api;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePass = true;

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final passwordConfirm = _passwordConfirmController.text;

    if (email.isEmpty || password.isEmpty || passwordConfirm.isEmpty) {
      _toast('Harap isi semua bidang');
      return;
    }
    if (password != passwordConfirm) {
      _toast('Konfirmasi password tidak cocok');
      return;
    }
    if (password.length < 8) {
      _toast('Password minimal 8 karakter');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await widget.api.post(
        '/forgot-password',
        body: {
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirm,
        },
      );
      if (res['success'] == true) {
        _toast('Password berhasil direset, silakan login');
        if (mounted) Navigator.of(context).pop();
      } else {
        _toast(res['message'] ?? 'Gagal reset password');
      }
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EAE0), // Match AuthScreen _bgColor
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF2E402B),
        ), // Match AuthScreen _darkGreen
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.lock_reset_rounded,
                size: 72,
                color: Color(0xFF2E402B),
              ),
              const SizedBox(height: 24),
              const Text(
                'Lupa Password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2E402B),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Masukkan email terdaftar dan password baru Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
              const SizedBox(height: 48),
              _buildLabel('Email'),
              _buildTextField(
                controller: _emailController,
                hint: 'Masukkan email',
              ),
              const SizedBox(height: 20),
              _buildLabel('Password Baru'),
              _buildTextField(
                controller: _passwordController,
                hint: 'Minimal 8 karakter',
                isPassword: true,
                obscureText: _obscurePass,
                onTogglePassword: () =>
                    setState(() => _obscurePass = !_obscurePass),
              ),
              const SizedBox(height: 20),
              _buildLabel('Konfirmasi Password'),
              _buildTextField(
                controller: _passwordConfirmController,
                hint: 'Ketik ulang password',
                isPassword: true,
                obscureText: _obscurePass,
                onTogglePassword: () =>
                    setState(() => _obscurePass = !_obscurePass),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E402B), // Match _darkGreen
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Reset Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF2E402B),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E402B), width: 1.5),
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.black45,
                ),
                onPressed: onTogglePassword,
              )
            : null,
      ),
    );
  }
}
