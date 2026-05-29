import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import 'manage_rolls.dart';
import 'manage_orders.dart';
import 'manage_customers.dart';
import '../intro_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.superficieGris,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        elevation: 0,
        title: const Text('Kinsui Admin Panel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: Column(
        children: [
          // Banner de bienvenida Admin
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: AppColors.primaryCafe,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Panel de Gestión', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Control total de Kinsui Express', style: TextStyle(color: Colors.white60, fontSize: 14)),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(20),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _adminButton(context, 'Catálogo', 'Gestionar Rollos', Icons.restaurant_menu, const ManageRolls()),
                _adminButton(context, 'Pedidos', 'Ver órdenes', Icons.delivery_dining, const ManageOrders()),
                _adminButton(context, 'Clientes', 'Roles y Accesos', Icons.people_alt_outlined, const ManageCustomers()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) async {
    await Provider.of<AuthProvider>(context, listen: false).logout();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const IntroScreen()), (route) => false);
  }

  Widget _adminButton(BuildContext context, String title, String sub, IconData icon, Widget? screen) {
    return GestureDetector(
      onTap: screen != null ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)) : null,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.primaryCafe.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppColors.primaryCafe, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentNegro)),
            Text(sub, style: const TextStyle(color: AppColors.textoGris, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}