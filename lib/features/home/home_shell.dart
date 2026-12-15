import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../dashboard/dashboard_page.dart';
import '../design/design_center_page.dart';
import '../orders/order_form_dialog.dart';
import '../orders/orders_page.dart';
import '../profile/profile_page.dart';
import '../sales/sale_form_dialog.dart';
import '../sales/sales_page.dart';
import 'home_tab.dart';

/// Estructura principal: barra superior, pestañas inferiores y botón de acción.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = HomeTab.dashboard;

  static const _titles = [
    'Resumen',
    'Pedidos',
    'Centro de diseño',
    'Ventas',
    'Mi cuenta',
  ];

  void _go(int index) => setState(() => _index = index);

  Widget? _floatingButton() => switch (_index) {
        HomeTab.orders => FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => addOrderFlow(context),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo pedido'),
          ),
        HomeTab.sales => FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => addSaleFlow(context),
            icon: const Icon(Icons.add),
            label: const Text('Registrar venta'),
          ),
        _ => null,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.dashboard_customize_rounded, color: AppColors.violet),
              const SizedBox(width: 10),
              const Text('VK Desk', style: TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  _titles[_index],
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: () => confirmSignOut(context),
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        // IndexedStack conserva cada pestaña viva: no se pierde el scroll,
        // la búsqueda ni los filtros al cambiar de sección.
        body: IndexedStack(
          index: _index,
          children: [
            DashboardPage(onNavigate: _go),
            const OrdersPage(),
            const DesignCenterPage(),
            const SalesPage(),
            const ProfilePage(),
          ],
        ),
        floatingActionButton: _floatingButton(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Pedidos',
            ),
            NavigationDestination(
              icon: Icon(Icons.design_services_outlined),
              label: 'Diseño',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              label: 'Ventas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Cuenta',
            ),
          ],
        ),
      );
}
