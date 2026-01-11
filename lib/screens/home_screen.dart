import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:vibration/vibration.dart';
import '../models/calculation_record.dart';
import '../services/currency_calculator.dart';
import '../services/history_service.dart';
import '../widgets/quick_amount_buttons.dart';
import '../widgets/change_suggestion_card.dart';
import '../widgets/smart_suggestion_card.dart';
import '../widgets/damascus_pattern.dart';
import '../widgets/number_ticker.dart';
import '../widgets/sliding_currency_switch.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _paidController = TextEditingController();
  final HistoryService _historyService = HistoryService();

  String _paymentCurrency = 'old';
  CurrencyChange? _result;
  String _error = '';
  List<CalculationRecord> _history = [];
  int _activeTab = 0;

  late AnimationController _resultAnimationController;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadHistory();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _paidController.dispose();
    _resultAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await _historyService.getHistory();
    setState(() {
      _history = history;
    });
  }

  void _calculate() async {
    // اهتزاز لمسي (Haptic Success)
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 50);
    }

    setState(() {
      _error = '';
      _showResults = false;
    });

    final priceNum = int.tryParse(_priceController.text);
    final paidNum = int.tryParse(_paidController.text);

    if (priceNum == null || paidNum == null) {
      setState(() {
        _error = 'يرجى إدخال جميع المبالغ';
      });
      return;
    }

    final paidInOld = _paymentCurrency == 'new' ? convertNewToOld(paidNum) : paidNum;

    final validationError = validateInput(priceNum, paidInOld);
    if (validationError != null) {
      setState(() {
        _error = validationError;
      });
      return;
    }

    final changeResult = calculateChange(priceNum, paidInOld);
    if (changeResult == null) {
      setState(() {
        _error = 'المبلغ المدفوع أقل من المطلوب!';
      });
      return;
    }

    setState(() {
      _result = changeResult;
      _showResults = true;
    });

    _historyService.addRecord(
      CalculationRecord(
        id: const Uuid().v4(),
        priceInNew: priceNum,
        paidAmount: paidNum,
        paymentCurrency: _paymentCurrency,
        changeInNew: changeResult.newCurrency,
        changeInOld: changeResult.oldCurrency,
        timestamp: DateTime.now(),
      ),
    );

    _loadHistory();
    _resultAnimationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf0f4f3),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/app_icon.jpg', height: 30),
            const SizedBox(width: 10),
            const Text('عملتي', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF428177),
      ),
      body: Column(
        children: [
          _buildTabNavigation(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: _activeTab == 0 ? _buildCalculatorTab() : _buildHistoryTab(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      color: const Color(0xFF428177),
      child: Row(
        children: [
          _buildTabItem('الحاسبة', 0),
          _buildTabItem('السجل (${_history.length})', 1),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _activeTab == index ? const Color(0xFFd4af37) : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: _activeTab == index ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorTab() {
    final priceInOld = _priceController.text.isNotEmpty ? convertNewToOld(int.parse(_priceController.text)) : 0;
    final paidInOldDisplay = _paymentCurrency == 'new' && _paidController.text.isNotEmpty
        ? convertNewToOld(int.parse(_paidController.text))
        : _paidController.text.isNotEmpty ? int.parse(_paidController.text) : 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          DamascusPatternBackground(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildInputSection(
                    label: 'المبلغ المراد دفعه',
                    sublabel: '(ليرة جديدة)',
                    controller: _priceController,
                    equivalentValue: priceInOld,
                  ),
                  const SizedBox(height: 12),
                  QuickAmountButtons(currencyType: 'new', onAmountSelected: (val) => setState(() => _priceController.text = val.toString())),
                  const SizedBox(height: 24),
                  const Text('اختر العملة المدفوعة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF428177))),
                  const SizedBox(height: 12),
                  SlidingCurrencySwitch(value: _paymentCurrency, onChanged: (val) => setState(() => _paymentCurrency = val)),
                  const SizedBox(height: 24),
                  _buildInputSection(
                    label: 'المبلغ المدفوع',
                    sublabel: '(ليرة ${_paymentCurrency == 'new' ? 'جديدة' : 'قديمة'})',
                    controller: _paidController,
                    equivalentValue: paidInOldDisplay,
                  ),
                  const SizedBox(height: 12),
                  QuickAmountButtons(currencyType: _paymentCurrency, onAmountSelected: (val) => setState(() => _paidController.text = val.toString())),
                  const SizedBox(height: 32),
                  _buildCalculateButton(),
                ],
              ),
            ),
          ),
          if (_error.isNotEmpty) _buildErrorSection(),
          if (_showResults && _result != null) _buildResultsSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          const Text('حاسبة العملة السورية', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF428177))),
          const SizedBox(height: 4),
          Text('احسب الفرق والترجيع بدقة واحترافية', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildInputSection({required String label, required String sublabel, required TextEditingController controller, required int equivalentValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(sublabel, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF428177)),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        if (equivalentValue > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Text('المعادل بالقديم: ', style: TextStyle(fontSize: 12)),
                NumberTicker(value: equivalentValue, textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFd4af37)), suffix: 'ل.س'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCalculateButton() {
    return GestureDetector(
      onTapDown: (_) => HapticFeedback.mediumImpact(),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: _calculate,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF428177),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 4,
          ),
          child: const Text('احسب الترجيع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildErrorSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFEF4444).withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFEF4444))),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFEF4444)),
            const SizedBox(width: 12),
            Text(_error, style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    return FadeInUp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text('مبلغ الترجيع المستحق:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF428177))),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF428177), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFF428177).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]),
            child: Column(
              children: [
                NumberTicker(value: _result!.newCurrency, textStyle: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white), suffix: 'ليرة جديدة'),
                const Divider(color: Colors.white24, height: 20),
                NumberTicker(value: _result!.oldCurrency, textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFd4af37)), suffix: 'ليرة قديمة'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_result!.smartSuggestions.isNotEmpty) ...[
            const Text('اقتراحات ذكية لتسهيل الترجيع:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._result!.smartSuggestions.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StaggeredFadeIn(index: entry.key, child: SmartSuggestionCard(suggestion: entry.value, index: entry.key)),
            )),
          ],
          const SizedBox(height: 24),
          const Text('خيارات توزيع العملة:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._result!.suggestions.asMap().entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: StaggeredFadeIn(index: entry.key + 2, child: ChangeSuggestionCard(suggestion: entry.value)),
          )),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_history.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('لا يوجد سجل عمليات حتى الآن')));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final record = _history[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text('ترجيع: ${formatNumber(record.changeInNew)} جديدة', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('المطلوب: ${formatNumber(record.priceInNew)} | المدفوع: ${formatNumber(record.paidAmount)} (${record.paymentCurrency == 'new' ? 'جديدة' : 'قديمة'})'),
            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteRecord(record.id)),
          ),
        );
      },
    );
  }

  void _deleteRecord(String id) async {
    await _historyService.deleteRecord(id);
    _loadHistory();
  }
}

// تحريكات مساعدة
class FadeInUp extends StatelessWidget {
  final Widget child;
  const FadeInUp({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) => Opacity(opacity: value, child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child)),
      child: child,
    );
  }
}

class StaggeredFadeIn extends StatelessWidget {
  final Widget child;
  final int index;
  const StaggeredFadeIn({super.key, required this.child, required this.index});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.delayed(Duration(milliseconds: 100 * index)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) return FadeInUp(child: child);
        return const SizedBox.shrink();
      },
    );
  }
}
