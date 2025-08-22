import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final Color? backgroundColor;
  final double displacement;
  final double strokeWidth;

  const AnimatedRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.backgroundColor,
    this.displacement = 40.0,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color ?? Theme.of(context).primaryColor,
      backgroundColor: backgroundColor ?? Theme.of(context).cardColor,
      displacement: displacement,
      strokeWidth: strokeWidth,
      child: child,
    );
  }
}

class BouncingRefreshIndicator extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final double triggerDistance;

  const BouncingRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.triggerDistance = 100.0,
  });

  @override
  State<BouncingRefreshIndicator> createState() =>
      _BouncingRefreshIndicatorState();
}

class _BouncingRefreshIndicatorState extends State<BouncingRefreshIndicator>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _rotationController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotationAnimation;

  bool _isRefreshing = false;
  double _dragDistance = 0.0;

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    _rotationController.repeat();

    try {
      await widget.onRefresh();
    } finally {
      _rotationController.stop();
      _rotationController.reset();
      setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollUpdateNotification) {
          if (notification.metrics.pixels < 0) {
            setState(() {
              _dragDistance = -notification.metrics.pixels;
            });

            if (_dragDistance > widget.triggerDistance && !_isRefreshing) {
              _bounceController.forward().then((_) {
                _bounceController.reverse();
                _handleRefresh();
              });
            }
          }
        } else if (notification is ScrollEndNotification) {
          setState(() => _dragDistance = 0.0);
        }
        return false;
      },
      child: Stack(
        children: [
          widget.child,
          if (_dragDistance > 0 || _isRefreshing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildRefreshIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _buildRefreshIndicator() {
    final progress = math.min(_dragDistance / widget.triggerDistance, 1.0);

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceAnimation, _rotationAnimation]),
      builder: (context, child) {
        return Container(
          height: 60,
          alignment: Alignment.center,
          child: Transform.scale(
            scale: _isRefreshing ? 1.0 : progress,
            child: Transform.rotate(
              angle:
                  _isRefreshing
                      ? _rotationAnimation.value * 2 * math.pi
                      : progress * 2 * math.pi,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.color ?? Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  _isRefreshing ? Icons.refresh : Icons.arrow_downward,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class LiquidRefreshIndicator extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final double height;

  const LiquidRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.height = 80.0,
  });

  @override
  State<LiquidRefreshIndicator> createState() => _LiquidRefreshIndicatorState();
}

class _LiquidRefreshIndicatorState extends State<LiquidRefreshIndicator>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _progressController;
  late Animation<double> _waveAnimation;
  late Animation<double> _progressAnimation;

  bool _isRefreshing = false;
  double _dragDistance = 0.0;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(_waveController);

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    _waveController.repeat();
    _progressController.forward();

    try {
      await widget.onRefresh();
    } finally {
      _waveController.stop();
      _progressController.reverse();
      setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollUpdateNotification) {
          if (notification.metrics.pixels < 0) {
            setState(() {
              _dragDistance = -notification.metrics.pixels;
            });

            if (_dragDistance > widget.height && !_isRefreshing) {
              _handleRefresh();
            }
          }
        } else if (notification is ScrollEndNotification) {
          setState(() => _dragDistance = 0.0);
        }
        return false;
      },
      child: Stack(
        children: [
          widget.child,
          if (_dragDistance > 0 || _isRefreshing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildLiquidIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _buildLiquidIndicator() {
    final progress = math.min(_dragDistance / widget.height, 1.0);

    return AnimatedBuilder(
      animation: Listenable.merge([_waveAnimation, _progressAnimation]),
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height * progress),
          painter: LiquidPainter(
            color: widget.color ?? Theme.of(context).primaryColor,
            progress: _isRefreshing ? _progressAnimation.value : progress,
            waveOffset: _waveAnimation.value,
          ),
        );
      },
    );
  }
}

class LiquidPainter extends CustomPainter {
  final Color color;
  final double progress;
  final double waveOffset;

  LiquidPainter({
    required this.color,
    required this.progress,
    required this.waveOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color.withOpacity(0.3)
          ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = 10.0;
    final waveWidth = size.width / 2;

    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x += 1) {
      final y =
          size.height -
          (size.height * progress) +
          waveHeight * math.sin((x / waveWidth + waveOffset) * 2 * math.pi);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MorphingRefreshIndicator extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;

  const MorphingRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
  });

  @override
  State<MorphingRefreshIndicator> createState() =>
      _MorphingRefreshIndicatorState();
}

class _MorphingRefreshIndicatorState extends State<MorphingRefreshIndicator>
    with TickerProviderStateMixin {
  late AnimationController _morphController;
  late Animation<double> _morphAnimation;

  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();

    _morphController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _morphAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _morphController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _morphController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    _morphController.repeat(reverse: true);

    try {
      await widget.onRefresh();
    } finally {
      _morphController.stop();
      _morphController.reset();
      setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: widget.child,
      color: widget.color ?? Theme.of(context).primaryColor,
    );
  }
}
