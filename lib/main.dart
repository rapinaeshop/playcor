import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math'; 
import 'package:flutter/foundation.dart' show kIsWeb;

String generatedOTP = ""; 

void main() => runApp(
      DevicePreview(
        enabled: true,
        builder: (context) => const PlayCordApp(),
      ),
    );

class PlayCordApp extends StatelessWidget {
  const PlayCordApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      useInheritedMediaQuery: true,
      locale: const Locale('en'),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F10),
      ),
      home: const LoginScreen(),
    );
  }
}

// --- 1. شاشة تسجيل الدخول ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isAccepted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildAuroraBackground(_controller),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  _buildAnimatedLogo(_controller),
                  const SizedBox(height: 40),
                  _buildGlassField("Email or Username"),
                  const SizedBox(height: 15),
                  _buildGlassField("Password", isPass: true),
                  _buildTermsCheckbox("I accept the Privacy terms", _isAccepted, (val) => setState(() => _isAccepted = val!)),
                  const SizedBox(height: 20),
                  _buildButton("Login", Colors.white, Colors.black, () {
                    if (_isAccepted) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainAppScreen()));
                    } else {
                      _showSnack("Please accept terms first!");
                    }
                  }),
                  const SizedBox(height: 15),
                  _buildButton("Create New Account", Colors.transparent, Colors.white, () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpScreen()));
                  }, isOutlined: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _showSnack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}

// --- 2. شاشة التسجيل (المحدثة بالنص الجذاب) ---
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();
  late AnimationController _textAnimController;
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isAccepted = false;

  @override
  void initState() {
    super.initState();
    _textAnimController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _textAnimController.dispose();
    super.dispose();
  }

  void _validateAndSubmit() {
    if (!_isAccepted) { _showSnack("Please accept terms first!"); return; }
    final user = _userController.text;
    if (user != user.toLowerCase() || !RegExp(r'(.*[0-9].*){2,}').hasMatch(user)) {
      _showSnack("Username: lowercase + 2 numbers!"); return;
    }
    if (_passController.text != _confirmPassController.text) {
      _showSnack("Passwords mismatch!"); return;
    }

    generatedOTP = (Random().nextInt(9000) + 1000).toString();
    debugPrint("******************************************");
    debugPrint("PLAYCORD CODE: $generatedOTP");
    debugPrint("******************************************");

    Navigator.push(context, MaterialPageRoute(builder: (context) => VerificationScreen(email: _emailController.text)));
  }

  void _showSnack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildStaticAurora(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  // تأثير Sign Up الجديد والمحترف
                  AnimatedBuilder(
                    animation: _textAnimController,
                    builder: (context, child) {
                      return Text(
                        "Sign Up",
                        style: TextStyle(
                          fontSize: 55,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          letterSpacing: -2,
                          foreground: Paint()
                            ..shader = LinearGradient(
                              colors: const [Color(0xFF8FFFE1), Color(0xFFD69DFF), Colors.white],
                              stops: [_textAnimController.value - 0.2, _textAnimController.value, _textAnimController.value + 0.2],
                            ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                          shadows: [
                            Shadow(color: const Color(0xFF8FFFE1).withOpacity(0.8), blurRadius: 20 * _textAnimController.value),
                            Shadow(color: const Color(0xFFD69DFF).withOpacity(0.8), blurRadius: 10 * (1 - _textAnimController.value)),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  _buildProfilePicker(),
                  const SizedBox(height: 30),
                  _buildGlassField("Username (e.g. user12)", controller: _userController),
                  const SizedBox(height: 12),
                  _buildGlassField("Email Address", controller: _emailController),
                  const SizedBox(height: 12),
                  _buildGlassField("Password", isPass: true, controller: _passController),
                  const SizedBox(height: 12),
                  _buildGlassField("Confirm Password", isPass: true, controller: _confirmPassController),
                  _buildTermsCheckbox("I agree to terms and conditions", _isAccepted, (val) => setState(() => _isAccepted = val!)),
                  const SizedBox(height: 30),
                  _buildButton("Send Code", Colors.white, Colors.black, _validateAndSubmit),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePicker() {
    return GestureDetector(
      onTap: () async {
        final img = await _picker.pickImage(source: ImageSource.gallery);
        if (img != null) setState(() => _imageFile = img);
      },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.white.withOpacity(0.1), blurRadius: 20, spreadRadius: 5)],
        ),
        child: CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white12,
          backgroundImage: _imageFile != null ? (kIsWeb ? NetworkImage(_imageFile!.path) : FileImage(File(_imageFile!.path)) as ImageProvider) : null,
          child: _imageFile == null ? const Icon(Icons.add_photo_alternate_outlined, size: 35, color: Colors.white70) : null,
        ),
      ),
    );
  }
}

// --- 3. شاشة التحقق ---
class VerificationScreen extends StatelessWidget {
  final String email;
  final TextEditingController _otpInput = TextEditingController();
  VerificationScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Check VS Code Debug Console for code", textAlign: TextAlign.center),
              const SizedBox(height: 30),
              _buildGlassField("Enter 4-digit code", controller: _otpInput),
              const SizedBox(height: 25),
              _buildButton("Verify & Enter", Colors.white, Colors.black, () {
                if (_otpInput.text == generatedOTP) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainAppScreen()));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid Code!")));
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class MainAppScreen extends StatelessWidget {
  const MainAppScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF313338),
      body: Center(child: Text("Main App Area", style: TextStyle(fontSize: 20))),
    );
  }
}

// --- المساعدات والجماليات ---
Widget _buildTermsCheckbox(String label, bool value, Function(bool?) onChanged) => CheckboxListTile(title: Text(label, style: const TextStyle(fontSize: 12)), value: value, onChanged: onChanged, controlAffinity: ListTileControlAffinity.leading, activeColor: const Color(0xFF8FFFE1), contentPadding: EdgeInsets.zero);
Widget _buildStaticAurora() => Container(decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, 0.7), radius: 1.5, colors: [Color(0xFF8FFFE1), Color(0xFFD69DFF), Color(0xFF0F0F10)])));
Widget _buildAuroraBackground(AnimationController c) => AnimatedBuilder(animation: c, builder: (context, child) => Container(decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(0, 0.5 + (0.2 * c.value)), radius: 1.5, colors: const [Color(0xFF8FFFE1), Color(0xFFD69DFF), Color(0xFF0F0F10)]))));
Widget _buildAnimatedLogo(AnimationController c) => AnimatedBuilder(animation: c, builder: (context, child) => Text("P", style: TextStyle(fontSize: 80, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(color: const Color(0xFF8FFFE1), blurRadius: 25 * c.value)])));

Widget _buildGlassField(String hint, {bool isPass = false, TextEditingController? controller}) => TextField(
  controller: controller, 
  obscureText: isPass, 
  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold), 
  decoration: InputDecoration(
    hintText: hint, 
    hintStyle: const TextStyle(color: Colors.black45),
    filled: true, 
    fillColor: Colors.white.withOpacity(0.6), 
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
  )
);

Widget _buildButton(String text, Color bg, Color txt, VoidCallback press, {bool isOutlined = false}) {
  return SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      onPressed: press,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: txt,
        side: isOutlined ? const BorderSide(color: Colors.white, width: 1.5) : BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    ),
  );
}