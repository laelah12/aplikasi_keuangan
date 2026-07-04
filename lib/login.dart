import 'package:aplikasi_keuangan/db_helper.dart';
import 'package:aplikasi_keuangan/mainpage.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool isLogin = true;

  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _konfirmasi_password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              Image.asset('images/banner.jpg'),

              Text('Selamat Datang di Sistem Keuangan kost ku'),
              SizedBox(height: 70),
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  icon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 30),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.lock),
                ),
              ),
              if (isLogin == false) ...[
                SizedBox(height: 30),
                TextField(
                  controller: _konfirmasi_password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Ketik Ulang Password',
                    icon: Icon(Icons.lock),
                  ),
                ),
              ],
              SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  foregroundColor: Colors.white,
                ),
                child: Text(isLogin ? 'Login' : 'Registrasi'),
                onPressed: () async {
                  DbHelper _db = DbHelper();
                  if (isLogin) {
                    bool loginSukses = await _db.checkLogin(
                      _username.text,
                      _password.text,
                    );
                    if (loginSukses) {
                      final snackBar = SnackBar(
                        content: Text('Login Berhasil'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainPage(),
                        ),
                      );
                    } else {
                      final snackBar = SnackBar(
                        content: Text('Username atau Password salah'),
                        backgroundColor: Colors.redAccent,
                        duration: Duration(seconds: 2),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                  } else {
                    if (_password.text == _konfirmasi_password.text &&
                        _username.text.isNotEmpty) {
                      await _db.register(_username.text, _password.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registrasi Berhasil dan anda sudah bisa login',
                          ),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      setState(() {
                        isLogin = true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registrasi gagal pastikan data yang anda masukkan benar',
                          ),
                          backgroundColor: Colors.redAccent,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
              ),
              SizedBox(height: 30),
              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin
                      ? 'Belum punya akun? Silahkan registrasi'
                      : 'Sudah Punya akun? Silahkan login',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}