enum TreeLevel { seedling, sapling, tree, bigTree, legendary }

extension TreeLevelInfo on TreeLevel {
  String get name {
    switch (this) {
      case TreeLevel.seedling:   return 'Саженец';
      case TreeLevel.sapling:    return 'Деревце';
      case TreeLevel.tree:       return 'Дерево';
      case TreeLevel.bigTree:    return 'Большое дерево';
      case TreeLevel.legendary:  return 'Великое дерево';
    }
  }

  String get emoji {
    switch (this) {
      case TreeLevel.seedling:   return '🌱';
      case TreeLevel.sapling:    return '🌿';
      case TreeLevel.tree:       return '🌲';
      case TreeLevel.bigTree:    return '🌳';
      case TreeLevel.legendary:  return '👑';
    }
  }

  static TreeLevel fromHealth(int health) {
    if (health <= 20) return TreeLevel.seedling;
    if (health <= 45) return TreeLevel.sapling;
    if (health <= 65) return TreeLevel.tree;
    if (health <= 85) return TreeLevel.bigTree;
    return TreeLevel.legendary;
  }
}
