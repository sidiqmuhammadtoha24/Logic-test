import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Jangan lupa import ini
import 'package:onlytesting/views/home_view.dart';
import 'package:siqma_field/siqma_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isLoading = false;
  bool isHide = true;

  // --- HELPER SNACKBAR ---
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- LOGIC PERMISSION CHECK ---
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Cek apakah GPS aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar('Tolong aktifkan GPS/Lokasi Anda', Colors.red);
      return false;
    }

    // 2. Cek status permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnackBar(
          'Izin lokasi ditolak, absensi membutuhkan lokasi.',
          Colors.red,
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnackBar(
        'Izin lokasi diblokir permanen. Buka pengaturan HP untuk mengaktifkan.',
        Colors.red,
      );
      return false;
    }

    return true; // Izin aman
  }

  onLoadingEvent() async {
    // 1. Start Loading UI
    setState(() {
      isLoading = true;
    });

    // 2. CEK PERMISSION SEBELUM PINDAH HALAMAN
    // Jika izin gagal/ditolak, kita stop proses login disini
    bool hasPermission = await _handleLocationPermission();

    if (!hasPermission) {
      setState(() {
        isLoading = false; // Stop loading
      });
      return; // Jangan lanjut ke HomeView
    }

    // 3. Simulasi API Call (Delay)
    await Future.delayed(Duration(seconds: 2)); // Kurangi jadi 2s biar ga lama

    // 4. Stop Loading UI
    setState(() {
      isLoading = false;
    });

    // 5. Pindah halaman jika mounted
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeView()),
      );
    }
  }

  onHide() {
    setState(() {
      isHide = !isHide;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          // Tambahkan ini biar aman kalau keyboard muncul
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 80), // Sesuaikan height
              Row(
                children: [
                  Text(
                    "Masuk",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                  ),
                ],
              ),

              Row(
                children: [
                  Text(
                    "Selamat datang di absenku ",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: Color(0xff6B7280),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 30),

              SiqmaField(label: "Email", controller: emailController),
              SizedBox(height: 20),

              SiqmaField(
                label: "Password",
                obscureText: isHide,
                obscuringCharacter: "●",
                controller: passwordController,
                suffixIcon: GestureDetector(
                  onTap: () {
                    onHide();
                  },
                  child: Icon(
                    isHide ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                    color: Color(0xff6B7280),
                  ),
                ),
              ),
              SizedBox(height: 20),

              InkWell(
                borderRadius: BorderRadius.circular(12),
                // Disable tap jika sedang loading
                onTap: isLoading
                    ? null
                    : () async {
                        if (emailController.text.isNotEmpty &&
                            passwordController.text.isNotEmpty) {
                          await onLoadingEvent();
                        } else {
                          _showSnackBar(
                            "Email dan Password harus diisi",
                            Colors.orange,
                          );
                        }
                      },
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Center(
                    child: isLoading
                        ? CupertinoActivityIndicator()
                        : Text(
                            "Masuk",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xff6B7280),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
