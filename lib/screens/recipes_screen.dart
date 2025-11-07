import 'package:flutter/material.dart';
import 'dart:ui' show PointerDeviceKind;
import '../models/recipe.dart';
import '../data/recipes_data.dart';
import 'recipe_detail_screen.dart';

// Retourne une icône appropriée pour la catégorie (fallback fourni)
IconData _iconForCategory(String cat) {
  final key = cat.toLowerCase();
  if (key.contains('trad') || key.contains('plat')) {
    return Icons.restaurant;
  }
  if (key.contains('épic') || key.contains('epic') || key.contains('piquant')) {
    return Icons.local_fire_department;
  }
  if (key.contains('veg') || key.contains('vég') || key.contains('végét')) {
    return Icons.eco;
  }
  if (key.contains('dessert')) {
    return Icons.cake;
  }
  if (key.contains('boisson') || key.contains('drink')) {
    return Icons.local_drink;
  }
  return Icons.restaurant_menu;
}

// ScrollBehavior that prevents the platform scrollbar from being shown
class _NoScrollbarBehavior extends ScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  // allow mouse and touch dragging so horizontal scroll still works on desktop
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        centerTitle: false,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Material(
            color: theme.colorScheme.primaryContainer,
            shape: const CircleBorder(),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: theme.colorScheme.onPrimaryContainer,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
              splashRadius: 20,
              padding: const EdgeInsets.all(6),
            ),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Recettes',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ScrollConfiguration(
          behavior: _NoScrollbarBehavior(),
          child: ListView(
            children: recipesByCategory.entries.map((entry) {
              final cat = entry.key;
              final items = entry.value;
              final icon = _iconForCategory(cat);

              // Use an outer LayoutBuilder to determine available width for each category block
              return LayoutBuilder(
                builder: (ctx, constraints) {
                  final containerWidth = constraints.maxWidth;

                  // childAspect previously used to compute heights; now we compute heights
                  // from image aspect ratio directly so this value is no longer needed.

                  // Build the display list: ensure at least 2 visible items and keep a 'Bientôt' placeholder
                  final List<dynamic> displayList = [];
                  if (items.isEmpty) {
                    displayList.addAll([
                      const _PlaceholderRecipeCard(),
                      const _PlaceholderRecipeCard(),
                    ]);
                  } else if (items.length == 1) {
                    displayList.add(items[0]);
                    displayList.add(items[0]);
                    displayList.add(const _PlaceholderRecipeCard());
                  } else {
                    displayList.addAll(items);
                  }

                  // Make cards more compact: smaller width and slightly reduced height
                  final itemWidth = (containerWidth * 0.32).clamp(120.0, 460.0);
                  // Compute image height from aspect ratio (4/3) then add a safe content area
                  final imageHeight = itemWidth * (3 / 4);
                  const double minContentArea =
                      72.0; // space for title, icons and button
                  final itemHeight = (imageHeight + minContentArea).clamp(
                    120.0,
                    900.0,
                  );

                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: icon + title + "Voir tout"
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                cat,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  // Reduced category title sizes for a more compact layout
                                  fontSize: containerWidth > 800 ? 16 : 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: Icon(
                                Icons.chevron_right,
                                color: theme.colorScheme.primary,
                                size: 18,
                              ),
                              tooltip: 'Voir tout',
                              splashRadius: 18,
                              padding: const EdgeInsets.all(4),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Horizontal list of cards
                        SizedBox(
                          height: itemHeight,
                          child: ScrollConfiguration(
                            behavior: _NoScrollbarBehavior(),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: displayList.length,
                              padding: EdgeInsets.zero,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final obj = displayList[index];
                                if (obj is Recipe) {
                                  return SizedBox(
                                    width: itemWidth,
                                    child: _RecipeCard(recipe: obj),
                                  );
                                }
                                // placeholder widget
                                return SizedBox(
                                  width: itemWidth,
                                  child: obj as Widget,
                                );
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _RecipeCard extends StatefulWidget {
  final Recipe recipe;
  const _RecipeCard({required this.recipe});

  @override
  State<_RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<_RecipeCard> {
  bool _hover = false;
  bool _pressed = false;

  double get _scale => _pressed ? 0.96 : (_hover ? 1.02 : 1.0);

  void _onTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(recipe: widget.recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 150),
          scale: _scale,
          curve: Curves.easeOut,
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final w = constraints.maxWidth;
              final scaleFactor = (w / 300).clamp(0.65, 1.0);
              // reduce baselines so text / icons / paddings are smaller
              // Slightly reduced title baseline to fit the more compact card
              final double titleSize = (16 * scaleFactor).clamp(12.0, 18.0);
              final double smallSize = (10 * scaleFactor).clamp(9.0, 12.0);
              // Increased star size baseline and upper clamp for better visibility
              final double iconSize = (15 * scaleFactor).clamp(10.0, 16.0);
              // reduce internal padding for a tighter card layout
              final double paddingAll = (6 * scaleFactor).clamp(4.0, 8.0);

              return Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Image.asset(
                              widget.recipe.image,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  Container(color: Colors.grey[200]),
                            ),
                          ),
                          // author initial avatar top-right
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              radius: (12 * scaleFactor).clamp(10.0, 18.0),
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              child: Text(
                                widget.recipe.authorInitial,
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                  fontSize: (12 * scaleFactor).clamp(
                                    10.0,
                                    14.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(paddingAll),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.recipe.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: titleSize,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: paddingAll / 2),
                          // Use a Wrap so the info can wrap to the next line on small widths
                          Wrap(
                            spacing: 8 * scaleFactor,
                            runSpacing: 6 * scaleFactor,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    size: iconSize,
                                    color: theme.colorScheme.primary,
                                  ),
                                  SizedBox(width: 6 * scaleFactor),
                                  Text(
                                    widget.recipe.rating.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: smallSize,
                                    ),
                                  ),
                                ],
                              ),

                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule,
                                    size: (iconSize - 2).clamp(10.0, 16.0),
                                    color: theme.colorScheme.onSurface
                                        .withAlpha(180),
                                  ),
                                  SizedBox(width: 6 * scaleFactor),
                                  Text(
                                    '${widget.recipe.minutes} min',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: smallSize,
                                    ),
                                  ),
                                ],
                              ),

                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.kitchen,
                                    size: (iconSize - 2).clamp(10.0, 16.0),
                                    color: theme.colorScheme.onSurface
                                        .withAlpha(180),
                                  ),
                                  SizedBox(width: 6 * scaleFactor),
                                  Text(
                                    '${widget.recipe.ingredients.length}',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: smallSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          SizedBox(height: paddingAll / 2),
                          Row(children: [const Spacer()]),
                          // 'Voir plus' button removed (compact card)
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PlaceholderRecipeCard extends StatelessWidget {
  const _PlaceholderRecipeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.surface.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty,
            size: 36,
            color: theme.colorScheme.onSurface.withAlpha(140),
          ),
          const SizedBox(height: 8),
          Text('Bientôt', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Plus de recettes à venir',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withAlpha(140),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
