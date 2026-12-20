import 'package:flutter/material.dart';

class CategoryIconOption {
  final String key;
  final String name;
  final IconData icon;
  final String group;

  const CategoryIconOption({
    required this.key,
    required this.name,
    required this.icon,
    required this.group,
  });
}

class CategoryIcons {
  static const List<CategoryIconOption> options = [
    // Общие
    CategoryIconOption(key: 'folder', name: 'Папка', icon: Icons.folder_rounded, group: 'Общие'),
    CategoryIconOption(key: 'bookmark', name: 'Закладка', icon: Icons.bookmark_rounded, group: 'Общие'),
    CategoryIconOption(key: 'label', name: 'Метка', icon: Icons.label_rounded, group: 'Общие'),
    CategoryIconOption(key: 'star', name: 'Избранное', icon: Icons.star_rounded, group: 'Общие'),
    CategoryIconOption(key: 'flag', name: 'Флаг', icon: Icons.flag_rounded, group: 'Общие'),
    CategoryIconOption(key: 'favorite', name: 'Сердце', icon: Icons.favorite_rounded, group: 'Общие'),
    CategoryIconOption(key: 'check_circle', name: 'Готово', icon: Icons.check_circle_rounded, group: 'Общие'),
    CategoryIconOption(key: 'lightbulb', name: 'Идея', icon: Icons.lightbulb_rounded, group: 'Общие'),
    CategoryIconOption(key: 'bolt', name: 'Энергия', icon: Icons.bolt_rounded, group: 'Общие'),
    CategoryIconOption(key: 'tag', name: 'Тег', icon: Icons.tag_rounded, group: 'Общие'),

    // Дом и быт
    CategoryIconOption(key: 'home', name: 'Дом', icon: Icons.home_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'cleaning', name: 'Уборка', icon: Icons.cleaning_services_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'kitchen', name: 'Кухня', icon: Icons.kitchen_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'weekend', name: 'Гостиная', icon: Icons.weekend_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'bed', name: 'Спальня', icon: Icons.bed_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'pets', name: 'Питомцы', icon: Icons.pets_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'plants', name: 'Растения', icon: Icons.local_florist_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'tools', name: 'Инструменты', icon: Icons.build_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'water', name: 'Вода', icon: Icons.water_drop_rounded, group: 'Дом и быт'),
    CategoryIconOption(key: 'laundry', name: 'Стирка', icon: Icons.dry_cleaning_rounded, group: 'Дом и быт'),

    // Работа и учеба
    CategoryIconOption(key: 'work', name: 'Работа', icon: Icons.work_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'school', name: 'Учёба', icon: Icons.school_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'book', name: 'Книга', icon: Icons.menu_book_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'laptop', name: 'Ноутбук', icon: Icons.laptop_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'business', name: 'Бизнес', icon: Icons.business_center_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'assignment', name: 'Задание', icon: Icons.assignment_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'event', name: 'Календарь', icon: Icons.event_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'code', name: 'Код', icon: Icons.code_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'science', name: 'Наука', icon: Icons.science_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'calculate', name: 'Расчеты', icon: Icons.calculate_rounded, group: 'Работа и учёба'),
    CategoryIconOption(key: 'edit', name: 'Заметки', icon: Icons.edit_rounded, group: 'Работа и учёба'),

    // Спорт и здоровье
    CategoryIconOption(key: 'fitness', name: 'Спорт', icon: Icons.fitness_center_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'run', name: 'Бег', icon: Icons.directions_run_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'basketball', name: 'Баскетбол', icon: Icons.sports_basketball_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'pool', name: 'Бассейн', icon: Icons.pool_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'medical', name: 'Здоровье', icon: Icons.medical_services_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'spa', name: 'Спа', icon: Icons.spa_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'mind', name: 'Медитация', icon: Icons.self_improvement_rounded, group: 'Спорт и здоровье'),
    CategoryIconOption(key: 'food', name: 'Питание', icon: Icons.restaurant_rounded, group: 'Спорт и здоровье'),

    // Покупки и финансы
    CategoryIconOption(key: 'shopping', name: 'Покупки', icon: Icons.shopping_bag_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'cart', name: 'Корзина', icon: Icons.shopping_cart_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'mall', name: 'Магазин', icon: Icons.local_mall_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'card', name: 'Карта', icon: Icons.credit_card_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'money', name: 'Деньги', icon: Icons.payments_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'receipt', name: 'Чек', icon: Icons.receipt_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'savings', name: 'Сбережения', icon: Icons.savings_rounded, group: 'Покупки и финансы'),
    CategoryIconOption(key: 'discount', name: 'Скидки', icon: Icons.local_offer_rounded, group: 'Покупки и финансы'),

    // Транспорт и поездки
    CategoryIconOption(key: 'car', name: 'Авто', icon: Icons.directions_car_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'flight', name: 'Самолет', icon: Icons.flight_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'train', name: 'Поезд', icon: Icons.train_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'bike', name: 'Велосипед', icon: Icons.directions_bike_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'gas', name: 'Топливо', icon: Icons.local_gas_station_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'luggage', name: 'Багаж', icon: Icons.luggage_rounded, group: 'Транспорт и поездки'),
    CategoryIconOption(key: 'map', name: 'Карта', icon: Icons.map_rounded, group: 'Транспорт и поездки'),

    // Хобби и развлечения
    CategoryIconOption(key: 'palette', name: 'Творчество', icon: Icons.palette_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'music', name: 'Музыка', icon: Icons.music_note_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'games', name: 'Игры', icon: Icons.sports_esports_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'camera', name: 'Фото', icon: Icons.photo_camera_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'headphones', name: 'Наушники', icon: Icons.headset_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'movie', name: 'Кино', icon: Icons.movie_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'puzzle', name: 'Пазл', icon: Icons.extension_rounded, group: 'Хобби и отдых'),
    CategoryIconOption(key: 'party', name: 'Праздник', icon: Icons.celebration_rounded, group: 'Хобби и отдых'),
  ];

  static IconData getIcon(String? key) {
    if (key == null || key.isEmpty) {
      return Icons.folder_rounded;
    }
    final option = options.firstWhere(
      (o) => o.key == key,
      orElse: () => options.first,
    );
    return option.icon;
  }

  static String getName(String? key) {
    if (key == null || key.isEmpty) {
      return 'Без иконки';
    }
    final option = options.firstWhere(
      (o) => o.key == key,
      orElse: () => options.first,
    );
    return option.name;
  }
}
