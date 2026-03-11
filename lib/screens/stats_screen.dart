import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _barController;

  final List<Map<String, dynamic>> expectedCrowd = [
    {'time': '6 AM', 'crowd': 10, 'icon': Icons.wb_twilight},
    {'time': '7 AM', 'crowd': 18, 'icon': Icons.wb_sunny_outlined},
    {'time': '8 AM', 'crowd': 25, 'icon': Icons.wb_sunny},
    {'time': '12 PM', 'crowd': 12, 'icon': Icons.wb_cloudy},
    {'time': '5 PM', 'crowd': 35, 'icon': Icons.wb_sunny},
    {'time': '6 PM', 'crowd': 50, 'icon': Icons.nights_stay_outlined},
    {'time': '7 PM', 'crowd': 45, 'icon': Icons.nights_stay},
    {'time': '8 PM', 'crowd': 30, 'icon': Icons.bedtime_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
  }

  @override
  void dispose() {
    _barController.dispose();
    super.dispose();
  }

  Color _barColor(int crowd) {
    if (crowd <= 15) return AppColors.neonLime;
    if (crowd <= 25) return AppColors.cyan;
    if (crowd <= 40) return AppColors.electricOrange;
    return AppColors.hotRed;
  }

  @override
  Widget build(BuildContext context) {
    final maxCrowd =
        expectedCrowd.map((e) => e['crowd'] as int).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('PREDICTION')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0D0D), Color(0xFF1A1A2E), Color(0xFF0D0D0D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Expected crowd throughout the day',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Bar chart
              Expanded(
                child: AnimatedBuilder(
                  animation: _barController,
                  builder: (context, _) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(expectedCrowd.length, (index) {
                          final item = expectedCrowd[index];
                          final crowd = item['crowd'] as int;
                          final color = _barColor(crowd);
                          final ratio = crowd / maxCrowd;

                          // Staggered animation
                          final delay = index / expectedCrowd.length;
                          final curvedValue = Curves.easeOutCubic.transform(
                            ((_barController.value - delay * 0.4) / 0.6)
                                .clamp(0.0, 1.0),
                          );

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Count label
                                  Opacity(
                                    opacity: curvedValue,
                                    child: Text(
                                      '$crowd',
                                      style: GoogleFonts.orbitron(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Bar
                                  Container(
                                    height: 200 * ratio * curvedValue,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          color.withValues(alpha: 0.3),
                                          color,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withValues(alpha: 0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, -3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Time label
                                  Text(
                                    item['time'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Legend
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _legendItem('Low', AppColors.neonLime),
                      _legendItem('Medium', AppColors.cyan),
                      _legendItem('High', AppColors.electricOrange),
                      _legendItem('Packed', AppColors.hotRed),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}