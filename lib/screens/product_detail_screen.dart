import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';
import '../providers/cart_provider.dart';
import '../theme/colors.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool palillos = false;
  bool tenedor = false;
  bool servilletas = false;
  bool wasabi = false;
  bool jengibre = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondoBlanco,
      body: CustomScrollView(
        slivers: [
          // Header Expandible con la imagen del Sushi
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.primaryCafe,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.product.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[300])),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black38, Colors.transparent, Colors.black45],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(widget.product.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.accentNegro, letterSpacing: -0.5)),
                      ),
                      const SizedBox(width: 10),
                      Text('\$${widget.product.price}', style: const TextStyle(fontSize: 26, color: AppColors.primaryCafe, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ingredientes: ${widget.product.ingredients.join(", ")}', 
                    style: const TextStyle(color: AppColors.textoGris, fontSize: 15, height: 1.4)
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(color: AppColors.superficieGris, thickness: 2),
                  ),
                  const Text('¿Deseas agregar complementos?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentNegro, letterSpacing: -0.3)),
                  const SizedBox(height: 10),
                  
                  // Caja de Complementos Estilizada
                  _buildCustomCheckbox('Palillos tradicionales', palillos, (v) => setState(() => palillos = v!)),
                  _buildCustomCheckbox('Tenedor occidental', tenedor, (v) => setState(() => tenedor = v!)),
                  _buildCustomCheckbox('Servilletas extra', servilletas, (v) => setState(() => servilletas = v!)),
                  _buildCustomCheckbox('Wasabi artesanal 🌶️', wasabi, (v) => setState(() => wasabi = v!)),
                  _buildCustomCheckbox('Jengibre encurtido', jengibre, (v) => setState(() => jengibre = v!)),
                  
                  const SizedBox(height: 100), // Espacio para el botón flotante inferior
                ],
              ),
            ),
          )
        ],
      ),
      // Botón Inferior Fijo de tipo Premium Flotante
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.fondoBlanco,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryCafe,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          onPressed: () {
            final cartItem = CartItem(
              id: DateTime.now().toString(),
              productName: widget.product.name,
              productPrice: widget.product.price,
              imageUrl: widget.product.imageUrl,
              palillos: palillos,
              tenedor: tenedor,
              servilletas: servilletas,
              wasabi: wasabi,
              jengibre: jengibre,
            );
            Provider.of<CartProvider>(context, listen: false).addToCart(cartItem);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Añadido a tu orden'),
                backgroundColor: AppColors.accentNegro,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('Agregar a la Orden', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildCustomCheckbox(String title, bool value, ValueChanged<bool?> onChanged) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: value ? AppColors.primaryCafe.withOpacity(0.05) : AppColors.superficieGris.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CheckboxListTile(
        title: Text(title, style: TextStyle(fontSize: 15, fontWeight: value ? FontWeight.bold : FontWeight.normal, color: AppColors.accentNegro)),
        value: value,
        activeColor: AppColors.primaryCafe,
        checkColor: Colors.white,
        controlAffinity: ListTileControlAffinity.leading, 
        onChanged: onChanged,
      ),
    );
  }
}