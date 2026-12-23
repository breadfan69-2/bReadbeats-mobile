import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/connection_provider.dart';
import '../../widgets/neumorphic_tile.dart';
import 'tile_button.dart';
import '../../l10n/app_localizations.dart';

class BeatIntelligenceTile extends StatelessWidget {
  const BeatIntelligenceTile({
    required this.onOpenDetail,
    required this.onToggleIntelligence,
    super.key,
  });

  final VoidCallback onOpenDetail;
  final VoidCallback onToggleIntelligence;

  @override
  Widget build(BuildContext context) {
    return Selector<
      ConnectionProvider,
      ({
        bool learningEnabled,
        bool tempoUnlockHoldEnabled,
        bool adaptiveLeadEnabled,
        bool hardFillGateEnabled,
      })
    >(
      selector: (_, ConnectionProvider c) => (
        learningEnabled: c.learningEnabled,
        tempoUnlockHoldEnabled: c.tempoUnlockHoldEnabled,
        adaptiveLeadEnabled: c.adaptiveLeadEnabled,
        hardFillGateEnabled: c.hardFillGateEnabled,
      ),
      builder: (_, data, _) {
        final bool anyActive =
            data.learningEnabled ||
            data.tempoUnlockHoldEnabled ||
            data.adaptiveLeadEnabled ||
            data.hardFillGateEnabled;

        final List<String> activeNames = <String>[
          if (data.learningEnabled) AppLocalizations.of(context).brainLearning,
          if (data.tempoUnlockHoldEnabled) AppLocalizations.of(context).brainTempoHold,
          if (data.adaptiveLeadEnabled) AppLocalizations.of(context).brainAdaptiveLead,
          if (data.hardFillGateEnabled) AppLocalizations.of(context).brainHardFillGate,
        ];

        final String subtitle = activeNames.isNotEmpty
            ? activeNames.join(' · ')
            : AppLocalizations.of(context).brainOff;

        return NeumorphicTile(
          depth: 5,
          sunken: !anyActive,
          onTap: onToggleIntelligence,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.psychology,
                    size: 20,
                    color: anyActive ? kAccentCyan : Colors.white38,
                  ),
                  const Spacer(),
                  HomeTileButton(
                    icon: Icons.more_horiz,
                    size: 18,
                    onPressed: onOpenDetail,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context).brainTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: anyActive ? kAccentCyan : Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
