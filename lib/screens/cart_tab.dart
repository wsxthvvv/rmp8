import 'package:flutter/material.dart';
import 'package:prakt8_shop/models/cart_item.dart';
import 'package:prakt8_shop/services/shop_repository.dart';

class CartTab extends StatelessWidget {
  const CartTab({
    super.key,
    required this.repository,
    required this.uid,
  });

  final ShopRepository repository;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: repository.watchCart(uid),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Ошибка корзины:\n${snap.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return const Center(
            child: Text('Корзина пуста. Добавьте товары во вкладке «Каталог».'),
          );
        }
        final total = items.fold<double>(0, (s, e) => s + e.lineTotal);
        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final c = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(c.name),
                      subtitle: Text('${c.price.toStringAsFixed(0)} ₽ за шт.'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => repository.setQuantity(
                              uid,
                              c.productId,
                              c.quantity - 1,
                            ),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${c.quantity}'),
                          IconButton(
                            onPressed: () => repository.setQuantity(
                              uid,
                              c.productId,
                              c.quantity + 1,
                            ),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            onPressed: () =>
                                repository.removeFromCart(uid, c.productId),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Material(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Итого: ${total.toStringAsFixed(0)} ₽',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
