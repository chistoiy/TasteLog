import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/providers/timer_provider.dart';

class TimerPage extends StatefulWidget {
  final int? presetMinutes;

  const TimerPage({super.key, this.presetMinutes});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  @override
  void initState() {
    super.initState();
    if (widget.presetMinutes != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<TimerProvider>();
        if (!provider.isActive) {
          provider.startTimer(widget.presetMinutes!, '烹饪');
        }
      });
    }
  }

  void _showTimerComplete(String label) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('计时结束'),
          content: Text('「$label」计时已完成！'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainingSeconds = seconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final timerProvider = context.watch<TimerProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('烹饪计时器'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 220.w,
              height: 220.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? ThemeProvider.darkSurface
                    : ThemeProvider.lightSurface,
                boxShadow: isDark
                    ? themeProvider.neumorphismDarkShadow
                    : themeProvider.neumorphismLightShadow,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200.w,
                    height: 200.w,
                    child: CircularProgressIndicator(
                      value: timerProvider.isActive ? timerProvider.progress : 0,
                      strokeWidth: 8.w,
                      backgroundColor: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          ThemeProvider.primaryColor),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timerProvider.isActive
                            ? _formatTime(timerProvider.remainingSeconds)
                            : '00:00',
                        style: TextStyle(
                          fontSize: 48.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF333333),
                        ),
                      ),
                      if (timerProvider.timerName != null)
                        Text(
                          timerProvider.timerName!,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildControlButton(
                  icon: timerProvider.isRunning ? Icons.pause : Icons.play_arrow,
                  label: timerProvider.isRunning ? '暂停' : '开始',
                  onPressed: timerProvider.isRunning
                      ? () => timerProvider.pauseTimer()
                      : (timerProvider.isActive
                          ? () => timerProvider.resumeTimer()
                          : _showTimePickerDialog),
                  enabled: true,
                  isDark: isDark,
                ),
                SizedBox(width: 24.w),
                _buildControlButton(
                  icon: Icons.refresh,
                  label: '重置',
                  onPressed: () => timerProvider.cancelTimer(),
                  enabled: timerProvider.isActive,
                  isDark: isDark,
                ),
              ],
            ),
            SizedBox(height: 32.h),
            _buildQuickTimerButtons(isDark, timerProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool enabled,
    required bool isDark,
  }) {
    final themeProvider = context.watch<ThemeProvider>();

    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        decoration: BoxDecoration(
          color:
              isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isDark
              ? themeProvider.neumorphismDarkShadow
              : themeProvider.neumorphismLightShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 32.sp,
              color: enabled
                  ? ThemeProvider.primaryColor
                  : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: enabled
                    ? ThemeProvider.primaryColor
                    : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTimerButtons(bool isDark, TimerProvider timerProvider) {
    final themeProvider = context.watch<ThemeProvider>();

    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: [5, 10, 15, 20, 30].map((minutes) {
        return GestureDetector(
          onTap: () {
            timerProvider.startTimer(minutes, '烹饪');
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 18.sp,
                  color: ThemeProvider.primaryColor,
                ),
                SizedBox(width: 6.w),
                Text(
                  '$minutes分钟',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showTimePickerDialog() {
    int selectedHours = 0;
    int selectedMinutes = 5;
    int selectedSeconds = 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final themeProvider =
                Provider.of<ThemeProvider>(context, listen: true);
            final isDark = themeProvider.isDarkMode;

            final totalSeconds =
                selectedHours * 3600 + selectedMinutes * 60 + selectedSeconds;

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismDarkShadow
                      : themeProvider.neumorphismLightShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '设置计时',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Container(
                      width: 180.w,
                      height: 180.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? ThemeProvider.darkSurface
                            : ThemeProvider.lightSurface,
                        boxShadow: isDark
                            ? themeProvider.neumorphismDarkShadow
                            : themeProvider.neumorphismLightShadow,
                      ),
                      child: Center(
                        child: Text(
                          _formatTime(totalSeconds),
                          style: TextStyle(
                            fontSize: 40.sp,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : const Color(0xFF333333),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _buildTimeSlider(
                      label: '小时',
                      value: selectedHours,
                      max: 23,
                      isDark: isDark,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedHours = value;
                        });
                      },
                    ),
                    SizedBox(height: 16.h),
                    _buildTimeSlider(
                      label: '分钟',
                      value: selectedMinutes,
                      max: 59,
                      isDark: isDark,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedMinutes = value;
                        });
                      },
                    ),
                    SizedBox(height: 16.h),
                    _buildTimeSlider(
                      label: '秒',
                      value: selectedSeconds,
                      max: 59,
                      step: 30,
                      isDark: isDark,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedSeconds = value;
                        });
                      },
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(dialogContext),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade400,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '取消',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF333333),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(dialogContext);
                              if (totalSeconds > 0) {
                                context.read<TimerProvider>().startTimerWithSeconds(
                                  totalSeconds,
                                  '烹饪',
                                );
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              decoration: BoxDecoration(
                                color: ThemeProvider.primaryColor,
                                borderRadius: BorderRadius.circular(12.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: ThemeProvider.primaryColor
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '开始',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTimeSlider({
    required String label,
    required int value,
    required int max,
    int step = 1,
    required bool isDark,
    required ValueChanged<int> onChanged,
  }) {
    final divisions = max ~/ step;
    final sliderValue = value / step;
    final sliderMax = max / step;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            Text(
              '$value ${label == '小时' ? '时' : (label == '分钟' ? '分' : '秒')}',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: ThemeProvider.primaryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6.h,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.r),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 18.r),
            activeTrackColor: ThemeProvider.primaryColor,
            inactiveTrackColor:
                isDark ? Colors.grey.shade700 : Colors.grey.shade300,
            thumbColor: ThemeProvider.primaryColor,
            overlayColor: ThemeProvider.primaryColor.withOpacity(0.2),
          ),
          child: Slider(
            value: sliderValue.toDouble(),
            min: 0,
            max: sliderMax.toDouble(),
            divisions: divisions,
            onChanged: (v) {
              onChanged((v * step).round());
            },
          ),
        ),
      ],
    );
  }
}
