import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'operations_hub.dart';

void main() => runApp(ChangeNotifierProvider(create: (_) => AppState(), child: const WassilApp()));

abstract final class C {
  static const navy = Color(0xFF142C46), teal = Color(0xFF16B8A6), bg = Color(0xFFF4F7FA);
  static const ink = Color(0xFF172B3A), muted = Color(0xFF718096), line = Color(0xFFE5EBF0);
  static const amber = Color(0xFFF5A623);
}

enum Service { food, grocery, parcel, pharmacy, ride, custom }
extension ServiceUi on Service {
  String get label => switch (this) {
    Service.food => 'مطاعم', Service.grocery => 'بقالة', Service.parcel => 'طرود',
    Service.pharmacy => 'صيدلية', Service.ride => 'مشوار', Service.custom => 'طلب خاص'
  };
  IconData get icon => switch (this) {
    Service.food => Icons.restaurant, Service.grocery => Icons.shopping_basket,
    Service.parcel => Icons.inventory_2, Service.pharmacy => Icons.medical_services,
    Service.ride => Icons.route, Service.custom => Icons.edit_note
  };
}

enum OrderStatus { received, preparing, assigned, onWay, delivered }
extension StatusUi on OrderStatus {
  String get label => switch (this) {
    OrderStatus.received => 'تم استلام الطلب', OrderStatus.preparing => 'قيد التحضير',
    OrderStatus.assigned => 'تم إسناد المندوب', OrderStatus.onWay => 'في الطريق',
    OrderStatus.delivered => 'تم التوصيل'
  };
}

class Shop {
  const Shop(this.name, this.category, this.rating, this.fee, this.icon);
  final String name, category;
  final double rating, fee;
  final IconData icon;
}
class Order {
  Order(this.id, this.service, this.pickup, this.dropoff, this.details, this.payment, this.total);
  final String id, pickup, dropoff, details, payment;
  final Service service;
  final double total;
  OrderStatus status = OrderStatus.received;
}
class Address {
  Address(this.name, this.value);
  final String name, value;
}
class CartEntry {
  CartEntry(this.shop, this.quantity);
  final Shop shop;
  int quantity;
  double get lineTotal => shop.fee * quantity;
}
class AppState extends ChangeNotifier {
  final shops = const [
    Shop('مطعم مذاق', 'وجبات ومأكولات', 4.8, 500, Icons.lunch_dining),
    Shop('سوبر ماركت المدينة', 'بقالة واحتياجات يومية', 4.6, 300, Icons.storefront),
    Shop('صيدلية الشفاء', 'صيدلية ومنتجات صحية', 4.7, 250, Icons.medical_services),
    Shop('متجر الهدايا', 'طرود وهدايا', 4.5, 400, Icons.card_giftcard),
  ];
  final orders = <Order>[];
  final cart = <CartEntry>[];
  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);
  double get cartTotal => cart.fold(0.0, (sum, item) => sum + item.lineTotal);
  final addresses = [Address('المنزل', 'صنعاء، شارع حدة'), Address('العمل', 'صنعاء، شارع الزبيري')];
  int tab = 0;
  String name = 'ضيف وصّل', email = '', location = 'صنعاء، اليمن';
  bool loggedIn = false;
  void setTab(int v) { tab = v; notifyListeners(); }
  void login(String n, String e) { name = n; email = e; loggedIn = true; notifyListeners(); }
  void logout() { name = 'ضيف وصّل'; email = ''; loggedIn = false; notifyListeners(); }
  void addAddress(String n, String v) { addresses.add(Address(n, v)); notifyListeners(); }
  void addShop(Shop shop) {
    CartEntry? found;
    for (final item in cart) {
      if (item.shop.name == shop.name) { found = item; break; }
    }
    if (found == null) { cart.add(CartEntry(shop, 1)); } else { found.quantity++; }
    notifyListeners();
  }
  void changeCart(CartEntry item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) cart.remove(item);
    notifyListeners();
  }
  void clearCart() { cart.clear(); notifyListeners(); }
  Order createOrder(Service s, String from, String to, String details, String payment, double fee) {
    final o = Order('WS-' + DateTime.now().millisecondsSinceEpoch.toString().substring(7), s, from, to, details, payment, fee);
    orders.insert(0, o); tab = 1; notifyListeners(); return o;
  }
  void advance(Order o) { if (o.status.index < OrderStatus.delivered.index) o.status = OrderStatus.values[o.status.index + 1]; notifyListeners(); }
}

class WassilApp extends StatelessWidget {
  const WassilApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'وصّل | WASSIL', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: C.teal, primary: C.navy, secondary: C.teal),
      appBarTheme: const AppBarTheme(backgroundColor: C.bg, foregroundColor: C.navy, elevation: 0),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: C.line))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.all(15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: C.teal, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: Shell()),
  );
}

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AppState>(builder: (_, s, __) => Scaffold(
    body: IndexedStack(index: s.tab, children: const [HomePage(), OrdersPage(), WalletPage(), ProfilePage()]),
    bottomNavigationBar: NavigationBar(selectedIndex: s.tab, onDestinationSelected: s.setTab, destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
      NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'طلباتي'),
      NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'المحفظة'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
    ]),
  ));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
    Consumer<AppState>(builder: (_, s, __) => Row(children: [
      const CircleAvatar(backgroundColor: C.navy, child: Icon(Icons.local_shipping, color: Colors.white)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('موقع التوصيل', style: TextStyle(color: C.muted, fontSize: 11)),
        InkWell(onTap: () => editLocation(context, s), child: Text(s.location, style: const TextStyle(fontWeight: FontWeight.bold))),
      ])),
      IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())), icon: Badge(label: Text(s.cartCount.toString()), isLabelVisible: s.cartCount > 0, child: const Icon(Icons.shopping_cart_outlined))),
      IconButton(onPressed: () => msg(context, 'لا توجد إشعارات جديدة'), icon: const Icon(Icons.notifications_none)),
    ])),
    const SizedBox(height: 20),
    const Text('أهلاً بك! ماذا تريد أن نوصّل؟', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: C.ink)),
    const SizedBox(height: 14),
    const TextField(readOnly: true, decoration: InputDecoration(hintText: 'ابحث عن متجر أو خدمة أو منتج', prefixIcon: Icon(Icons.search))),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [C.navy, Color(0xFF24516B)]), borderRadius: BorderRadius.circular(20)),
      child: const Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('عرض خاص', style: TextStyle(color: C.amber, fontWeight: FontWeight.bold)),
        SizedBox(height: 8), Text('توصيلك الأول علينا!', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
        Text('اطلب الآن واستمتع بخدمات وصّل', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])), Icon(Icons.local_shipping, color: C.teal, size: 55)])),
    const SizedBox(height: 22),
    const Headline('خدماتنا'),
    const SizedBox(height: 12),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.08,
      children: Service.values.map((v) => InkWell(onTap: () => openService(context, v), child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: C.line)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(v.icon, color: C.teal, size: 27), const SizedBox(height: 7), Text(v.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))])))).toList()),
    const SizedBox(height: 22),
    const Headline('متاجر وخدمات قريبة'),
    const SizedBox(height: 10),
    ...context.watch<AppState>().shops.map((shop) => Card(child: ListTile(
      leading: CircleAvatar(backgroundColor: C.teal.withValues(alpha: .12), child: Icon(shop.icon, color: C.navy)),
      title: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(shop.category + '  •  ★ ' + shop.rating.toString()),
      trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(shop.fee.toStringAsFixed(0) + ' ر.ي', style: const TextStyle(color: C.teal, fontWeight: FontWeight.bold)),
        const Text('رسوم التوصيل', style: TextStyle(fontSize: 9, color: C.muted)),
        IconButton(onPressed: () { context.read<AppState>().addShop(shop); msg(context, 'تمت إضافة ' + shop.name + ' إلى السلة'); }, icon: const Icon(Icons.add_shopping_cart, color: C.teal)),
      ]),
      onTap: () { context.read<AppState>().addShop(shop); msg(context, 'تمت الإضافة إلى السلة'); },
    ))),
  ]));
}

class Headline extends StatelessWidget {
  const Headline(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800));
}

class ServiceForm extends StatefulWidget {
  const ServiceForm({super.key, required this.service});
  final Service service;
  @override
  State<ServiceForm> createState() => _ServiceFormState();
}
class _ServiceFormState extends State<ServiceForm> {
  final from = TextEditingController(), to = TextEditingController(), details = TextEditingController();
  String size = 'متوسط';
  @override
  void dispose() { from.dispose(); to.dispose(); details.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('طلب ' + widget.service.label)), body: ListView(padding: const EdgeInsets.all(18), children: [
    Text('حدد تفاصيل طلب ' + widget.service.label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 18),
    TextField(controller: from, decoration: const InputDecoration(labelText: 'موقع الاستلام', prefixIcon: Icon(Icons.my_location))),
    const SizedBox(height: 14),
    TextField(controller: to, decoration: const InputDecoration(labelText: 'موقع التسليم', prefixIcon: Icon(Icons.location_on_outlined))),
    if (widget.service == Service.parcel) ...[
      const SizedBox(height: 14),
      DropdownButtonFormField<String>(value: size, decoration: const InputDecoration(labelText: 'حجم الطرد'), items: ['صغير', 'متوسط', 'كبير'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (x) => setState(() => size = x ?? 'متوسط')),
    ],
    const SizedBox(height: 14),
    TextField(controller: details, maxLines: 3, decoration: const InputDecoration(labelText: 'وصف الطلب وملاحظات')),
    const SizedBox(height: 22),
    ElevatedButton(onPressed: () {
      if (from.text.trim().isEmpty || to.text.trim().isEmpty) { msg(context, 'يرجى إدخال موقعي الاستلام والتسليم'); return; }
      Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutPage(service: widget.service, from: from.text.trim(), to: to.text.trim(), details: details.text + (widget.service == Service.parcel ? ' • الحجم: ' + size : ''))));
    }, child: const Text('متابعة إلى الدفع')),
  ]));
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.service, required this.from, required this.to, required this.details});
  final Service service;
  final String from, to, details;
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}
class _CheckoutPageState extends State<CheckoutPage> {
  String payment = 'الدفع عند الاستلام';
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('إتمام الطلب')), body: ListView(padding: const EdgeInsets.all(18), children: [
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('ملخص التوصيل', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), Text('الاستلام: ' + widget.from), const SizedBox(height: 8),
      Text('التسليم: ' + widget.to), if (widget.details.isNotEmpty) Text('التفاصيل: ' + widget.details),
    ]))),
    const SizedBox(height: 18),
    const Headline('طريقة الدفع'),
    ...['الدفع عند الاستلام', 'محفظة وصّل', 'بطاقة / دفع إلكتروني'].map((v) => RadioListTile<String>(value: v, groupValue: payment, onChanged: (x) => setState(() => payment = x!), title: Text(v), secondary: Icon(v.contains('محفظة') ? Icons.account_balance_wallet : v.contains('بطاقة') ? Icons.credit_card : Icons.payments))),
    const Card(child: ListTile(title: Text('رسوم التوصيل التقديرية'), trailing: Text('700 ر.ي', style: TextStyle(fontWeight: FontWeight.bold, color: C.teal)), subtitle: Text('قد تختلف حسب المسافة والطلب'))),
    const SizedBox(height: 18),
    ElevatedButton(onPressed: () {
      if (payment != 'الدفع عند الاستلام') { msg(context, 'سيتم تفعيل هذه الوسيلة بعد ربط بوابة الدفع'); return; }
      final appState = context.read<AppState>();
      final order = appState.createOrder(widget.service, widget.from, widget.to, widget.details, payment, 700);
      appState.clearCart();
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => TrackingPage(order: order)), (r) => r.isFirst);
    }, child: const Text('تأكيد الطلب')),
  ]));
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('سلة الطلبات')),
    body: Consumer<AppState>(builder: (_, s, __) => s.cart.isEmpty
      ? const Empty(icon: Icons.shopping_cart_outlined, text: 'سلتك فارغة، أضف متجراً من الصفحة الرئيسية')
      : ListView(padding: const EdgeInsets.all(18), children: [
        ...s.cart.map((item) => Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: C.teal.withValues(alpha: .12), child: Icon(item.shop.icon, color: C.navy)),
          title: Text(item.shop.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(item.shop.fee.toStringAsFixed(0) + ' ر.ي × ' + item.quantity.toString()),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: () => s.changeCart(item, -1), icon: const Icon(Icons.remove_circle_outline)),
            Text(item.quantity.toString()),
            IconButton(onPressed: () => s.changeCart(item, 1), icon: const Icon(Icons.add_circle_outline)),
          ]),
        ))),
        Card(child: ListTile(title: const Text('الإجمالي التقديري'), trailing: Text(s.cartTotal.toStringAsFixed(0) + ' ر.ي', style: const TextStyle(fontWeight: FontWeight.w800, color: C.teal)))),
        ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutPage(
          service: Service.food, from: s.cart.map((x) => x.shop.name).join('، '),
          to: s.location, details: s.cart.map((x) => x.shop.name + ' × ' + x.quantity.toString()).join('، '),
        ))), child: const Text('متابعة إلى إتمام الطلب')),
      ])),
  );
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: Consumer<AppState>(builder: (_, s, __) => ListView(padding: const EdgeInsets.all(18), children: [
    const Headline('طلباتي'), const Text('تابع حالة جميع طلباتك', style: TextStyle(color: C.muted)),
    const SizedBox(height: 14),
    if (s.orders.isEmpty) const Empty(icon: Icons.receipt_long, text: 'لا توجد طلبات حتى الآن'),
    ...s.orders.map((o) => Card(child: ListTile(
      title: Text(o.service.label + ' • ' + o.id, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(o.pickup + ' ← ' + o.dropoff + '\n' + o.status.label),
      isThreeLine: true,
      trailing: IconButton(icon: const Icon(Icons.map_outlined, color: C.teal), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrackingPage(order: o)))),
    ))),
  ])));
}

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key, required this.order});
  final Order order;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تتبع الطلب')), body: Consumer<AppState>(builder: (_, s, __) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(height: 165, decoration: BoxDecoration(color: const Color(0xFFE0F0EC), borderRadius: BorderRadius.circular(20)), child: const Stack(alignment: Alignment.center, children: [
      Icon(Icons.map_outlined, size: 95, color: Color(0xFF9BC8C0)),
      Positioned(top: 25, right: 55, child: Icon(Icons.location_on, size: 32, color: C.teal)),
      Positioned(bottom: 20, left: 55, child: Icon(Icons.store, size: 27, color: C.navy)),
      Positioned(bottom: 9, child: Text('معاينة خريطة — تتطلب ربط خرائط حية', style: TextStyle(fontSize: 10, color: C.ink))),
    ])),
    const SizedBox(height: 18),
    Text('رقم الطلب: ' + order.id, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
    const SizedBox(height: 12),
    Card(child: Column(children: OrderStatus.values.map((status) => ListTile(
      leading: Icon(status.index <= order.status.index ? Icons.check_circle : Icons.radio_button_unchecked, color: status.index <= order.status.index ? C.teal : C.muted),
      title: Text(status.label, style: TextStyle(fontWeight: status == order.status ? FontWeight.bold : FontWeight.normal)),
    )).toList())),
    const Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('مندوب وصّل'), subtitle: Text('تظهر بيانات المندوب بعد إسناد الطلب'), trailing: Icon(Icons.phone_outlined))),
    if (order.status != OrderStatus.delivered) ElevatedButton(onPressed: () => s.advance(order), child: const Text('محاكاة تحديث الحالة للتجربة')),
  ])));
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
    const Headline('المحفظة والعروض'),
    const SizedBox(height: 14),
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.account_balance_wallet, color: C.teal, size: 34), SizedBox(height: 15),
      Text('رصيد المحفظة', style: TextStyle(color: Colors.white70)),
      Text('0 ر.ي', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
      Text('يتم تفعيل المحفظة عند ربط بوابة الدفع.', style: TextStyle(color: Colors.white70, fontSize: 11)),
    ])),
    const SizedBox(height: 18),
    const Headline('قسائم الخصم'),
    const Card(child: ListTile(leading: Icon(Icons.local_offer, color: C.amber), title: Text('خصم ترحيبي'), subtitle: Text('استخدم الرمز WASSIL10 عند توفر المتاجر المشاركة'))),
  ]));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: Consumer<AppState>(builder: (_, s, __) => ListView(padding: const EdgeInsets.all(18), children: [
    const Headline('حسابي'), const Text('إدارة بياناتك وعناوينك', style: TextStyle(color: C.muted)),
    const SizedBox(height: 14),
    Card(child: ListTile(leading: const CircleAvatar(backgroundColor: C.navy, child: Icon(Icons.person, color: Colors.white)), title: Text(s.name), subtitle: Text(s.loggedIn ? s.email : 'لم تسجل الدخول'), trailing: !s.loggedIn ? TextButton(onPressed: () => authDialog(context, s), child: const Text('دخول')) : null)),
    const SizedBox(height: 16), const Headline('عناويني'),
    ...s.addresses.map((a) => Card(child: ListTile(leading: const Icon(Icons.location_on, color: C.teal), title: Text(a.name), subtitle: Text(a.value)))),
    OutlinedButton.icon(onPressed: () => addressDialog(context, s), icon: const Icon(Icons.add_location_alt), label: const Text('إضافة عنوان')),
    const SizedBox(height: 12),
    Card(child: ListTile(
      leading: const Icon(Icons.dashboard_customize, color: C.teal),
      title: const Text('لوحات المندوب والمتجر والإدارة والعروض'),
      subtitle: const Text('واجهات تشغيل تجريبية ومعلومات التكامل'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OperationsHubPage())),
    )),
    const Card(child: Column(children: [
      ListTile(leading: Icon(Icons.language), title: Text('اللغة'), subtitle: Text('العربية — دعم الإنجليزية ضمن التطوير')),
      Divider(height: 1), ListTile(leading: Icon(Icons.dark_mode_outlined), title: Text('المظهر'), subtitle: Text('الوضع الفاتح')),
      Divider(height: 1), ListTile(leading: Icon(Icons.support_agent), title: Text('المساعدة والدعم')),
    ])),
    if (s.loggedIn) OutlinedButton.icon(onPressed: s.logout, icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')),
  ])));
}

class Empty extends StatelessWidget {
  const Empty({super.key, required this.icon, required this.text});
  final IconData icon; final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(35), child: Column(children: [Icon(icon, size: 55, color: C.muted), const SizedBox(height: 12), Text(text, style: const TextStyle(color: C.muted))]));
}

void openService(BuildContext context, Service s) => Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceForm(service: s)));
void msg(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

void editLocation(BuildContext context, AppState s) {
  final c = TextEditingController(text: s.location);
  showDialog(context: context, builder: (_) => AlertDialog(title: const Text('تغيير الموقع'), content: TextField(controller: c), actions: [
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
    ElevatedButton(onPressed: () { if (c.text.trim().isNotEmpty) { s.location = c.text.trim(); s.notifyListeners(); } Navigator.pop(context); }, child: const Text('حفظ')),
  ]));
}
void authDialog(BuildContext context, AppState s) {
  final n = TextEditingController(), e = TextEditingController();
  showDialog(context: context, builder: (_) => AlertDialog(title: const Text('تسجيل الدخول / إنشاء حساب'), content: Column(mainAxisSize: MainAxisSize.min, children: [
    TextField(controller: n, decoration: const InputDecoration(labelText: 'الاسم')),
    const SizedBox(height: 8), TextField(controller: e, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
    const Text('جلسة محلية تجريبية وليست مصادقة حقيقية', style: TextStyle(fontSize: 10, color: C.muted)),
  ]), actions: [
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
    ElevatedButton(onPressed: () { if (n.text.trim().isEmpty || !e.text.contains('@')) { msg(context, 'أدخل الاسم والبريد الصحيح'); return; } s.login(n.text.trim(), e.text.trim()); Navigator.pop(context); }, child: const Text('متابعة')),
  ]));
}
void addressDialog(BuildContext context, AppState s) {
  final n = TextEditingController(), v = TextEditingController();
  showDialog(context: context, builder: (_) => AlertDialog(title: const Text('إضافة عنوان'), content: Column(mainAxisSize: MainAxisSize.min, children: [
    TextField(controller: n, decoration: const InputDecoration(labelText: 'اسم العنوان')),
    const SizedBox(height: 8), TextField(controller: v, decoration: const InputDecoration(labelText: 'العنوان بالتفصيل')),
  ]), actions: [
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
    ElevatedButton(onPressed: () { if (n.text.trim().isEmpty || v.text.trim().isEmpty) { msg(context, 'أكمل بيانات العنوان'); return; } s.addAddress(n.text.trim(), v.text.trim()); Navigator.pop(context); }, child: const Text('حفظ')),
  ]));
}
