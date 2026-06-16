import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/can_data.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CAN IDS',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0E14),
        primaryColor: Colors.cyanAccent,
        colorScheme: const ColorScheme.dark(
          primary: Colors.cyanAccent,
          secondary: Colors.pinkAccent,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  CanData? data;
  Timer? timer;
  bool _isLoading = false;

  // Animation for the status dot
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    loadData();

    timer = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => loadData(),
    );

    // Pulsing animation for the anomaly dot
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> loadData() async {
    if (_isLoading) return; // prevent overlapping requests
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.fetchData();
      setState(() {
        data = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A0F1A),
              Color(0xFF121A2D),
              Color(0xFF0B0E14),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: data == null
                    ? _buildShimmerLoader()
                    : _buildDashboard(size),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Custom App Bar ----------
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CAN IDS',
                style: GoogleFonts.orbitron(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.cyanAccent,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: Colors.cyanAccent.withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'REAL‑TIME MONITOR',
                style: GoogleFonts.shareTechMono(
                  fontSize: 12,
                  color: Colors.white54,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
          // Refresh button with loading animation
          GestureDetector(
            onTap: loadData,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
                boxShadow: _isLoading
                    ? [
                        BoxShadow(
                          color: Colors.cyanAccent.withOpacity(0.5),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.cyanAccent,
                      ),
                    )
                  : const Icon(Icons.refresh, color: Colors.cyanAccent, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Loading shimmer ----------
  Widget _buildShimmerLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Colors.cyanAccent),
          const SizedBox(height: 20),
          Text(
            'Connecting to CAN bus...',
            style: GoogleFonts.shareTechMono(
              color: Colors.white38,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Main Dashboard ----------
  Widget _buildDashboard(Size size) {
final canData = data!;
final prediction = canData.prediction.toLowerCase();

late Color statusColor;
late String statusText;

switch (prediction) {
  case 'normal':
    statusColor = Colors.greenAccent;
    statusText = 'NORMAL';
    break;
  case 'fuzz':
    statusColor = Colors.orangeAccent;
    statusText = 'FUZZ';
    break;
  case 'dos':
    statusColor = Colors.redAccent;
    statusText = 'DOS';
    break;
  default:
    statusColor = Colors.grey;
    statusText = 'UNKNOWN';
}


    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----- CAN ID & Status Card -----
          _buildGlassCard(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: Curves.easeInOut,
              child: Column(
                key: ValueKey(canData.canId),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Pulsating status dot
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withOpacity(0.8),
                                blurRadius: 15,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'CAN ID: ${canData.canId}',
                        style: GoogleFonts.orbitron(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const Spacer(),
                      // Status label
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor, width: 1.5),
                        ),
                        child: Text(
                          statusText,
                          style: GoogleFonts.shareTechMono(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Confidence gauge
                  _buildConfidenceGauge(canData.confidence, statusColor),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ----- Timestamp & Additional Info -----
          _buildGlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoChip(
                  icon: Icons.access_time,
                  label: 'TIMESTAMP',
                  value: _formatTimestamp(canData.timestamp),
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: Colors.white12,
                ),
                _infoChip(
                  icon: Icons.memory,
                  label: 'RAW BYTES',
                  value: '${canData.rawData.length}',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ----- Raw Data Panel -----
          Text(
            'RAW DATA',
            style: GoogleFonts.shareTechMono(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          _buildGlassCard(
            child: SizedBox(
              height: 160,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Text(
                  canData.rawData.toString(),
                  style: GoogleFonts.shareTechMono(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ---------- Helper Widgets ----------

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildConfidenceGauge(double confidence, Color accentColor) {
    final percentage = (confidence * 100).clamp(0.0, 100.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percentage / 100),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, value, _) {
        return Row(
          children: [
            SizedBox(
              width: 70,
              height: 70,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 6,
                      backgroundColor: Colors.white10,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                  Text(
                    '${(value * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONFIDENCE',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 12,
                    color: Colors.white38,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  percentage.toStringAsFixed(2) + '%',
                  style: GoogleFonts.orbitron(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white38, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.shareTechMono(
              fontSize: 10,
              color: Colors.white38,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.shareTechMono(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(double timestamp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt());
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }
}