import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../theme.dart';
import '../widgets/recipe_card.dart';

const _cuisines = [
  'Indian',
  'Italian',
  'Mexican',
  'Chinese',
  'Japanese',
  'Thai',
  'Korean',
  'Vietnamese',
  'Mediterranean',
  'Middle Eastern',
  'French',
  'Greek',
  'Spanish',
  'American',
  'African',
  'Caribbean',
];

const _diets = [
  'vegetarian',
  'vegan',
  'pescatarian',
  'gluten-free',
  'dairy-free',
  'nut-free',
  'egg-free',
  'halal',
  'kosher',
  'low-carb',
  'keto',
  'high-protein',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = RecipeApi();
  final _queryCtrl = TextEditingController();
  final _ingredientCtrl = TextEditingController();

  final List<String> _ingredients = [];
  final Set<String> _selectedDiets = {};
  String? _cuisine;
  int? _maxMinutes;
  int _servings = 2;

  List<Recipe> _recipes = [];
  String? _note;
  String? _error;
  bool _loading = false;
  bool _searchedWithIngredients = false;

  @override
  void dispose() {
    _queryCtrl.dispose();
    _ingredientCtrl.dispose();
    super.dispose();
  }

  bool get _canGenerate =>
      !_loading &&
      (_queryCtrl.text.trim().isNotEmpty || _ingredients.isNotEmpty);

  void _addIngredients(String raw) {
    final parts = raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .map((s) => s.length > 60 ? s.substring(0, 60) : s);
    setState(() {
      for (final p in parts) {
        final exists =
            _ingredients.any((i) => i.toLowerCase() == p.toLowerCase());
        if (!exists && _ingredients.length < 30) _ingredients.add(p);
      }
      _ingredientCtrl.clear();
    });
  }

  Future<void> _generate({bool more = false}) async {
    FocusScope.of(context).unfocus();
    // Flush any text left in the ingredient box.
    if (_ingredientCtrl.text.trim().isNotEmpty) {
      _addIngredients(_ingredientCtrl.text);
    }

    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _recipes = [];
        _note = null;
      }
    });

    try {
      final res = await _api.generate(RecipeRequest(
        query: _queryCtrl.text.trim(),
        ingredients: List.of(_ingredients),
        cuisine: _cuisine,
        diets: _selectedDiets.toList(),
        maxMinutes: _maxMinutes,
        servings: _servings,
        count: 3,
        exclude: _recipes.map((r) => r.title).toList(),
      ));
      if (!mounted) return;
      setState(() {
        _recipes = more ? [..._recipes, ...res.recipes] : res.recipes;
        _note = res.note.isEmpty ? null : res.note;
        _searchedWithIngredients = _ingredients.isNotEmpty;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1498837167922-ddd27525d352'
            '?auto=format&fit=crop&w=1800&q=85',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xCCFFF8EE),
                  Color(0xDDF7F1E7),
                  Color(0xF2F7F1E7),
                ],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x22000000),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PantryAI',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: kText,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Aha! Emi Bhojanam! 😋',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: kPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tell me what you have or what you crave.',
                            style: TextStyle(
                              fontSize: 16,
                              color: kMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'I’ll invent something delicious from around the world.',
                            style: TextStyle(fontSize: 14, color: kMuted),
                          ),
                          const SizedBox(height: 16),
                          _field(
                            controller: _queryCtrl,
                            hint: 'A dish or craving (e.g. spicy noodles)',
                            icon: Icons.restaurant_menu,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) =>
                                _canGenerate ? _generate() : null,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            controller: _ingredientCtrl,
                            hint: 'Ingredients you have',
                            icon: Icons.kitchen,
                            onSubmitted: _addIngredients,
                            suffix: IconButton(
                              icon:
                                  const Icon(Icons.add_circle, color: kPrimary),
                              onPressed: () =>
                                  _addIngredients(_ingredientCtrl.text),
                            ),
                          ),
                          if (_ingredients.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                for (final i in _ingredients)
                                  InputChip(
                                    label: Text(i,
                                        style: const TextStyle(
                                            color: Colors.white)),
                                    backgroundColor: kPrimary,
                                    deleteIconColor: Colors.white,
                                    onDeleted: () =>
                                        setState(() => _ingredients.remove(i)),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          _preferences(),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _canGenerate ? () => _generate() : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: kPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text(
                              'Generate recipes',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_loading) _loadingView(),
                    if (_error != null) _errorView(_error!),
                    if (_note != null && !_loading)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(_note!,
                            style: const TextStyle(
                                fontSize: 14, color: kMuted, height: 1.4)),
                      ),
                    for (var i = 0; i < _recipes.length; i++)
                      RecipeCard(
                        key: ValueKey('${_recipes[i].title}-$i'),
                        recipe: _recipes[i],
                        hadIngredients: _searchedWithIngredients,
                      ),
                    if (_recipes.isNotEmpty && !_loading) ...[
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => _generate(more: true),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Show me different ones'),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Recipes and nutrition values are AI-generated estimates. Always check '
                        'ingredient labels for allergens and use your own judgement for food safety.',
                        style:
                            TextStyle(fontSize: 12, color: kMuted, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    Widget? suffix,
  }) {
    OutlineInputBorder border() => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: border(),
        enabledBorder: border(),
      ),
    );
  }

  Widget _preferences() {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: kBorder),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: const Text('Preferences & dietary needs',
            style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          [
            if (_cuisine != null) _cuisine!,
            ..._selectedDiets,
            if (_maxMinutes != null) '≤ $_maxMinutes min',
            '$_servings serving${_servings == 1 ? '' : 's'}',
          ].join(' · '),
          style: const TextStyle(fontSize: 12, color: kMuted),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cuisine', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            initialValue: _cuisine,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [
              const DropdownMenuItem<String?>(
                  value: null, child: Text('Any cuisine (surprise me)')),
              for (final c in _cuisines)
                DropdownMenuItem<String?>(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _cuisine = v),
          ),
          const SizedBox(height: 14),
          const Text('Dietary needs',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final d in _diets)
                FilterChip(
                  label: Text(d),
                  selected: _selectedDiets.contains(d),
                  onSelected: (on) => setState(() {
                    on ? _selectedDiets.add(d) : _selectedDiets.remove(d);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Max cooking time',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final m in <int?>[null, 15, 30, 60])
                ChoiceChip(
                  label: Text(m == null ? 'Any' : '≤ $m min'),
                  selected: _maxMinutes == m,
                  onSelected: (_) => setState(() => _maxMinutes = m),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('Servings',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              IconButton(
                onPressed:
                    _servings > 1 ? () => setState(() => _servings--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_servings',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              IconButton(
                onPressed:
                    _servings < 12 ? () => setState(() => _servings++) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _loadingView() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            CircularProgressIndicator(color: kPrimary),
            SizedBox(height: 14),
            Text('Cooking up ideas… this can take 20–40 seconds.',
                style: TextStyle(color: kMuted)),
          ],
        ),
      );

  Widget _errorView(String message) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kErrorLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child:
            Text(message, style: const TextStyle(color: kError, fontSize: 14)),
      );
}
