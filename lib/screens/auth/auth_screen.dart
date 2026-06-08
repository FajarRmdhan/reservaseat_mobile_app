import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import 'forgot_password_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.api,
    required this.onAuthenticated,
  });

  final ApiClient api;
  final void Function(String token, Map<String, dynamic> user) onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();
  final _registerConfirm = TextEditingController();
  final _apiBase = TextEditingController();

  bool _isRegister = false;
  bool _loading = false;

  // State untuk show/hide password
  bool _obscureLoginPass = true;
  bool _obscureRegPass = true;
  bool _obscureRegConfirm = true;

  @override
  void initState() {
    super.initState();
    _apiBase.text = widget.api.baseUrl;
  }

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _phone.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _registerConfirm.dispose();
    _apiBase.dispose();
    super.dispose();
  }

  // --- BACKEND JANGAN DIUBAH ---
  Future<void> _submit() async {
    setState(() {
      _loading = true;
      widget.api.baseUrl = _apiBase.text.trim();
    });

    try {
      final response = _isRegister
          ? await widget.api.post(
              '/register',
              body: {
                'name': _name.text.trim(),
                'phone': _phone.text.trim(),
                'email': _registerEmail.text.trim(),
                'password': _registerPassword.text,
                'password_confirmation': _registerConfirm.text,
              },
            )
          : await widget.api.post(
              '/login',
              body: {
                'email': _loginEmail.text.trim(), // di UI labelnya Username
                'password': _loginPassword.text,
              },
            );

      final data = response['data'] as Map<String, dynamic>;
      widget.onAuthenticated(
        data['token'].toString(),
        data['user'] as Map<String, dynamic>,
      );
    } catch (error) {
      if (!mounted) return;
      showError(context, error);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
  // -----------------------------

  // --- WARNA SESUAI GAMBAR ---
  final Color _darkGreen = const Color(0xFF2E402B);
  final Color _bgColor = const Color(0xFFF3EAE0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      // Jika punya gambar background pattern, bisa tambahkan Container + BoxDecoration di sini
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 24.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Judul
                Text(
                  'ReservaSeat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: _darkGreen,
                  ),
                ),
                const SizedBox(height: 40),

                // Form Login ATAU Register
                if (!_isRegister) _buildLoginView() else _buildRegisterView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= TAMPILAN LOGIN =================
  Widget _buildLoginView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('Email'),
        _buildTextField(controller: _loginEmail, hint: 'Masukkan Email'),
        const SizedBox(height: 20),

        _buildLabel('Password'),
        _buildTextField(
          controller: _loginPassword,
          hint: 'Masukkan password',
          isPassword: true,
          obscureText: _obscureLoginPass,
          onTogglePassword: () =>
              setState(() => _obscureLoginPass = !_obscureLoginPass),
        ),
        const SizedBox(height: 32),

        _buildSubmitButton('Sign in'),

        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ForgotPasswordScreen(api: widget.api),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.black87),
              child: const Text(
                'Lupa password?',
                style: TextStyle(fontWeight: FontWeight.normal),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isRegister = true),
              style: TextButton.styleFrom(foregroundColor: Colors.black87),
              child: const Text(
                'Belum punya akun?',
                style: TextStyle(fontWeight: FontWeight.normal),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ================= TAMPILAN REGISTER =================
  Widget _buildRegisterView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('Username'),
        _buildTextField(controller: _name, hint: 'Masukkan nama'),
        const SizedBox(height: 16),

        _buildLabel('Email'),
        _buildTextField(
          controller: _registerEmail,
          hint: 'Masukkan email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        _buildLabel('Nomor Telepon'),
        _buildTextField(
          controller: _phone,
          hint: 'Masukkan nomor telepon',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        // Kolom Password & Konfirmasi Sejajar (Row)
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Password'),
                  _buildTextField(
                    controller: _registerPassword,
                    hint: 'Password',
                    isPassword: true,
                    obscureText: _obscureRegPass,
                    onTogglePassword: () =>
                        setState(() => _obscureRegPass = !_obscureRegPass),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Konfirmasi Password'),
                  _buildTextField(
                    controller: _registerConfirm,
                    hint: 'Konfirmasi',
                    isPassword: true,
                    obscureText: _obscureRegConfirm,
                    onTogglePassword: () => setState(
                      () => _obscureRegConfirm = !_obscureRegConfirm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),

        _buildSubmitButton(
          'Sign in',
        ), // Mengikuti text di gambar (walaupun ini register)

        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Sudah punya akun? ',
              style: TextStyle(color: Colors.black87),
            ),
            GestureDetector(
              onTap: () => setState(() => _isRegister = false),
              child: const Text(
                'Sign in',
                style: TextStyle(
                  color: Color(0xFF6A7A54),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ================= WIDGET HELPER =================
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black54,
                ),
                onPressed: onTogglePassword,
              )
            : null,
      ),
    );
  }

  Widget _buildSubmitButton(String text) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
