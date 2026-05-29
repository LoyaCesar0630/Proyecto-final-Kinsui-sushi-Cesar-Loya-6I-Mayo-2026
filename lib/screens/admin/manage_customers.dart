import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/colors.dart';

class ManageCustomers extends StatelessWidget {
  const ManageCustomers({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.superficieGris,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        title: const Text('Base de Clientes', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, i) {
              var doc = snapshot.data!.docs[i];
              var data = doc.data() as Map<String, dynamic>;
              bool isAdmin = data['isAdmin'] ?? false;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.primaryCafe.withOpacity(0.1), child: const Icon(Icons.person, color: AppColors.primaryCafe)),
                  title: Text(data['name'] ?? 'Usuario', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(data['email'] ?? ''),
                  trailing: Switch(
                    activeColor: AppColors.primaryCafe,
                    value: isAdmin,
                    onChanged: (val) => doc.reference.update({'isAdmin': val}),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}