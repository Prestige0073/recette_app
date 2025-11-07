import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'filter_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'benin_map_screen.dart';
import 'profile_screen.dart';
import 'recipes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ApiService api = ApiService();
  List recipes = [];
  int _selectedBottom = 0;

  // FAB float animation
  late final AnimationController _fabController;
  late final Animation<double> _fabAnim;

  // Controllers and hint flags for horizontal lists so we can show affordances
  late final ScrollController _catsController;
  late final ScrollController _popularController;
  bool _showCatsHint = true;
  bool _showPopularHint = true;

  // local favorites tracking for popular cards (store recipe index)
  final Set<int> _favorites = <int>{};

  // temporary local data for Popular cards (will later be replaced by API)
  final List<Map<String, String>> _popularSamples = [
    {'title': 'Poulet Yassa', 'image': 'assets/images/b1.jpg'},
    {'title': 'Attiéké au poisson', 'image': 'assets/images/b2.jpg'},
    {'title': 'Mafé du chef', 'image': 'assets/images/b3.jpg'},
    {'title': 'Fufu & sauce', 'image': 'assets/images/b1.jpg'},
    {'title': 'Riz gras', 'image': 'assets/images/b2.jpg'},
    {'title': 'Brochettes épicées', 'image': 'assets/images/b3.jpg'},
  ];

  @override
  void initState() {
    super.initState();
    fetchRecipes();

    _catsController = ScrollController();
    _catsController.addListener(() {
      if (_catsController.hasClients &&
          _catsController.offset > 10 &&
          _showCatsHint) {
        setState(() => _showCatsHint = false);
      }
    });

    _popularController = ScrollController();
    _popularController.addListener(() {
      if (_popularController.hasClients &&
          _popularController.offset > 10 &&
          _showPopularHint) {
        setState(() => _showPopularHint = false);
      }
    });

    // FAB animation: gentle vertical float
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fabAnim = Tween<double>(
      begin: -6.0,
      end: 6.0,
    ).animate(CurvedAnimation(parent: _fabController, curve: Curves.easeInOut));
    _fabController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _catsController.dispose();
    _popularController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  void fetchRecipes() async {
    try {
      final data = await api.getRecipes();
      if (!mounted) return;
      setState(() => recipes = data);
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    // responsive category strip height (slightly reduced on small screens)
    final double catHeight = width > 800 ? 88.0 : (width > 400 ? 76.0 : 68.0);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withAlpha(31),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Builder(
                            builder: (ctx) {
                              try {
                                return SvgPicture.asset(
                                  'assets/images/logo.svg',
                                  width: 28,
                                  height: 28,
                                  colorFilter: ColorFilter.mode(
                                    theme.colorScheme.primary,
                                    BlendMode.srcIn,
                                  ),
                                  // child argument intentionally last (none here)
                                );
                              } catch (_) {
                                return Text(
                                  'NA',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'nùdidà',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RecipesScreen()),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Recettes',
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Rechercher',
                    onPressed: _openSearchModal,
                    icon: Icon(
                      Icons.search,
                      color: theme.colorScheme.onSurface.withAlpha(204),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          'A',
                          style: TextStyle(color: theme.colorScheme.onPrimary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Hero carousel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                height: width > 800 ? 260 : 180,
                child: _HeroCarousel(
                  height: width > 800 ? 260 : 180,
                  onExplore: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FilterScreen(title: 'Explorer'),
                    ),
                  ),
                  onCook: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FilterScreen(title: 'Commencer'),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Main scrollable content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => fetchRecipes(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Categories
                      Padding(
                        padding: EdgeInsets.zero,
                        child: SizedBox(
                          height: catHeight,
                          child: Stack(
                            children: [
                              ListView(
                                controller: _catsController,
                                primary: false,
                                shrinkWrap: true,
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                children: [
                                  const SizedBox(width: 8),
                                  _buildCategory(
                                    context,
                                    Icons.restaurant,
                                    'Plats traditionnels',
                                  ),
                                  _buildCategory(
                                    context,
                                    Icons.local_fire_department,
                                    'Épicés',
                                  ),
                                  _buildCategory(
                                    context,
                                    Icons.grass,
                                    'Végétarien',
                                  ),
                                  _buildCategory(
                                    context,
                                    Icons.timer,
                                    'Rapides',
                                  ),
                                  _buildCategory(context, Icons.star, 'Chefs'),
                                  const SizedBox(width: 8),
                                ],
                              ),
                              if (_showCatsHint)
                                Positioned(
                                  right: 4,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          Colors.transparent,
                                          theme.colorScheme.surface.withAlpha(
                                            31,
                                          ),
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: theme.colorScheme.onPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Popular
                      Padding(
                        padding: EdgeInsets.zero,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withAlpha(18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.local_fire_department,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Populaires du moment',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: width > 800 ? 18 : 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // 'Voir tout' stylized button placed below the bar, right aligned
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const FilterScreen(title: 'Populaires'),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.primary,
                            backgroundColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            minimumSize: const Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Voir tout',
                                style: TextStyle(
                                  fontSize: width > 800 ? 10 : 9,
                                  fontWeight: FontWeight.w500,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right,
                                size: 12,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),

                      GridView.builder(
                        shrinkWrap: true,
                        primary: false,
                        padding: EdgeInsets.zero,
                        // choose a childAspectRatio that adapts to screen width
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: width > 800 ? 200 : 160,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: width > 800
                              ? 0.78
                              : (width > 400 ? 0.72 : 0.68),
                        ),
                        itemCount: _popularSamples.length,
                        itemBuilder: (context, index) {
                          final item = _popularSamples[index];
                          return _buildPopularCard(item, index, theme);
                        },
                      ),

                      const SizedBox(height: 16),

                      // Régions du Bénin
                      Padding(
                        padding: EdgeInsets.zero,
                        child: Text(
                          'Régions du Bénin',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Large regions (départements / grandes zones)
                      SizedBox(
                        height: 96,
                        child: ListView(
                          primary: false,
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildRegionCard(context, 'Littoral'),
                            _buildRegionCard(context, 'Atlantique'),
                            _buildRegionCard(context, 'Ouémé'),
                            _buildRegionCard(context, 'Plateau'),
                            _buildRegionCard(context, 'Zou'),
                            _buildRegionCard(context, 'Collines'),
                            _buildRegionCard(context, 'Borgou'),
                            _buildRegionCard(context, 'Alibori'),
                            _buildRegionCard(context, 'Donga'),
                            _buildRegionCard(context, 'Atacora'),
                            _buildRegionCard(context, 'Couffo'),
                            _buildRegionCard(context, 'Mono'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Carte interactive du Bénin (cliquable -> écran carte)
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BeninMapScreen(),
                          ),
                        ),
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            color: theme.colorScheme.surface,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Placeholder map area (InteractiveViewer is on the map screen)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.map,
                                          size: 36,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Carte du Bénin',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Touchez pour ouvrir la carte interactive',
                                          style: TextStyle(
                                            color: theme.colorScheme.onSurface
                                                .withAlpha(150),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withAlpha(24),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.my_location,
                                          size: 16,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Géolocalisation',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: AnimatedBuilder(
          animation: _fabAnim,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, 20 + _fabAnim.value), // base 20 + animated offset
            child: child,
          ),
          child: FloatingActionButton.small(
            onPressed: () {
              // 'Ajouter' action: select index 2 (Ajouter) or open an add screen
              setState(() => _selectedBottom = 2);
            },
            backgroundColor: theme.colorScheme.primary,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.add, size: 20),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        elevation: 4,
        color: theme.colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                // 5 equal columns: home | recettes | spacer (for FAB) | favoris | profil
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _navItem(Icons.home, 'Home', 0, theme),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _navItem(Icons.menu_book, 'Recettes', 1, theme),
                  ),
                ),
                // center empty cell to reserve space for the FAB
                const Expanded(child: SizedBox()),
                Expanded(
                  child: Center(
                    child: _navItem(Icons.favorite, 'Favoris', 3, theme),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _navItem(Icons.person, 'Profil', 4, theme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index, ThemeData theme) {
    final selected = _selectedBottom == index;
    return InkWell(
      onTap: () {
        if (index == 4) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
          return;
        }

        // Navigate to Recettes screen when tapping the 'Recettes' nav item
        if (index == 1) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const RecipesScreen()));
          setState(() => _selectedBottom = index);
          return;
        }

        setState(() => _selectedBottom = index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withAlpha(153),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withAlpha(153),
            ),
          ),
        ],
      ),
    );
  }

  void _openSearchModal() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black26,
      builder: (ctx) {
        return GestureDetector(
          onTap: () => Navigator.of(ctx).pop(),
          child: DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.25,
            maxChildSize: 0.9,
            builder: (_, controller) => Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'search-hero',
                        child: Material(
                          color: Colors.transparent,
                          child: Icon(
                            Icons.search,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: TextEditingController(),
                          decoration: InputDecoration(
                            hintText: 'Rechercher une recette, ingrédient...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (v) {},
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(
                          Icons.close,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: 6,
                      itemBuilder: (_, i) => ListTile(
                        leading: GestureDetector(
                          onTap: () => Navigator.of(ctx).push(
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: theme.colorScheme.primary,
                            child: Text('R${i + 1}'),
                          ),
                        ),
                        title: Text('Résultat exemple ${i + 1}'),
                        subtitle: Text('Suggestion patrimoine culinaire'),
                        onTap: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionAnimationController: null,
    );
  }

  Widget _buildCategory(BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);
    final sw = MediaQuery.of(context).size.width;
    // dynamic label width and icon padding to make the strip responsive
    final double labelW = (sw * 0.18).clamp(64.0, 92.0);
    final double iconPad = sw > 800 ? 12.0 : (sw > 400 ? 10.0 : 8.0);
    final double vPad = sw > 400 ? 6.0 : 4.0;
    final double fontSize = sw > 800 ? 13.0 : (sw > 400 ? 12.0 : 11.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: vPad),
      child: Column(
        children: [
          Material(
            color: theme.colorScheme.primary.withAlpha(20),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.all(iconPad),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
            ),
          ),
          SizedBox(height: vPad),
          SizedBox(
            width: labelW,
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: fontSize),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionCard(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 160,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Découvrir recettes',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withAlpha(179),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularCard(dynamic item, int index, ThemeData theme) {
    final title = (item is Map && item['title'] != null)
        ? item['title'] as String
        : 'Recette';
    final image = (item is Map && item['image'] != null)
        ? item['image'] as String
        : 'assets/images/b1.jpg';

    final isFav = _favorites.contains(index);
    final double rating = 4.5 + (index % 5) * 0.1;
    final String ratingStr = rating.toStringAsFixed(1);
    final String authorInitial = title.isNotEmpty
        ? title[0].toUpperCase()
        : 'A';
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        // onTap removed: popular cards should no longer navigate to the detail page
        onTap: null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Use the actual card width to compute a scale factor so
            // fonts and circle sizes shrink on narrow cards.
            final double cardW = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width / 2;
            // base width 160 -> scale 1.0, smaller widths scale down to 0.7
            final double scale = (cardW / 160).clamp(0.7, 1.0);

            final double titleFont = (14.0 * scale).clamp(10.0, 14.0);
            final double smallFont = (12.0 * scale).clamp(9.0, 12.0);
            // bump star size so the rating icon is more prominent on all sizes
            final double starSize = (20.0 * scale).clamp(14.0, 20.0);
            final double avatarRadius = (12.0 * scale).clamp(8.0, 12.0);
            final double favIconSize = (18.0 * scale).clamp(12.0, 18.0);

            return Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: Colors.grey[300]),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Material(
                          color: Colors.black26,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              setState(() {
                                if (isFav) {
                                  _favorites.remove(index);
                                } else {
                                  _favorites.add(index);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav
                                    ? theme.colorScheme.primary
                                    : Colors.white,
                                size: favIconSize,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Fill the remaining card height and anchor title + bottom row to the bottom
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 10, 38),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: titleFont,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: starSize,
                              color: theme.colorScheme.primary,
                            ),
                            SizedBox(width: 6 * scale),
                            Text(
                              ratingStr,
                              style: TextStyle(fontSize: smallFont),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ProfileScreen(),
                                ),
                              ),
                              child: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  authorInitial,
                                  style: TextStyle(
                                    fontSize: (12.0 * scale).clamp(8.0, 12.0),
                                    color: theme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  final double height;
  final VoidCallback onExplore;
  final VoidCallback onCook;
  const _HeroCarousel({
    required this.height,
    required this.onExplore,
    required this.onCook,
  });

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  late final PageController _pageCtrl;
  late final int _initialPage;
  int _index = 0;
  late final List<String> _images;

  @override
  void initState() {
    super.initState();
    _images = [
      'assets/images/b1.jpg',
      'assets/images/b2.jpg',
      'assets/images/b3.jpg',
    ];
    _initialPage = _images.length * 1000;
    _pageCtrl = PageController(
      viewportFraction: 0.92,
      initialPage: _initialPage,
    );
    Future.delayed(const Duration(seconds: 4), _autoScroll);
  }

  void _autoScroll() {
    if (!mounted) return;
    final currentAbsolute = _pageCtrl.hasClients
        ? (_pageCtrl.page?.round() ?? _pageCtrl.initialPage)
        : _initialPage;
    final nextAbsolute = currentAbsolute + 1;
    _pageCtrl.animateToPage(
      nextAbsolute,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
    setState(() => _index = nextAbsolute % _images.length);
    Future.delayed(const Duration(seconds: 3), _autoScroll);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageCtrl,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (ctx, i) {
                final img = _images[i % _images.length];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.0,
                    vertical: 4.0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      img,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (c, e, s) =>
                          Container(color: Colors.grey[300]),
                    ),
                  ),
                );
              },
              onPageChanged: (i) => setState(() => _index = i % _images.length),
            ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withAlpha(71),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),

            Positioned(
              left: 24,
              right: 24,
              bottom: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Découvre les saveurs de l\'Afrique',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        ElevatedButton(
                          onPressed: widget.onExplore,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            alignment: Alignment.center,
                          ),
                          child: const Center(
                            child: Text(
                              'Explorer les recettes',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: widget.onCook,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Colors.white.withAlpha(153),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            alignment: Alignment.center,
                          ),
                          child: const Center(
                            child: Text(
                              'Commencer à cuisiner',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              right: 24,
              bottom: 12,
              child: Row(
                children: List.generate(
                  _images.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _index == i ? 10 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _index == i
                          ? theme.colorScheme.primary
                          : Colors.white.withAlpha(153),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
