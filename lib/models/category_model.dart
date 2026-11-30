import 'package:flutter/material.dart';

class CategoryModel {
  static const defaults = <CategoryModel>[
    CategoryModel(
      id: 'cat_exp_food',
      name: 'Makan',
      iconName: 'restaurant',
      colorHex: '#E45B64',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_transport',
      name: 'Transport',
      iconName: 'directions_car',
      colorHex: '#253B80',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_shopping',
      name: 'Belanja',
      iconName: 'shopping_bag',
      colorHex: '#F59E0B',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_bills',
      name: 'Tagihan',
      iconName: 'receipt_long',
      colorHex: '#6366F1',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_entertainment',
      name: 'Hiburan',
      iconName: 'movie',
      colorHex: '#EC4899',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_health',
      name: 'Kesehatan',
      iconName: 'local_hospital',
      colorHex: '#10B981',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_education',
      name: 'Pendidikan',
      iconName: 'school',
      colorHex: '#0EA5E9',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_exp_other',
      name: 'Lainnya',
      iconName: 'more_horiz',
      colorHex: '#8A90A0',
      type: 'expense',
    ),
    CategoryModel(
      id: 'cat_inc_salary',
      name: 'Gaji',
      iconName: 'payments',
      colorHex: '#22A06B',
      type: 'income',
    ),
    CategoryModel(
      id: 'cat_inc_freelance',
      name: 'Freelance',
      iconName: 'work',
      colorHex: '#253B80',
      type: 'income',
    ),
    CategoryModel(
      id: 'cat_inc_invest',
      name: 'Investasi',
      iconName: 'trending_up',
      colorHex: '#10B981',
      type: 'income',
    ),
    CategoryModel(
      id: 'cat_inc_gift',
      name: 'Hadiah',
      iconName: 'card_giftcard',
      colorHex: '#F59E0B',
      type: 'income',
    ),
    CategoryModel(
      id: 'cat_inc_other',
      name: 'Lainnya',
      iconName: 'more_horiz',
      colorHex: '#8A90A0',
      type: 'income',
    ),
  ];

  final String id;
  final String name;
  final String iconName;
  final String colorHex;
  final String type; // 'income' atau 'expense'

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_name': iconName,
      'color_hex': colorHex,
      'type': type,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconName: map['icon_name'] as String,
      colorHex: map['color_hex'] as String,
      type: map['type'] as String,
    );
  }

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    final value = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
    return Color(value ?? 0xFF253B80);
  }

  IconData get iconData {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'receipt_long':
        return Icons.receipt_long_rounded;
      case 'movie':
        return Icons.movie_rounded;
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'more_horiz':
        return Icons.more_horiz_rounded;
      case 'payments':
        return Icons.payments_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'card_giftcard':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
