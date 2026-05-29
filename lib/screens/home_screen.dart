import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/shop_provider.dart';
import '../theme/colors.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  String selectedCategory = "Todos";

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Provider.of<ShopProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = Provider.of<ShopProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final lastProduct = shop.lastAddedProduct;

    // Lógica de filtrado combinado (Buscador + Categoría del Menú lateral/Botones)
    final filteredProducts = shop.products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory = selectedCategory == "Todos" || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryCafe,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_filled, color: Colors.white, size: 28),
          onPressed: () => setState(() => selectedCategory = "Todos"),
        ),
        title: Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            onChanged: (val) => setState(() => searchQuery = val),
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: const InputDecoration(
              hintText: '¿Qué rollo se te antoja?',
              hintStyle: TextStyle(color: Colors.white70),
              prefixIcon: Icon(Icons.search, color: Colors.white70),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
          Builder(builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
            onPressed: () => Scaffold.of(context).openEndDrawer(),
          )),
        ],
      ),
      // Menú Hamburguesa dinámico con categorías de Sushi requeridas
      endDrawer: Drawer(
        backgroundColor: AppColors.fondoBlanco,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primaryCafe),
              accountName: Text(auth.currentUser?.name ?? "Usuario", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text(auth.currentUser?.email ?? ""),
              currentAccountPicture: const CircleAvatar(backgroundColor: AppColors.accentNegro, child: Text('K', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppColors.primaryCafe),
              title: const Text('Mi Perfil y Pedidos', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 10, bottom: 5),
              child: Align(alignment: Alignment.centerLeft, child: Text('CATEGORÍAS SUSHI', style: TextStyle(color: AppColors.textoGris, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: shop.categories.length,
                itemBuilder: (context, idx) {
                  final cat = shop.categories[idx];
                  return ListTile(
                    leading: const Icon(Icons.restaurant_menu, size: 20, color: AppColors.primaryCafe),
                    title: Text(cat, style: TextStyle(fontWeight: selectedCategory == cat ? FontWeight.bold : FontWeight.normal, color: selectedCategory == cat ? AppColors.primaryCafe : AppColors.accentNegro)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 12),
                    onTap: () {
                      setState(() => selectedCategory = cat);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner de bienvenida elegante
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.primaryCafe,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('¡Bienvenido a Kinsui Express!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 5),
                  const Text('Rollos premium listos para disfrutar', style: TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sección Último Agregado (Destacado del Chef)
                  if (lastProduct != null && searchQuery.isEmpty && selectedCategory == "Todos") ...[
                    const Text('Última creación del Chef ✨', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentNegro)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: lastProduct))),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: Image.network(lastProduct.imageUrl, width: double.infinity, height: 160, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[200], height: 160, child: const Icon(Icons.fastfood, size: 50))),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(lastProduct.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      Text('\$${lastProduct.price}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryCafe)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text('Ingredientes: ${lastProduct.ingredients.join(", ")}', style: const TextStyle(color: AppColors.textoGris, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],

                  // Sección Grid de Productos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(selectedCategory == "Todos" ? 'Los más Populares 🔥' : 'Menú: $selectedCategory', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentNegro)),
                      Text('${filteredProducts.length} items', style: const TextStyle(color: AppColors.textoGris, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Grid elegante de 2 columnas
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final prod = filteredProducts[index];
                      return GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod))),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.withOpacity(0.15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  child: Image.network(prod.imageUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[100], child: const Icon(Icons.restaurant, color: AppColors.primaryCafe))),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text('\$${prod.price}', style: const TextStyle(color: AppColors.primaryCafe, fontWeight: FontWeight.bold, fontSize: 14)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}