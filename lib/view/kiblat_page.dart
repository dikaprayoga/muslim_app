import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/shalat_view_model.dart';

class KiblatPage extends StatefulWidget {
  const KiblatPage({super.key});

  @override
  State<KiblatPage> createState() => _KiblatPageState();
}

class _KiblatPageState extends State<KiblatPage> with SingleTickerProviderStateMixin {
  // Mecca direction from Indonesia is roughly 295 degrees (West-Northwest)
  final double qiblaAngle = 295.0; 

  double _currentRotation = 0.0; // In degrees (0 - 360)
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _simulateAutoAlign() {
    // Animate compass rotation to the target Qibla angle
    // So the arrow points directly to the top (0 rotation of arrow relative to dial,
    // which means dial must rotate to 360 - qiblaAngle)
    final double targetRotation = (360.0 - qiblaAngle) % 360.0;
    
    _rotationAnimation = Tween<double>(
      begin: _currentRotation,
      end: targetRotation,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    )..addListener(() {
        setState(() {
          _currentRotation = _rotationAnimation.value;
        });
      });

    _animationController.reset();
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final shalatVm = context.watch<ShalatViewModel>();

    // Calculate how close the compass is to pointing at the Qibla (Kaaba)
    // The Kaaba arrow is fixed on the dial at 295 degrees.
    // If the phone is rotated, the dial rotates by _currentRotation.
    // The Kaaba direction points straight up when:
    // (qiblaAngle + _currentRotation) % 360 == 0 (or 360)
    final double currentQiblaDirection = (qiblaAngle + _currentRotation) % 360.0;
    
    // Aligned if the arrow points close to the top (e.g. 355° to 360° or 0° to 5°)
    final bool isAligned = (currentQiblaDirection - 360.0).abs() < 5.0 || currentQiblaDirection < 5.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Arah Kiblat',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF004D40),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE0F2F1),
                        child: Icon(Icons.explore, color: Color(0xFF004D40)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shalatVm.selectedCityName,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                            ),
                            Text(
                              'Sudut Kiblat: $qiblaAngle° dari Utara (U)',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Interactive Compass Widget
              Center(
                child: GestureDetector(
                  onPanUpdate: (details) {
                    // Calculate angle based on touch position relative to compass center
                    // Allows users to manually drag/rotate the compass
                    final RenderBox box = context.findRenderObject() as RenderBox;
                    final Offset center = box.size.center(Offset.zero);
                    final Offset touchPos = details.localPosition;
                    
                    final double dx = touchPos.dx - center.dx;
                    final double dy = touchPos.dy - center.dy;
                    
                    double angle = math.atan2(dy, dx) * (180.0 / math.pi);
                    if (angle < 0) angle += 360.0;
                    
                    setState(() {
                      _currentRotation = angle % 360.0;
                    });
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glow background when aligned
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isAligned 
                              ? const Color(0xFFD4AF37).withValues(alpha: 0.15) 
                              : Colors.transparent,
                          boxShadow: isAligned ? [
                            BoxShadow(
                              color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                              blurRadius: 30,
                              spreadRadius: 5,
                            )
                          ] : [],
                        ),
                      ),
                      
                      // Rotating Compass Dial
                      Transform.rotate(
                        angle: _currentRotation * (math.pi / 180.0),
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: isAligned ? const Color(0xFFD4AF37) : const Color(0xFFB2DFDB),
                              width: 3.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // North indicator
                              const Positioned(
                                top: 12,
                                child: Text(
                                  'U',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                              // South
                              const Positioned(
                                bottom: 12,
                                child: Text(
                                  'S',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              // East
                              const Positioned(
                                right: 12,
                                child: Text(
                                  'T',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              // West
                              const Positioned(
                                left: 12,
                                child: Text(
                                  'B',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),

                              // Qibla Target Needle (Drawn inside the compass dial at 295 degrees)
                              Transform.rotate(
                                angle: qiblaAngle * (math.pi / 180.0),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Pointer Line
                                    Positioned(
                                      top: 40,
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.mosque,
                                            color: Color(0xFFD4AF37), // Gold
                                            size: 26,
                                          ),
                                          Container(
                                            width: 4,
                                            height: 70,
                                            color: const Color(0xFFD4AF37),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Inner compass center
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF004D40),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Fixed Outer Pointer (Always points straight up)
                      Positioned(
                        top: 0,
                        child: Icon(
                          Icons.arrow_drop_down,
                          color: isAligned ? const Color(0xFFD4AF37) : const Color(0xFF004D40),
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),

              // Status Display
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isAligned
                      ? Container(
                          key: const ValueKey('aligned'),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFA5D6A7), width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                              SizedBox(width: 8),
                              Text(
                                'Kiblat Terarah!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E7D32),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          key: const ValueKey('not-aligned'),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFFCC80), width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.sync, color: Color(0xFFE65100)),
                              SizedBox(width: 8),
                              Text(
                                'Putar kompas untuk meluruskan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE65100),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),

              // Actions Button
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF004D40), width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        setState(() {
                          _currentRotation = 0.0;
                        });
                      },
                      icon: const Icon(Icons.refresh, color: Color(0xFF004D40)),
                      label: const Text('Reset', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF004D40),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _simulateAutoAlign,
                      icon: const Icon(Icons.auto_awesome, color: Colors.white),
                      label: const Text('Simulasikan', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
