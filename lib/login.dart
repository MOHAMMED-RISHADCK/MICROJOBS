import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:microjobs/dashboard.dart';
import 'package:microjobs/guest.dart';
import 'package:microjobs/reg.dart';
import 'package:shared_preferences/shared_preferences.dart';



// ✅ Global variable for login ID (you can import this in other files)
int? loginid;

class LoginPg extends StatefulWidget {
  const LoginPg({super.key});

  @override
  State<LoginPg> createState() => _LoginPgState();
}

class _LoginPgState extends State<LoginPg> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool visible = true;

  // 🧠 LOGIN FUNCTION
   Future<void> _login() async {
  
    
  if (!formKey.currentState!.validate()) return;

  try {
    var dio = Dio();
    String url = '$baseurl/LoginPage/';

    Response response = await dio.post(url, data: {
      'username': email.text.trim(),
      'password': password.text.trim(),
    });

    print(response.data);

    if (response.statusCode == 200 || response.statusCode == 201) {
      var data = response.data;
      loginid = data['login_id'];
      String username = data['username'] ?? email.text.trim();
      String userEmail = data['email'] ?? '';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('login_id', loginid ?? 0);
      await prefs.setString('username', username);
      await prefs.setString('email', userEmail);

      // ✅ Add this line — tells splash screen user is logged in
      await prefs.setBool('logged_in', true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ModernHomePage(
           
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${response.statusMessage}')),
      );
    }
  } on DioException catch (e) {
    String message = 'Login failed';
    if (e.response != null && e.response?.data != null) {
      message = e.response?.data.toString() ?? message;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}

  // 👤 GUEST LOGIN FUNCTION
  void _guestLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Guest()),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guest login activated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4A148C),
              Color(0xFF7B1FA2),
              Color(0xFFE91E63),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    Image.network(
                      'https://cdn-icons-png.flaticon.com/512/7556/7556944.png',
                      height: 170,
                    ),
                    const SizedBox(height: 35),
                    const Text(
                      "Welcome to MICROJOBS",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Find work. Hire talent. Grow together.",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 50),

                    // ✉ Email Field
                    TextFormField(
                      controller: email,
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter your email' : null,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Email",
                        labelStyle: const TextStyle(color: Colors.white70),
                        prefixIcon:
                            const Icon(Icons.mail_outline, color: Colors.white),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.15),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // 🔒 Password Field
                    TextFormField(
                      controller: password,
                      obscureText: visible,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        } else if (value.length < 8) {
                          return 'Password must be at least 8 characters';
                        }
                        return null;
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Password",
                        labelStyle: const TextStyle(color: Colors.white70),
                        prefixIcon:
                            const Icon(Icons.lock_outline, color: Colors.white),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => visible = !visible),
                          icon: Icon(
                            visible
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.white70,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.15),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // 🔹 Login Button
                    ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6A1B9A),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Login",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // 👤 Guest Login
                    OutlinedButton.icon(
                      onPressed: _guestLogin,
                      icon: const Icon(Icons.person_outline,
                          color: Colors.white),
                      label: const Text(
                        "Continue as Guest",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        side: const BorderSide(color: Colors.white70),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 50),

                    // 📝 Register Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account?",
                          style: TextStyle(color: Colors.white70),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const regipage()),
                            );
                          },
                          child: const Text(
                            "Register Now",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
