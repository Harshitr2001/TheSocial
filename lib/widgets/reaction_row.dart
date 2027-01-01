import 'package:flutter/material.dart';

import '../models/reaction.dart';
import '../theme/app_colors.dart';

/// The five reaction pictures in a row, used to pick an award or a sticker.
class ReactionRow extends StatelessWidget {
  const ReactionRow({super.key, required this.onPick, this.selected});

  final ValueChanged<Reaction> onPick;
  final Reaction? selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (final reaction in Reaction.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: reaction == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onPick(reaction),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: reaction == selected ? AppColors.blue : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      children: [
                        ExcludeSemantics(child: Image.asset(reaction.asset, height: 44)),
                        const SizedBox(height: 6),
                        Text(
                          reaction.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
