import 'database_helper.dart';
import 'repositories/item_repository.dart';
import 'repositories/user_repository.dart';
import 'models/item_model.dart';
import 'models/user_model.dart';

/// Database initializer for setting up sample data
class DatabaseInitializer {
  /// Initialize database with sample data if needed
  static Future<void> initialize() async {
    try {
      // Ensure database is initialized
      await DatabaseHelper.instance.database;
      final userRepo = UserRepository();
      final itemRepo = ItemRepository();

      // Check if users already exist
      final userCount = await userRepo.getUserCount();
      if (userCount == 0) {
        // Create admin user
        await _createAdminUser(userRepo);
      }

      // Check if items already exist
      final itemCount = await itemRepo.getItemCount();
      if (itemCount == 0) {
        // Load sample items
        await _loadSampleItems(itemRepo);
      }
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  /// Create admin user
  static Future<void> _createAdminUser(UserRepository userRepo) async {
    final adminUser = User(
      userName: 'Admin',
      userEmail: 'admin@admin.com',
      userPassword: 'admin1234',
      userPhone: null,
    );

    try {
      await userRepo.insertUser(adminUser);
      print('Admin user created successfully');
    } catch (e) {
      // If admin already exists, that's okay
      print('Admin user creation: $e');
    }
  }

  /// Load sample items into database
  static Future<void> _loadSampleItems(ItemRepository itemRepo) async {
    final sampleItems = [
      Item(
        itemName: 'بى كوكونت شيكولاته بجوز الهند اكسترا كاكاو',
        itemPrice: 6.25,
        itemBarcode: '6223007374118',
        itemCategory: 'شيكولاته',
        stockQuantity: 50,
      ),
      Item(
        itemName: 'الفان ترافل بار كريسبى',
        itemPrice: 5.00,
        itemBarcode: '6223005611543',
        itemCategory: 'شيكولاته',
        stockQuantity: 30,
      ),
      Item(
        itemName: 'هيمتو بار شيكولاته',
        itemPrice: 6.00,
        itemBarcode: '6624000443700',
        itemCategory: 'شيكولاته',
        stockQuantity: 40,
      ),
      Item(
        itemName: 'مورو نوجا بالكراميل مغطاه بالشيكولاته',
        itemPrice: 12.00,
        itemBarcode: '7622202205859',
        itemCategory: 'شيكولاته',
        stockQuantity: 25,
      ),
      Item(
        itemName: 'جلاكسي فلوتس اصابع شيكولاته',
        itemPrice: 4.50,
        itemBarcode: '6221134010657',
        itemCategory: 'شيكولاته',
        stockQuantity: 60,
      ),
      Item(
        itemName: 'كورونا شيكولاتة ميلك قطعة واحدة',
        itemPrice: 15.50,
        itemBarcode: '6221073011241',
        itemCategory: 'شيكولاته',
        stockQuantity: 20,
      ),
      Item(
        itemName: 'جلاكسي ميلك',
        itemPrice: 11.00,
        itemBarcode: '6221134009613',
        itemCategory: 'شيكولاته',
        stockQuantity: 35,
      ),
      Item(
        itemName: 'كادبوري شيكولاته سي دي ام وسط بندق',
        itemPrice: 9.25,
        itemBarcode: '7622202032516',
        itemCategory: 'شيكولاته',
        stockQuantity: 45,
      ),
      Item(
        itemName: 'اولكر فينجر بسكويت سادة',
        itemPrice: 10.00,
        itemBarcode: '6222024102407',
        itemCategory: 'بسكويت',
        stockQuantity: 70,
      ),
      Item(
        itemName: 'فرسكا بلوك كابتشينو',
        itemPrice: 6.50,
        itemBarcode: '6223000496312',
        itemCategory: 'بسكويت',
        stockQuantity: 55,
      ),
      Item(
        itemName: 'اوريو الاصلى 3ق',
        itemPrice: 4.75,
        itemBarcode: '7622202213205',
        itemCategory: 'بسكويت',
        stockQuantity: 80,
      ),
      Item(
        itemName: 'اوريو الاصلى 6ق',
        itemPrice: 8.75,
        itemBarcode: '7622202213281',
        itemCategory: 'بسكويت',
        stockQuantity: 50,
      ),
      Item(
        itemName: 'تايجر سوبر فلفل حلو 20-30جم',
        itemPrice: 5.00,
        itemBarcode: '6223000508572',
        itemCategory: 'شيبسي',
        stockQuantity: 100,
      ),
      Item(
        itemName: 'تايجر سوبر شيبسي طماطم 20-30جم',
        itemPrice: 5.00,
        itemBarcode: '6223000508602',
        itemCategory: 'شيبسي',
        stockQuantity: 100,
      ),
      Item(
        itemName: 'شيبسي كبير اللمة بطاطس بالشطة و الليمون 63-73جم',
        itemPrice: 9.50,
        itemBarcode: '6221031490675',
        itemCategory: 'شيبسي',
        stockQuantity: 60,
      ),
      Item(
        itemName: 'بيج شيبس بريميوم ملح و خل 45-55جم',
        itemPrice: 9.75,
        itemBarcode: '6222035205814',
        itemCategory: 'شيبسي',
        stockQuantity: 45,
      ),
      Item(
        itemName: 'كرانشي بطعم الفراخ 10ج 70-80جم',
        itemPrice: 9.50,
        itemBarcode: '6221031003691',
        itemCategory: 'شيبسي',
        stockQuantity: 40,
      ),
      Item(
        itemName: 'بيك رولز ميكس جبنة وسط 5ج 25جم',
        itemPrice: 4.75,
        itemBarcode: '6223000492369',
        itemCategory: 'سناكس',
        stockQuantity: 65,
      ),
      Item(
        itemName: 'جاجوار كريشين تشيز بولز 45-55جم',
        itemPrice: 9.50,
        itemBarcode: '6222035204848',
        itemCategory: 'سناكس',
        stockQuantity: 50,
      ),
      Item(
        itemName: 'جاجوار ستيكس تشيزبرجر 35-43جم',
        itemPrice: 5.00,
        itemBarcode: '6222035204558',
        itemCategory: 'سناكس',
        stockQuantity: 55,
      ),
    ];

    await itemRepo.insertItems(sampleItems);
    print('Sample items loaded successfully');
  }
}

