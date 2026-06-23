import 'package:flutter/material.dart';
import 'package:ag_mall/screens/cart/Cart_Screen.dart';

class SubscriptionCartScreen extends StatelessWidget {
  const SubscriptionCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Subscription cart flow disabled project-wide.
    return const CartScreen();
  }
}
