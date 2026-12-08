import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';

class JadwalHeaderWidget extends StatelessWidget {
  final String title;
  final String location;

  const JadwalHeaderWidget({
    super.key,
    this.title = 'Jadwal & Libur',
    this.location = 'SPPG Rawamangun 01',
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
            location,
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
