class MockData {

  static const String demoOtpCode = '123456';
  static const int otpResendSeconds = 60;
  static const int otpExpiryMinutes = 5;

  static final Map<String, Map<String, dynamic>> otpRecords = {
    '0912345678': {
      'code': demoOtpCode,
      'expires_at': DateTime.now().add(const Duration(minutes: 5)),
      'attempts': 0,
      'verified': false,
    },
  };
  static var users = [
    {
      'id': 1,
      'name': 'عمر برمو',
      'phone': '0912345678',
      'password': 'password123',
      'role': 'borrower',
    },
    {
      'id': 2,
      'name': 'أحمد علي',
      'phone': '0998765432',
      'password': 'password123',
      'role': 'borrower',
    },
  ];

  static final Map<int, Map<String, dynamic>> profiles = {
    1: {
      'user_id': 1,
      'first_name': 'عمر',
      'last_name': 'برمو',
      'bio': 'طالب هندسة معلوماتية - مستعير في مكتبة الجامعة',
      'birth_date': '2004-05-12',
    },
    2: {
      'user_id': 2,
      'first_name': 'أحمد',
      'last_name': 'علي',
      'bio': 'عضو مكتبة جامعية',
      'birth_date': '2003-11-20',
    },
  };

  static var categories = [
    'الكل',
    'برمجة',
    'روايات',
    'تاريخ',
    'تطوير ذات',
  ];

  static var books = [
    {
      'id': 1,
      'category_id': 1,
      'title': 'الخوارزميات وهياكل البيانات',
      'author': 'أحمد السالم',
      'category': 'برمجة',
      'price': 15000,
      'quantity': 4,
      'description': 'شرح عملي ومبسط للخوارزميات الأساسية وهياكل البيانات.',
      'created_at': '2026-11-01',
      'cover_url': null,
      'is_favorite': true,
    },
    {
      'id': 2,
      'category_id': 1,
      'title': 'أساسيات Flutter و Dart',
      'author': 'خالد المنصور',
      'category': 'برمجة',
      'price': 20000,
      'quantity': 2,
      'description': 'دليل سريع لبناء واجهات الموبايل في Flutter.',
      'created_at': '2026-1-01',
      'cover_url': null,
      'is_favorite': false,
    },
    {
      'id': 3,
      'category_id': 2,
      'title': 'أرض زيكولا',
      'author': 'عمرو عبد الحميد',
      'category': 'روايات',
      'price': 12000,
      'quantity': 6,
      'description': 'رواية خيالية معروفة.',
      'created_at': '2026-4-01',
      'cover_url': null,
      'is_favorite': true,
    },
    {
      'id': 4,
      'category_id': 3,
      'title': 'تاريخ دمشق الحديث',
      'author': 'سمير الحلبي',
      'category': 'تاريخ',
      'price': 18000,
      'quantity': 3,
      'description': 'ملخص تاريخي وثقافي عن دمشق.',
      'created_at': '2026-7-01',
      'cover_url': null,
      'is_favorite': false,
    },
    {
      'id': 5,
      'category_id': 4,
      'title': 'العادات الذرية',
      'author': 'جيمس كلير',
      'category': 'تطوير ذات',
      'price': 16000,
      'quantity': 5,
      'description': 'أفكار عملية لبناء العادات اليومية.',
      'created_at': '2026-9-01',
      'cover_url': null,
      'is_favorite': false,
    },
  ];

  static final List orders = [
  {
  'id': 101,
  'user_id': 1,
  'status': 'قيد التحضير',
  'payment_status': 'غير مدفوع',
  'location_info': 'دمشق - الميدان - كلية الهندسة المعلوماتية',
  'payment_info': '',
  'created_at': '2026-12-15',
  'items': [
  {
  'order_id': 101,
  'book_id': 1,
  'title': 'الخوارزميات وهياكل البيانات',
  'quantity': 1,
  'unit_price': 15000,
  'return_date': '2027-01-15',
  },
  ],
  },
  {
  'id': 88,
  'user_id': 1,
  'status': 'مستلمة',
  'payment_status': 'مدفوع',
  'location_info': 'مكتبة الجامعة المركزية',
  'payment_info': '',
  'created_at': '2026-09-10',
  'items': [
  {
  'order_id': 88,
  'book_id': 3,
  'title': 'أرض زيكولا',
  'quantity': 1,
  'unit_price': 12000,
  'return_date': '2026-10-10',
  },
  ],
  },
  {
  'id': 74,
  'user_id': 1,
  'status': 'ملغاة',
  'payment_status': 'غير مدفوع',
  'location_info': 'دمشق - الميدان',
  'payment_info': '',
  'created_at': '2026-08-02',
  'items': [
  {
  'order_id': 74,
  'book_id': 4,
  'title': 'تاريخ دمشق الحديث',
  'quantity': 1,
  'unit_price': 18000,
  'return_date': '2026-09-02',
  },
  ],
  },
  ];

  static final List notifications = [
  {
  'id': 1,
  'user_id': 1,
  'order_id': 101,
  'title': 'تحديث حالة الطلب #101',
  'message': 'طلبك حالياً قيد التحضير لدى أمين المكتبة.',
  'is_read': false,
  'created_at': '2026-12-15',
  },
  {
  'id': 2,
  'user_id': 1,
  'order_id': 88,
  'title': 'اكتمل إرجاع الطلب #88',
  'message': 'تم تسجيل استلام الكتب في الأرشيف بنجاح.',
  'is_read': true,
  'created_at': '2026-10-10',
  },
  ];
}