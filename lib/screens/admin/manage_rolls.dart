import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/colors.dart';

class ManageRolls extends StatelessWidget {
  const ManageRolls({super.key});

  void _showRollForm(BuildContext context, {String? docId, Map<String, dynamic>? currentData}) {
    final nameCtrl = TextEditingController(text: currentData?['name']);
    final priceCtrl = TextEditingController(text: currentData?['price']?.toString());
    final urlCtrl = TextEditingController(text: currentData?['imageUrl']);
    final categoryCtrl = TextEditingController(text: currentData?['category'] ?? 'Tradicionales');
    // Convertimos la lista de ingredientes a un texto separado por comas para editarlo fácilmente
    final ingredientsCtrl = TextEditingController(
      text: currentData?['ingredients'] != null 
          ? (currentData!['ingredients'] as List).join(', ') 
          : 'Arroz, Alga, Salmón'
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fondoBlanco,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, 
          left: 24, 
          right: 24, 
          top: 24
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                docId == null ? 'Nuevo Rollo' : 'Editar Rollo',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accentNegro),
              ),
              const SizedBox(height: 20),
              _buildAdminInputField(nameCtrl, 'Nombre del Rollo', Icons.restaurant_menu),
              const SizedBox(height: 12),
              _buildAdminInputField(priceCtrl, 'Precio', Icons.attach_money, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildAdminInputField(urlCtrl, 'URL de la Imagen', Icons.link),
              const SizedBox(height: 12),
              _buildAdminInputField(categoryCtrl, 'Categoría (Ej: Especiales, Tempura)', Icons.folder_open),
              const SizedBox(height: 12),
              _buildAdminInputField(ingredientsCtrl, 'Ingredientes (separados por comas)', Icons.list),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCafe,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: () async {
                  if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;

                  // Procesamos el string de ingredientes de vuelta a una List<String>
                  List<String> ingredientsList = ingredientsCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();

                  final data = {
                    'name': nameCtrl.text,
                    'price': double.tryParse(priceCtrl.text) ?? 0.0,
                    'imageUrl': urlCtrl.text,
                    'category': categoryCtrl.text.isEmpty ? 'Tradicionales' : categoryCtrl.text,
                    'ingredients': ingredientsList,
                    'salesCount': currentData?['salesCount'] ?? 0,
                    'description': currentData?['description'] ?? 'Delicioso rollo preparado al momento.',
                  };

                  if (docId == null) {
                    await FirebaseFirestore.instance.collection('products').add(data);
                  } else {
                    await FirebaseFirestore.instance.collection('products').doc(docId).update(data);
                  }

                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Guardar Producto', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminInputField(TextEditingController ctrl, String label, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.superficieGris,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.textoGris, fontSize: 14),
          prefixIcon: Icon(icon, color: AppColors.primaryCafe, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.superficieGris,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        elevation: 0,
        title: const Text('Gestión de Catálogo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentNegro,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showRollForm(context),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryCafe));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay rollos registrados en Kinsui.', style: TextStyle(color: AppColors.textoGris)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, i) {
              var doc = snapshot.data!.docs[i];
              var data = doc.data() as Map<String, dynamic>;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      color: AppColors.superficieGris,
                      child: Image.network(
                        data['imageUrl'] ?? '',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          width: 60,
                          height: 60,
                          child: Icon(Icons.broken_image, color: AppColors.textoGris),
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    data['name'] ?? 'Sin nombre', 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentNegro),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '\$${data['price']} • ${data['category'] ?? 'Tradicionales'}', 
                      style: const TextStyle(color: AppColors.primaryCafe, fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                        onPressed: () => _showRollForm(context, docId: doc.id, currentData: data),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        onPressed: () {
                          // Diálogo rápido de confirmación de borrado estético
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('¿Eliminar rollo?'),
                              content: Text('Esta acción quitará "${data['name']}" del menú permanentemente.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar', style: TextStyle(color: AppColors.textoGris))),
                                TextButton(
                                  onPressed: () {
                                    doc.reference.delete();
                                    Navigator.pop(ctx);
                                  }, 
                                  child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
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