import 'package:go_router/go_router.dart';

import '../../presentation/pages/product_detail_page.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ProductDetailPage(),
    ),
  ],
);