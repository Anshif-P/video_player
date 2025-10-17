import 'package:flutter/material.dart';
import '../../../../common/style/app_colors.dart';

class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({super.key, required this.label, required this.onPressed, this.enabled = true});

  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final borderColor = enabled ? AppColors.border : AppColors.borderSoft;
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        SizedBox(
          height: 50,
          child: Material(
            color: Colors.transparent,
            shape: StadiumBorder(side: BorderSide(color: borderColor)),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(label, style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 6,
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.accentRed,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_right, color: Colors.white),
          ),
        )
      ],
    );
  }
}
