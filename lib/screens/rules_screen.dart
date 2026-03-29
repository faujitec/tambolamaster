import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/constants/app_constants.dart';
import 'package:tambola_master_house/core/utils/responsive.dart';
import 'package:tambola_master_house/providers/ticket_provider.dart';
import 'package:tambola_master_house/services/interstitial_controller.dart';
import 'package:tambola_master_house/widgets/app_banner_ad.dart';
import 'package:tambola_master_house/widgets/neu_button.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key});

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  static const _items = <_RuleItem>[
    _RuleItem(
      title: 'Early Five',
      icon: Icons.flash_on_rounded,
      body:
          'First player to mark any 5 called numbers on a single ticket wins.',
    ),
    _RuleItem(
      title: 'Top Line',
      icon: Icons.horizontal_rule_rounded,
      body: 'Complete the top row: all 5 numbers in row 1 must be marked.',
    ),
    _RuleItem(
      title: 'Middle Line',
      icon: Icons.drag_handle_rounded,
      body: 'Complete the middle row: all 5 numbers in row 2 must be marked.',
    ),
    _RuleItem(
      title: 'Bottom Line',
      icon: Icons.horizontal_rule,
      body: 'Complete the bottom row: all 5 numbers in row 3 must be marked.',
    ),
    _RuleItem(
      title: 'Four Corners',
      icon: Icons.crop_free_rounded,
      body:
          'Mark the 4 corner cells of the ticket: top-left, top-right, bottom-left, bottom-right.',
    ),
    _RuleItem(
      title: 'King\'s Corner',
      icon: Icons.shield_rounded,
      body:
          'A host-defined corner pattern. The host must announce the exact cells/pattern before the game starts.',
    ),
    _RuleItem(
      title: 'Queen\'s Corner',
      icon: Icons.verified_user_rounded,
      body:
          'A second host-defined corner pattern (different from King\'s Corner). Announce the exact pattern before start.',
    ),
    _RuleItem(
      title: 'Center Number',
      icon: Icons.adjust_rounded,
      body:
          'Mark the middle cell of the ticket (the center position). Confirm the exact center cell with the host if needed.',
    ),
    _RuleItem(
      title: 'Full House',
      icon: Icons.home_rounded,
      body:
          'First player to mark all 15 numbers on a single ticket wins Full House.',
    ),
    _RuleItem(
      title: 'Full House 2',
      icon: Icons.house_rounded,
      body:
          'Second player to mark all 15 numbers on a single ticket wins Full House 2.',
    ),
    _RuleItem(
      title: 'Mega House',
      icon: Icons.emoji_events_rounded,
      body:
          'Jackpot round. The host announces the exact winning condition before the game starts.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _RulesScreenView(
      items: _items,
    );
  }
}

class _RulesScreenView extends StatefulWidget {
  const _RulesScreenView({required this.items});
  final List<_RuleItem> items;

  @override
  State<_RulesScreenView> createState() => _RulesScreenViewState();
}

class _RulesScreenViewState extends State<_RulesScreenView> {
  final _nameController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _addCustomRule() {
    final name = _nameController.text.trim();
    final body = _bodyController.text.trim();
    if (name.isEmpty || body.isEmpty) return;

    context.read<TicketProvider>().addCustomRule(
          title: name,
          body: body,
          includedInPdf: false,
        );
    context.read<InterstitialController>().registerEvent('rules_add');

    _nameController.clear();
    _bodyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = context.watch<TicketProvider>();
    return Padding(
      padding: pagePadding(context),
      child: Column(
        children: [
          const Center(child: AppBannerAd()),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: widget.items.length + ticketProvider.customRules.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                if (i < widget.items.length) {
                  return _RuleTile(item: widget.items[i]);
                }
                final customIndex = i - widget.items.length;
                if (customIndex < ticketProvider.customRules.length) {
                  final r = ticketProvider.customRules[customIndex];
                  return _RuleTile(
                    item: _RuleItem(
                      title: r.title,
                      icon: Icons.add_circle_outline_rounded,
                      body: r.body,
                    ),
                  );
                }

                // Last entry: add new rule form.
                return NeuSurface(
                  style: NeuStyle.raised,
                  borderRadius: BorderRadius.circular(14),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Add your own rule',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'Rule name',
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _bodyController,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Winning condition / rule text',
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      NeuButton(
                        label: 'Add',
                        icon: Icons.add_rounded,
                        expanded: true,
                        onPressed: _addCustomRule,
                      ),
                      if (ticketProvider.customRules.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Your added rules are shown here for reference.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.65),
                                ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleItem {
  const _RuleItem({
    required this.title,
    required this.icon,
    required this.body,
  });

  final String title;
  final IconData icon;
  final String body;
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({required this.item});

  final _RuleItem item;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 6),
          minTileHeight: 44,
          visualDensity: const VisualDensity(vertical: -2),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: Icon(item.icon, color: AppColors.accentCalled, size: 20),
          title: Text(
            item.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.2,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Text(
                item.body,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: onSurface.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

