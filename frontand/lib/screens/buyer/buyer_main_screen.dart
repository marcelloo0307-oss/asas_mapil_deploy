import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/cart_service.dart';
import '../../l10n/app_strings.dart';
import 'buyer_home_tab.dart';
import 'buyer_explore_tab.dart';
import 'cart_screen.dart';
import 'order_history_tab.dart';
import 'buyer_profile_tab.dart';

class BuyerMainScreen extends StatefulWidget {
  final int initialIndex;
  const BuyerMainScreen({super.key, this.initialIndex = 0});

  @override
  State<BuyerMainScreen> createState() => _BuyerMainScreenState();
}

class _BuyerMainScreenState extends State<BuyerMainScreen> {
  late int _currentIndex;
  String? _filterCategory;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final cartService = CartService();

    final tabs = [
      BuyerHomeTab(
        onNavigateToCart: () => setState(() => _currentIndex = 2),
        onSelectCategory: (cat) {
          setState(() {
            _filterCategory = cat;
            _currentIndex = 1;
          });
        },
      ),
      BuyerExploreTab(initialCategory: _filterCategory),
      const CartScreen(),
      const OrderHistoryTab(),
      BuyerProfileTab(
        onNavigateToOrders: () => setState(() => _currentIndex = 3),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFF1E3D3), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ListenableBuilder(
          listenable: cartService,
          builder: (context, _) {
            final cartCount = cartService.totalItemCount;

            return BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: Colors.white,
              selectedItemColor: AppTheme.primaryOrange,
              unselectedItemColor: const Color(0xFFAFA295),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  activeIcon: const Icon(Icons.home_rounded),
                  label: S.t('nav_home'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.explore_outlined),
                  activeIcon: const Icon(Icons.explore_rounded),
                  label: S.t('nav_explore'),
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    backgroundColor: AppTheme.primaryOrange,
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  activeIcon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    backgroundColor: AppTheme.primaryOrange,
                    child: const Icon(Icons.shopping_bag_rounded),
                  ),
                  label: S.t('nav_cart'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.receipt_long_outlined),
                  activeIcon: const Icon(Icons.receipt_long_rounded),
                  label: S.t('nav_orders'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline_rounded),
                  activeIcon: const Icon(Icons.person_rounded),
                  label: S.t('nav_profile'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

