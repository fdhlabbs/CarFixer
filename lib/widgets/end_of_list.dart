import 'package:car_fixer/utils/text_style.dart';
import 'package:flutter/material.dart';

class EndOfList extends StatelessWidget {
  const EndOfList({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 32),
      child: Center(
        child: Text(
          'End of list',
          style: AppTextStyles.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(.6),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}