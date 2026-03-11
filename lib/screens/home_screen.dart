import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/crowd_service.dart';
import 'booking_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  bool inGym = false;
  int crowd = 0;
  bool _loading = true;

  late AnimationController _gaugeController;
  late AnimationController _buttonPulse;
  late AnimationController _cardSlideController;

  late Animation<double> _gaugeAnim;
  late Animation<double> _buttonScale;
  late Animation<Offset> _card1Slide;
  late Animation<Offset> _card2Slide;

  @override
  void initState() {
    super.initState();

    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _gaugeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic),
    );

    _buttonPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _buttonScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _buttonPulse, curve: Curves.easeInOut),
    );

    _cardSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _card1Slide = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardSlideController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
    ));
    _card2Slide = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardSlideController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));

    _fetchCrowd();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _buttonPulse.dispose();
    _cardSlideController.dispose();
    super.dispose();
  }

  Future<void> _fetchCrowd() async {
    try {
      final count = await CrowdService.getCrowd();
      if (mounted) {
        setState(() {
          crowd = count;
          _loading = false;
        });
        _gaugeController.forward(from: 0.0);
        _cardSlideController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        _cardSlideController.forward();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load crowd: $e'),
            backgroundColor: AppColors.hotRed,
          ),
        );
      }
    }
  }

  Future<void> _toggleGymStatus() async {
    setState(() => _loading = true);
    try {
      if (inGym) {
        await CrowdService.leaveGym(widget.userId);
      } else {
        await CrowdService.enterGym(widget.userId);
      }
      final count = await CrowdService.getCrowd();
      if (mounted) {
        setState(() {
          inGym = !inGym;
          crowd = count;
          _loading = false;
        });
        _gaugeController.forward(from: 0.0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.hotRed),
        );
      }
    }
  }

  Color get _crowdColor {
    if (crowd <= 15) return AppColors.neonLime;
    if (crowd <= 30) return AppColors.electricOrange;
    return AppColors.hotRed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('GYMCROWD')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0D0D), Color(0xFF1A1A2E), Color(0xFF0D0D0D)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Crowd gauge
                AnimatedBuilder(
                  animation: _gaugeController,
                  builder: (context, _) {
                    return _buildCrowdGauge();
                  },
                ),

                const SizedBox(height: 36),

                // Enter/Leave button
                AnimatedBuilder(
                  animation: _buttonPulse,
                  builder: (context, _) {
                    final color = inGym ? AppColors.hotRed : AppColors.neonLime;
                    return Transform.scale(
                      scale: _buttonScale.value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _toggleGymStatus,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: _loading
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      color: AppColors.background,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(inGym
                                          ? Icons.logout_rounded
                                          : Icons.login_rounded),
                                      const SizedBox(width: 10),
                                      Text(
                                        inGym ? 'LEAVE GYM' : "I'M IN GYM",
                                        style: GoogleFonts.orbitron(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),

                // Action cards
                Row(
                  children: [
                    Expanded(
                      child: SlideTransition(
                        position: _card1Slide,
                        child: _buildActionCard(
                          icon: Icons.calendar_today_rounded,
                          title: 'BOOKING',
                          subtitle: 'Reserve your slot',
                          color: AppColors.cyan,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const BookingScreen()),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SlideTransition(
                        position: _card2Slide,
                        child: _buildActionCard(
                          icon: Icons.bar_chart_rounded,
                          title: 'STATS',
                          subtitle: 'Crowd prediction',
                          color: AppColors.electricOrange,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const StatsScreen()),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrowdGauge() {
    final maxCrowd = 60;
    final ratio = (crowd / maxCrowd).clamp(0.0, 1.0);
    final animatedRatio = ratio * _gaugeAnim.value;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _crowdColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: _crowdColor.withValues(alpha: 0.08),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'PEOPLE IN GYM',
            style: GoogleFonts.orbitron(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 180,
            height: 180,
            child: CustomPaint(
              painter: _GaugePainter(
                progress: animatedRatio,
                color: _crowdColor,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(crowd * _gaugeAnim.value).round()}',
                      style: GoogleFonts.orbitron(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: _crowdColor,
                        shadows: [
                          Shadow(
                            color: _crowdColor.withValues(alpha: 0.5),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'of $maxCrowd',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _crowdColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              crowd <= 15
                  ? '🟢  LOW CROWD — GREAT TIME!'
                  : crowd <= 30
                      ? '🟡  MODERATE — GETTING BUSY'
                      : '🔴  HIGH CROWD — PACKED!',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _crowdColor,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.05),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.orbitron(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const startAngle = 2.3;
    const sweepAngle = 2 * pi - 1.3;

    // Background arc
    final bgPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [color.withValues(alpha: 0.3), color],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * progress,
      false,
      progressPaint,
    );

    // Glow at tip
    if (progress > 0.01) {
      final tipAngle = startAngle + sweepAngle * progress;
      final tipX = center.dx + radius * cos(tipAngle);
      final tipY = center.dy + radius * sin(tipAngle);
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(Offset(tipX, tipY), 8, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}