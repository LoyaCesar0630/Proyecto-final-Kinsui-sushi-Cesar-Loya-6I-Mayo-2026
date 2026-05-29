import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import '../theme/colors.dart';
import 'intro_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _favCtrl = TextEditingController();
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    
    if (!_isEditing) {
      _nameCtrl.text = auth.currentUser?.name ?? "";
      _phoneCtrl.text = auth.currentUser?.phone ?? "";
      _favCtrl.text = auth.currentUser?.favoriteRoll ?? "";
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        title: const Text('Mi Cuenta Kinsui', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta de información extendida del usuario
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
              ),
              child: Column(
                children: [
                  TextField(controller: _nameCtrl, enabled: _isEditing, decoration: const InputDecoration(labelText: 'Nombre Completo', icon: Icon(Icons.person, color: AppColors.primaryCafe))),
                  TextField(controller: _phoneCtrl, enabled: _isEditing, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono de Contacto', icon: Icon(Icons.phone, color: AppColors.primaryCafe))),
                  TextField(controller: _favCtrl, enabled: _isEditing, decoration: const InputDecoration(labelText: 'Rollo Favorito', icon: Icon(Icons.star, color: AppColors.primaryCafe))),
                  const SizedBox(height: 8),
                  ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.email, color: AppColors.textoGris), title: const Text('Email corporativo/personal', style: TextStyle(fontSize: 12, color: AppColors.textoGris)), subtitle: Text(auth.currentUser?.email ?? '', style: const TextStyle(fontSize: 15, color: AppColors.accentNegro))),
                  if (_isEditing) ...[
                    const SizedBox(height: 15),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryCafe, minimumSize: const Size(double.infinity, 45)),
                      onPressed: () async {
                        await auth.updateProfile(_nameCtrl.text, _phoneCtrl.text, _favCtrl.text);
                        setState(() => _isEditing = false);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Información resguardada con éxito')));
                      },
                      child: const Text('Guardar Datos', style: TextStyle(color: Colors.white)),
                    ),
                  ]
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            const Text('Mis Pedidos Recientes 🍣', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentNegro)),
            const SizedBox(height: 10),

            // Historial de pedidos dinámico de Firebase
            StreamBuilder(
              stream: FirebaseFirestore.instance.collection('orders').where('userId', isEqualTo: auth.currentUser?.uid).snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.primaryCafe));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(20.0), child: Center(child: Text('Aún no has hecho pedidos.', style: TextStyle(color: AppColors.textoGris))));
                
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, i) {
                    var order = snapshot.data!.docs[i].data() as Map<String, dynamic>;
                    String status = order['status'] ?? 'Pendiente';
                    
                    Color statusColor = Colors.orange;
                    if (status == 'En camino') statusColor = Colors.blue;
                    if (status == 'Entregado') statusColor = Colors.green;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Total: \$${order['total']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryCafe)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                                  child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                )
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Dirección: ${order['address']}', style: const TextStyle(fontSize: 13, color: AppColors.accentNegro)),
                            Text('Pago: ${order['paymentMethod']}', style: const TextStyle(fontSize: 12, color: AppColors.textoGris)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentNegro, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                await auth.logout();
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const IntroScreen()), (route) => false);
              },
              child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}