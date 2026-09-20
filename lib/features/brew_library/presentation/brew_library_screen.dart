import 'package:flutter/material.dart';

import '../../../core/theme/brewly_theme.dart';

class BrewLibraryScreen extends StatefulWidget {
  const BrewLibraryScreen({super.key});

  @override
  State<BrewLibraryScreen> createState() => _BrewLibraryScreenState();
}

class _BrewLibraryScreenState extends State<BrewLibraryScreen> {
  var _method = 'V60';

  @override
  Widget build(BuildContext context) {
    final brews = <_Brew>[
      const _Brew('Ethiopia — Aricha', 'Light roast', 'Jasmine · Peach · Bergamot', '4.8', 0.88),
      const _Brew('Colombia — La Palma', 'Medium roast', 'Red apple · Caramel · Cocoa', '4.6', 0.74),
      const _Brew('Kenya — Kirinyaga', 'Light roast', 'Blackcurrant · Tomato · Sugar', '4.5', 0.63),
    ];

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
                  Text('YOUR BREWS', style: Theme.of(context).textTheme.labelMedium),
                  const Text('Recent  ⌄', style: TextStyle(color: BrewlyColors.ivory)),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: brews.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => _BrewCard(brew: brews[index]),
                ),
              ),
              const SizedBox(height: 12),
              const _NewBrewButton(),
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
    const options = ['V60', 'ESPRESSO', 'AEROPRESS'];
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: BrewlyColors.line), borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: options.map((option) {
          final selected = option == value;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Semantics(
                button: true,
                selected: selected,
                child: InkWell(
                  onTap: () => onChanged(option),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: selected ? BrewlyColors.lime : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(option, textAlign: TextAlign.center, style: TextStyle(color: selected ? BrewlyColors.ink : BrewlyColors.ivory, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .6)),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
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
              const Icon(Icons.star_rounded, color: BrewlyColors.lime, size: 18),
              const SizedBox(width: 4),
              Text(brew.rating, style: const TextStyle(color: BrewlyColors.ivory, fontSize: 18, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 7),
            Text(brew.roast, style: const TextStyle(color: BrewlyColors.roast)),
            const SizedBox(height: 8),
            Text(brew.notes, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            _ExtractionLine(progress: brew.extraction),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Metric('DOSE', '15 g'), _Metric('WATER', '250 g'), _Metric('RATIO', '1:16.7'), _Metric('TIME', '2:45'),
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
          child: LinearProgressIndicator(value: value, minHeight: 4, backgroundColor: BrewlyColors.line, valueColor: const AlwaysStoppedAnimation(BrewlyColors.lime)),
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
  const _NewBrewButton();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add, color: BrewlyColors.lime),
          label: const Text('NEW BREW'),
          style: OutlinedButton.styleFrom(foregroundColor: BrewlyColors.ivory, side: const BorderSide(color: BrewlyColors.lime), padding: const EdgeInsets.symmetric(vertical: 18)),
        ),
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
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: BrewlyColors.lime), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.coffee_outlined), label: 'Brew'),
          NavigationDestination(icon: Icon(Icons.article_outlined), label: 'Journal'),
        ],
      );
}

class _Brew {
  const _Brew(this.name, this.roast, this.notes, this.rating, this.extraction);
  final String name;
  final String roast;
  final String notes;
  final String rating;
  final double extraction;
}
