import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/utils/ui_feedback.dart';
import 'package:tambola_master_house/providers/meanings_provider.dart';
import 'package:tambola_master_house/services/interstitial_controller.dart';
import 'package:tambola_master_house/widgets/app_banner_ad.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

class MeaningsScreen extends StatefulWidget {
  const MeaningsScreen({super.key});

  @override
  State<MeaningsScreen> createState() => _MeaningsScreenState();
}

class _MeaningsScreenState extends State<MeaningsScreen> {
  @override
  Widget build(BuildContext context) {
    final meanings = context.watch<MeaningsProvider>();
    final numbers = List<int>.generate(90, (i) => i + 1);

    return Column(
      children: [
        const SizedBox(height: 10),
        const Center(child: AppBannerAd()),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            itemCount: numbers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, i) {
              final n = numbers[i];
              final current = meanings.meaningFor(n);
              final fallback = meanings.defaultMeaningFor(n);
              return NeuSurface(
                style: NeuStyle.raised,
                borderRadius: BorderRadius.circular(14),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: Text(
                        '$n',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        current.isEmpty ? '(No meaning)' : current,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit meaning',
                      onPressed: () async {
                        playUiClick();
                        final controller = TextEditingController(text: current);
                        final result = await showDialog<String>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text('Meaning for $n'),
                              content: TextField(
                                controller: controller,
                                autofocus: true,
                                decoration: InputDecoration(
                                  hintText: fallback.isEmpty ? 'Type meaning' : fallback,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, ''),
                                  child: const Text('Clear'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, controller.text),
                                  child: const Text('Save'),
                                ),
                              ],
                            );
                          },
                        );
                        if (result != null) {
                          await meanings.setMeaning(n, result);
                          if (!context.mounted) return;
                          context
                              .read<InterstitialController>()
                              .registerEvent('meanings_edit');
                        }
                      },
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

