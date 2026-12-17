import '../../core/utils/formatters.dart';
import '../models/canteen_settings_model.dart';
import '../models/daily_menu_model.dart';
import '../models/enums.dart';
import '../models/food_item_model.dart';
import '../models/notification_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';

class DemoData {
  DemoData._();

  static List<UserModel> initialUsers() => const [
        UserModel(
          id: 'u_emp_1',
          employeeCode: 'EMP-1024',
          name: 'Aarav Sharma',
          email: 'aarav.sharma@apexcorp.com',
          department: 'Engineering',
          designation: 'Senior Software Engineer',
          role: UserRole.employee,
          isActive: true,
          dietaryPreference: 'Veg',
          phone: '+1 555-0142',
        ),
        UserModel(
          id: 'u_emp_2',
          employeeCode: 'EMP-1058',
          name: 'Maya Patel',
          email: 'maya.patel@apexcorp.com',
          department: 'Product',
          designation: 'Product Manager',
          role: UserRole.employee,
          isActive: true,
          dietaryPreference: 'Vegan',
          phone: '+1 555-0189',
        ),
        UserModel(
          id: 'u_emp_3',
          employeeCode: 'EMP-1102',
          name: 'Liam O\'Connor',
          email: 'liam.oconnor@apexcorp.com',
          department: 'Design',
          designation: 'UI/UX Lead',
          role: UserRole.employee,
          isActive: true,
          dietaryPreference: 'No Restrictions',
          phone: '+1 555-0194',
        ),
        UserModel(
          id: 'u_emp_4',
          employeeCode: 'EMP-1145',
          name: 'Sophia Chen',
          email: 'sophia.chen@apexcorp.com',
          department: 'Finance',
          designation: 'Financial Analyst',
          role: UserRole.employee,
          isActive: true,
          dietaryPreference: 'Veg',
          phone: '+1 555-0167',
        ),
        UserModel(
          id: 'u_emp_5',
          employeeCode: 'EMP-1180',
          name: 'Noah Williams',
          email: 'noah.williams@apexcorp.com',
          department: 'Operations',
          designation: 'Facilities Coordinator',
          role: UserRole.employee,
          isActive: false,
          dietaryPreference: 'No Restrictions',
          phone: '+1 555-0123',
        ),
        UserModel(
          id: 'u_admin_1',
          employeeCode: 'ADM-001',
          name: 'Elena Vance',
          email: 'elena.vance@apexcorp.com',
          department: 'Canteen Operations',
          designation: 'Canteen Manager',
          role: UserRole.admin,
          isActive: true,
          dietaryPreference: 'No Restrictions',
          phone: '+1 555-0101',
        ),
      ];

  static List<FoodItemModel> initialFoodItems() => const [
        // Breakfast
        FoodItemModel(
          id: 'f_bf_1',
          name: 'Avocado & Poached Egg Toast',
          description:
              'Sourdough toast topped with smashed avocado, poached egg, and microgreens.',
          category: 'Mains',
          price: 4.50,
          stockQuantity: 24,
          lowStockThreshold: 8,
          calories: 380,
          dietaryType: DietaryType.veg,
          mealTypes: [MealType.breakfast],
          emoji: '🥑',
        ),
        FoodItemModel(
          id: 'f_bf_2',
          name: 'Steel-Cut Berry Oatmeal',
          description:
              'Warm oats with blueberries, chia seeds, toasted almonds, and maple drizzle.',
          category: 'Bowls',
          price: 3.50,
          stockQuantity: 30,
          lowStockThreshold: 10,
          calories: 310,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.breakfast],
          emoji: '🥣',
        ),
        FoodItemModel(
          id: 'f_bf_3',
          name: 'Masala Idli & Sambar',
          description:
              'Steamed rice cakes served with spiced lentil stew and coconut chutney.',
          category: 'Traditional',
          price: 3.75,
          stockQuantity: 6, // Low stock for demo!
          lowStockThreshold: 10,
          calories: 340,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.breakfast],
          emoji: '🍛',
        ),
        FoodItemModel(
          id: 'f_bf_4',
          name: 'Chicken Sausage Croissant',
          description:
              'Flaky butter croissant with grilled chicken sausage and cheddar.',
          category: 'Bakery',
          price: 4.75,
          stockQuantity: 18,
          lowStockThreshold: 6,
          calories: 460,
          dietaryType: DietaryType.nonVeg,
          mealTypes: [MealType.breakfast],
          emoji: '🥐',
        ),

        // Lunch
        FoodItemModel(
          id: 'f_ln_1',
          name: 'Grilled Herb Chicken Bowl',
          description:
              'Herb-marinated chicken breast with quinoa, roasted peppers, and tzatziki.',
          category: 'Power Bowls',
          price: 7.50,
          stockQuantity: 35,
          lowStockThreshold: 10,
          calories: 540,
          dietaryType: DietaryType.nonVeg,
          mealTypes: [MealType.lunch, MealType.dinner],
          emoji: '🍗',
        ),
        FoodItemModel(
          id: 'f_ln_2',
          name: 'Paneer Tikka Thali',
          description:
              'Char-grilled cottage cheese in tomato gravy, jeera rice, dal, and 2 rotis.',
          category: 'Thali & Combos',
          price: 6.75,
          stockQuantity: 28,
          lowStockThreshold: 8,
          calories: 620,
          dietaryType: DietaryType.veg,
          mealTypes: [MealType.lunch, MealType.dinner],
          emoji: '🍲',
        ),
        FoodItemModel(
          id: 'f_ln_3',
          name: 'Mediterranean Falafel Wrap',
          description:
              'Crispy chickpea falafel, hummus, pickled turnips, and greens in lavash.',
          category: 'Wraps',
          price: 5.75,
          stockQuantity: 7, // Low stock!
          lowStockThreshold: 10,
          calories: 470,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.lunch],
          emoji: '🌯',
        ),
        FoodItemModel(
          id: 'f_ln_4',
          name: 'Teriyaki Salmon & Greens',
          description:
              'Pan-seared salmon fillet with sesame broccoli and steamed jasmine rice.',
          category: 'Mains',
          price: 8.90,
          stockQuantity: 15,
          lowStockThreshold: 5,
          calories: 580,
          dietaryType: DietaryType.nonVeg,
          mealTypes: [MealType.lunch, MealType.dinner],
          emoji: '🐟',
        ),
        FoodItemModel(
          id: 'f_ln_5',
          name: 'Roasted Pumpkin & Lentil Soup',
          description:
              'Velvety spiced pumpkin soup with toasted sourdough croutons.',
          category: 'Soups & Salads',
          price: 4.25,
          stockQuantity: 22,
          lowStockThreshold: 8,
          calories: 290,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.lunch, MealType.dinner],
          emoji: '🥗',
        ),

        // Dinner
        FoodItemModel(
          id: 'f_dn_1',
          name: 'Thai Green Curry & Jasmine Rice',
          description:
              'Aromatic coconut green curry with tofu, bamboo shoots, and Thai basil.',
          category: 'Mains',
          price: 6.50,
          stockQuantity: 20,
          lowStockThreshold: 8,
          calories: 510,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.dinner],
          emoji: '🍜',
        ),
        FoodItemModel(
          id: 'f_dn_2',
          name: 'Classic Margherita Flatbread',
          description:
              'Stone-baked flatbread with San Marzano tomatoes, mozzarella, and basil.',
          category: 'Mains',
          price: 5.50,
          stockQuantity: 4, // Low stock!
          lowStockThreshold: 8,
          calories: 490,
          dietaryType: DietaryType.veg,
          mealTypes: [MealType.dinner],
          emoji: '🍕',
        ),

        // Beverages / Sides across meals
        FoodItemModel(
          id: 'f_bv_1',
          name: 'Cold Brew Iced Coffee',
          description: '18-hour steeped single-origin Arabica cold brew.',
          category: 'Beverages',
          price: 2.25,
          stockQuantity: 45,
          lowStockThreshold: 12,
          calories: 15,
          dietaryType: DietaryType.vegan,
          mealTypes: [MealType.breakfast, MealType.lunch],
          emoji: '☕',
        ),
        FoodItemModel(
          id: 'f_bv_2',
          name: 'Fresh Mango Lassi',
          description: 'Chilled Alphonso mango yogurt smoothie with cardamom.',
          category: 'Beverages',
          price: 2.75,
          stockQuantity: 19,
          lowStockThreshold: 8,
          calories: 190,
          dietaryType: DietaryType.veg,
          mealTypes: [MealType.lunch, MealType.dinner],
          emoji: '🥭',
        ),
      ];

  static List<DailyMenuModel> initialDailyMenus(DateTime now) {
    final todayKey = Formatters.dateKey(now);
    return [
      DailyMenuModel(
        id: 'menu_${todayKey}_breakfast',
        dateKey: todayKey,
        mealType: MealType.breakfast,
        foodItemIds: ['f_bf_1', 'f_bf_2', 'f_bf_3', 'f_bf_4', 'f_bv_1'],
        isPublished: true,
        isLocked: false,
        notes: 'Fresh morning batch served hot until 10:00 AM.',
      ),
      DailyMenuModel(
        id: 'menu_${todayKey}_lunch',
        dateKey: todayKey,
        mealType: MealType.lunch,
        foodItemIds: [
          'f_ln_1',
          'f_ln_2',
          'f_ln_3',
          'f_ln_4',
          'f_ln_5',
          'f_bv_1',
          'f_bv_2',
        ],
        isPublished: true,
        isLocked: false,
        notes: 'Chef special: Paneer Tikka Thali & Grilled Herb Chicken Bowl.',
      ),
      DailyMenuModel(
        id: 'menu_${todayKey}_dinner',
        dateKey: todayKey,
        mealType: MealType.dinner,
        foodItemIds: [
          'f_dn_1',
          'f_dn_2',
          'f_ln_1',
          'f_ln_2',
          'f_ln_5',
          'f_bv_2',
        ],
        isPublished: true,
        isLocked: false,
        notes: 'Evening express counter open from 6:30 PM.',
      ),
    ];
  }

  static List<ReservationModel> initialReservations(DateTime now) {
    final todayKey = Formatters.dateKey(now);
    final yesterdayKey =
        Formatters.dateKey(now.subtract(const Duration(days: 1)));

    return [
      ReservationModel(
        id: 'res_1',
        bookingId: 'BK-20261125-001',
        userId: 'u_emp_1',
        userName: 'Aarav Sharma',
        employeeCode: 'EMP-1024',
        department: 'Engineering',
        dateKey: todayKey,
        mealType: MealType.lunch,
        items: const [
          ReservationItem(
            foodItemId: 'f_ln_2',
            foodName: 'Paneer Tikka Thali',
            unitPrice: 6.75,
            quantity: 1,
            emoji: '🍲',
          ),
          ReservationItem(
            foodItemId: 'f_bv_2',
            foodName: 'Fresh Mango Lassi',
            unitPrice: 2.75,
            quantity: 1,
            emoji: '🥭',
          ),
        ],
        status: ReservationStatus.reserved,
        createdAt: now.subtract(const Duration(hours: 2)),
        specialNotes: 'Less spicy gravy please.',
      ),
      ReservationModel(
        id: 'res_2',
        bookingId: 'BK-20261125-002',
        userId: 'u_emp_2',
        userName: 'Maya Patel',
        employeeCode: 'EMP-1058',
        department: 'Product',
        dateKey: todayKey,
        mealType: MealType.lunch,
        items: const [
          ReservationItem(
            foodItemId: 'f_ln_3',
            foodName: 'Mediterranean Falafel Wrap',
            unitPrice: 5.75,
            quantity: 1,
            emoji: '🌯',
          ),
        ],
        status: ReservationStatus.preparing,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 30)),
      ),
      ReservationModel(
        id: 'res_3',
        bookingId: 'BK-20261125-003',
        userId: 'u_emp_3',
        userName: 'Liam O\'Connor',
        employeeCode: 'EMP-1102',
        department: 'Design',
        dateKey: todayKey,
        mealType: MealType.breakfast,
        items: const [
          ReservationItem(
            foodItemId: 'f_bf_4',
            foodName: 'Chicken Sausage Croissant',
            unitPrice: 4.75,
            quantity: 1,
            emoji: '🥐',
          ),
          ReservationItem(
            foodItemId: 'f_bv_1',
            foodName: 'Cold Brew Iced Coffee',
            unitPrice: 2.25,
            quantity: 1,
            emoji: '☕',
          ),
        ],
        status: ReservationStatus.ready,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      ReservationModel(
        id: 'res_4',
        bookingId: 'BK-20261124-019',
        userId: 'u_emp_1',
        userName: 'Aarav Sharma',
        employeeCode: 'EMP-1024',
        department: 'Engineering',
        dateKey: yesterdayKey,
        mealType: MealType.lunch,
        items: const [
          ReservationItem(
            foodItemId: 'f_ln_5',
            foodName: 'Roasted Pumpkin & Lentil Soup',
            unitPrice: 4.25,
            quantity: 1,
            emoji: '🥗',
          ),
        ],
        status: ReservationStatus.completed,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      ReservationModel(
        id: 'res_5',
        bookingId: 'BK-20261124-014',
        userId: 'u_emp_4',
        userName: 'Sophia Chen',
        employeeCode: 'EMP-1145',
        department: 'Finance',
        dateKey: yesterdayKey,
        mealType: MealType.dinner,
        items: const [
          ReservationItem(
            foodItemId: 'f_dn_2',
            foodName: 'Classic Margherita Flatbread',
            unitPrice: 5.50,
            quantity: 1,
            emoji: '🍕',
          ),
        ],
        status: ReservationStatus.cancelled,
        createdAt: now.subtract(const Duration(days: 1, hours: 5)),
      ),
    ];
  }

  static List<NotificationModel> initialNotifications(DateTime now) => [
        NotificationModel(
          id: 'notif_1',
          userId: 'u_emp_1',
          title: 'Reservation Confirmed',
          message:
              'Your Lunch reservation BK-20261125-001 (Paneer Tikka Thali, Fresh Mango Lassi) is confirmed.',
          type: NotificationType.reservation,
          createdAt: now.subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        NotificationModel(
          id: 'notif_2',
          userId: 'all',
          title: 'Today\'s Menus Published',
          message:
              'Breakfast, Lunch, and Dinner menus for today are now live. Reserve before cutoff!',
          type: NotificationType.menuPublished,
          createdAt: now.subtract(const Duration(hours: 5)),
          isRead: false,
        ),
        NotificationModel(
          id: 'notif_3',
          userId: 'u_emp_3',
          title: 'Order Ready for Pickup',
          message:
              'Booking BK-20261125-003 is ready at Counter 2. Enjoy your meal!',
          type: NotificationType.orderStatus,
          createdAt: now.subtract(const Duration(minutes: 45)),
          isRead: false,
        ),
      ];

  static CanteenSettingsModel initialSettings() =>
      CanteenSettingsModel.defaults();
}
