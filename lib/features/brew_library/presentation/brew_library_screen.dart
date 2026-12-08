import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/brewly_theme.dart';

class BrewLibraryScreen extends StatefulWidget {
  const BrewLibraryScreen({super.key});

  @override
  State<BrewLibraryScreen> createState() => _BrewLibraryScreenState();
}

class _BrewLibraryScreenState extends State<BrewLibraryScreen> {
  var _method = 'Espresso';
  final _brews = <_Brew>[
    const _Brew(
      'Colombia — La Palma',
      'Medium roast',
      'Red apple · Caramel · Cocoa',
      '4.8',
      0.88,
      method: 'Espresso',
      dose: '18 g',
      yield: '36 g',
      ratio: '1:2',
      time: '28 s',
    ),
    const _Brew(
      'Brazil — Fazenda',
      'Medium-dark roast',
      'Hazelnut · Chocolate · Brown sugar',
      '4.6',
      0.74,
      method: 'Espresso',
      dose: '18 g',
      yield: '40 g',
      ratio: '1:2.2',
      time: '31 s',
    ),
    const _Brew(
      'Ethiopia — Aricha',
      'Light roast',
      'Jasmine · Peach · Bergamot',
      '4.5',
      0.63,
      method: 'Espresso',
      dose: '18.5 g',
      yield: '42 g',
      ratio: '1:2.3',
      time: '33 s',
    ),
  ];

  Future<void> _openNewBrew() async {
    final brew = await showModalBottomSheet<_Brew>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewBrewSheet(initialMethod: _method),
    );

    if (brew == null || !mounted) return;
    setState(() {
      _method = brew.method;
      _brews.insert(0, brew);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleBrews = _brews.where((brew) => brew.method == _method).toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Header(),
              const SizedBox(height: 30),
              Text('Good morning, Taran', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),
              _MethodPicker(value: _method, onChanged: (value) => setState(() => _method = value)),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('YOUR ${_method.toUpperCase()} BREWS', style: Theme.of(context).textTheme.labelMedium),
                  const Text('Recent  ⌄', style: TextStyle(color: BrewlyColors.ivory)),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: visibleBrews.isEmpty
                      ? _EmptyMethodState(key: ValueKey('empty-$_method'), method: _method)
                      : ListView.separated(
                          key: ValueKey(_method),
                          physics: const BouncingScrollPhysics(),
                          itemCount: visibleBrews.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (_, index) => _BrewCard(brew: visibleBrews[index]),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              _NewBrewButton(onPressed: _openNewBrew),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text('BREWLY', style: TextStyle(color: BrewlyColors.ivory, fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: 4)),
          CircleAvatar(radius: 18, backgroundColor: BrewlyColors.roast, child: Text('T', style: TextStyle(color: BrewlyColors.ink))),
        ],
      );
}

class _MethodPicker extends StatelessWidget {
  const _MethodPicker({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = ['Espresso', 'Pour Over', 'AeroPress'];
    final selectedIndex = options.indexOf(value);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: BrewlyColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final indicatorWidth = constraints.maxWidth / options.length;
            return SizedBox(
              height: 48,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: selectedIndex.toDouble()),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      builder: (context, position, child) => Transform.translate(
                        offset: Offset(indicatorWidth * position, 0),
                        child: child,
                      ),
                      child: SizedBox(
                        width: indicatorWidth,
                        height: 48,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: BrewlyColors.accentPrimary, borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                Row(
                  children: options.map((option) {
                    final selected = option == value;
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: selected,
                        child: InkWell(
                          onTap: () => onChanged(option),
                          borderRadius: BorderRadius.circular(14),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                color: selected ? BrewlyColors.ink : BrewlyColors.ivory,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: .6,
                              ),
                              child: Text(option, textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyMethodState extends StatelessWidget {
  const _EmptyMethodState({super.key, required this.method});
  final String method;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: BrewlyColors.panelRaised, borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.coffee_outlined, color: BrewlyColors.accentPrimary),
              ),
              const SizedBox(height: 16),
              Text('No $method brews yet', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 7),
              Text(
                'Log one with New Brew and it will live here.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _BrewCard extends StatelessWidget {
  const _BrewCard({required this.brew});
  final _Brew brew;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: BrewlyColors.panel, border: Border.all(color: BrewlyColors.line), borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(brew.name, style: Theme.of(context).textTheme.titleLarge)),
              const Icon(Icons.star_rounded, color: BrewlyColors.accentPrimary, size: 18),
              const SizedBox(width: 4),
              Text(brew.rating, style: const TextStyle(color: BrewlyColors.ivory, fontSize: 18, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 7),
            Text('${brew.method} · ${brew.roast}', style: const TextStyle(color: BrewlyColors.roast)),
            const SizedBox(height: 8),
            Text(brew.notes, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            _ExtractionLine(progress: brew.extraction),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Metric('DOSE', brew.dose),
                _Metric('YIELD', brew.yield),
                _Metric('RATIO', brew.ratio),
                _Metric('TIME', brew.time),
              ],
            ),
          ],
        ),
      );
}

class _ExtractionLine extends StatelessWidget {
  const _ExtractionLine({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, value, __) => ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(value: value, minHeight: 4, backgroundColor: BrewlyColors.line, valueColor: const AlwaysStoppedAnimation(BrewlyColors.accentPrimary)),
        ),
      );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 9)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: BrewlyColors.ivory, fontWeight: FontWeight.w600)),
      ]);
}

class _NewBrewButton extends StatelessWidget {
  const _NewBrewButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.add, color: BrewlyColors.accentPrimary),
          label: const Text('NEW BREW'),
          style: OutlinedButton.styleFrom(foregroundColor: BrewlyColors.ivory, side: const BorderSide(color: BrewlyColors.accentPrimary), padding: const EdgeInsets.symmetric(vertical: 18)),
        ),
      );
}

class _NewBrewSheet extends StatefulWidget {
  const _NewBrewSheet({required this.initialMethod});
  final String initialMethod;

  @override
  State<_NewBrewSheet> createState() => _NewBrewSheetState();
}

class _NewBrewSheetState extends State<_NewBrewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _coffeeController = TextEditingController();
  final _timeController = TextEditingController(text: '28');
  final _notesController = TextEditingController();
  late String _method;
  var _roast = 'Medium roast';
  var _recipe = const _RecipeState(dose: 18, yieldAmount: 36);
  var _seconds = 28;
  var _isDraggingRecipe = false;
  final _tasteProfile = <_TasteAxis, double>{
    _TasteAxis.sweetness: .9,
    _TasteAxis.acidity: .75,
    _TasteAxis.bitterness: .55,
    _TasteAxis.body: .85,
    _TasteAxis.balance: .9,
  };

  @override
  void initState() {
    super.initState();
    _method = widget.initialMethod;
  }

  @override
  void dispose() {
    _coffeeController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final ratio = _recipe.ratio;
    final ratioText = ratio == ratio.roundToDouble() ? ratio.toStringAsFixed(0) : ratio.toStringAsFixed(1);
    final extraction = (0.4 + _rating / 10).clamp(0.0, 1.0).toDouble();

    Navigator.pop(
      context,
      _Brew(
        _coffeeController.text.trim(),
        _roast,
        _notesController.text.trim().isEmpty ? 'No tasting notes yet' : _notesController.text.trim(),
        _rating.toStringAsFixed(1),
        extraction,
        method: _method,
        dose: '${_formatNumber(_recipe.dose)} g',
        yield: '${_formatNumber(_recipe.yieldAmount)} g',
        ratio: '1:$ratioText',
        time: '$_seconds s',
      ),
    );
  }

  String _formatNumber(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  String get _outputLabel => _method == 'Espresso' ? 'Yield' : 'Water';

  double get _rating => _tasteProfile.values.reduce((sum, value) => sum + value) / _tasteProfile.length * 5;

  void _setDose(double value) {
    setState(() {
      final dose = math.max(.1, value).toDouble();
      _recipe = _recipe.copyWith(
        dose: dose,
        yieldAmount: _recipe.ratioLocked ? math.max(.1, dose * _recipe.ratio).toDouble() : _recipe.yieldAmount,
      );
    });
  }

  void _setOutput(double value) {
    setState(() {
      final yieldAmount = math.max(.1, value).toDouble();
      _recipe = _recipe.copyWith(
        yieldAmount: yieldAmount,
        dose: _recipe.ratioLocked ? math.max(.1, yieldAmount / _recipe.ratio).toDouble() : _recipe.dose,
      );
    });
  }

  void _setRecipeDragging(bool dragging) {
    if (_isDraggingRecipe == dragging) return;
    setState(() => _isDraggingRecipe = dragging);
  }

  void _toggleRatioLock() => setState(() => _recipe = _recipe.copyWith(ratioLocked: !_recipe.ratioLocked));

  void _setSeconds(double value) {
    setState(() {
      _seconds = math.max(1, value.round()).toInt();
      _timeController.text = _seconds.toString();
    });
  }

  Future<void> _editNumber({
    required String label,
    required String unit,
    required double value,
    required double step,
    required ValueChanged<double> onChanged,
    required double minimum,
    required double maximum,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _NumericPadSheet(
      label: label,
      unit: unit,
      value: value,
      step: step,
      minimum: minimum,
      maximum: maximum,
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return DraggableScrollableSheet(
      initialChildSize: .92,
      minChildSize: .6,
      maxChildSize: .96,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: BrewlyColors.panel,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(20, 12, 20, keyboardInset + 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(color: BrewlyColors.line, borderRadius: BorderRadius.circular(99)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Text('Log a brew', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 28))),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        color: BrewlyColors.ivory,
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('Everything here is entered by hand.', style: TextStyle(color: BrewlyColors.muted)),
                  const SizedBox(height: 24),
                  _FormSection(
                    title: 'BREW METHOD',
                    child: _MethodPicker(value: _method, onChanged: (value) => setState(() => _method = value)),
                  ),
                  const SizedBox(height: 22),
                  _FormSection(
                    title: 'COFFEE',
                    child: Column(
                      children: [
                        _EntryField(controller: _coffeeController, label: 'Coffee name', hint: 'e.g. Colombia — La Palma', validator: _required),
                        const SizedBox(height: 12),
                        _RoastSelector(value: _roast, onChanged: (value) => setState(() => _roast = value)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _FormSection(
                    title: 'RECIPE',
                    child: Column(
                      children: [
                        _DoseDiagram(
                          dose: _recipe.dose,
                          onChanged: _setDose,
                          onDragStateChanged: _setRecipeDragging,
                          animate: !_isDraggingRecipe,
                          onEdit: () => _editNumber(
                            label: 'Dose',
                            unit: 'g',
                            value: _recipe.dose,
                            step: .1,
                            minimum: 1,
                            maximum: 80,
                            onChanged: _setDose,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _RatioVessels(
                          dose: _recipe.dose,
                          output: _recipe.yieldAmount,
                          outputLabel: _outputLabel,
                          onOutputChanged: _setOutput,
                          onDoseChanged: _setDose,
                          onDragStateChanged: _setRecipeDragging,
                          animate: !_isDraggingRecipe,
                          ratioLocked: _recipe.ratioLocked,
                          onLockChanged: _toggleRatioLock,
                          onEditOutput: () => _editNumber(
                            label: _outputLabel,
                            unit: 'g',
                            value: _recipe.yieldAmount,
                            step: .1,
                            minimum: 1,
                            maximum: 500,
                            onChanged: _setOutput,
                          ),
                          onEditRatio: () => _editNumber(
                            label: 'Ratio',
                            unit: '×',
                            value: _recipe.ratio,
                            step: .1,
                            minimum: .5,
                            maximum: 30,
                            onChanged: (ratio) => _setOutput(_recipe.dose * ratio),
                          ),
                          onRatioChanged: (ratio) => _setOutput(_recipe.dose * ratio),
                        ),
                        const SizedBox(height: 14),
                        _TimeDial(
                          seconds: _seconds,
                          onChanged: _setSeconds,
                          onEdit: () => _editNumber(
                            label: 'Brew time',
                            unit: 's',
                            value: _seconds.toDouble(),
                            step: 1,
                            minimum: 1,
                            maximum: 600,
                            onChanged: _setSeconds,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _FormSection(
                    title: 'TASTE',
                    child: Column(
                      children: [
                        _EntryField(controller: _notesController, label: 'Tasting notes', hint: 'e.g. chocolate, sweet, balanced', maxLines: 2),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Text('Taste profile', style: TextStyle(color: BrewlyColors.ivory, fontWeight: FontWeight.w600)),
                            const Spacer(),
                            Text('${_rating.toStringAsFixed(1)} / 5', style: const TextStyle(color: BrewlyColors.accentSecondary, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _TasteRadar(
                          profile: _tasteProfile,
                          onChanged: (axis, value) => setState(() => _tasteProfile[axis] = value),
                          onEdit: (axis) => _editNumber(
                            label: axis.label,
                            unit: '/ 1',
                            value: _tasteProfile[axis] ?? .5,
                            step: .05,
                            minimum: 0,
                            maximum: 1,
                            onChanged: (value) => setState(() => _tasteProfile[axis] = value),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Drag a point, or tap a label to type a precise value.', style: TextStyle(color: BrewlyColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('SAVE BREW'),
                      style: FilledButton.styleFrom(
                        backgroundColor: BrewlyColors.accentPrimary,
                        foregroundColor: BrewlyColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Add a value' : null;

  String? _positiveNumber(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    return number == null || number <= 0 ? 'Use a number above zero' : null;
  }

  String? _positiveWholeNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    return number == null || number <= 0 ? 'Use whole seconds' : null;
  }
}

class _DoseDiagram extends StatelessWidget {
  const _DoseDiagram({required this.dose, required this.onChanged, required this.onEdit, required this.onDragStateChanged, required this.animate});
  final double dose;
  final ValueChanged<double> onChanged;
  final VoidCallback onEdit;
  final ValueChanged<bool> onDragStateChanged;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Coffee dose',
      value: '${dose.toStringAsFixed(1)} grams',
      hint: 'Drag the bar or tap the number to edit',
      child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: BrewlyColors.panelRaised, borderRadius: BorderRadius.circular(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('DOSE', style: TextStyle(color: BrewlyColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                  const Spacer(),
                  _EditableValue(
                    value: dose,
                    suffix: 'g',
                    step: .1,
                    onTap: onEdit,
                    onChanged: onChanged,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _InteractiveBar(
                value: dose,
                minimum: 10,
                maximum: 24,
                animate: animate,
                onDragStateChanged: onDragStateChanged,
                onChanged: onChanged,
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('10 g', style: TextStyle(color: BrewlyColors.muted, fontSize: 11)),
                  Text('24 g', style: TextStyle(color: BrewlyColors.muted, fontSize: 11)),
                ],
              ),
            ],
          ),
      ),
    );
  }
}

class _BasketPainter extends CustomPainter {
  const _BasketPainter(this.dose);
  final double dose;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final basketWidth = math.min(size.width * .48, 176.0);
    final left = centerX - basketWidth / 2;
    final right = centerX + basketWidth / 2;
    final top = 7.0;
    final bottom = size.height - 14;
    final stroke = Paint()
      ..color = BrewlyColors.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = BrewlyColors.accentPrimary.withValues(alpha: .68)
      ..style = PaintingStyle.fill;

    final basket = Path()
      ..moveTo(left, top)
      ..lineTo(left + basketWidth * .1, bottom)
      ..quadraticBezierTo(centerX, bottom + 7, right - basketWidth * .1, bottom)
      ..lineTo(right, top);
    canvas.drawPath(basket, stroke);
    canvas.drawLine(Offset(left - 16, top), Offset(right + 16, top), stroke);

    final fillAmount = ((dose - 10) / 14).clamp(0.0, 1.0).toDouble();
    final groundsTop = bottom - 10 - fillAmount * (bottom - top - 25);
    final grounds = Path()
      ..moveTo(left + basketWidth * .07, groundsTop)
      ..lineTo(right - basketWidth * .07, groundsTop)
      ..lineTo(right - basketWidth * .1, bottom - 2)
      ..quadraticBezierTo(centerX, bottom + 4, left + basketWidth * .1, bottom - 2)
      ..close();
    canvas.drawPath(grounds, fill);
    canvas.drawLine(Offset(left + basketWidth * .07, groundsTop), Offset(right - basketWidth * .07, groundsTop), stroke..color = BrewlyColors.accentPrimary);

    final handle = Paint()
      ..color = BrewlyColors.line
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(right + 9, top + 5), Offset(right + 34, top + 5), handle);
  }

  @override
  bool shouldRepaint(covariant _BasketPainter oldDelegate) => oldDelegate.dose != dose;
}

class _RatioVessels extends StatelessWidget {
  const _RatioVessels({
    required this.dose,
    required this.output,
    required this.outputLabel,
    required this.onOutputChanged,
    required this.onDoseChanged,
    required this.onDragStateChanged,
    required this.animate,
    required this.ratioLocked,
    required this.onLockChanged,
    required this.onEditOutput,
    required this.onEditRatio,
    required this.onRatioChanged,
  });
  final double dose;
  final double output;
  final String outputLabel;
  final ValueChanged<double> onOutputChanged;
  final ValueChanged<double> onDoseChanged;
  final ValueChanged<bool> onDragStateChanged;
  final bool animate;
  final bool ratioLocked;
  final VoidCallback onLockChanged;
  final VoidCallback onEditOutput;
  final VoidCallback onEditRatio;
  final ValueChanged<double> onRatioChanged;

  @override
  Widget build(BuildContext context) {
    final ratio = output / dose;
    final scaleMax = math.max(60.0, math.max(output, dose * 3)).toDouble();
    return Semantics(
      label: 'Brew ratio',
      value: 'One to ${ratio.toStringAsFixed(1)}',
      hint: 'Drag the output bar or tap a number to edit',
      child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: BrewlyColors.panelRaised, borderRadius: BorderRadius.circular(28)),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('RATIO', style: TextStyle(color: BrewlyColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                  const Spacer(),
                  IconButton(
                    onPressed: onLockChanged,
                    icon: Icon(ratioLocked ? Icons.lock_rounded : Icons.lock_open_rounded, size: 17),
                    color: ratioLocked ? BrewlyColors.accentSecondary : BrewlyColors.muted,
                    tooltip: ratioLocked ? 'Unlock ratio' : 'Lock ratio',
                    visualDensity: VisualDensity.compact,
                  ),
                  _EditableValue(
                    value: ratio,
                    prefix: '1 : ',
                    suffix: '',
                    step: .1,
                    digits: 1,
                    onTap: onEditRatio,
                    onChanged: onRatioChanged,
                    underlineColor: BrewlyColors.accentSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _RecipeBar(
                label: 'DOSE',
                value: dose,
                scaleMaximum: scaleMax,
                onChanged: onDoseChanged,
                onDragStateChanged: onDragStateChanged,
                animate: animate,
              ),
              const SizedBox(height: 12),
              _RecipeBar(
                label: outputLabel.toUpperCase(),
                value: output,
                scaleMaximum: scaleMax,
                onChanged: onOutputChanged,
                onDragStateChanged: onDragStateChanged,
                animate: animate,
                onTapValue: onEditOutput,
              ),
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Drag anywhere to rebalance', style: TextStyle(color: BrewlyColors.muted, fontSize: 11)),
              ),
            ],
          ),
      ),
    );
  }
}

class _RecipeBar extends StatelessWidget {
  const _RecipeBar({
    required this.label,
    required this.value,
    required this.scaleMaximum,
    required this.onChanged,
    required this.onDragStateChanged,
    required this.animate,
    this.onTapValue,
  });
  final String label;
  final double value;
  final double scaleMaximum;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool> onDragStateChanged;
  final bool animate;
  final VoidCallback? onTapValue;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(color: BrewlyColors.muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
              const Spacer(),
              InkWell(
                onTap: onTapValue,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text('${value.toStringAsFixed(1)} g', style: const TextStyle(color: BrewlyColors.ivory, fontSize: 16, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()])),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          _InteractiveBar(
            value: value,
            minimum: 0,
            maximum: scaleMaximum,
            animate: animate,
            onChanged: onChanged,
            onDragStateChanged: onDragStateChanged,
          ),
        ],
      );
}

class _InteractiveBar extends StatefulWidget {
  const _InteractiveBar({
    required this.value,
    required this.minimum,
    required this.maximum,
    required this.onChanged,
    required this.onDragStateChanged,
    required this.animate,
  });
  final double value;
  final double minimum;
  final double maximum;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool> onDragStateChanged;
  final bool animate;

  @override
  State<_InteractiveBar> createState() => _InteractiveBarState();
}

class _InteractiveBarState extends State<_InteractiveBar> {
  var _dragging = false;
  int? _lastTick;

  void _setValue(Offset position, double width, {required bool feedback}) {
    if (width <= 0) return;
    final fraction = (position.dx / width).clamp(0.0, 1.0).toDouble();
    final value = widget.minimum + (widget.maximum - widget.minimum) * fraction;
    final rounded = (value * 10).round() / 10;
    if (feedback) {
      final tick = (rounded * 10).round();
      if (_lastTick != tick) {
        _lastTick = tick;
        if (tick % 10 == 0) {
          HapticFeedback.mediumImpact();
        } else {
          HapticFeedback.selectionClick();
        }
      }
    }
    widget.onChanged(rounded);
  }

  void _start(DragStartDetails details, double width) {
    setState(() => _dragging = true);
    widget.onDragStateChanged(true);
    _lastTick = (widget.value * 10).round();
    _setValue(details.localPosition, width, feedback: false);
  }

  void _end() {
    setState(() => _dragging = false);
    widget.onDragStateChanged(false);
    _lastTick = null;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 30,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final fill = ((widget.value - widget.minimum) / (widget.maximum - widget.minimum)).clamp(0.0, 1.0).toDouble();
            final duration = _dragging || !widget.animate ? Duration.zero : const Duration(milliseconds: 250);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (details) => _start(details, width),
              onHorizontalDragUpdate: (details) => _setValue(details.localPosition, width, feedback: true),
              onHorizontalDragEnd: (_) => _end(),
              onHorizontalDragCancel: _end,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fill),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, animatedFill, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      top: 9,
                      bottom: 9,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: BrewlyColors.track, borderRadius: BorderRadius.circular(99)),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 9,
                      bottom: 9,
                      width: width * animatedFill,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: OverflowBox(
                          alignment: Alignment.centerLeft,
                          minWidth: width,
                          maxWidth: width,
                          child: SizedBox(
                            width: width,
                            child: const DecoratedBox(decoration: BoxDecoration(gradient: BrewlyColors.accentGradient)),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: (width * animatedFill - 10).clamp(0.0, math.max(0.0, width - 20)).toDouble(),
                      top: 5,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: BrewlyColors.ivory,
                          shape: BoxShape.circle,
                          border: Border.all(color: BrewlyColors.accentPrimary, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _EditableValue extends StatelessWidget {
  const _EditableValue({
    required this.value,
    required this.suffix,
    required this.step,
    required this.onTap,
    required this.onChanged,
    this.prefix = '',
    this.digits = 1,
    this.underlineColor = BrewlyColors.accentPrimary,
  });

  final double value;
  final String prefix;
  final String suffix;
  final double step;
  final int digits;
  final Color underlineColor;
  final VoidCallback onTap;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(icon: Icons.remove_rounded, onPressed: () => onChanged(value - step)),
          const SizedBox(width: 4),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: underlineColor.withValues(alpha: .7), width: 1.5))),
              child: Text(
                '$prefix${value.toStringAsFixed(digits)}$suffix',
                style: const TextStyle(color: BrewlyColors.ivory, fontSize: 25, fontWeight: FontWeight.w400, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _StepButton(icon: Icons.add_rounded, onPressed: () => onChanged(value + step)),
        ],
      );
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onPressed,
          radius: 19,
          child: Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(color: BrewlyColors.line, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: BrewlyColors.ivory),
          ),
        ),
      );
}

class _FlatValueBar extends StatelessWidget {
  const _FlatValueBar({required this.label, required this.value, required this.suffix, required this.fill, required this.onTap});
  final String label;
  final double value;
  final String suffix;
  final double fill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            children: [
              Row(
                children: [
                  Text(label, style: const TextStyle(color: BrewlyColors.muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                  const Spacer(),
                  Text('${value.toStringAsFixed(1)} $suffix', style: const TextStyle(color: BrewlyColors.ivory, fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()])),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 7,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: ColoredBox(color: BrewlyColors.line)),
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        widthFactor: fill,
                        child: const ColoredBox(color: BrewlyColors.accentPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _TimeDial extends StatelessWidget {
  const _TimeDial({required this.seconds, required this.onChanged, required this.onEdit});
  final int seconds;
  final ValueChanged<double> onChanged;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: BrewlyColors.panelRaised, borderRadius: BorderRadius.circular(28)),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: CustomPaint(
                painter: _TimeRingPainter(seconds.toDouble()),
                child: Center(
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(44),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('$seconds', style: const TextStyle(color: BrewlyColors.ivory, fontSize: 28, fontWeight: FontWeight.w400, fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('BREW TIME', style: TextStyle(color: BrewlyColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                  const SizedBox(height: 5),
                  const Text('Tap the time to edit', style: TextStyle(color: BrewlyColors.muted, fontSize: 12)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StepButton(icon: Icons.remove_rounded, onPressed: () => onChanged((seconds - 1).toDouble())),
                      const SizedBox(width: 8),
                      const Text('1 second', style: TextStyle(color: BrewlyColors.ivory, fontSize: 13)),
                      const SizedBox(width: 8),
                      _StepButton(icon: Icons.add_rounded, onPressed: () => onChanged((seconds + 1).toDouble())),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _TimeRingPainter extends CustomPainter {
  const _TimeRingPainter(this.seconds);
  final double seconds;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 5;
    final base = Paint()
      ..color = BrewlyColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final active = Paint()
      ..color = BrewlyColors.accentPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, base);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, math.pi * 2 * (seconds / 60).clamp(.06, 1.0).toDouble(), false, active);
  }

  @override
  bool shouldRepaint(covariant _TimeRingPainter oldDelegate) => oldDelegate.seconds != seconds;
}

class _RatioVesselsPainter extends CustomPainter {
  const _RatioVesselsPainter({required this.dose, required this.output});
  final double dose;
  final double output;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = BrewlyColors.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final active = Paint()
      ..color = BrewlyColors.accentPrimary.withValues(alpha: .72)
      ..style = PaintingStyle.fill;
    final vesselWidth = math.min(size.width * .19, 78.0);
    final vesselHeight = size.height - 13;
    final leftX = size.width * .2 - vesselWidth / 2;
    final rightX = size.width * .8 - vesselWidth / 2;
    final vesselTop = 5.0;
    final vesselBottom = vesselTop + vesselHeight;

    void drawVessel(double x, double amount, double maxAmount) {
      final body = RRect.fromRectAndRadius(Rect.fromLTWH(x, vesselTop, vesselWidth, vesselHeight), const Radius.circular(13));
      canvas.drawRRect(body, outline);
      final fillFraction = (amount / maxAmount).clamp(.08, .92).toDouble();
      final fillTop = vesselBottom - vesselHeight * fillFraction;
      final liquid = RRect.fromRectAndRadius(Rect.fromLTWH(x + 3, fillTop, vesselWidth - 6, vesselBottom - fillTop - 3), const Radius.circular(10));
      canvas.drawRRect(liquid, active);
      canvas.drawLine(Offset(x + 7, fillTop), Offset(x + vesselWidth - 7, fillTop), outline..color = BrewlyColors.accentPrimary);
    }

    drawVessel(leftX, dose, 24);
    drawVessel(rightX, output, 80);
    final link = Paint()
      ..color = BrewlyColors.line
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final middleY = vesselTop + vesselHeight * .5;
    canvas.drawLine(Offset(leftX + vesselWidth + 10, middleY), Offset(rightX - 10, middleY), link);
    canvas.drawCircle(Offset(size.width / 2, middleY), 4, Paint()..color = BrewlyColors.accentPrimary);
  }

  @override
  bool shouldRepaint(covariant _RatioVesselsPainter oldDelegate) => oldDelegate.dose != dose || oldDelegate.output != output;
}

enum _TasteAxis { sweetness, acidity, bitterness, body, balance }

extension on _TasteAxis {
  String get label => switch (this) {
        _TasteAxis.sweetness => 'Sweet',
        _TasteAxis.acidity => 'Acid',
        _TasteAxis.bitterness => 'Bitter',
        _TasteAxis.body => 'Body',
        _TasteAxis.balance => 'Balance',
      };
}

class _TasteRadar extends StatelessWidget {
  const _TasteRadar({required this.profile, required this.onChanged, required this.onEdit});
  final Map<_TasteAxis, double> profile;
  final void Function(_TasteAxis axis, double value) onChanged;
  final ValueChanged<_TasteAxis> onEdit;

  _TasteAxis _axisFor(Offset point) {
    const size = 244.0;
    const center = Offset(size / 2, size / 2);
    final vector = point - center;
    var chosenAxis = _TasteAxis.sweetness;
    var greatestProjection = -double.infinity;

    for (var index = 0; index < _TasteAxis.values.length; index++) {
      final angle = -math.pi / 2 + 2 * math.pi * index / _TasteAxis.values.length;
      final projection = vector.dx * math.cos(angle) + vector.dy * math.sin(angle);
      if (projection > greatestProjection) {
        greatestProjection = projection;
        chosenAxis = _TasteAxis.values[index];
      }
    }
    return chosenAxis;
  }

  void _updateProfile(Offset point) {
    const size = 244.0;
    const center = Offset(size / 2, size / 2);
    const radius = 72.0;
    final vector = point - center;
    final chosenAxis = _axisFor(point);
    final index = _TasteAxis.values.indexOf(chosenAxis);
    final angle = -math.pi / 2 + 2 * math.pi * index / _TasteAxis.values.length;
    final projection = vector.dx * math.cos(angle) + vector.dy * math.sin(angle);
    onChanged(chosenAxis, (projection / radius).clamp(.1, 1.0).toDouble());
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Semantics(
          label: 'Taste profile radar chart',
          hint: 'Drag each axis outward to strengthen that taste',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => onEdit(_axisFor(details.localPosition)),
            onPanDown: (details) => _updateProfile(details.localPosition),
            onPanUpdate: (details) => _updateProfile(details.localPosition),
            child: CustomPaint(size: const Size(244, 244), painter: _TasteRadarPainter(profile)),
          ),
        ),
      );
}

class _TasteRadarPainter extends CustomPainter {
  const _TasteRadarPainter(this.profile);
  final Map<_TasteAxis, double> profile;

  Offset _point(Offset center, double radius, int index) {
    final angle = -math.pi / 2 + 2 * math.pi * index / _TasteAxis.values.length;
    return Offset(center.dx + math.cos(angle) * radius, center.dy + math.sin(angle) * radius);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 72.0;
    final grid = Paint()
      ..color = BrewlyColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final profileFill = Paint()
      ..color = BrewlyColors.accentPrimary.withValues(alpha: .2)
      ..style = PaintingStyle.fill;
    final profileStroke = Paint()
      ..color = BrewlyColors.accentPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;

    for (final fraction in [.34, .67, 1.0]) {
      final polygon = Path();
      for (var index = 0; index < _TasteAxis.values.length; index++) {
        final point = _point(center, radius * fraction, index);
        if (index == 0) {
          polygon.moveTo(point.dx, point.dy);
        } else {
          polygon.lineTo(point.dx, point.dy);
        }
      }
      polygon.close();
      canvas.drawPath(polygon, grid);
    }

    final profilePath = Path();
    for (var index = 0; index < _TasteAxis.values.length; index++) {
      final axis = _TasteAxis.values[index];
      final point = _point(center, radius * (profile[axis] ?? .5), index);
      if (index == 0) {
        profilePath.moveTo(point.dx, point.dy);
      } else {
        profilePath.lineTo(point.dx, point.dy);
      }
      canvas.drawLine(center, _point(center, radius, index), grid);
    }
    profilePath.close();
    canvas.drawPath(profilePath, profileFill);
    canvas.drawPath(profilePath, profileStroke);

    for (var index = 0; index < _TasteAxis.values.length; index++) {
      final axis = _TasteAxis.values[index];
      final point = _point(center, radius * (profile[axis] ?? .5), index);
      canvas.drawCircle(point, 4, Paint()..color = BrewlyColors.accentPrimary);
      final labelPoint = _point(center, radius + 29, index);
      final painter = TextPainter(
        text: TextSpan(text: axis.label, style: const TextStyle(color: BrewlyColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(labelPoint.dx - painter.width / 2, labelPoint.dy - painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _TasteRadarPainter oldDelegate) => true;
}

class _NumericPadSheet extends StatefulWidget {
  const _NumericPadSheet({
    required this.label,
    required this.unit,
    required this.value,
    required this.step,
    required this.minimum,
    required this.maximum,
    required this.onChanged,
  });
  final String label;
  final String unit;
  final double value;
  final double step;
  final double minimum;
  final double maximum;
  final ValueChanged<double> onChanged;

  @override
  State<_NumericPadSheet> createState() => _NumericPadSheetState();
}

class _NumericPadSheetState extends State<_NumericPadSheet> {
  late String _text;
  var _replaceOnInput = true;

  @override
  void initState() {
    super.initState();
    _text = _format(widget.value);
  }

  String _format(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  double? get _number => double.tryParse(_text);

  void _setText(String next) {
    setState(() => _text = next);
    final value = double.tryParse(next);
    if (value != null && value >= 0) widget.onChanged(value);
  }

  void _type(String character) {
    if (_replaceOnInput) {
      _replaceOnInput = false;
      _setText(character == '.' ? '0.' : character);
      return;
    }
    if (character == '.' && _text.contains('.')) return;
    if (_text == '0' && character != '.') {
      _setText(character);
      return;
    }
    _setText('$_text$character');
  }

  @override
  Widget build(BuildContext context) {
    final number = _number;
    final outsideSuggestedRange = number != null && (number < widget.minimum || number > widget.maximum);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: BrewlyColors.panel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4, decoration: BoxDecoration(color: BrewlyColors.line, borderRadius: BorderRadius.circular(99))),
            const SizedBox(height: 22),
            Text(widget.label.toUpperCase(), style: const TextStyle(color: BrewlyColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.3)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StepButton(
                  icon: Icons.remove_rounded,
                  onPressed: () {
                    _replaceOnInput = false;
                    _setText(_format((number ?? widget.value) - widget.step));
                  },
                ),
                const SizedBox(width: 18),
                Text('$_text ${widget.unit}', style: const TextStyle(color: BrewlyColors.ivory, fontSize: 40, fontWeight: FontWeight.w300, fontFeatures: [FontFeature.tabularFigures()])),
                const SizedBox(width: 18),
                _StepButton(
                  icon: Icons.add_rounded,
                  onPressed: () {
                    _replaceOnInput = false;
                    _setText(_format((number ?? widget.value) + widget.step));
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: outsideSuggestedRange ? 1 : 0,
              child: Text(
                'Typical range: ${_format(widget.minimum)}–${_format(widget.maximum)} ${widget.unit}',
                style: const TextStyle(color: BrewlyColors.muted, fontSize: 12),
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.75,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final key in const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0']) _NumberKey(label: key, onTap: () => _type(key)),
                _NumberKey(
                  icon: Icons.backspace_outlined,
                  onTap: () {
                    _replaceOnInput = false;
                    if (_text.isNotEmpty) _setText(_text.substring(0, _text.length - 1));
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    _replaceOnInput = false;
                    _setText('');
                  },
                  child: const Text('Clear'),
                ),
                const Spacer(),
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberKey extends StatelessWidget {
  const _NumberKey({this.label, this.icon, required this.onTap});
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: BrewlyColors.panelRaised,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: icon == null
                ? Text(label!, style: const TextStyle(color: BrewlyColors.ivory, fontSize: 21, fontWeight: FontWeight.w500, fontFeatures: [FontFeature.tabularFigures()]))
                : Icon(icon, color: BrewlyColors.ivory, size: 20),
          ),
        ),
      );
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 9),
          child,
        ],
      );
}

class _EntryField extends StatelessWidget {
  const _EntryField({
    required this.controller,
    required this.label,
    this.hint,
    this.suffix,
    this.numeric = false,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? suffix;
  final bool numeric;
  final int maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator,
        onChanged: onChanged,
        maxLines: maxLines,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: const TextStyle(color: BrewlyColors.ivory, fontWeight: FontWeight.w600),
        cursorColor: BrewlyColors.accentPrimary,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          labelStyle: const TextStyle(color: BrewlyColors.muted),
          hintStyle: const TextStyle(color: BrewlyColors.muted),
          suffixStyle: const TextStyle(color: BrewlyColors.roast, fontWeight: FontWeight.w700),
          filled: true,
          fillColor: BrewlyColors.panelRaised,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          enabledBorder: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(24)),
          focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: BrewlyColors.accentPrimary, width: 1.5), borderRadius: BorderRadius.circular(24)),
          errorBorder: OutlineInputBorder(borderSide: const BorderSide(color: BrewlyColors.accentPrimary), borderRadius: BorderRadius.circular(24)),
          focusedErrorBorder: OutlineInputBorder(borderSide: const BorderSide(color: BrewlyColors.accentPrimary, width: 1.5), borderRadius: BorderRadius.circular(24)),
        ),
      );
}

class _RoastSelector extends StatelessWidget {
  const _RoastSelector({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: BrewlyColors.panelRaised,
        iconEnabledColor: BrewlyColors.accentPrimary,
        style: const TextStyle(color: BrewlyColors.ivory, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: 'Roast level',
          labelStyle: const TextStyle(color: BrewlyColors.muted),
          filled: true,
          fillColor: BrewlyColors.panelRaised,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          enabledBorder: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(24)),
          focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: BrewlyColors.accentPrimary, width: 1.5), borderRadius: BorderRadius.circular(24)),
        ),
        items: const ['Light roast', 'Medium-light roast', 'Medium roast', 'Medium-dark roast', 'Dark roast']
            .map((roast) => DropdownMenuItem(value: roast, child: Text(roast)))
            .toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();
  @override
  Widget build(BuildContext context) => NavigationBar(
        height: 72,
        backgroundColor: BrewlyColors.panel,
        indicatorColor: BrewlyColors.panelRaised,
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: BrewlyColors.accentPrimary), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.coffee_outlined), label: 'Brew'),
          NavigationDestination(icon: Icon(Icons.article_outlined), label: 'Journal'),
        ],
      );
}

class _RecipeState {
  const _RecipeState({required this.dose, required this.yieldAmount, this.ratioLocked = false});
  final double dose;
  final double yieldAmount;
  final bool ratioLocked;

  double get ratio => yieldAmount / dose;

  _RecipeState copyWith({double? dose, double? yieldAmount, bool? ratioLocked}) => _RecipeState(
        dose: dose ?? this.dose,
        yieldAmount: yieldAmount ?? this.yieldAmount,
        ratioLocked: ratioLocked ?? this.ratioLocked,
      );
}

class _Brew {
  const _Brew(
    this.name,
    this.roast,
    this.notes,
    this.rating,
    this.extraction, {
    required this.method,
    required this.dose,
    required this.yield,
    required this.ratio,
    required this.time,
  });
  final String name;
  final String roast;
  final String notes;
  final String rating;
  final double extraction;
  final String method;
  final String dose;
  final String yield;
  final String ratio;
  final String time;
}
