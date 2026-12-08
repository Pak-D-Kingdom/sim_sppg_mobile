import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';

class PayrollHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;

  const PayrollHeaderWidget({
    super.key,
    this.title = 'Payroll',
    this.subtitle = 'SPPG Rawamangun 01 • Closing Tgl 25',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
