import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/colors.dart';

class ManageOrders extends StatelessWidget {
  const ManageOrders({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.superficieGris,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        title: const Text('Órdenes de Cocina', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('orders').orderBy('date', descending: true).snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, i) {
              var doc = snapshot.data!.docs[i];
              var data = doc.data() as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total: \$${data['total']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryCafe)),
                        _statusChip(data['status']),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('📍 Dirección: ${data['address']}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Text('💳 Pago: ${data['paymentMethod']}', style: const TextStyle(color: AppColors.textoGris)),
                    const SizedBox(height: 16),
                    const Text('Cambiar estado del pedido:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statusButton(doc.reference, 'Pendiente', Colors.orange),
                        _statusButton(doc.reference, 'En camino', Colors.blue),
                        _statusButton(doc.reference, 'Entregado', Colors.green),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color = Colors.orange;
    if (status == 'En camino') color = Colors.blue;
    if (status == 'Entregado') color = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _statusButton(DocumentReference ref, String status, Color color) {
    return InkWell(
      onTap: () => ref.update({'status': status}),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(border: Border.all(color: color.withOpacity(0.3)), borderRadius: BorderRadius.circular(10)),
        child: Icon(Icons.circle, color: color, size: 14),
      ),
    );
  }
}