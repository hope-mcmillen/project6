import 'package:flutter/material.dart';

import '../core/data/firebase_backend.dart';
import '../core/logging/app_log.dart';
import '../core/widgets/app_logo.dart';
import '../features/closet/add_item_screen.dart';
import '../features/closet/closet_heading.dart';
import '../features/closet/closet_screen.dart';
import '../features/fit_check/fit_check_screen.dart';
import '../features/outfits/outfit_request_screen.dart';
import '../features/settings/settings_screen.dart';
import 'app_dependencies.dart';
import 'offline_banner.dart';

class Garment {
  Garment(this.name, this.category, this.color, this.days, this.icon);
  final String name, category;
  final Color color;
  int days;
  final IconData icon;
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const tabNames = [
    'Today',
    'Wardrobe',
    'Add item',
    'Outfits',
    'Fit Check',
  ];

  int tab = 0;
  String occasion = 'Everyday', style = 'Casual';
  bool saved = false;
  final input = TextEditingController();
  final chatScroll = ScrollController();
  final messages = <(String, bool)>[];
  final clothes = <Garment>[
    Garment(
      'Daisy tee',
      'Tops',
      const Color(0xFFE59AB6),
      10,
      Icons.local_florist_outlined,
    ),
    Garment(
      'Linen shirt',
      'Tops',
      const Color(0xFFD9BC77),
      8,
      Icons.checkroom_outlined,
    ),
    Garment(
      'Green sneakers',
      'Shoes',
      const Color(0xFF65816A),
      1,
      Icons.directions_walk,
    ),
    Garment(
      'Everyday shorts',
      'Bottoms',
      const Color(0xFFBEB39A),
      6,
      Icons.checkroom_outlined,
    ),
    Garment(
      'Sunday heels',
      'Shoes',
      const Color(0xFFC6A6B7),
      20,
      Icons.directions_walk,
    ),
    Garment(
      'Floral skirt',
      'Bottoms',
      const Color(0xFFE3BD55),
      40,
      Icons.local_florist_outlined,
    ),
  ];

  @override
  void dispose() {
    input.dispose();
    chatScroll.dispose();
    super.dispose();
  }

  /// Switches tabs and logs where the user went and how they got there.
  void goToTab(int value, String how) {
    if (value == tab) {
      AppLog.nav('Already on the ${tabNames[tab]} tab ($how)');
      return;
    }
    AppLog.nav('Tab ${tabNames[tab]} -> ${tabNames[value]} ($how)');
    setState(() => tab = value);
  }

  void openSettings() {
    AppLog.tap('Settings', screen: tabNames[tab]);
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/settings'),
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void notice(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                child: Row(
                  children: [
                    const AppLogo(size: 40),
                    const SizedBox(width: 12),
                    // Expanded, so large text sizes shorten the title rather
                    // than push the buttons off screen.
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'FitCheck AI',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Home',
                      onPressed: () => goToTab(0, 'home button'),
                      icon: const Icon(Icons.home_outlined),
                    ),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: openSettings,
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
              ),
              OfflineBanner(connection: AppDependencies.of(context).connection),
              Expanded(
                child: switch (tab) {
                  0 => home(),
                  1 => wardrobe(),
                  2 => capture(),
                  3 => outfits(),
                  _ => FitCheckScreen(service: BackendScope.of(context).ai),
                },
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => goToTab(value, 'bottom bar'),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.space_dashboard_outlined),
          selectedIcon: Icon(Icons.space_dashboard),
          label: 'Today',
        ),
        NavigationDestination(
          icon: Icon(Icons.checkroom_outlined),
          label: 'Wardrobe',
        ),
        NavigationDestination(
          icon: Icon(Icons.add_a_photo_outlined),
          label: 'Add item',
        ),
        NavigationDestination(
          icon: Icon(Icons.auto_awesome_outlined),
          label: 'Outfits',
        ),
        NavigationDestination(
          icon: Icon(Icons.camera_alt_outlined),
          selectedIcon: Icon(Icons.camera_alt),
          label: 'Fit Check',
        ),
      ],
    ),
  );

  Widget heading(String eyebrow, String title, String subtitle) =>
      ClosetHeading(eyebrow: eyebrow, title: title, subtitle: subtitle);

  Widget card(Widget child) => ClosetCard(child: child);

  /// A small muted label above a group of chips.
  Widget sectionLabel(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  void _openOutfitPlanner() {
    final services = BackendScope.of(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OutfitRequestScreen(
          loadCloset: services.closet.getItems,
          ai: services.ai,
          initialOccasion: occasion,
        ),
      ),
    );
  }

  Widget home() => ListView(
    key: const PageStorageKey('today'),
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
    children: [
      heading(
        'YOUR DAILY EDIT',
        'Good outfits start here.',
        'Rediscover your wardrobe. Make every piece count.',
      ),
      OutlinedButton.icon(
        onPressed: _openOutfitPlanner,
        icon: const Icon(Icons.wb_cloudy_outlined),
        label: const Text('Plan an outfit with live weather'),
      ),
      const SizedBox(height: 24),
      Text(
        'What’s on your agenda?',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 14),
      card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionLabel('THE OCCASION'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Everyday', 'Work', 'Party', 'Picnic']
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s),
                      selected: occasion == s,
                      onSelected: (_) {
                        AppLog.tap('Occasion: $s', screen: 'Today');
                        setState(() => occasion = s);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            sectionLabel('YOUR MOOD'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Casual', 'Minimal', 'Dressy']
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s),
                      selected: style == s,
                      onSelected: (_) {
                        AppLog.tap('Mood: $s', screen: 'Today');
                        setState(() => style = s);
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      FilledButton.icon(
        onPressed: () {
          AppLog.tap('Put a look together', screen: 'Today');
          goToTab(3, '$occasion, $style');
        },
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Put a look together'),
      ),
      const SizedBox(height: 24),
      card(
        Row(
          children: [
            const Icon(Icons.favorite_border),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${clothes.length} pieces, endless possibilities.\nYour next favorite outfit is already in your closet.',
                style: const TextStyle(height: 1.5, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // Member 1's closet, backed by Firestore and the shared AI service.
  Widget wardrobe() =>
      ClosetScreen(onAddItem: () => goToTab(2, 'closet add button'));

  Widget garment(Garment item, double size) => Container(
    width: size + 28,
    height: size + 28,
    decoration: BoxDecoration(
      color: item.color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Icon(item.icon, size: size, color: item.color),
  );

  Widget capture() => AddItemScreen(onSaved: () => goToTab(1, 'item saved'));

  void send([String? text]) {
    final value = (text ?? input.text).trim();
    if (value.isEmpty) {
      AppLog.ui('Stylist chat: ignored an empty message');
      return;
    }
    AppLog.ui(
      'Stylist chat: sent a ${value.length}-character message '
      '(demo reply, not the AI)',
    );
    setState(() {
      messages.add((value, true));
      messages.add((
        'Here’s a sample look: a linen shirt, everyday shorts, and green sneakers. A relaxed combination for your plans.',
        false,
      ));
      saved = false;
    });
    input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatScroll.hasClients) {
        chatScroll.animateTo(
          chatScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget outfits() => Column(
    children: [
      Expanded(
        child: ListView(
          controller: chatScroll,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          children: [
            heading(
              'YOUR PERSONAL STYLING SPACE',
              'Let’s find your fit.',
              '$occasion plans. $style energy. Entirely you.',
            ),
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 18),
                const SizedBox(width: 8),
                // Expanded, so large text sizes shorten this label rather
                // than push "Demo chat" off screen.
                const Expanded(
                  child: Text(
                    'Stylist preview',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  'Demo chat',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openOutfitPlanner,
                icon: const Icon(Icons.wb_cloudy_outlined),
                label: const Text('Plan an outfit with live weather'),
              ),
            ),
            bubble(
              'What are you dressing for today? Tell me about the event, the weather, or a piece you’d love to wear.',
              false,
            ),
            if (messages.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      [
                            'A picnic in the park',
                            'Style my green sneakers',
                            'Something for a party',
                          ]
                          .map(
                            (s) => ActionChip(
                              label: Text(
                                s,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () {
                                AppLog.tap('Suggestion: $s', screen: 'Outfits');
                                send(s);
                              },
                            ),
                          )
                          .toList(),
                ),
              ),
            ...messages.map((m) => bubble(m.$1, m.$2)),
            if (messages.isNotEmpty) ...[
              const SizedBox(height: 12),
              card(
                Column(
                  children: [
                    const Row(
                      children: [
                        EyebrowPill('THE WEEKEND EDIT'),
                        Spacer(),
                        Icon(Icons.favorite_border),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final i in [1, 3, 2])
                          garment(
                            Garment(
                              '',
                              '',
                              [
                                const Color(0xFFD9BC77),
                                const Color(0xFFBEB39A),
                                const Color(0xFF65816A),
                              ][[1, 3, 2].indexOf(i)],
                              0,
                              i == 2
                                  ? Icons.directions_walk
                                  : Icons.checkroom_outlined,
                            ),
                            55,
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Easy layers. Fresh perspective.',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Linen shirt · Everyday shorts · Green sneakers',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: saved
                          ? null
                          : () {
                              AppLog.tap(
                                'Choose this outfit',
                                screen: 'Outfits',
                              );
                              setState(() => saved = true);
                              notice('Outfit selected for this session.');
                            },
                      icon: Icon(saved ? Icons.check : Icons.favorite_border),
                      label: Text(
                        saved ? 'Outfit selected' : 'Choose this outfit',
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        AppLog.tap('Try a different outfit', screen: 'Outfits');
                        notice(
                          'More outfit combinations will be available when the stylist is connected.',
                        );
                      },
                      child: const Text('Try a different outfit'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: TextField(
          controller: input,
          onSubmitted: (_) {
            AppLog.tap('Keyboard send', screen: 'Outfits');
            send();
          },
          decoration: InputDecoration(
            hintText: 'What do you feel like wearing?',
            hintStyle: const TextStyle(fontSize: 13),
            suffixIcon: IconButton(
              tooltip: 'Send message',
              onPressed: () {
                AppLog.tap('Send message', screen: 'Outfits');
                send();
              },
              icon: const Icon(Icons.arrow_upward),
            ),
          ),
        ),
      ),
    ],
  );

  Widget bubble(String text, bool user) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        margin: const EdgeInsets.only(bottom: 12, top: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Ink text on tomato; white on tomato is too low in contrast.
          color: user ? colors.primary : colors.surfaceContainerHigh,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(user ? 20 : 4),
            bottomRight: Radius.circular(user ? 4 : 20),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: user ? colors.onPrimary : colors.onSurface,
            height: 1.5,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
