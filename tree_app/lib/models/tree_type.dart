enum TreeType { pine, oak, jacaranda }

extension TreeTypeInfo on TreeType {
  String get displayName {
    switch (this) {
      case TreeType.pine: return 'Сосна';
      case TreeType.oak: return 'Дуб';
      case TreeType.jacaranda: return 'Жакаранда';
    }
  }

  String get description {
    switch (this) {
      case TreeType.pine: return 'Стройная ёлка. Растёт ввысь,\nустойчива к холодам.';
      case TreeType.oak: return 'Могучий дуб. Широкая крона,\nтолстый ствол.';
      case TreeType.jacaranda: return 'Цветущее дерево. Фиолетовые\nцветы при расцвете.';
    }
  }
}
