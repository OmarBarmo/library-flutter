import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/language_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/orders_provider.dart';
import 'my_orders_screen.dart';
import 'package:flutter/services.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  String _paymentMethodNote = '';

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  String _formatDefaultReturnDate() {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, now.day);
    final y = nextMonth.year.toString().padLeft(4, '0');
    final m = nextMonth.month.toString().padLeft(2, '0');
    final d = nextMonth.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _showFastSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text(message),
      ),
    );
  }

  Future<void> _openPaymentDialog(bool isAr) async {
    final controller = TextEditingController(text: _paymentMethodNote);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAr ? 'طرق الدفع' : 'Payment Methods'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: isAr
                ? 'دفع عند الاستلام (اختياري/مؤقت)'
                : 'Pay on pickup (placeholder)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(isAr ? 'حفظ' : 'Save'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() => _paymentMethodNote = result);
    }
  }

  void _submitOrder(BuildContext context) {
    final lang = context.read<LanguageProvider>();
    final isAr = lang.isArabic;
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final orders = context.read<OrdersProvider>();

    if (cart.items.isEmpty) {
      _showFastSnackBar(
        context,
        isAr ? 'السلة فارغة حالياً' : 'Your cart is empty',
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final userId = (auth.currentUser?['id'] as int?) ?? 1;
    final locationInfo = _locationController.text.trim();
    final returnDate = _formatDefaultReturnDate();

    final cartItems = cart.items.map((item) {
      final map = Map<String, dynamic>.from(item);
      final bookId = map['book_id'] ?? map['id'];
      final unitPrice = map['unit_price'] ?? map['price'] ?? 0;

      return <String, dynamic>{
        'book_id': bookId,
        'title': map['title'] ?? '',
        'quantity': map['quantity'] ?? 1,
        'unit_price': unitPrice,
        'return_date': map['return_date'] ?? returnDate,
      };
    }).toList();

    final orderId = orders.createOrder(
      userId: userId,
      locationInfo: locationInfo,
      cartItems: cartItems,
      paymentInfo: _paymentMethodNote,
    );

    // إذا كان عندك دالة إضافة إشعار في NotificationsProvider اربطها هنا بعد التأكد من اسمها
    final _ = context.read<NotificationsProvider>();

    cart.clearCart();
    _locationController.clear();
    _paymentMethodNote = '';

    _showFastSnackBar(
      context,
      isAr
          ? 'تم إرسال طلبية الاستعارة #$orderId بنجاح'
          : 'Borrow order #$orderId submitted',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0284C7);
    const bgSlate = Color(0xFFF8FAFC);

    final cart = context.watch<CartProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;
    final defaultReturnDate = _formatDefaultReturnDate();

    return Directionality(
      textDirection: lang.textDirection,
      child: Scaffold(
        backgroundColor: bgSlate,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(
            isAr ? 'طلبية الاستعارة' : 'Borrow Cart',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: cart.items.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                size: 60,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: 12),
              Text(
                isAr ? 'سلة الاستعارة فارغة' : 'Your cart is empty',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
        )
            : Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...List.generate(cart.items.length, (index) {
                final item = cart.items[index];
                final bookId = ((item['book_id'] ?? item['id']) as num).toInt();
                final title = '${item['title'] ?? ''}';
                final unitPrice =
                    ((item['unit_price'] ?? item['price']) as num?)?.toInt() ?? 0;
                final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                final maxQty =
                    (item['max_quantity'] as num?)?.toInt() ?? 99;
                final returnDate =
                    '${item['return_date'] ?? defaultReturnDate}';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => cart.removeBook(bookId),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFE11D48),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              title,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        isAr
                            ? 'موعد الإرجاع: $returnDate'
                            : 'Return date: $returnDate',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isAr
                                ? '${unitPrice * qty} ل.س'
                                : '${unitPrice * qty} SYP',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: primaryBlue,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => cart.decrementQuantity(bookId),
                                icon: const Icon(
                                  Icons.remove_circle_outline_rounded,
                                ),
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              IconButton(
                                onPressed: qty >= maxQty
                                    ? null
                                    : () => cart.incrementQuantity(bookId),
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 4),
              TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9٠-٩]')),
                ],
                decoration: InputDecoration(
                  labelText: isAr
                      ? 'الموقع / عنوان التسليم *'
                      : 'Location / Delivery Address *',
                  hintText: isAr
                      ? 'مثال: دمشق - الميدان - كلية الهندسة'
                      : 'e.g. Damascus - Al-Midan',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: primaryBlue,
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return isAr
                        ? 'الموقع مطلوب لإرسال طلبية الاستعارة'
                        : 'Location is required to submit the order';
                  }
                  if (text.length < 4) {
                    return isAr
                        ? 'أدخل عنواناً واضحاً (4 أحرف على الأقل)'
                        : 'Enter a valid address (at least 4 chars)';
                  }
                  if (RegExp(r'[0-9٠-٩]').hasMatch(text)) {
                    return isAr
                        ? 'يجب ألا يحتوي العنوان على أرقام'
                        : 'Address must not contain numbers';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _openPaymentDialog(isAr),
                icon: const Icon(Icons.credit_card_outlined),
                label: Text(
                  _paymentMethodNote.isEmpty
                      ? (isAr ? 'طرق الدفع' : 'Payment Methods')
                      : (isAr
                      ? 'الدفع: $_paymentMethodNote'
                      : 'Payment: $_paymentMethodNote'),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: primaryBlue,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isAr
                          ? '${cart.totalPrice} ل.س'
                          : '${cart.totalPrice} SYP',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: primaryBlue,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      isAr
                          ? 'الإجمالي (${cart.totalQuantity} نسخ)'
                          : 'Total (${cart.totalQuantity} copies)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _submitOrder(context),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryBlue,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isAr ? 'إرسال الطلبية' : 'Submit Order',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}