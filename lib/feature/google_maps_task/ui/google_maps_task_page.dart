import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gps_task/feature/google_maps_task/cubit/google_maps_task_cubit.dart';
import 'package:gps_task/feature/google_maps_task/cubit/google_maps_task_state.dart';

class GoogleMapsTaskPage extends StatelessWidget {
  const GoogleMapsTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GoogleMapsTaskCubit(),
      child: const GoogleMapsTaskView(),
    );
  }
}

class GoogleMapsTaskView extends StatefulWidget {
  const GoogleMapsTaskView({super.key});

  @override
  State<GoogleMapsTaskView> createState() => _GoogleMapsTaskViewState();
}

class _GoogleMapsTaskViewState extends State<GoogleMapsTaskView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Live Status & Map',
          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildTopStatusCard(),
          Expanded(child: _buildMapSimulator()),
          _buildActionFooter(),
        ],
      ),
    );
  }

  Widget _buildTopStatusCard() {
    return BlocBuilder<GoogleMapsTaskCubit, GoogleMapsTaskState>(
      builder: (context, state) {
        final isAvailable = state.status == AvailabilityStatus.available;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: (isAvailable ? Colors.green : Colors.red).withOpacity(
                  0.1,
                ),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: (isAvailable ? Colors.green : Colors.red).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isAvailable ? Colors.green : Colors.red).withOpacity(
                    0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAvailable ? Icons.check_circle : Icons.do_not_disturb_on,
                  color: isAvailable ? Colors.green : Colors.red,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAvailable ? 'Currently Available' : 'Busy / Invisible',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      isAvailable
                          ? 'Clients can see your location'
                          : 'Your location is hidden',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isAvailable,
                onChanged: (_) =>
                    context.read<GoogleMapsTaskCubit>().toggleAvailability(),
                activeColor: Colors.green,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMapSimulator() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Mock Map Grid
            Positioned.fill(
              child: Container(
                color: const Color(0xFFF8F9FA),
                child: CustomPaint(painter: MapGridPainter()),
              ),
            ),
            // Decorative Landmarks
            Positioned(
              top: 60,
              left: 80,
              child: _buildLandmark(Icons.restaurant, "Food Court"),
            ),
            Positioned(
              bottom: 120,
              right: 60,
              child: _buildLandmark(Icons.local_hospital, "Wellness Center"),
            ),
            Positioned(
              top: 150,
              right: 100,
              child: _buildLandmark(Icons.shopping_bag, "Plaza 9"),
            ),

            // Moving Pin
            BlocBuilder<GoogleMapsTaskCubit, GoogleMapsTaskState>(
              builder: (context, state) {
                final double x = 0.5 + (state.pinLng - 31.2357) * 12;
                final double y = 0.5 - (state.pinLat - 30.0444) * 12;

                return AnimatedAlign(
                  duration: const Duration(milliseconds: 1800),
                  curve: Curves.elasticOut,
                  alignment: Alignment(
                    (x * 2 - 1).clamp(-1.0, 1.0),
                    (y * 2 - 1).clamp(-1.0, 1.0),
                  ),
                  child: _buildAnimatedPin(
                    state.status == AvailabilityStatus.available,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandmark(IconData icon, String name) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey.withOpacity(0.4)),
        Text(
          name,
          style: TextStyle(
            fontSize: 9,
            color: Colors.blueGrey.withOpacity(0.5),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedPin(bool isAvailable) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double bounce = _pulseController.value * 12;
        return Transform.translate(
          offset: Offset(0, -bounce - 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (isAvailable ? Colors.green : Colors.red)
                          .withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  isAvailable ? 'ONLINE' : 'OFFLINE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: isAvailable ? Colors.green : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.location_on,
                size: 56,
                color: isAvailable ? Colors.green : Colors.red,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              // Shadow on ground
              Transform.translate(
                offset: Offset(0, bounce),
                child: Container(
                  width: 24 - (_pulseController.value * 8),
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () =>
                    context.read<GoogleMapsTaskCubit>().moveToRandomLocation(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Simulate Movement',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () =>
                  context.read<GoogleMapsTaskCubit>().movePin(30.0444, 31.2357),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.my_location, color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey.withOpacity(0.05)
      ..strokeWidth = 1.0;

    const spacing = 45.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 20.0;

    // Some "curvy" roads for aesthetics
    final path = Path()
      ..moveTo(0, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.1,
        size.width,
        size.height * 0.4,
      )
      ..moveTo(size.width * 0.2, 0)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.5,
        size.width * 0.1,
        size.height,
      );

    canvas.drawPath(path, roadPaint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
