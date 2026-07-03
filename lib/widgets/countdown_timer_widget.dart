import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CountdownTimerWidget extends StatefulWidget {
  final dynamic startedAt;
  final dynamic bookingDate;
  final int durationMinutes;
  final TextStyle? style;
  final bool isLarge;

  const CountdownTimerWidget({
    super.key,
    this.startedAt,
    this.bookingDate,
    required this.durationMinutes,
    this.style,
    this.isLarge = false,
  });

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget> {
  Timer? _timer;
  late DateTime _startTime;
  late Duration _totalDuration;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initTimer();
  }

  @override
  void didUpdateWidget(CountdownTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startedAt != widget.startedAt || 
        oldWidget.bookingDate != widget.bookingDate || 
        oldWidget.durationMinutes != widget.durationMinutes) {
      _initTimer();
    }
  }

  void _initTimer() {
    _timer?.cancel();
    
    DateTime? startTime;
    
    // Parse startedAt
    if (widget.startedAt != null) {
      if (widget.startedAt is Timestamp) {
        startTime = widget.startedAt.toDate();
      } else if (widget.startedAt is String && widget.startedAt.isNotEmpty) {
        startTime = DateTime.tryParse(widget.startedAt);
      }
    }
    
    // Parse bookingDate fallback
    if (startTime == null && widget.bookingDate != null) {
      if (widget.bookingDate is Timestamp) {
        startTime = widget.bookingDate.toDate();
      } else if (widget.bookingDate is String && widget.bookingDate.isNotEmpty) {
        startTime = DateTime.tryParse(widget.bookingDate);
      }
    }

    if (startTime == null) {
      _isInitialized = false;
      return;
    }

    _startTime = startTime.toLocal();
    _totalDuration = Duration(minutes: widget.durationMinutes);
    _isInitialized = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Text(
        "--:--", 
        style: widget.style ?? TextStyle(
          fontSize: widget.isLarge ? 20 : 10,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        )
      );
    }

    final now = DateTime.now();
    final elapsed = now.difference(_startTime);
    final remaining = _totalDuration - elapsed;

    final isOverdue = remaining.isNegative;
    final absRemaining = remaining.abs();

    final minutes = absRemaining.inMinutes;
    final seconds = absRemaining.inSeconds % 60;
    
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    final displayString = "${isOverdue ? '+' : ''}$minutesStr:$secondsStr";
    final color = isOverdue ? const Color(0xFFEF4444) : (widget.isLarge ? const Color(0xFF38BDF8) : const Color(0xFF0369A1));

    if (widget.isLarge) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isOverdue ? const Color(0x22EF4444) : const Color(0x2238BDF8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isOverdue ? Icons.warning_amber_rounded : Icons.timer_outlined, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              displayString,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: isOverdue ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isOverdue ? Icons.warning : Icons.timer, color: color, size: 10),
            const SizedBox(width: 4),
            Text(
              displayString,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      );
    }
  }
}
