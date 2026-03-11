import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;

  final List<Map<String, dynamic>> slots = [
    {'time': '6 AM - 7 AM', 'available': 8, 'max': 15, 'icon': Icons.wb_twilight},
    {'time': '7 AM - 8 AM', 'available': 3, 'max': 15, 'icon': Icons.wb_sunny_outlined},
    {'time': '5 PM - 6 PM', 'available': 1, 'max': 15, 'icon': Icons.wb_sunny},
    {'time': '6 PM - 7 PM', 'available': 12, 'max': 15, 'icon': Icons.nights_stay_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  Color _availabilityColor(int available, int max) {
    final ratio = available / max;
    if (ratio > 0.5) return AppColors.neonLime;
    if (ratio > 0.2) return AppColors.electricOrange;
    return AppColors.hotRed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('BOOK SLOT')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0D0D), Color(0xFF1A1A2E), Color(0xFF0D0D0D)],
          ),
        ),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: slots.length,
            itemBuilder: (context, index) {
              final slot = slots[index];
              final color = _availabilityColor(slot['available'], slot['max']);
              final interval = Interval(
                (index * 0.2).clamp(0.0, 1.0),
                ((index + 1) * 0.25).clamp(0.0, 1.0),
                curve: Curves.easeOutCubic,
              );

              return AnimatedBuilder(
                animation: _staggerController,
                builder: (context, child) {
                  final anim = interval.transform(_staggerController.value);
                  return Transform.translate(
                    offset: Offset(0, 40 * (1 - anim)),
                    child: Opacity(opacity: anim, child: child),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withValues(alpha: 0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.06),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Time icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(slot['icon'] as IconData, color: color, size: 28),
                      ),
                      const SizedBox(width: 16),

                      // Time & availability
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slot['time'],
                              style: GoogleFonts.orbitron(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: color,
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.6),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${slot['available']} spots left',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: color,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Book button
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '✅ Booked ${slot['time']}!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: AppColors.neonLime.withValues(alpha: 0.9),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            foregroundColor: AppColors.background,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'BOOK',
                            style: GoogleFonts.orbitron(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}