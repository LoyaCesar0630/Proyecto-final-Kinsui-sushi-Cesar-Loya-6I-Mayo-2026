import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/colors.dart';
import '../widgets/logo_widget.dart';
import 'home_screen.dart';
import 'admin/admin_dashboard.dart';

class AuthScreen extends StatefulWidget {
  final bool isLogin;
  const AuthScreen({super.key, required this.isLogin});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool success;
    
    if (widget.isLogin) {
      success = await auth.login(_emailCtrl.text, _passCtrl.text);
    } else {
      success = await auth.register(_nameCtrl.text, _emailCtrl.text, _passCtrl.text, _phoneCtrl.text);
    }

    if (mounted) {
      if (success) {
        if (auth.currentUser!.isAdmin) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AdminDashboard()), (route) => false);
        } else {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false);
        }
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Verifica tus credenciales'), backgroundColor: Colors.redAccent)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondoBlanco,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: AppColors.accentNegro)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: KinsuiLogo(size: 80)),
            const SizedBox(height: 30),
            Text(
              widget.isLogin ? 'Bienvenido de\nvuelta' : 'Crea tu cuenta\nKinsui',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.accentNegro, height: 1.1),
            ),
            const SizedBox(height: 10),
            Text(
              widget.isLogin ? 'Ingresa tus datos para continuar' : 'Únete a la mejor experiencia de sushi',
              style: const TextStyle(color: AppColors.textoGris, fontSize: 16),
            ),
            const SizedBox(height: 40),
            
            if (!widget.isLogin) ...[
              _buildTextField(_nameCtrl, 'Nombre completo', Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(_phoneCtrl, 'Teléfono', Icons.phone_android_outlined, keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
            ],
            _buildTextField(_emailCtrl, 'Correo electrónico', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            _buildTextField(_passCtrl, 'Contraseña', Icons.lock_outline, isPassword: true),
            
            const SizedBox(height: 40),
            
            _isLoading 
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryCafe))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCafe,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: _submit,
                  child: Text(
                    widget.isLogin ? 'Entrar ahora' : 'Completar registro',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.superficieGris,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: ctrl,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.textoGris, fontSize: 14),
          prefixIcon: Icon(icon, color: AppColors.primaryCafe, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}