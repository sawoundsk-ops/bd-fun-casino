import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const BDFunCasinoApp());

const gold = Color(0xFFFFD166);
const dark = Color(0xFF101014);
const panel = Color(0xFF1D1D25);

class BDFunCasinoApp extends StatelessWidget {
  const BDFunCasinoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'BD FUN CASINO',
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: dark,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      useMaterial3: true),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int coins = 1000;
  bool bn = false;
  String tr(String en, String b) => bn ? b : en;
  void add(int n) => setState(() => coins += n);
  void spend(int n) {
    if (coins < n) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Not enough coins','পর্যাপ্ত কয়েন নেই'))));
    } else { setState(() => coins -= n); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('BD FUN CASINO', style: TextStyle(color: gold, fontWeight: FontWeight.w900)),
      actions: [TextButton(onPressed: () => setState(() => bn = !bn), child: Text(bn ? 'EN' : 'বাংলা'))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF46300C), Color(0xFF17151A)]),
        borderRadius: BorderRadius.circular(20), border: Border.all(color: gold)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('WELCOME BACK!','স্বাগতম!'), style: const TextStyle(color: gold)),
          Text('$coins 🪙', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
          Text(tr('Your free coins','আপনার ফ্রি কয়েন')),
          FilledButton.icon(onPressed: () => add(100), icon: const Icon(Icons.card_giftcard),
            label: Text(tr('Daily free gift +100','দৈনিক উপহার +১০০'))),
        ])),
      const SizedBox(height: 22),
      Text(tr('PLAY & HAVE FUN','খেলুন ও আনন্দ করুন'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      _tile(Icons.casino, tr('Lucky Slots','লাকি স্লট'), tr('Play with free coins','ফ্রি কয়েন দিয়ে খেলুন'),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => SlotScreen(spend: spend, add: add)))),
      _tile(Icons.cyclone, tr('Lucky Wheel','লাকি হুইল'), tr('Get a free coin reward','ফ্রি কয়েন পুরস্কার'),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => WheelScreen(add: add)))),
      _tile(Icons.card_giftcard, tr('Free Daily Gift','দৈনিক উপহার'), tr('Collect 100 free coins','১০০ ফ্রি কয়েন নিন'), () => add(100)),
      const SizedBox(height: 16),
      const Text('FREE-PLAY ONLY • No deposits • No withdrawals • No cash prizes',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11)),
    ]),
  );
  Widget _tile(IconData icon, String title, String sub, VoidCallback tap) => Card(
    color: panel, child: ListTile(leading: Icon(icon, color: gold), title: Text(title),
      subtitle: Text(sub), trailing: const Icon(Icons.chevron_right), onTap: tap));
}

class SlotScreen extends StatefulWidget {
  final void Function(int) spend, add;
  const SlotScreen({super.key, required this.spend, required this.add});
  @override
  State<SlotScreen> createState() => _SlotScreenState();
}
class _SlotScreenState extends State<SlotScreen> {
  final r = Random();
  List<String> s = ['🍒','⭐','🍋'];
  String msg = 'Spin for fun with 10 free coins';
  bool busy = false;
  Future<void> spin() async {
    if (busy) return;
    widget.spend(10);
    setState(() => busy = true);
    await Future.delayed(const Duration(milliseconds: 600));
    const all = ['🍒','⭐','🍋','🔔','💎'];
    final out = List.generate(3, (_) => all[r.nextInt(all.length)]);
    final win = out.toSet().length == 1 ? 50 : 0;
    if (win > 0) widget.add(win);
    setState(() { s = out; msg = win > 0 ? 'You won $win free coins!' : 'Good try!'; busy = false; });
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Lucky Slots')),
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('FREE COIN SLOT', style: TextStyle(color: gold)),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: panel,
        borderRadius: BorderRadius.circular(18), border: Border.all(color: gold)),
        child: Row(mainAxisSize: MainAxisSize.min, children: s.map((x) => Padding(
          padding: const EdgeInsets.all(8), child: Text(x, style: const TextStyle(fontSize: 40)))).toList())),
      const SizedBox(height: 20), Text(msg),
      const SizedBox(height: 16), FilledButton(onPressed: busy ? null : spin,
        child: Text(busy ? 'SPINNING...' : 'SPIN • 10 FREE COINS')),
    ])));
}

class WheelScreen extends StatefulWidget {
  final void Function(int) add;
  const WheelScreen({super.key, required this.add});
  @override
  State<WheelScreen> createState() => _WheelScreenState();
}
class _WheelScreenState extends State<WheelScreen> {
  bool done = false; int reward = 0;
  void spin() { if (done) return; reward = [10,20,30,50][Random().nextInt(4)];
    widget.add(reward); setState(() => done = true); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Lucky Wheel')),
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.cyclone, size: 130, color: gold),
      Text(done ? 'You got $reward free coins!' : 'Spin for free coins!'),
      const SizedBox(height: 16), FilledButton(onPressed: done ? null : spin,
        child: Text(done ? 'COLLECTED' : 'SPIN THE WHEEL')),
    ])));
}
