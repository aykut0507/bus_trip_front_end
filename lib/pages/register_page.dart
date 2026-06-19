import 'package:demo_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_register_model.dart';
import '../models/user_type_model.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final AuthService _authService = AuthService();
  int? _selectedUserType;
  List<UserTypeModel> _userTypes = [];

  @override
  void initState() {
    super.initState(); // her zaman ilk satırda olmalı

    // Buraya başlangıç işlemleri yazılır
    getUserTypes();
  }

  Future<void> getUserTypes() async {
    //setState(() => _isLoading = true);

    try {
      final response = await _authService.getUserTypesForRegisterPage();
      setState(() {
        if (response['success'] == true) {
          final Map<String, dynamic> body = response;
          final List<dynamic> jsonList = body['data'];
          _userTypes = jsonList.map((json) => UserTypeModel.fromJson(json)).toList();
        }
      });
    } catch (e) {
      print('Hata: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedUserType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kullanıcı Tipi Seçiniz!')),
        );
        return;
      }
      setState(() => _isLoading = true);
      try {
        // API çağrısı

        final request = UserRegisterModel(email: _emailController.text, password: _passwordController.text, userType: _selectedUserType?.toInt() ?? 0);

        final response = await _authService.register(request);
        //final SharedPreferences prefs = await SharedPreferences.getInstance();
        //await prefs.setString('token', token);


        //await Future.delayed(const Duration(seconds: 2)); // simülasyon

        if (response['success'] == false) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: ${response['errorMessage']}')),
          );
          return;
        }

        // Başarılıysa yönlendir
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kullanıcı Kayıt İşlemi Başarılıdır.')),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToLoginPage() async {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [

                    /*AbsorbPointer(
                      absorbing: _isLoading,
                      child: CircularProgressIndicator(),
                    ),*/

                    if (_isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.3),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ),
                // Logo
                const FlutterLogo(size: 80),
                const SizedBox(height: 32),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'E-posta boş olamaz';
                    }
                    if (!value.contains('@')) {
                      return 'Geçerli bir e-posta girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Şifre
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Şifre boş olamaz';
                    }
                    if (value.length < 6) {
                      return 'Şifre en az 6 karakter olmalı';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                DropdownButton<int>(
                  value: _selectedUserType,
                  hint: Text('Kullanıcı Tipi Seçiniz'),
                  items: _userTypes.map((UserTypeModel item) {
                    return DropdownMenuItem<int>(
                      value: item.userTypeId,
                      child: Text(item.userTypeName),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedUserType = newValue;
                    });
                  }
                ),
                const SizedBox(height: 16),

                // Kayıt Ol Butonu
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Kayıt Ol', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 16),

                // Şifremi Unuttum
                TextButton(
                  onPressed: () {},
                  child: const Text('Şifremi Unuttum'),
                ),

                // Giriş Yap
                TextButton(
                  onPressed: _goToLoginPage,
                  child: const Text('Giriş Yap'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}