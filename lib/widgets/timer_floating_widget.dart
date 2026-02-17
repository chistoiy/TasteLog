import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/providers/timer_provider.dart';

class TimerFloatingWidget extends StatefulWidget {
  final VoidCallback? onTap;

  const TimerFloatingWidget({super.key, this.onTap});

  @override
  State<TimerFloatingWidget> createState() => _TimerFloatingWidgetState();
}

class _TimerFloatingWidgetState extends State<TimerFloatingWidget> {
  bool _isMinimized = false;
  double _x = 0;
  double _y = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final size = MediaQuery.of(context).size;
      _x = size.width / 2 - 100;
      _y = size.height - 180;
      _initialized = true;
    }
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _toggleMinimize() {
    setState(() {
      _isMinimized = !_isMinimized;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final timerProvider = context.watch<TimerProvider>();
    final size = MediaQuery.of(context).size;

    if (!timerProvider.isActive) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        Positioned(
          left: _x.clamp(0, size.width - (_isMinimized ? 80 : 320)),
          top: _y.clamp(0, size.height - (_isMinimized ? 80 : 120)),
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _x += details.delta.dx;
                _y += details.delta.dy;
              });
            },
            onPanEnd: (details) {
              setState(() {
                _x = _x.clamp(0, size.width - (_isMinimized ? 80 : 320));
                _y = _y.clamp(0, size.height - (_isMinimized ? 80 : 120));
              });
            },
            child: _isMinimized
                ? _buildMinimizedWidget(isDark, timerProvider)
                : _buildExpandedWidget(isDark, themeProvider, timerProvider),
          ),
        ),
      ],
    );
  }

  Widget _buildMinimizedWidget(bool isDark, TimerProvider timerProvider) {
    return GestureDetector(
      onTap: _toggleMinimize,
      onLongPress: widget.onTap,
      child: Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: ThemeProvider.primaryColor.withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              timerProvider.isRunning ? Icons.timer : Icons.timer_off,
              color: ThemeProvider.primaryColor,
              size: 18.sp,
            ),
            SizedBox(height: 2.h),
            Text(
              _formatTime(timerProvider.remainingSeconds),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF333333),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedWidget(
    bool isDark,
    ThemeProvider themeProvider,
    TimerProvider timerProvider,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: ThemeProvider.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _toggleMinimize,
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.remove,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                size: 18.sp,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: ThemeProvider.primaryColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              timerProvider.isRunning ? Icons.timer : Icons.timer_off,
              color: ThemeProvider.primaryColor,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(timerProvider.remainingSeconds),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (timerProvider.timerName != null)
                Text(
                  timerProvider.timerName!,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          SizedBox(width: 10.w),
          GestureDetector(
            onTap: () {
              if (timerProvider.isRunning) {
                timerProvider.pauseTimer();
              } else {
                timerProvider.resumeTimer();
              }
            },
            child: Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                timerProvider.isRunning ? Icons.pause : Icons.play_arrow,
                color: ThemeProvider.primaryColor,
                size: 20.sp,
              ),
            ),
          ),
          SizedBox(width: 6.w),
          GestureDetector(
            onTap: () {
              timerProvider.cancelTimer();
            },
            child: Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                color: Colors.red,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
