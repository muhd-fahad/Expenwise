import '../../domain/entities/category.dart';
import '../../domain/enums/transaction_type.dart';

abstract final class DefaultCategories {
  static const List<Category> values = [
    // Expense categories

    Category(
      id: 'expense_food',
      name: 'Food',
      type: TransactionType.expense,
      iconKey: 'restaurant',
      colorValue: 0xFFE58B34,
    ),

    Category(
      id: 'expense_transport',
      name: 'Transport',
      type: TransactionType.expense,
      iconKey: 'transport',
      colorValue: 0xFF397AC7,
    ),

    Category(
      id: 'expense_shopping',
      name: 'Shopping',
      type: TransactionType.expense,
      iconKey: 'shopping',
      colorValue: 0xFFA15DC5,
    ),

    Category(
      id: 'expense_groceries',
      name: 'Groceries',
      type: TransactionType.expense,
      iconKey: 'groceries',
      colorValue: 0xFF409866,
    ),

    Category(
      id: 'expense_bills',
      name: 'Bills',
      type: TransactionType.expense,
      iconKey: 'bills',
      colorValue: 0xFF64748B,
    ),

    Category(
      id: 'expense_healthcare',
      name: 'Healthcare',
      type: TransactionType.expense,
      iconKey: 'healthcare',
      colorValue: 0xFFDC6262,
    ),

    Category(
      id: 'expense_entertainment',
      name: 'Entertainment',
      type: TransactionType.expense,
      iconKey: 'entertainment',
      colorValue: 0xFF6366C6,
    ),

    Category(
      id: 'expense_education',
      name: 'Education',
      type: TransactionType.expense,
      iconKey: 'education',
      colorValue: 0xFF159EA0,
    ),

    Category(
      id: 'expense_travel',
      name: 'Travel',
      type: TransactionType.expense,
      iconKey: 'travel',
      colorValue: 0xFF399ED0,
    ),

    Category(
      id: 'expense_housing',
      name: 'Housing',
      type: TransactionType.expense,
      iconKey: 'housing',
      colorValue: 0xFF99755D,
    ),

    Category(
      id: 'expense_other',
      name: 'Other',
      type: TransactionType.expense,
      iconKey: 'other',
      colorValue: 0xFF78838E,
    ),

    // Income categories
    Category(
      id: 'income_salary',
      name: 'Salary',
      type: TransactionType.income,
      iconKey: 'salary',
      colorValue: 0xFF16866A,
    ),

    Category(
      id: 'income_freelance',
      name: 'Freelance',
      type: TransactionType.income,
      iconKey: 'freelance',
      colorValue: 0xFF397AC7,
    ),

    Category(
      id: 'income_business',
      name: 'Business',
      type: TransactionType.income,
      iconKey: 'business',
      colorValue: 0xFF99755D,
    ),

    Category(
      id: 'income_gifts',
      name: 'Gifts',
      type: TransactionType.income,
      iconKey: 'gift',
      colorValue: 0xFFA15DC5,
    ),

    Category(
      id: 'income_other',
      name: 'Other',
      type: TransactionType.income,
      iconKey: 'other',
      colorValue: 0xFF78838E,
    ),
  ];
}
