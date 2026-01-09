import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'go_router Package',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      routerConfig: router,
    );
  }
}

// GoRouter Configuration
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    // 1. Basic Route - Home Screen
    GoRoute(path: '/', name: 'home', builder: (context, state) => const HomeScreen()),

    // 2. Simple Route with Named Navigation
    GoRoute(path: '/settings', name: 'settings', builder: (context, state) => const SettingsScreen()),

    // 3. Path Parameters - Dynamic segments in URL
    GoRoute(
      path: '/user/:userId',
      name: 'user',
      builder: (context, state) {
        final userId = state.pathParameters['userId']!;
        return UserScreen(userId: userId);
      },
    ),

    // 4. Query Parameters - Data after ? in URL
    GoRoute(
      path: '/product-details',
      name: 'product-details',
      builder: (context, state) {
        final productId = state.uri.queryParameters['id'] ?? '';
        final productName = state.uri.queryParameters['name'] ?? '';
        return ProductDetailsScreen(productId: productId, productName: productName);
      },
    ),

    // 5. Nested Routes - Parent with children
    GoRoute(
      path: '/products',
      name: 'products',
      builder: (context, state) => const ProductsScreen(),
      routes: [
        // Child route becomes /products/reviews
        GoRoute(path: 'reviews', name: 'reviews', builder: (context, state) => const ReviewsScreen()),
      ],
    ),

    // 6. Route with onExit Guard - Confirm before leaving
    GoRoute(
      path: '/form',
      name: 'form',
      builder: (context, state) => const FormScreen(),
      onExit: (context, state) async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Unsaved Changes'),
            content: const Text('Leave without saving?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
            ],
          ),
        );
        return shouldExit ?? false;
      },
    ),

    // 7. Redirect - Old routes to new routes
    GoRoute(path: '/old-settings', redirect: (context, state) => '/settings'),

    // 8. Custom Page Transition
    GoRoute(
      path: '/modal',
      name: 'modal',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          child: const ModalScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      },
    ),
  ],
  // Global error handling
  errorBuilder: (context, state) => const ErrorScreen(),
);

// ========== HOME SCREEN ==========
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('go_router Package'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Card(
            elevation: 4,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade700]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GoRouter',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text('Declarative routing for Flutter', style: TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Feature Cards
          _buildFeatureCard(
            context,
            'Named Routes',
            'Navigate using route names',
            Icons.label,
            Colors.blue,
            () => context.pushNamed('settings'),
          ),
          _buildFeatureCard(
            context,
            'Path Parameters',
            'Dynamic URL: /user/:userId',
            Icons.person,
            Colors.green,
            () => context.push('/user/12345'),
          ),
          _buildFeatureCard(
            context,
            'Query Parameters',
            'Pass data: ?id=123&name=Product',
            Icons.search,
            Colors.orange,
            () => context.pushNamed('product-details', queryParameters: {'id': '101', 'name': 'Smart Watch'}),
          ),
          _buildFeatureCard(
            context,
            'Nested Routes',
            'Parent/child route structure',
            Icons.folder_open,
            Colors.purple,
            () => context.push('/products'),
          ),
          _buildFeatureCard(
            context,
            'Route Guards',
            'Confirm before leaving page',
            Icons.security,
            Colors.red,
            () => context.push('/form'),
          ),
          _buildFeatureCard(
            context,
            'Redirects',
            'Redirect old to new routes',
            Icons.shortcut,
            Colors.teal,
            () => context.push('/old-settings'),
          ),
          _buildFeatureCard(
            context,
            'Custom Transitions',
            'Animated page transitions',
            Icons.animation,
            Colors.pink,
            () => context.push('/modal'),
          ),
          _buildFeatureCard(
            context,
            'Navigation Methods',
            'push vs go vs pop',
            Icons.swap_horiz,
            Colors.indigo,
            () => _showNavigationDialog(context),
          ),

          const SizedBox(height: 24),

          // Info Card
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Key Features',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('✓ Type-safe navigation'),
                  const Text('✓ Deep linking support'),
                  const Text('✓ URL-based routing'),
                  const Text('✓ Nested routes'),
                  const Text('✓ Route guards'),
                  const Text('✓ Easy to test'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        subtitle: Text(description, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showNavigationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Navigation Methods'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• push() - Adds to stack', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('  Back button works ✓'),
            SizedBox(height: 8),
            Text('• go() - Replaces current'),
            Text('  Clears navigation stack'),
            SizedBox(height: 8),
            Text('• pop() - Go back'),
            SizedBox(height: 8),
            Text('• pushNamed() - Named route'),
            Text('• goNamed() - Named + replace'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}

// ========== SETTINGS SCREEN ==========
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, size: 80, color: Colors.blue),
            const SizedBox(height: 16),
            const Text('Settings Screen', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('Named Route: "settings"', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Text(
                'Navigation:\ncontext.pushNamed(\'settings\')',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== USER SCREEN ==========
class UserScreen extends StatelessWidget {
  const UserScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            const SizedBox(height: 16),
            Text('User ID: $userId', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Path Parameter Example', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  const Text('Route: /user/:userId', style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('URL: /user/$userId', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== PRODUCT DETAILS SCREEN ==========
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId, required this.productName});

  final String productId;
  final String productName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_bag, size: 80, color: Colors.orange),
            const SizedBox(height: 16),
            Text(productName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('ID: $productId', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('Query Parameter Example', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  const Text('Route: /product-details', style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    'Query: ?id=$productId&name=$productName',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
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

// ========== PRODUCTS SCREEN ==========
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.purple.shade50,
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.purple),
                SizedBox(width: 12),
                Expanded(child: Text('This screen has nested routes')),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart, size: 80, color: Colors.purple),
                  const SizedBox(height: 16),
                  const Text('Products Screen', style: TextStyle(fontSize: 24)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/products/reviews'),
                    icon: const Icon(Icons.star),
                    label: const Text('View Reviews (Nested Route)'),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(8)),
                    child: const Text(
                      'Parent: /products\nChild: /products/reviews',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ========== REVIEWS SCREEN ==========
class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('Product Reviews', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('Nested Route Example', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Text(
                'Full Path: /products/reviews',
                style: TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== FORM SCREEN ==========
class FormScreen extends StatelessWidget {
  const FormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.edit, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Form Screen', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('Route Guard Example', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Column(
                children: [
                  Text('🛡️ Protected Route', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    'Try to go back!\nYou\'ll see a confirmation dialog',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'onExit: (context, state) async { ... }',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11),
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

// ========== MODAL SCREEN ==========
class ModalScreen extends StatelessWidget {
  const ModalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.animation, size: 80, color: Colors.pink),
                const SizedBox(height: 16),
                const Text('Custom Transition', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Fade Animation', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(8)),
                  child: const Text(
                    'pageBuilder with\nFadeTransition',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => context.pop(), child: const Text('Close')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========== ERROR SCREEN ==========
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text('404 - Page Not Found', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('The page you are looking for doesn\'t exist', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => context.go('/'), child: const Text('Go Home')),
          ],
        ),
      ),
    );
  }
}
