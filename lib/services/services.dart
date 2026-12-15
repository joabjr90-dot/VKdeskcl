import 'auth_service.dart';
import 'orders_repository.dart';
import 'sales_repository.dart';

/// Punto único de acceso a los servicios. Son perezosos: no tocan Firebase
/// hasta que se usan por primera vez (después de `Firebase.initializeApp`).
class Services {
  Services._();

  static final AuthService auth = AuthService();
  static final OrdersRepository orders = OrdersRepository();
  static final SalesRepository sales = SalesRepository();
}
