import 'package:go_router/go_router.dart';

import '../auth/change_password_page.dart';
import '../auth/login_page.dart';
import '../auth/welcome_page.dart';
import '../owner/facilities/facility_page.dart';
import '../owner/owner_home.dart';
import '../owner/rooms/room_page.dart';
import '../owner/tenants/tenant_page.dart';
import '../tenant/profile/profile_page.dart';
import '../tenant/rooms/vacant_room_page.dart';
import '../tenant/tenant_home.dart';
import '../owner/invoices/invoice_page.dart';
import '../owner/settings/setting_page.dart';
import '../tenant/invoices/tenant_invoice_page.dart';
import '../owner/payments/payment_page.dart';
import '../owner/expenses/expense_page.dart';
import '../tenant/damages/damage_list_page.dart';
import '../owner/damages/damage_page.dart';
import '../owner/dashboard/dashboard_page.dart';
import '../owner/ratings/owner_rating_page.dart';
import '../tenant/payments/payment_history_page.dart';
import '../tenant/ratings/tenant_rating_page.dart';
import 'api_client.dart';
import 'auth_store.dart';

GoRouter buildRouter(AuthStore auth, ApiClient api) {
  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // Pengguna belum login hanya boleh membuka welcome dan login.
      if (!auth.loggedIn) {
        if (loc == '/welcome' || loc == '/login') {
          return null;
        }
        return '/welcome';
      }

      // Pengguna wajib mengganti password.
      if (auth.mustChangePassword) {
        return loc == '/change-password' ? null : '/change-password';
      }

      // Arahkan pengguna berdasarkan role.
      final home = auth.role == 'owner' ? '/owner' : '/tenant';

      if (loc == '/welcome' || loc == '/login' || loc == '/change-password') {
        return home;
      }

      if (auth.role == 'owner' && loc.startsWith('/tenant')) {
        return home;
      }

      if (auth.role == 'tenant' && loc.startsWith('/owner')) {
        return home;
      }

      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomePage()),
      GoRoute(
        path: '/login',
        builder: (_, __) => LoginPage(auth: auth, api: api),
      ),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => ChangePasswordPage(auth: auth, api: api),
      ),
      GoRoute(
        path: '/owner',
        builder: (_, __) => OwnerHome(auth: auth),
        routes: [
          GoRoute(
            path: 'facilities',
            builder: (_, __) => FacilityPage(api: api),
          ),
          GoRoute(
            path: 'rooms',
            builder: (_, __) => RoomPage(api: api),
          ),
          GoRoute(
            path: 'tenants',
            builder: (_, __) => TenantPage(api: api),
          ),
          GoRoute(
            path: 'invoices',
            builder: (_, __) => InvoicePage(api: api),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, __) => SettingPage(api: api, auth: auth),
          ),
          GoRoute(
            path: 'payments',
            builder: (_, __) => PaymentPage(api: api),
          ),
          GoRoute(
            path: 'expenses',
            builder: (_, __) => ExpensePage(api: api),
          ),
          GoRoute(
            path: 'damages',
            builder: (_, __) => OwnerDamagePage(api: api),
          ),
          GoRoute(
            path: 'dashboard',
            builder: (_, __) => DashboardPage(api: api),
          ),
          GoRoute(
            path: 'ratings',
            builder: (_, __) => OwnerRatingPage(api: api),
          ),
        ],
      ),
      GoRoute(
        path: '/tenant',
        builder: (_, __) => TenantHome(auth: auth, api: api,),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (_, __) => ProfilePage(api: api, auth: auth),
          ),
          GoRoute(
            path: 'rooms',
            builder: (_, __) => VacantRoomPage(api: api),
          ),
          GoRoute(
            path: 'invoices',
            builder: (_, __) => TenantInvoicePage(api: api),
          ),
          GoRoute(
            path: 'damages',
            builder: (_, __) => DamageListPage(api: api),
          ),
          GoRoute(
            path: 'payments',
            builder: (_, __) => PaymentHistoryPage(api: api),
          ),
          GoRoute(
            path: 'ratings',
            builder: (_, __) => TenantRatingPage(api: api),
          ),
        ],
      ),
    ],
  );
}
