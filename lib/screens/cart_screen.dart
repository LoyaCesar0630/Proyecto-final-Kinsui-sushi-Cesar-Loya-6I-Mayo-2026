import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/colors.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _addressCtrl = TextEditingController();
  String _paymentMethod = "Efectivo";

  void _processPayment(CartProvider cart, String userId) async {
    if (_addressCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa la dirección de entrega')));
      return;
    }

    await FirebaseFirestore.instance.collection('orders').add({
      'userId': userId,
      'items': cart.items.map((i) => {
        'name': i.productName,
        'quantity': i.quantity,
        'complements': {'palillos': i.palillos, 'tenedor': i.tenedor, 'servilletas': i.servilletas, 'wasabi': i.wasabi, 'jengibre': i.jengibre}
      }).toList(),
      'total': cart.totalAmount,
      'address': _addressCtrl.text,
      'paymentMethod': _paymentMethod,
      'status': 'Pendiente',
      'date': Timestamp.now(),
    });

    cart.clearCart();

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: AppColors.fondoBlanco,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(32),
        height: 320,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 36, backgroundColor: Colors.green, child: Icon(Icons.check, size: 40, color: Colors.white)),
            const SizedBox(height: 20),
            const Text('¡Pedido Completado!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.accentNegro)),
            const SizedBox(height: 8),
            const Text('Tu repartidor de Kinsui llega en 20 minutos.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textoGris, fontSize: 15)),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryCafe, minimumSize: const Size(160, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text('Excelente', style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.fondoBlanco,
      appBar: AppBar(
        backgroundColor: AppColors.fondoBlanco, 
        elevation: 0, 
        title: const Text('Mi Orden', style: TextStyle(color: AppColors.accentNegro, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.accentNegro),
      ),
      body: cart.items.isEmpty
          ? const Center(child: Text('No has agregado rollos a tu carrito', style: TextStyle(color: AppColors.textoGris)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (ctx, i) {
                      final item = cart.items[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.superficieGris),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(item.imageUrl, width: 70, height: 70, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.fastfood)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text('\$${item.productPrice}', style: const TextStyle(color: AppColors.primaryCafe, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(icon: const Icon(Icons.remove_circle_outline, size: 22, color: AppColors.textoGris), onPressed: () => cart.updateQuantity(item.id, item.quantity - 1)),
                                Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                IconButton(icon: const Icon(Icons.add_circle_outline, size: 22, color: AppColors.primaryCafe), onPressed: () => cart.updateQuantity(item.id, item.quantity + 1)),
                                IconButton(icon: const Icon(Icons.delete_sweep, color: Colors.redAccent), onPressed: () => cart.removeItem(item.id)),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, -4))],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _addressCtrl, 
                        decoration: InputDecoration(
                          labelText: 'Dirección de entrega', 
                          prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primaryCafe),
                          filled: true,
                          fillColor: AppColors.superficieGris.withOpacity(0.5),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(color: AppColors.superficieGris.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _paymentMethod,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryCafe),
                            items: ['Efectivo', 'Tarjeta'].map((m) => DropdownMenuItem(value: m, child: Text('Método: $m', style: const TextStyle(fontSize: 15)))).toList(),
                            onChanged: (val) => setState(() => _paymentMethod = val!),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(color: AppColors.superficieGris),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total neto:', style: TextStyle(fontSize: 16, color: AppColors.textoGris)),
                          Text('\$${cart.totalAmount}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.accentNegro)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryCafe, 
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: () => _processPayment(cart, auth.currentUser!.uid),
                        child: const Text('Confirmar y pagar orden', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }
}