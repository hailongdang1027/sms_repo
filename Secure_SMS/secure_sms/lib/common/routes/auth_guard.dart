// import 'package:auto_route/auto_route.dart';
//
// class AuthGuard extends AutoRouteGuard {
//   AuthGuard();
//
//   @override
//   void onNavigation(NavigationResolver resolver, StackRouter router) {
//     resolver.next(true);
//     if (isLoggedIn()) {
//       // User is authenticated, allow navigation
//       resolver.next(true);
//     } else {
//       // User is not authenticated, redirect to login page
//       router.push(const SignupRoute());
//     }
//   }
// }
