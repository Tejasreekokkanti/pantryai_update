import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/recipe.dart';
import '../theme.dart';

class RecipeCard extends StatefulWidget {
  final Recipe recipe;

  /// True when the user typed ingredients (so "you have everything" is meaningful).
  final bool hadIngredients;
  final bool initiallyOpen;

  const RecipeCard({
    super.key,
    required this.recipe,
    this.hadIngredients = false,
    this.initiallyOpen = false,
  });

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  late bool _open = widget.initiallyOpen;

  String _n(double v) => v.round().toString();

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final n = r.nutrition;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: kText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (r.cuisine.isNotEmpty)
                              _Tag(r.cuisine, strong: true),
                            for (final t in r.dietaryTags.take(3)) _Tag(t),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ProteinBadge(grams: n.proteinG),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '⏱ ${r.totalMinutes} min · 🍽 ${r.servings} serving${r.servings == 1 ? '' : 's'}'
                '${r.difficulty.isEmpty ? '' : ' · ${r.difficulty}'} · 🔥 ${_n(n.calories)} kcal',
                style: const TextStyle(fontSize: 13, color: kMuted),
              ),
              const SizedBox(height: 4),
              Text(
                r.description,
                maxLines: _open ? null : 2,
                overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 14, color: kText, height: 1.35),
              ),
              const SizedBox(height: 10),
              if (r.missingIngredients.isNotEmpty)
                _Pill(
                  text: 'You may need: ${r.missingIngredients.join(', ')}',
                  color: kWarn,
                  background: kWarnLight,
                )
              else if (widget.hadIngredients)
                const _Pill(
                  text: '✓ Uses what you have (plus pantry staples)',
                  color: kPrimary,
                  background: kPrimaryLight,
                ),
              if (_open) ...[
                const SizedBox(height: 14),
                const Divider(color: kBorder, height: 1),
                const SizedBox(height: 12),
                const _SectionTitle('Nutrition per serving (estimate)'),
                Row(
                  children: [
                    _Stat(label: 'Calories', value: _n(n.calories)),
                    _Stat(
                        label: 'Protein',
                        value: '${n.proteinG.toStringAsFixed(1)} g'),
                    _Stat(label: 'Carbs', value: '${_n(n.carbsG)} g'),
                    _Stat(label: 'Fat', value: '${_n(n.fatG)} g'),
                    _Stat(label: 'Fibre', value: '${_n(n.fiberG)} g'),
                  ],
                ),
                const SizedBox(height: 16),
                const _SectionTitle('Ingredients'),
                for (final i in r.ingredients)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ${i.quantity} ${i.name}${i.optional ? ' (optional)' : ''}',
                          style: const TextStyle(fontSize: 14, height: 1.3),
                        ),
                        if (i.substitutes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              'Swap: ${i.substitutes.join(', ')}',
                              style:
                                  const TextStyle(fontSize: 12, color: kMuted),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const _SectionTitle('Steps'),
                for (var s = 0; s < r.steps.length; s++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${s + 1}. ${r.steps[s]}',
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                if (r.tips.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const _SectionTitle('Tips'),
                  for (final t in r.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('💡 $t',
                          style: const TextStyle(fontSize: 14, height: 1.35)),
                    ),
                ],
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  _open ? 'Tap to collapse' : 'Tap for full recipe',
                  style: const TextStyle(fontSize: 12, color: kMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

class _Tag extends StatelessWidget {
  final String text;
  final bool strong;
  const _Tag(this.text, {this.strong = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: strong ? kPrimary : kBackground,
          borderRadius: BorderRadius.circular(10),
          border: strong ? null : Border.all(color: kBorder),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: strong ? Colors.white : kMuted,
          ),
        ),
      );
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;
  const _Pill(
      {required this.text, required this.color, required this.background});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: color),
        ),
      );
}

class _ProteinBadge extends StatelessWidget {
  final double grams;
  const _ProteinBadge({required this.grams});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: kPrimaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '${grams.toStringAsFixed(1)} g',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kPrimary,
              ),
            ),
            const Text('protein',
                style: TextStyle(fontSize: 11, color: kPrimary)),
          ],
        ),
      );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: kBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 10, color: kMuted)),
            ],
          ),
        ),
      );
}
