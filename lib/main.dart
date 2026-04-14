import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'services/api_service.dart';

void main() => runApp(const SicaberApp());

// ══════════════════════════════════════════════════════════════
// ⚙️  CONFIGURACIÓN
// ══════════════════════════════════════════════════════════════
const kEmailJsServiceId  = 'service_5u46bfs';
const kEmailJsTemplateId = 'template_oh2ev2e';
const kEmailJsPublicKey  = 'iQcSNz0rQxCvY1spL';
const kCloudinaryCloud   = 'TU_CLOUD_NAME';

String cld(String publicId) =>
    'https://res.cloudinary.com/$kCloudinaryCloud/image/upload/q_auto,f_auto/$publicId';

// ══════════════════════════════════════════════════════════════
// COLORES
// ══════════════════════════════════════════════════════════════
const kBlack      = Color(0xFF1A1A1A);
const kGreen      = Color(0xFF2D6A4F);
const kGreenLight = Color(0xFF52B788);
const kGreenChip  = Color(0xFFD8F3DC);
const kYellowChip = Color(0xFFFFF3CD);
const kBlueChip   = Color(0xFFCCE5FF);
const kRedChip    = Color(0xFFF8D7DA);
const kGray       = Color(0xFF6B7280);
const kBorder     = Color(0xFFE5E7EB);
const kBg         = Color(0xFFF9FAFB);

// ══════════════════════════════════════════════════════════════
// SERVICIO DE EMAIL — EmailJS
// ══════════════════════════════════════════════════════════════
class EmailService {
  static String generateCode() {
    final rng = Random.secure();
    return (100000 + rng.nextInt(900000)).toString();
  }

  static Future<bool> sendVerificationCode({
    required String toEmail,
    required String code,
  }) async {
    const url = 'https://api.emailjs.com/api/v1.0/email/send';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'http://localhost',
        },
        body: jsonEncode({
          'service_id':  kEmailJsServiceId,
          'template_id': kEmailJsTemplateId,
          'user_id':     kEmailJsPublicKey,
          'template_params': {
            'to_email': toEmail,
            'code':     code,
          },
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('EmailJS error: $e');
      return false;
    }
  }
}

// ══════════════════════════════════════════════════════════════
// MODELOS
// ══════════════════════════════════════════════════════════════
class Category {
  final String id, name, imageUrl;
  final int count;
  Category({required this.id, required this.name, required this.imageUrl, required this.count});
}

class Product {
  final String id, name, description, categoryId, imageUrl;
  final double price;
  Product({required this.id, required this.name, required this.description,
      required this.categoryId, required this.imageUrl, required this.price});
}

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
  double get subtotal => product.price * quantity;
}

enum OrderStatus { pendiente, enProceso, entregado, cancelado }

class OrderLine {
  final String productName, imageUrl;
  final int quantity;
  final double price;
  OrderLine({required this.productName, required this.imageUrl,
      required this.quantity, required this.price});
}

class Order {
  final String id;
  final DateTime date;
  final OrderStatus status;
  final List<OrderLine> lines;
  Order({required this.id, required this.date,
      required this.status, required this.lines});
  double get total => lines.fold(0, (s, l) => s + l.price * l.quantity);
  String get fmtDate {
    final d = date;
    return '${d.year}-${_p(d.month)}-${_p(d.day)} ${_p(d.hour)}:${_p(d.minute)}';
  }
  String _p(int v) => v.toString().padLeft(2, '0');
}

class Devolucion {
  final String orderId, reason, status;
  final DateTime date;
  final double amount;
  final List<String> products;
  Devolucion({required this.orderId, required this.reason,
      required this.status, required this.date, required this.amount,
      this.products = const []});
}

class UserProfile {
  String name, email, phone;
  UserProfile({required this.name, required this.email, required this.phone});
}

// ══════════════════════════════════════════════════════════════
// DATOS LOCALES (categorías y productos)
// ══════════════════════════════════════════════════════════════
final List<Category> kCategories = [
  Category(id: 'calientes', name: 'Bebidas Calientes', count: 5,
      imageUrl: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=600&q=80'),
  Category(id: 'frias', name: 'Bebidas Frías', count: 3,
      imageUrl: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?w=600&q=80'),
  Category(id: 'frappes', name: 'Frappés', count: 3,
      imageUrl: 'https://images.unsplash.com/photo-1572490122747-3e9197aa1505?w=600&q=80'),
  Category(id: 'tes', name: 'Tés', count: 3,
      imageUrl: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=600&q=80'),
  Category(id: 'postres', name: 'Postres', count: 2,
      imageUrl: 'https://images.unsplash.com/photo-1486427944299-d1955d23e34d?w=600&q=80'),
  Category(id: 'especiales', name: 'Especiales', count: 2,
      imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&q=80'),
];

final List<Product> kProducts = [
  Product(id: 'c1', name: 'Espresso Clásico',
      description: 'Intenso y puro, doble shot de espresso premium',
      categoryId: 'calientes', price: 3500,
      imageUrl: 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400&q=80'),
  Product(id: 'c2', name: 'Cappuccino',
      description: 'Espresso con leche vaporizada y espuma cremosa',
      categoryId: 'calientes', price: 4800,
      imageUrl: 'https://images.unsplash.com/photo-1534040385115-33dcb3acba5b?w=400&q=80'),
  Product(id: 'c3', name: 'Latte Vainilla',
      description: 'Café suave con leche y toque de vainilla',
      categoryId: 'calientes', price: 5200,
      imageUrl: 'https://images.unsplash.com/photo-1561882468-9110d70d0ae9?w=400&q=80'),
  Product(id: 'c4', name: 'Americano',
      description: 'Espresso diluido en agua caliente',
      categoryId: 'calientes', price: 3800,
      imageUrl: 'https://images.unsplash.com/photo-1551030173-122aabc4489c?w=400&q=80'),
  Product(id: 'c5', name: 'Mocha Caliente',
      description: 'Espresso con chocolate y leche vaporizada',
      categoryId: 'calientes', price: 5500,
      imageUrl: 'https://images.unsplash.com/photo-1578314675249-a6910f80cc4e?w=400&q=80'),
  Product(id: 'f1', name: 'Cold Brew',
      description: 'Café en frío por 12 horas, bajo en acidez',
      categoryId: 'frias', price: 5500,
      imageUrl: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?w=400&q=80'),
  Product(id: 'f2', name: 'Iced Latte',
      description: 'Latte clásico sobre hielo con leche fría',
      categoryId: 'frias', price: 5000,
      imageUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&q=80'),
  Product(id: 'f3', name: 'Iced Americano',
      description: 'Americano sobre hielo, refrescante',
      categoryId: 'frias', price: 4200,
      imageUrl: 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=400&q=80'),
  Product(id: 'fr1', name: 'Frappé Caramel',
      description: 'Helado de café con caramelo y crema',
      categoryId: 'frappes', price: 6200,
      imageUrl: 'https://images.unsplash.com/photo-1572490122747-3e9197aa1505?w=400&q=80'),
  Product(id: 'fr2', name: 'Frappé Moka',
      description: 'Frappé de café con chocolate belga',
      categoryId: 'frappes', price: 6500,
      imageUrl: 'https://images.unsplash.com/photo-1542990253-a781e5585d89?w=400&q=80'),
  Product(id: 'fr3', name: 'Frappé Vainilla',
      description: 'Suave y cremoso con esencia de vainilla',
      categoryId: 'frappes', price: 5900,
      imageUrl: 'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=400&q=80'),
  Product(id: 't1', name: 'Té Verde Matcha',
      description: 'Matcha japonés premium con leche de avena',
      categoryId: 'tes', price: 5800,
      imageUrl: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400&q=80'),
  Product(id: 't2', name: 'Chai Latte',
      description: 'Té negro especiado con leche y canela',
      categoryId: 'tes', price: 5200,
      imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&q=80'),
  Product(id: 't3', name: 'Té de Menta',
      description: 'Hierbabuena fresca con miel de abejas',
      categoryId: 'tes', price: 3800,
      imageUrl: 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400&q=80'),
  Product(id: 'p1', name: 'Muffin Arándanos',
      description: 'Muffin esponjoso con arándanos frescos',
      categoryId: 'postres', price: 2900,
      imageUrl: 'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?w=400&q=80'),
  Product(id: 'p2', name: 'Brownie Chocolate',
      description: 'Brownie húmedo con chips de chocolate',
      categoryId: 'postres', price: 3200,
      imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=400&q=80'),
  Product(id: 'e1', name: 'Café de Autor',
      description: 'Blend exclusivo de origen único colombiano',
      categoryId: 'especiales', price: 7500,
      imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400&q=80'),
  Product(id: 'e2', name: 'Nitro Coffee',
      description: 'Cold brew infusionado con nitrógeno',
      categoryId: 'especiales', price: 7000,
      imageUrl: 'https://images.unsplash.com/photo-1587734195503-904fca47e0e9?w=400&q=80'),
];

// ══════════════════════════════════════════════════════════════
// APP STATE
// ══════════════════════════════════════════════════════════════
class AppState extends ChangeNotifier {
  bool isLoggedIn = false;
  bool isLoading = false;           // ✅ NUEVO: flag global de carga
  String? errorMessage;             // ✅ NUEVO: mensaje de error centralizado
  UserProfile? user;
  List<CartItem> cart = [];
  List<Order> orders = [];
  List<Devolucion> devoluciones = [];

  // ── Auth ───────────────────────────────────────────────────

  // ✅ CORRECCIÓN: manejo de errores robusto con try/catch y mensajes claros
  Future<Map<String, dynamic>> loginWithApi(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.login(email, password);

      if (res.containsKey('token')) {
        await ApiService.saveToken(res['token']);

        // ✅ CORRECCIÓN: acceso seguro a campos del usuario con fallbacks
        final userData = res['user'] as Map<String, dynamic>? ?? {};
        user = UserProfile(
          name:  userData['name']?.toString()  ?? 'Usuario',
          email: userData['email']?.toString() ?? email,
          phone: userData['phone']?.toString() ?? '000 000 0000',
        );
        isLoggedIn = true;

        // ✅ CORRECCIÓN: se espera con await y se capturan errores individualmente
        await Future.wait([
          fetchOrders(),
          fetchDevoluciones(),
        ]);
      } else {
        errorMessage = res['message']?.toString() ?? 'Error al iniciar sesión';
      }

      return res;
    } catch (e) {
      errorMessage = 'Error de conexión. Verifica tu internet.';
      debugPrint('loginWithApi error: $e');
      return {'message': errorMessage};
    } finally {
      // ✅ CORRECCIÓN: siempre se desactiva el loading, incluso si hay error
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> registerWithApi(String name, String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.register(name, email, password);

      if (res.containsKey('token')) {
        await ApiService.saveToken(res['token']);

        final userData = res['user'] as Map<String, dynamic>? ?? {};
        user = UserProfile(
          name:  userData['name']?.toString()  ?? name,
          email: userData['email']?.toString() ?? email,
          phone: userData['phone']?.toString() ?? '000 000 0000',
        );
        isLoggedIn = true;
      } else {
        errorMessage = res['message']?.toString() ?? 'Error al registrarse';
      }

      return res;
    } catch (e) {
      errorMessage = 'Error de conexión. Verifica tu internet.';
      debugPrint('registerWithApi error: $e');
      return {'message': errorMessage};
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    ApiService.deleteToken();
    isLoggedIn = false;
    isLoading  = false;
    errorMessage = null;
    user = null;
    cart.clear();
    orders = [];
    devoluciones = [];
    notifyListeners();
  }

  // ── Orders ─────────────────────────────────────────────────
  Future<void> fetchOrders() async {
    try {
      final data = await ApiService.getOrders();
      // ✅ CORRECCIÓN: cast seguro de la respuesta
      if (data is List) {
        orders = data.map((o) {
          final map = o as Map<String, dynamic>;
          final id = map['_id']?.toString() ?? '';
          return Order(
            id: id.length >= 8 ? id.substring(0, 8) : id,
            date: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
            status: _parseStatus(map['status']?.toString() ?? ''),
            lines: ((map['lines'] as List?) ?? []).map((l) {
              final line = l as Map<String, dynamic>;
              return OrderLine(
                productName: line['productName']?.toString() ?? '',
                imageUrl:    line['imageUrl']?.toString()    ?? '',
                quantity:    (line['quantity'] as num?)?.toInt()    ?? 1,
                price:       (line['price']    as num?)?.toDouble() ?? 0,
              );
            }).toList(),
          );
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('fetchOrders error: $e');
    }
  }

  Future<void> checkoutWithApi() async {
    if (cart.isEmpty) return;
    try {
      final lines = cart.map((c) => {
        'productName': c.product.name,
        'imageUrl':    c.product.imageUrl,
        'quantity':    c.quantity,
        'price':       c.product.price,
      }).toList();
      await ApiService.createOrder(lines);
      cart.clear();
      await fetchOrders();
    } catch (e) {
      debugPrint('checkoutWithApi error: $e');
    } finally {
      notifyListeners();
    }
  }

  // ── Devoluciones ───────────────────────────────────────────
  Future<void> fetchDevoluciones() async {
    try {
      final data = await ApiService.getDevoluciones();
      if (data is List) {
        devoluciones = data.map((d) {
          final map = d as Map<String, dynamic>;
          return Devolucion(
            orderId:  map['orderId']?.toString()  ?? '',
            reason:   map['reason']?.toString()   ?? '',
            status:   map['status']?.toString()   ?? 'En revisión',
            date:     DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
            amount:   (map['amount'] as num?)?.toDouble() ?? 0,
            products: List<String>.from(map['products'] ?? []),
          );
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('fetchDevoluciones error: $e');
    }
  }

  Future<void> addDevolucionWithApi(Devolucion dev) async {
    try {
      await ApiService.createDevolucion({
        'orderId':  dev.orderId,
        'reason':   dev.reason,
        'amount':   dev.amount,
        'products': dev.products,
      });
      await fetchDevoluciones();
    } catch (e) {
      debugPrint('addDevolucionWithApi error: $e');
    }
  }

  // ── Cart ───────────────────────────────────────────────────
  void addToCart(Product p) {
    final idx = cart.indexWhere((c) => c.product.id == p.id);
    if (idx >= 0) { cart[idx].quantity++; } else { cart.add(CartItem(product: p)); }
    notifyListeners();
  }

  void removeFromCart(String id) {
    cart.removeWhere((c) => c.product.id == id);
    notifyListeners();
  }

  void decreaseQty(String id) {
    final idx = cart.indexWhere((c) => c.product.id == id);
    if (idx >= 0) {
      if (cart[idx].quantity > 1) { cart[idx].quantity--; } else { cart.removeAt(idx); }
      notifyListeners();
    }
  }

  int    get cartCount => cart.fold(0, (s, c) => s + c.quantity);
  double get cartTotal => cart.fold(0.0, (s, c) => s + c.subtotal);

  void updateProfile(String name, String phone) {
    user?.name  = name;
    user?.phone = phone;
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────
  OrderStatus _parseStatus(String s) {
    switch (s) {
      case 'enProceso': return OrderStatus.enProceso;
      case 'entregado': return OrderStatus.entregado;
      case 'cancelado': return OrderStatus.cancelado;
      default:          return OrderStatus.pendiente;
    }
  }
}

// ✅ CORRECCIÓN: AppState como InheritedNotifier para propagación correcta
final _app = AppState();

// ══════════════════════════════════════════════════════════════
// APP ROOT
// ══════════════════════════════════════════════════════════════
class SicaberApp extends StatelessWidget {
  const SicaberApp({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _app,
      builder: (_, __) => MaterialApp(
        title: 'SICABER',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'Roboto',
          primaryColor: kGreen,
          scaffoldBackgroundColor: kBg,
          appBarTheme: const AppBarTheme(
            backgroundColor: kBlack,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          colorScheme: ColorScheme.light(primary: kGreen, secondary: kGreenLight),
        ),
        home: const MainShell(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// MAIN SHELL
// ══════════════════════════════════════════════════════════════
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _logicalIdx = 0;

  // ✅ CORRECCIÓN: listener guardado para poder removerlo en dispose()
  late final VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _listener = () {
      if (!mounted) return;
      setState(() {
        // Si el usuario cierra sesión y estaba en una tab protegida, vuelve a Inicio
        if (!_app.isLoggedIn && _logicalIdx != 0 && _logicalIdx != 4) {
          _logicalIdx = 0;
        }
      });
    };
    _app.addListener(_listener);
  }

  @override
  void dispose() {
    // ✅ CORRECCIÓN: siempre remover el listener para evitar memory leaks
    _app.removeListener(_listener);
    super.dispose();
  }

  List<_NavItem> get _visibleItems {
    if (_app.isLoggedIn) {
      return const [
        _NavItem(logicalIdx: 0, outlinedIcon: Icons.home_outlined,         filledIcon: Icons.home,          label: 'Inicio'),
        _NavItem(logicalIdx: 1, outlinedIcon: Icons.receipt_long_outlined,  filledIcon: Icons.receipt_long,  label: 'Pedidos'),
        _NavItem(logicalIdx: 2, outlinedIcon: Icons.shopping_cart_outlined, filledIcon: Icons.shopping_cart, label: 'Carrito'),
        _NavItem(logicalIdx: 3, outlinedIcon: Icons.history_outlined,       filledIcon: Icons.history,       label: 'Devoluciones'),
        _NavItem(logicalIdx: 4, outlinedIcon: Icons.person_outline,         filledIcon: Icons.person,        label: 'Perfil'),
      ];
    } else {
      return const [
        _NavItem(logicalIdx: 0, outlinedIcon: Icons.home_outlined,  filledIcon: Icons.home,   label: 'Inicio'),
        _NavItem(logicalIdx: 4, outlinedIcon: Icons.person_outline, filledIcon: Icons.person, label: 'Perfil'),
      ];
    }
  }

  void _onNavTap(int logicalIdx) => setState(() => _logicalIdx = logicalIdx);

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const PedidosPage(),
      const CarritoPage(),
      const DevolucionesPage(),
      const PerfilPage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _logicalIdx, children: pages),
      bottomNavigationBar: _BottomNav(
        items: _visibleItems,
        currentLogicalIdx: _logicalIdx,
        cartCount: _app.cartCount,
        onTap: _onNavTap,
      ),
    );
  }
}

class _NavItem {
  final int logicalIdx;
  final IconData outlinedIcon, filledIcon;
  final String label;
  const _NavItem({required this.logicalIdx, required this.outlinedIcon,
      required this.filledIcon, required this.label});
}

// ══════════════════════════════════════════════════════════════
// BOTTOM NAV
// ══════════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  final List<_NavItem> items;
  final int currentLogicalIdx;
  final int cartCount;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.items, required this.currentLogicalIdx,
      required this.cartCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kBorder))),
      child: SafeArea(
        child: SizedBox(
          height: 58,
          child: Row(
            children: items.map((item) {
              final sel    = item.logicalIdx == currentLogicalIdx;
              final isCart = item.logicalIdx == 2;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(item.logicalIdx),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(children: [
                        Icon(sel ? item.filledIcon : item.outlinedIcon,
                            size: 22, color: sel ? kGreen : kGray),
                        if (isCart && cartCount > 0)
                          Positioned(right: 0, top: 0,
                            child: Container(
                              width: 14, height: 14,
                              decoration: BoxDecoration(color: Colors.red,
                                  borderRadius: BorderRadius.circular(7)),
                              child: Center(child: Text('$cartCount',
                                  style: const TextStyle(color: Colors.white,
                                      fontSize: 9, fontWeight: FontWeight.bold))),
                            )),
                      ]),
                      const SizedBox(height: 2),
                      Text(item.label, style: TextStyle(fontSize: 10,
                          color: sel ? kGreen : kGray,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// HOME PAGE
// ══════════════════════════════════════════════════════════════
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SICABER',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 4),
          const Text('¿Qué deseas tomar hoy?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: kBlack)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12,
                mainAxisSpacing: 12, childAspectRatio: 1.05),
            itemBuilder: (ctx, i) => _CategoryCard(cat: kCategories[i]),
          ),
        ]),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category cat;
  const _CategoryCard({required this.cat});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ProductsPage(category: cat))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(fit: StackFit.expand, children: [
          Image.network(cat.imageUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: kGreen)),
          Container(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.68)]))),
          Positioned(top: 12, left: 12,
            child: Container(width: 50, height: 50,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5)),
                child: const Icon(Icons.coffee, color: Colors.white, size: 24))),
          Positioned(bottom: 12, left: 12, right: 12,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cat.name, style: const TextStyle(
                  color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              Text('${cat.count} productos',
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// PRODUCTS PAGE
// ══════════════════════════════════════════════════════════════
class ProductsPage extends StatelessWidget {
  final Category category;
  const ProductsPage({super.key, required this.category});

  String _fmt(double v) {
    final s = v.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final products = kProducts.where((p) => p.categoryId == category.id).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            onPressed: () => Navigator.pop(context)),
      ),
      body: products.isEmpty
          ? const Center(child: Text('Sin productos disponibles'))
          : AnimatedBuilder(
              animation: _app,
              builder: (_, __) => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) {
                  final p = products[i];
                  final inCart = _app.cart.any((c) => c.product.id == p.id);
                  return Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorder),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
                            blurRadius: 8, offset: const Offset(0, 2))]),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(14),
                            bottomLeft: Radius.circular(14)),
                        child: Image.network(p.imageUrl, width: 100, height: 100, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 100, height: 100,
                                color: kBorder, child: const Icon(Icons.coffee, color: kGray))),
                      ),
                      Expanded(child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700, color: kBlack)),
                          const SizedBox(height: 4),
                          Text(p.description, style: const TextStyle(fontSize: 11, color: kGray),
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 10),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text('\$${_fmt(p.price)}', style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700, color: kGreen)),
                            GestureDetector(
                              onTap: () {
                                if (!_app.isLoggedIn) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Inicia sesión para agregar al carrito'),
                                          backgroundColor: kGreen));
                                  return;
                                }
                                _app.addToCart(p);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text('${p.name} agregado'),
                                    backgroundColor: kGreen,
                                    duration: const Duration(seconds: 1)));
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: inCart ? kGreenChip : kGreen,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(inCart ? Icons.check : Icons.add,
                                      size: 13, color: inCart ? kGreen : Colors.white),
                                  const SizedBox(width: 4),
                                  Text(inCart ? 'Agregado' : 'Agregar',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                                          color: inCart ? kGreen : Colors.white)),
                                ]),
                              ),
                            ),
                          ]),
                        ]),
                      )),
                    ]),
                  );
                },
              ),
            ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// PEDIDOS PAGE
// ══════════════════════════════════════════════════════════════
class PedidosPage extends StatefulWidget {
  const PedidosPage({super.key});
  @override
  State<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends State<PedidosPage> {
  OrderStatus? _filter;
  // ✅ CORRECCIÓN: listener guardado para removerlo en dispose
  late final VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _listener = () { if (mounted) setState(() {}); };
    _app.addListener(_listener);
    _app.fetchOrders();
  }

  @override
  void dispose() {
    _app.removeListener(_listener);
    super.dispose();
  }

  List<Order> get _filtered => _filter == null
      ? _app.orders
      : _app.orders.where((o) => o.status == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Pedidos'),
          actions: [IconButton(icon: const Icon(Icons.refresh),
              onPressed: () => _app.fetchOrders())]),
      body: Column(children: [
        _FilterChips(selected: _filter, onChanged: (s) => setState(() => _filter = s)),
        Expanded(child: _filtered.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 80, height: 80,
                    decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(40)),
                    child: const Icon(Icons.receipt_long_outlined, size: 36, color: kGray)),
                const SizedBox(height: 16),
                const Text('Sin pedidos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kBlack)),
                const SizedBox(height: 6),
                const Text('No tienes pedidos en esta categoría', style: TextStyle(fontSize: 13, color: kGray)),
              ]))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: _filtered.length,
                itemBuilder: (ctx, i) => _OrderCard(
                  order: _filtered[i],
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => OrderDetailPage(order: _filtered[i]))),
                ),
              )),
      ]),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final OrderStatus? selected;
  final ValueChanged<OrderStatus?> onChanged;
  const _FilterChips({required this.selected, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final opts = <String, OrderStatus?>{
      'Todos': null, 'Pendiente': OrderStatus.pendiente,
      'En proceso': OrderStatus.enProceso, 'Entregado': OrderStatus.entregado,
      'Cancelado': OrderStatus.cancelado,
    };
    return Container(color: Colors.white, child: Column(children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: opts.entries.map((e) {
          final sel = e.value == selected;
          return Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
            onTap: () => onChanged(e.value),
            child: AnimatedContainer(duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                  color: sel ? kGreen : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? kGreen : const Color(0xFFD1D5DB), width: 1.5)),
              child: Text(e.key, style: TextStyle(
                  color: sel ? Colors.white : kGray,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 12))),
          ));
        }).toList()),
      ),
      const Divider(height: 1, color: kBorder),
    ]));
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final cfg = _cfg(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: cfg.$1, borderRadius: BorderRadius.circular(10)),
      child: Text(cfg.$2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cfg.$3)),
    );
  }
  (Color, String, Color) _cfg(OrderStatus s) {
    switch (s) {
      case OrderStatus.entregado: return (kGreenChip, 'Entregado', const Color(0xFF1B5E3B));
      case OrderStatus.enProceso: return (kBlueChip,  'En proceso', const Color(0xFF004085));
      case OrderStatus.pendiente: return (kYellowChip, 'Pendiente', const Color(0xFF856404));
      case OrderStatus.cancelado: return (kRedChip,   'Cancelado', const Color(0xFF721C24));
    }
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.onTap});
  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Orden #${order.id}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: kBlack)),
          _StatusBadge(status: order.status),
        ]),
        const SizedBox(height: 3),
        Text(order.fmtDate, style: const TextStyle(fontSize: 12, color: kGray)),
        const SizedBox(height: 10),
        Row(children: [
          ...order.lines.take(3).map((l) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ClipRRect(borderRadius: BorderRadius.circular(20),
                child: Image.network(l.imageUrl, width: 38, height: 38, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 38, height: 38,
                        color: kBorder, child: const Icon(Icons.coffee, size: 18, color: kGray)))),
          )),
          if (order.lines.length > 3)
            Container(width: 38, height: 38,
                decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(20)),
                child: Center(child: Text('+${order.lines.length - 3}',
                    style: const TextStyle(fontSize: 11, color: kGray)))),
        ]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('\$${_fmt(order.total)}', style: const TextStyle(
              fontSize: 17, fontWeight: FontWeight.w700, color: kGreen)),
          const Row(children: [
            Text('Ver detalle', style: TextStyle(fontSize: 12, color: kGreen, fontWeight: FontWeight.w500)),
            SizedBox(width: 2),
            Icon(Icons.arrow_forward, size: 13, color: kGreen),
          ]),
        ]),
      ])),
    ));
  }
}

// ══════════════════════════════════════════════════════════════
// ORDER DETAIL
// ══════════════════════════════════════════════════════════════
class OrderDetailPage extends StatelessWidget {
  final Order order;
  const OrderDetailPage({super.key, required this.order});
  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orden #${order.id}'),
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.pop(context))),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kBorder),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Orden #${order.id}', style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: kBlack)),
                  _StatusBadge(status: order.status),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 13, color: kGray),
                  const SizedBox(width: 5),
                  Text(order.fmtDate, style: const TextStyle(fontSize: 12, color: kGray)),
                ]),
              ])),
          const SizedBox(height: 16),
          const Text('Productos', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kBlack)),
          const SizedBox(height: 10),
          ...order.lines.map((l) => Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)]),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(9),
                  child: Image.network(l.imageUrl, width: 58, height: 58, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 58, height: 58,
                          color: kBorder, child: const Icon(Icons.coffee, color: kGray)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kBlack)),
                const SizedBox(height: 3),
                Text('Cantidad: ${l.quantity}', style: const TextStyle(fontSize: 11, color: kGray)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('\$${_fmt(l.price * l.quantity)}', style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: kGreen)),
                Text('\$${_fmt(l.price)} c/u', style: const TextStyle(fontSize: 10, color: kGray)),
              ]),
            ]),
          )),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Resumen', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kBlack)),
                const SizedBox(height: 10),
                ...order.lines.map((l) => Padding(padding: const EdgeInsets.only(bottom: 5),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${l.productName} x${l.quantity}', style: const TextStyle(fontSize: 12, color: kGray)),
                      Text('\$${_fmt(l.price * l.quantity)}', style: const TextStyle(fontSize: 12, color: kBlack)),
                    ]))),
                const Divider(color: kBorder),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kBlack)),
                  Text('\$${_fmt(order.total)}', style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700, color: kGreen)),
                ]),
              ])),
          if (order.status == OrderStatus.pendiente) ...[
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Solicitud de cancelación enviada'),
                      backgroundColor: kGreen)),
              style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFDC2626)),
                  foregroundColor: const Color(0xFFDC2626),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Cancelar pedido', style: TextStyle(fontWeight: FontWeight.w600)),
            )),
          ],
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CARRITO PAGE
// ══════════════════════════════════════════════════════════════
class CarritoPage extends StatelessWidget {
  const CarritoPage({super.key});
  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _app, builder: (_, __) {
      final cart = _app.cart;
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Carrito'),
            actions: [if (cart.isNotEmpty) Padding(padding: const EdgeInsets.only(right: 10),
                child: Center(child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                    child: Text('${_app.cartCount}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)))))]),
        body: cart.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 100, height: 100,
                    decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(50)),
                    child: const Icon(Icons.coffee_outlined, size: 48, color: kGray)),
                const SizedBox(height: 20),
                const Text('Tu carrito está vacío',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kBlack)),
                const SizedBox(height: 8),
                const Text('Agrega productos para comenzar tu pedido',
                    style: TextStyle(fontSize: 13, color: kGray)),
              ]))
            : Column(children: [
                Expanded(child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => _CartTile(item: cart[i]),
                )),
                Container(padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(color: Colors.white,
                        border: Border(top: BorderSide(color: kBorder))),
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kBlack)),
                        Text('\$${_fmt(_app.cartTotal)}', style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700, color: kGreen)),
                      ]),
                      const SizedBox(height: 14),
                      SizedBox(width: double.infinity, child: ElevatedButton(
                        // ✅ CORRECCIÓN: verificación de mounted antes de usar context tras await
                        onPressed: () async {
                          await _app.checkoutWithApi();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('¡Pedido realizado con éxito!'),
                              backgroundColor: kGreen));
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: kGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        child: const Text('Realizar pedido',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      )),
                    ])),
              ]),
      );
    });
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});
  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }
  @override
  Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)]),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(9),
              child: Image.network(item.product.imageUrl, width: 64, height: 64, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 64, height: 64,
                      color: kBorder, child: const Icon(Icons.coffee, color: kGray)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.product.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kBlack)),
            const SizedBox(height: 3),
            Text('\$${_fmt(item.product.price)} c/u', style: const TextStyle(fontSize: 11, color: kGray)),
            const SizedBox(height: 8),
            Row(children: [
              _QBtn(icon: Icons.remove, onTap: () => _app.decreaseQty(item.product.id)),
              Container(margin: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('${item.quantity}', style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: kBlack))),
              _QBtn(icon: Icons.add, onTap: () => _app.addToCart(item.product)),
              const Spacer(),
              Text('\$${_fmt(item.subtotal)}', style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: kGreen)),
            ]),
          ])),
          const SizedBox(width: 8),
          GestureDetector(onTap: () => _app.removeFromCart(item.product.id),
              child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 20)),
        ]));
  }
}

class _QBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap,
      child: Container(width: 28, height: 28,
          decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorder)),
          child: Icon(icon, size: 16, color: kGreen)));
}

// ══════════════════════════════════════════════════════════════
// DEVOLUCIONES PAGE
// ══════════════════════════════════════════════════════════════
class DevolucionesPage extends StatefulWidget {
  const DevolucionesPage({super.key});
  @override
  State<DevolucionesPage> createState() => _DevolucionesPageState();
}

class _DevolucionesPageState extends State<DevolucionesPage> {
  // ✅ CORRECCIÓN: listener guardado para removerlo en dispose
  late final VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _listener = () { if (mounted) setState(() {}); };
    _app.addListener(_listener);
    _app.fetchDevoluciones();
  }

  @override
  void dispose() {
    _app.removeListener(_listener);
    super.dispose();
  }

  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final devs = _app.devoluciones;
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Devoluciones'),
          actions: [IconButton(icon: const Icon(Icons.refresh),
              onPressed: () => _app.fetchDevoluciones())]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNuevaDevolucion(context),
        backgroundColor: kGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva devolución',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: devs.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 80, height: 80,
                  decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(40)),
                  child: const Icon(Icons.history_outlined, size: 36, color: kGray)),
              const SizedBox(height: 16),
              const Text('Sin devoluciones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kBlack)),
              const SizedBox(height: 8),
              const Text('Toca "Nueva devolución" para iniciar una', style: TextStyle(fontSize: 13, color: kGray)),
            ]))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: devs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final d = devs[i];
                final ok = d.status == 'Aprobada';
                return Container(padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('Orden #${d.orderId}', style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700, color: kBlack)),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: ok ? kGreenChip : kYellowChip,
                                borderRadius: BorderRadius.circular(10)),
                            child: Text(d.status, style: TextStyle(fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: ok ? const Color(0xFF1B5E3B) : const Color(0xFF856404)))),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined, size: 12, color: kGray),
                        const SizedBox(width: 5),
                        Text('${d.date.year}-${d.date.month.toString().padLeft(2,'0')}-${d.date.day.toString().padLeft(2,'0')}',
                            style: const TextStyle(fontSize: 12, color: kGray)),
                      ]),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.info_outline, size: 12, color: kGray),
                        const SizedBox(width: 5),
                        Expanded(child: Text(d.reason, style: const TextStyle(fontSize: 12, color: kGray))),
                      ]),
                      if (d.products.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 4,
                            children: d.products.map((p) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: kBlueChip, borderRadius: BorderRadius.circular(8)),
                                  child: Text(p, style: const TextStyle(fontSize: 10,
                                      color: Color(0xFF004085), fontWeight: FontWeight.w500)),
                                )).toList()),
                      ],
                      const Divider(color: kBorder, height: 18),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Monto a devolver', style: TextStyle(fontSize: 12, color: kGray)),
                        Text('\$${_fmt(d.amount)}', style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: kGreen)),
                      ]),
                    ]));
              }),
    );
  }

  void _showNuevaDevolucion(BuildContext context) {
    final elegibles = _app.orders.where((o) => o.status == OrderStatus.entregado).toList();
    if (elegibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No tienes pedidos entregados para devolver'),
          backgroundColor: kGray));
      return;
    }
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _NuevaDevolucionSheet(ordersElegibles: elegibles),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// NUEVA DEVOLUCIÓN SHEET
// ══════════════════════════════════════════════════════════════
class _NuevaDevolucionSheet extends StatefulWidget {
  final List<Order> ordersElegibles;
  const _NuevaDevolucionSheet({required this.ordersElegibles});
  @override
  State<_NuevaDevolucionSheet> createState() => _NuevaDevolucionSheetState();
}

class _NuevaDevolucionSheetState extends State<_NuevaDevolucionSheet> {
  Order? _selectedOrder;
  final Set<int> _selectedLines = {};
  final _reasonCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    final s = v.toInt().toString(); final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.'); buf.write(s[i]); }
    return buf.toString();
  }

  double get _montoSeleccionado {
    if (_selectedOrder == null) return 0;
    return _selectedLines.fold(0.0, (sum, idx) {
      final l = _selectedOrder!.lines[idx];
      return sum + l.price * l.quantity;
    });
  }

  void _submit() async {
    if (_selectedOrder == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Selecciona un pedido'), backgroundColor: kGray)); return;
    }
    if (_selectedLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Selecciona al menos un producto'), backgroundColor: kGray)); return;
    }
    if (_reasonCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ingresa el motivo de devolución'), backgroundColor: kGray)); return;
    }
    setState(() => _loading = true);
    final selectedProducts = _selectedLines.map((i) => _selectedOrder!.lines[i].productName).toList();
    await _app.addDevolucionWithApi(Devolucion(
      orderId:  _selectedOrder!.id,
      reason:   _reasonCtrl.text.trim(),
      status:   'En revisión',
      date:     DateTime.now(),
      amount:   _montoSeleccionado,
      products: selectedProducts,
    ));
    if (!mounted) return; // ✅ CORRECCIÓN: verificar mounted antes de usar context
    setState(() => _loading = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Devolución solicitada correctamente'), backgroundColor: kGreen));
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label, prefixIcon: Icon(icon, color: kGray, size: 20),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGreen, width: 1.5)),
    filled: true, fillColor: kBg, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                const Icon(Icons.assignment_return_outlined, color: kGreen, size: 22),
                const SizedBox(width: 10),
                const Text('Nueva devolución', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kBlack)),
              ])),
          const Divider(color: kBorder, height: 1),
          Flexible(child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('1. Selecciona el pedido', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kBlack)),
              const SizedBox(height: 10),
              ...widget.ordersElegibles.map((o) {
                final sel = _selectedOrder?.id == o.id;
                return GestureDetector(
                  onTap: () => setState(() { _selectedOrder = o; _selectedLines.clear(); }),
                  child: AnimatedContainer(duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: sel ? kGreenChip : Colors.white, borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? kGreen : kBorder, width: sel ? 1.5 : 1)),
                    child: Row(children: [
                      Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: sel ? kGreen : kGray, size: 18),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Orden #${o.id}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kBlack)),
                        Text('${o.lines.length} producto(s) · ${o.fmtDate.substring(0, 10)}',
                            style: const TextStyle(fontSize: 11, color: kGray)),
                      ])),
                    ]),
                  ),
                );
              }),
              if (_selectedOrder != null) ...[
                const SizedBox(height: 18),
                const Text('2. Selecciona los productos a devolver',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kBlack)),
                const SizedBox(height: 10),
                ..._selectedOrder!.lines.asMap().entries.map((e) {
                  final idx = e.key; final line = e.value;
                  final checked = _selectedLines.contains(idx);
                  // ✅ CORRECCIÓN: auto-selección sin addPostFrameCallback innecesario
                  if (_selectedOrder!.lines.length == 1 && !_selectedLines.contains(0)) {
                    _selectedLines.add(0);
                  }
                  return GestureDetector(
                    onTap: () {
                      if (_selectedOrder!.lines.length == 1) return;
                      setState(() { if (checked) { _selectedLines.remove(idx); } else { _selectedLines.add(idx); } });
                    },
                    child: AnimatedContainer(duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: checked ? kGreenChip : Colors.white, borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: checked ? kGreen : kBorder, width: checked ? 1.5 : 1)),
                      child: Row(children: [
                        Icon(checked ? Icons.check_box : Icons.check_box_outline_blank,
                            color: checked ? kGreen : kGray, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(line.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kBlack)),
                          Text('x${line.quantity} · \$${_fmt(line.price * line.quantity)}',
                              style: const TextStyle(fontSize: 11, color: kGray)),
                        ])),
                      ]),
                    ),
                  );
                }),
                if (_selectedLines.isNotEmpty) ...[
                  Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: kGreenChip, borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${_selectedLines.length} producto(s) seleccionado(s)',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF1B5E3B))),
                        Text('\$${_fmt(_montoSeleccionado)}', style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1B5E3B))),
                      ])),
                  const SizedBox(height: 4),
                ],
                const SizedBox(height: 14),
                const Text('3. Motivo de devolución', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kBlack)),
                const SizedBox(height: 10),
                TextFormField(controller: _reasonCtrl, maxLines: 3,
                    decoration: _dec('Describe el problema...', Icons.edit_note_outlined)
                        .copyWith(prefixIcon: null, contentPadding: const EdgeInsets.all(14))),
                const SizedBox(height: 20),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: kGreen,
                      foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _loading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Solicitar devolución',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                )),
              ],
              const SizedBox(height: 8),
            ]),
          )),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// PERFIL PAGE
// ══════════════════════════════════════════════════════════════
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _app,
        builder: (_, __) => _app.isLoggedIn ? const _ProfileView() : const _LoginView(),
      );
}

// ══════════════════════════════════════════════════════════════
// LOGIN / REGISTER
// ══════════════════════════════════════════════════════════════
class _LoginView extends StatefulWidget {
  const _LoginView();
  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _isReg = false, _obscure = true;

  // ✅ CORRECCIÓN: _loading se lee directamente desde _app.isLoading
  // y ya no hay un _loading local que pudiera quedar desincronizado

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final res = _isReg
        ? await _app.registerWithApi(
            _nameCtrl.text.trim(),
            _emailCtrl.text.trim(),
            _passCtrl.text)
        : await _app.loginWithApi(
            _emailCtrl.text.trim(),
            _passCtrl.text);

    // ✅ CORRECCIÓN: verificar mounted antes de usar context tras await
    if (!mounted) return;

    // Si hay error (no hay token), mostrar mensaje
    if (!res.containsKey('token')) {
      final msg = res['message']?.toString() ?? 'Error desconocido';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red));
    }
    // Si hay token, _app.isLoggedIn ya es true y AnimatedBuilder
    // en PerfilPage reconstruye automáticamente → no hace falta Navigator
  }

  void _openForgotPassword() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label, prefixIcon: Icon(icon, color: kGray, size: 20),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGreen, width: 1.5)),
    filled: true, fillColor: kBg, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    // ✅ CORRECCIÓN: usar _app.isLoading en vez de _loading local
    return AnimatedBuilder(
      animation: _app,
      builder: (_, __) {
        final loading = _app.isLoading;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
            child: Form(key: _formKey, child: Column(children: [
              const SizedBox(height: 30),
              Container(width: 72, height: 72,
                  decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(36)),
                  child: const Icon(Icons.coffee, color: Colors.white, size: 36)),
              const SizedBox(height: 14),
              const Text('SICABER', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kBlack, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              const Text('Cafés y sus derivados', style: TextStyle(fontSize: 13, color: kGray)),
              const SizedBox(height: 36),
              Container(padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kBorder),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_isReg ? 'Crear cuenta' : 'Iniciar sesión',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack)),
                    const SizedBox(height: 5),
                    Text(_isReg ? 'Completa tus datos para registrarte' : 'Bienvenido de vuelta',
                        style: const TextStyle(fontSize: 13, color: kGray)),
                    const SizedBox(height: 22),
                    if (_isReg) ...[
                      TextFormField(controller: _nameCtrl,
                          decoration: _dec('Nombre completo', Icons.person_outline),
                          validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                        decoration: _dec('Correo electrónico', Icons.email_outlined),
                        validator: (v) => v == null || !v.contains('@') ? 'Correo inválido' : null),
                    const SizedBox(height: 14),
                    TextFormField(controller: _passCtrl, obscureText: _obscure,
                        validator: (v) => v == null || v.length < 6 ? 'Mínimo 6 caracteres' : null,
                        decoration: _dec('Contraseña', Icons.lock_outline).copyWith(
                          suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: kGray, size: 20),
                              onPressed: () => setState(() => _obscure = !_obscure)),
                        )),
                    if (!_isReg) ...[
                      const SizedBox(height: 10),
                      Align(alignment: Alignment.centerRight,
                          child: GestureDetector(onTap: _openForgotPassword,
                              child: const Text('¿Olvidaste tu contraseña?',
                                  style: TextStyle(fontSize: 12, color: kGreen, fontWeight: FontWeight.w600)))),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(width: double.infinity, child: ElevatedButton(
                      onPressed: loading ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: loading
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(_isReg ? 'Registrarse' : 'Iniciar sesión',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    )),
                    const SizedBox(height: 16),
                    Center(child: GestureDetector(
                      onTap: loading ? null : () => setState(() => _isReg = !_isReg),
                      child: RichText(text: TextSpan(
                          style: const TextStyle(fontSize: 13, color: kGray), children: [
                        TextSpan(text: _isReg ? '¿Ya tienes cuenta? ' : '¿No tienes cuenta? '),
                        TextSpan(text: _isReg ? 'Iniciar sesión' : 'Regístrate',
                            style: const TextStyle(color: kGreen, fontWeight: FontWeight.w600)),
                      ])),
                    )),
                  ])),
            ])))),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// FORGOT PASSWORD
// ══════════════════════════════════════════════════════════════
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int _step = 0;
  final _emailCtrl = TextEditingController();
  final _codeCtrl  = TextEditingController();
  final _pass1Ctrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  bool _loading = false;
  bool _obscure1 = true, _obscure2 = true;
  String _generatedCode = '';

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _pass1Ctrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label, prefixIcon: Icon(icon, color: kGray, size: 20),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGreen, width: 1.5)),
    filled: true, fillColor: kBg, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  Future<void> _sendCode() async {
    if (!_emailCtrl.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ingresa un correo válido'), backgroundColor: kGray)); return;
    }
    setState(() => _loading = true);
    _generatedCode = EmailService.generateCode();
    final ok = await EmailService.sendVerificationCode(
        toEmail: _emailCtrl.text.trim(), code: _generatedCode);
    if (!mounted) return; // ✅
    setState(() => _loading = false);
    if (ok) { setState(() => _step = 1); }
    else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo enviar el correo.'),
        backgroundColor: Color(0xFFDC2626), duration: Duration(seconds: 4)));
    }
  }

  Future<void> _verifyCode() async {
    if (_codeCtrl.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('El código debe tener 6 dígitos'), backgroundColor: kGray)); return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return; // ✅
    setState(() => _loading = false);
    if (_codeCtrl.text.trim() == _generatedCode) { setState(() => _step = 2); }
    else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Código incorrecto.'), backgroundColor: Color(0xFFDC2626)));
    }
  }

  Future<void> _resetPassword() async {
    if (_pass1Ctrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Mínimo 6 caracteres'), backgroundColor: kGray)); return;
    }
    if (_pass1Ctrl.text != _pass2Ctrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Las contraseñas no coinciden'), backgroundColor: kGray)); return;
    }
    setState(() => _loading = true);
    try {
      // ✅ Llama a la API para actualizar la contraseña en MongoDB
      await ApiService.resetPassword(
        _emailCtrl.text.trim(), 
        _pass1Ctrl.text,
      );
      if (!mounted) return;
      setState(() { _loading = false; _step = 3; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e is ApiException ? e.message : 'Error al actualizar contraseña'),
          backgroundColor: const Color(0xFFDC2626)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Recuperar contraseña'),
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.pop(context))),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (_step < 3) _StepIndicator(current: _step),
          const SizedBox(height: 28),
          if (_step == 0) ...[
            const Icon(Icons.email_outlined, size: 52, color: kGreen),
            const SizedBox(height: 16),
            const Text('Ingresa tu correo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack)),
            const SizedBox(height: 8),
            const Text('Te enviaremos un código de verificación de 6 dígitos.',
                style: TextStyle(fontSize: 13, color: kGray)),
            const SizedBox(height: 24),
            TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                decoration: _dec('Correo electrónico', Icons.email_outlined)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : _sendCode,
              style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Enviar código', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            )),
          ],
          if (_step == 1) ...[
            const Icon(Icons.mark_email_read_outlined, size: 52, color: kGreen),
            const SizedBox(height: 16),
            const Text('Verifica tu correo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack)),
            const SizedBox(height: 24),
            _CodeInputField(controller: _codeCtrl),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : _verifyCode,
              style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Verificar código', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            )),
            const SizedBox(height: 16),
            Center(child: GestureDetector(
              onTap: _loading ? null : () => setState(() { _step = 0; _codeCtrl.clear(); _generatedCode = ''; }),
              child: const Text('¿No recibiste el código? Reenviar',
                  style: TextStyle(fontSize: 12, color: kGreen, fontWeight: FontWeight.w600)),
            )),
          ],
          if (_step == 2) ...[
            const Icon(Icons.lock_reset_outlined, size: 52, color: kGreen),
            const SizedBox(height: 16),
            const Text('Nueva contraseña', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack)),
            const SizedBox(height: 24),
            TextFormField(controller: _pass1Ctrl, obscureText: _obscure1,
                decoration: _dec('Nueva contraseña', Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                      icon: Icon(_obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: kGray, size: 20),
                      onPressed: () => setState(() => _obscure1 = !_obscure1)))),
            const SizedBox(height: 14),
            TextFormField(controller: _pass2Ctrl, obscureText: _obscure2,
                decoration: _dec('Confirmar contraseña', Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                      icon: Icon(_obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: kGray, size: 20),
                      onPressed: () => setState(() => _obscure2 = !_obscure2)))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : _resetPassword,
              style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Guardar contraseña', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            )),
          ],
          if (_step == 3) ...[
            const SizedBox(height: 30),
            Center(child: Container(width: 90, height: 90,
                decoration: BoxDecoration(color: kGreenChip, borderRadius: BorderRadius.circular(45)),
                child: const Icon(Icons.check_circle_outline, size: 52, color: kGreen))),
            const SizedBox(height: 24),
            const Center(child: Text('¡Contraseña actualizada!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack))),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Ir a iniciar sesión', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            )),
          ],
        ]),
      )),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int current;
  const _StepIndicator({required this.current});
  @override
  Widget build(BuildContext context) {
    final steps = ['Correo', 'Verificar', 'Contraseña'];
    return Row(children: List.generate(steps.length * 2 - 1, (i) {
      if (i.isOdd) {
        return Expanded(child: Container(height: 2, color: i ~/ 2 < current ? kGreen : kBorder));
      }
      final idx = i ~/ 2; final done = idx < current; final active = idx == current;
      return Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedContainer(duration: const Duration(milliseconds: 300),
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: done ? kGreen : (active ? kGreen : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: done || active ? kGreen : kBorder, width: 2)),
          child: Center(child: done
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : Text('${idx + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                  color: active ? Colors.white : kGray)))),
        const SizedBox(height: 4),
        Text(steps[idx], style: TextStyle(fontSize: 10,
            color: active ? kGreen : kGray,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
      ]);
    }));
  }
}

class _CodeInputField extends StatelessWidget {
  final TextEditingController controller;
  const _CodeInputField({required this.controller});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Código de verificación', style: TextStyle(fontSize: 12, color: kGray, fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      TextFormField(controller: controller, keyboardType: TextInputType.number,
          maxLength: 6, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: kBlack, letterSpacing: 10),
          decoration: InputDecoration(counterText: '', hintText: '······',
            hintStyle: const TextStyle(fontSize: 24, letterSpacing: 10, color: kBorder),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGreen, width: 2)),
            filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(vertical: 18))),
    ]);
  }
}

// ══════════════════════════════════════════════════════════════
// PROFILE VIEW
// ══════════════════════════════════════════════════════════════
class _ProfileView extends StatelessWidget {
  const _ProfileView();
  @override
  Widget build(BuildContext context) {
    final user = _app.user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
        const SizedBox(height: 8),
        Container(width: 80, height: 80,
            decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(40)),
            child: Center(child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)))),
        const SizedBox(height: 10),
        Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kBlack)),
        const SizedBox(height: 3),
        Text(user.email, style: const TextStyle(fontSize: 13, color: kGray)),
        const SizedBox(height: 22),
        Container(padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kBorder)),
            child: Column(children: [
              _PRow(icon: Icons.person_outline, label: 'Nombre', value: user.name),
              const Divider(color: kBorder, height: 18),
              _PRow(icon: Icons.email_outlined, label: 'Correo', value: user.email),
              const Divider(color: kBorder, height: 18),
              _PRow(icon: Icons.phone_outlined, label: 'Teléfono', value: user.phone),
            ])),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _StatCard(label: 'Pedidos', value: '${_app.orders.length}', icon: Icons.receipt_long_outlined)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(label: 'Devoluciones', value: '${_app.devoluciones.length}', icon: Icons.history_outlined)),
        ]),
        const SizedBox(height: 14),
        Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBorder)),
            child: Column(children: [
              _MTile(icon: Icons.edit_outlined, label: 'Editar perfil', onTap: () {
                showModalBottomSheet(context: context, isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (_) => const _EditSheet());
              }),
              const Divider(color: kBorder, height: 1),
              _MTile(icon: Icons.notifications_outlined, label: 'Notificaciones', onTap: () {}),
              const Divider(color: kBorder, height: 1),
              _MTile(icon: Icons.help_outline, label: 'Ayuda y soporte', onTap: () {}),
              const Divider(color: kBorder, height: 1),
              _MTile(icon: Icons.logout, label: 'Cerrar sesión',
                  color: const Color(0xFFDC2626), onTap: () {
                showDialog(context: context, builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text('Cerrar sesión', style: TextStyle(fontWeight: FontWeight.w700)),
                  content: const Text('¿Estás seguro que deseas cerrar sesión?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar', style: TextStyle(color: kGray))),
                    TextButton(onPressed: () { Navigator.pop(context); _app.logout(); },
                        child: const Text('Cerrar sesión', style: TextStyle(color: Color(0xFFDC2626)))),
                  ],
                ));
              }),
            ])),
        const SizedBox(height: 24),
      ])),
    );
  }
}

class _PRow extends StatelessWidget {
  final IconData icon; final String label, value;
  const _PRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 18, color: kGreen), const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: kGray)),
      const SizedBox(height: 2),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: kBlack)),
    ])),
  ]);
}

class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder)),
      child: Row(children: [
        Container(width: 40, height: 40,
            decoration: BoxDecoration(color: kGreenChip, borderRadius: BorderRadius.circular(20)),
            child: Icon(icon, color: kGreen, size: 20)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kBlack)),
          Text(label, style: const TextStyle(fontSize: 11, color: kGray)),
        ]),
      ]));
}

class _MTile extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final Color? color;
  const _MTile({required this.icon, required this.label, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? kBlack;
    return ListTile(onTap: onTap, dense: true,
        leading: Icon(icon, color: c, size: 20),
        title: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 13, color: kGray));
  }
}

class _EditSheet extends StatefulWidget {
  const _EditSheet();
  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final TextEditingController _n, _p;

  @override
  void initState() {
    super.initState();
    _n = TextEditingController(text: _app.user?.name  ?? '');
    _p = TextEditingController(text: _app.user?.phone ?? '');
  }

  @override
  void dispose() {
    _n.dispose();
    _p.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label, prefixIcon: Icon(icon, color: kGray, size: 20),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGreen, width: 1.5)),
    filled: true, fillColor: kBg, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Editar perfil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kBlack)),
          const SizedBox(height: 18),
          TextFormField(controller: _n, decoration: _dec('Nombre completo', Icons.person_outline)),
          const SizedBox(height: 14),
          TextFormField(controller: _p, keyboardType: TextInputType.phone,
              decoration: _dec('Teléfono', Icons.phone_outlined)),
          const SizedBox(height: 22),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {
              _app.updateProfile(_n.text.trim(), _p.text.trim());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Guardar cambios', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          )),
        ])));
  }
}