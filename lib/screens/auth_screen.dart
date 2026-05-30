import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool _isLoginMode = true; // للتبديل بين تسجيل الدخول وإنشاء الحساب
  final Map<String, String> _authData = {'email': '', 'password': ''};
  bool _isLoading = false;
  final _passwordController = TextEditingController();

  // تحسين UX: متغيرات للتحكم بإظهار وإخفاء كلمات المرور
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // تصميم نافذة تنبيهية احترافية ومتناسقة مع الثيم الداكن
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent),
            SizedBox(width: 10),
            Text(
              'خطأ في العملية',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(message,
            style: const TextStyle(color: Colors.white70, fontSize: 15)),
        actions: [
          TextButton(
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFD4AF37)),
            child: const Text('حسناً',
                style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    // 🌟 تحسين تجربة المستخدم (UX): إكمال البريد الإلكتروني تلقائياً ومنع الفراغات الزائدة
    String finalEmail = _authData['email']!.trim();
    if (!finalEmail.contains('@')) {
      finalEmail = '$finalEmail@gmail.com';
    }

    try {
      if (_isLoginMode) {
        // تسجيل الدخول الحقيقي عبر الفايربيس
        await Provider.of<AuthProvider>(context, listen: false).login(
          finalEmail,
          _authData['password']!,
        );
      } else {
        // إنشاء حساب حقيقي جديد عبر الفايربيس
        await Provider.of<AuthProvider>(context, listen: false).signUp(
          finalEmail,
          _authData['password']!,
        );
      }
    } catch (error) {
      var errorMessage = 'فشلت عملية التحقق. يرجى المحاولة لاحقاً.';
      if (error.toString().contains('EMAIL_EXISTS')) {
        errorMessage = 'هذا البريد الإلكتروني مسجل بالفعل لدينا.';
      } else if (error.toString().contains('INVALID_EMAIL')) {
        errorMessage = 'صيغة البريد الإلكتروني غير صحيحة، تأكد منه.';
      } else if (error.toString().contains('WEAK_PASSWORD')) {
        errorMessage = 'كلمة المرور ضعيفة جداً! يجب أن تكون 6 أحرف أو أكثر.';
      } else if (error.toString().contains('EMAIL_NOT_FOUND') ||
          error.toString().contains('INVALID_PASSWORD')) {
        errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      }
      _showErrorDialog(errorMessage);
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // الرمادي الداكن الفخم الموحد
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // شعار المتجر الملكي
                  const Icon(Icons.blur_on,
                      size: 85, color: Color(0xFFD4AF37)), // أيقونة ذهبية
                  const SizedBox(height: 12),
                  const Text(
                    'MONA ADEL PERFUMES',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD4AF37), // ذهبي ملكي
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLoginMode
                        ? 'تسجيل الدخول للمتجر'
                        : 'إنشاء حساب ملكي جديد',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 40),

                  // ✉️ حقل البريد الإلكتروني (مرن ومحسن لـ UX)
                  TextFormField(
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType
                        .emailAddress, // تظهر لوحة مفاتيح تدعم الإيميل وزر @ تلقائياً
                    textInputAction: TextInputAction.next,
                    decoration: _buildInputDecoration(
                        'البريد الإلكتروني أو اسم المستخدم', Icons.email, null),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال البريد الإلكتروني أو اسم المستخدم';
                      }
                      return null;
                    },
                    onSaved: (value) => _authData['email'] = value!,
                  ),
                  const SizedBox(height: 20),

                  // 🔒 حقل كلمة المرور (مع ميزة العين 👁️)
                  TextFormField(
                    style: const TextStyle(color: Colors.white),
                    obscureText: _obscurePassword,
                    controller: _passwordController,
                    textInputAction: _isLoginMode
                        ? TextInputAction.done
                        : TextInputAction.next,
                    onFieldSubmitted: (_) => _isLoginMode ? _submit() : null,
                    decoration: _buildInputDecoration(
                      'كلمة المرور',
                      Icons.lock,
                      IconButton(
                        icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: const Color(0xFFD4AF37)),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      if (value.length < 6) {
                        return 'كلمة المرور يجب أن لا تقل عن 6 أحرف لحماية حسابك';
                      }
                      return null;
                    },
                    onSaved: (value) => _authData['password'] = value!,
                  ),
                  const SizedBox(height: 20),

                  // 🔄 حقل تأكيد كلمة المرور (يظهر فقط في حالة إنشاء الحساب مع ميزة العين)
                  if (!_isLoginMode) ...[
                    TextFormField(
                      style: const TextStyle(color: Colors.white),
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: _buildInputDecoration(
                        'تأكيد كلمة المرور',
                        Icons.lock_clock,
                        IconButton(
                          icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFFD4AF37)),
                          onPressed: () => setState(() =>
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword),
                        ),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'كلمات المرور غير متطابقة!';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 25),

                  // 🔘 زر الإرسال الرئيسي (ممتد ومريح للضغط)
                  _isLoading
                      ? const CircularProgressIndicator(
                          color: Color(0xFFD4AF37))
                      : SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFD4AF37), // لون ذهبي للزر
                              foregroundColor: const Color(0xFF0F172A),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 3,
                            ),
                            child: Text(
                              _isLoginMode
                                  ? 'تسجيل الدخول'
                                  : 'إنشاء الحساب الملكي',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5),
                            ),
                          ),
                        ),

                  const SizedBox(height: 15),

                  // 🔄 زر التحويل السلس بين الوضعين
                  TextButton(
                    onPressed: () {
                      _formKey.currentState!
                          .reset(); // تفريغ الحقول لراحة المستخدم عند التنقل
                      setState(() => _isLoginMode = !_isLoginMode);
                    },
                    child: Text(
                      _isLoginMode
                          ? 'ليس لديك حساب؟ سجل الآن'
                          : 'لديك حساب بالفعل؟ سجل دخولك',
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // دالة موحدة لبناء الحقول لضمان تناسق واحترافية التصميم والتأثيرات التفاعلية
  InputDecoration _buildInputDecoration(
      String label, IconData icon, Widget? suffix) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFFD4AF37)),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.black.withOpacity(0.15),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white24),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.redAccent),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }
}
