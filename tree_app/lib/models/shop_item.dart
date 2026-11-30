enum ShopItemId {
  fertilizer,
  superFertilizer,
  unlockOak,
  unlockJacaranda,
}

class ShopItem {
  final ShopItemId id;
  final String emoji;
  final String title;
  final String description;
  final int price;

  const ShopItem({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.price,
  });

  static const List<ShopItem> catalog = [
    ShopItem(
      id: ShopItemId.fertilizer,
      emoji: '🌿',
      title: 'Удобрение',
      description: '+15 здоровья дереву прямо сейчас',
      price: 20,
    ),
    ShopItem(
      id: ShopItemId.superFertilizer,
      emoji: '💎',
      title: 'Суперудобрение',
      description: '+30 здоровья дереву прямо сейчас',
      price: 50,
    ),
    ShopItem(
      id: ShopItemId.unlockOak,
      emoji: '🌳',
      title: 'Разблокировать Дуб',
      description: 'Открыть второе дерево за монеты',
      price: 100,
    ),
    ShopItem(
      id: ShopItemId.unlockJacaranda,
      emoji: '🌸',
      title: 'Разблокировать Жакаранду',
      description: 'Открыть третье дерево за монеты',
      price: 250,
    ),
  ];
}
