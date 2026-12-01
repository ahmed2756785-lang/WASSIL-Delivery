import 'package:flutter/material.dart';

class OperationsHubPage extends StatefulWidget {
  const OperationsHubPage({super.key});

  @override
  State<OperationsHubPage> createState() => _OperationsHubPageState();
}

class _OperationsHubPageState extends State<OperationsHubPage> {
  int selected = 0;
  final List<String> offers = ['خصم 10% على أول طلب', 'توصيل مجاني للطلبات المؤهلة'];
  final List<String> roles = ['لوحة المندوب', 'لوحة المتجر', 'لوحة الإدارة', 'العروض', 'الخرائط والدفع'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة وصّل')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('مساحات العمل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(roles.length, (i) => ChoiceChip(
              label: Text(roles[i]),
              selected: selected == i,
              onSelected: (_) => setState(() => selected = i),
            )),
          ),
          const SizedBox(height: 16),
          _content(),
          const SizedBox(height: 16),
          const Text(
            'تنبيه: هذه لوحات تشغيل تجريبية محلية. لا تُنشئ حسابات حقيقية ولا ترسل بيانات إلى خادم حتى تتم إضافة خدمة خلفية وصلاحيات مستخدمين.',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    switch (selected) {
      case 0:
        return _panel('المندوب', Icons.delivery_dining, [
          _metric('طلبات بانتظار الاستلام', '3'),
          _metric('طلبات قيد التوصيل', '2'),
          _metric('إجمالي مستحقات تجريبية', '4,500 ر.ي'),
          const ListTile(leading: Icon(Icons.location_on_outlined), title: Text('مشاركة الموقع'), subtitle: Text('تحتاج إذن الموقع وربط خدمة تتبع مباشرة')),
          ElevatedButton(onPressed: () => _notice('سيتم تفعيل قبول الطلبات بعد ربط الخادم'), child: const Text('عرض الطلبات المتاحة')),
        ]);
      case 1:
        return _panel('المتجر', Icons.storefront, [
          _metric('طلبات جديدة', '5'),
          _metric('طلبات قيد التجهيز', '3'),
          _metric('مبيعات اليوم التجريبية', '18,000 ر.ي'),
          const ListTile(leading: Icon(Icons.inventory_2_outlined), title: Text('إدارة المنتجات'), subtitle: Text('إضافة المنتجات والأسعار والمخزون بعد ربط قاعدة البيانات')),
          ElevatedButton(onPressed: () => _notice('إدارة الطلبات تحتاج حساب متجر موثقاً'), child: const Text('إدارة الطلبات')),
        ]);
      case 2:
        return _panel('الإدارة', Icons.admin_panel_settings_outlined, [
          _metric('الطلبات اليوم', '28'),
          _metric('المتاجر المسجلة', '12'),
          _metric('المندوبون النشطون', '9'),
          _metric('إيرادات تجريبية', '62,000 ر.ي'),
          const ListTile(leading: Icon(Icons.verified_user_outlined), title: Text('إدارة الحسابات والصلاحيات'), subtitle: Text('تحتاج مصادقة خادم وأدواراً آمنة قبل استخدامها فعلياً')),
          ElevatedButton(onPressed: () => _notice('لوحة الإدارة الفعلية تتطلب Backend وقواعد صلاحيات'), child: const Text('إدارة المنصة')),
        ]);
      case 3:
        return _offersPanel();
      default:
        return _panel('الخرائط والدفع', Icons.map_outlined, [
          const ListTile(leading: Icon(Icons.map), title: Text('خرائط Google'), subtitle: Text('غير مفعّلة — يلزم مفتاح API وتفعيل الفوترة وقيود المفتاح')),
          const ListTile(leading: Icon(Icons.my_location), title: Text('تتبع المندوب المباشر'), subtitle: Text('يلزم تطبيق مندوب وخدمة موقع آنية وإذن المستخدم')),
          const Divider(),
          const ListTile(leading: Icon(Icons.money), title: Text('الدفع عند الاستلام'), subtitle: Text('متاح كتدفق تجريبي داخل التطبيق')),
          const ListTile(leading: Icon(Icons.account_balance_wallet), title: Text('المحفظة والبطاقات'), subtitle: Text('غير مفعّلة — يلزم مزود دفع متوافق مع اليمن وبيانات التاجر')),
          ElevatedButton(onPressed: () => _notice('لم يتم ربط أي بوابة دفع أو خريطة حقيقية بعد'), child: const Text('فحص إعدادات التكامل')),
        ]);
    }
  }

  Widget _offersPanel() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('العروض والقسائم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...offers.asMap().entries.map((entry) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.local_offer_outlined, color: Colors.orange),
          title: Text(entry.value),
          trailing: IconButton(
            tooltip: 'حذف العرض التجريبي',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(() => offers.removeAt(entry.key)),
          ),
        )),
        OutlinedButton.icon(
          onPressed: () async {
            final controller = TextEditingController();
            final value = await showDialog<String>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('إضافة عرض'),
                content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'اسم العرض أو القسيمة')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                  TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('إضافة')),
                ],
              ),
            );
            if (value != null && value.isNotEmpty) setState(() => offers.add(value));
          },
          icon: const Icon(Icons.add),
          label: const Text('إضافة عرض تجريبي'),
        ),
        const Text('العروض هنا داخل الجهاز فقط؛ يلزم خادم للتحقق من صلاحية القسائم ومنع إساءة استخدامها.', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
      ]),
    ),
  );

  Widget _panel(String title, IconData icon, List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(icon, size: 28), const SizedBox(width: 10), Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
        const Divider(height: 24),
        ...children,
      ]),
    ),
  );

  Widget _metric(String title, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
  );

  void _notice(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
