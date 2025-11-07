import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        title: Text(
          'Profil',
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card (responsive: vertical on narrow screens, horizontal on wide)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 520;
                    // make the profile avatar a bit larger (slightly increased)
                    final avatarSize = isNarrow ? 80.0 : 108.0;
                    final nameStyle = TextStyle(
                      fontSize: isNarrow ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    );

                    if (isNarrow) {
                      // Vertical layout for small widths
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildAvatar(avatarSize, theme),
                          const SizedBox(height: 12),
                          Text(
                            'Adélaïde K.',
                            style: nameStyle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Passionnée de cuisine traditionnelle. Partage de recettes et astuces.',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withAlpha(200),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildStat('Recettes', '124', theme),
                              const SizedBox(width: 12),
                              _buildStat('Abonnés', '3.2k', theme),
                              const SizedBox(width: 12),
                              _buildStat('Favoris', '88', theme),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    }

                    // Horizontal layout for wider screens
                    return Row(
                      children: [
                        _buildAvatar(avatarSize, theme),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Adélaïde K.', style: nameStyle),
                              const SizedBox(height: 6),
                              Text(
                                'Passionnée de cuisine traditionnelle. Partage de recettes et astuces.',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface.withAlpha(
                                    200,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _buildStat('Recettes', '124', theme),
                                  const SizedBox(width: 12),
                                  _buildStat('Abonnés', '3.2k', theme),
                                  const SizedBox(width: 12),
                                  _buildStat('Favoris', '88', theme),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Button removed as requested
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Favorites quick access
            Text(
              'Accès rapide',
              style: TextStyle(
                fontSize: 16,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.favorite, size: 18),
                    label: const Text(
                      'Mes favoris',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.receipt_long, size: 18),
                    label: const Text(
                      'Mes recettes',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Settings / actions
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Paramètres'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: const Text('Aide & support'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Se déconnecter'),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: theme.colorScheme.onSurface)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(160)),
        ),
      ],
    );
  }
}

Widget _buildAvatar(double size, ThemeData theme) {
  // Stack used to place a small camera icon at the top-right of the avatar
  return Stack(
    clipBehavior: Clip.none,
    children: [
      CircleAvatar(
        radius: size / 2,
        backgroundColor: theme.colorScheme.primary,
        child: Text(
          'A',
          style: TextStyle(
            color: theme.colorScheme.onPrimary,
            fontSize: size / 2.2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Positioned(
        right: -4,
        top: -4,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha(217),
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.onSurface.withAlpha(15),
                ),
              ),
              child: Icon(
                Icons.camera_alt,
                size: 14,
                color: theme.colorScheme.onSurface.withAlpha(230),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
