import 'dart:async';

import 'package:flutter/material.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';

class NodeFocusTimer extends StatefulWidget {
  const NodeFocusTimer({
    super.key,
    required this.totalMinutesLogged,
    required this.onLogMinutes,
  });

  final int totalMinutesLogged;
  final ValueChanged<int> onLogMinutes;

  @override
  State<NodeFocusTimer> createState() => _NodeFocusTimerState();
}

class _NodeFocusTimerState extends State<NodeFocusTimer> {
  static const List<int> _presets = [5, 15, 25, 45];
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  Timer? _timer;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleRunning() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        final completed = _selectedMinutes;
        setState(() {
          _running = false;
          _remainingSeconds = _selectedMinutes * 60;
        });
        widget.onLogMinutes(completed);
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _logElapsed() {
    final elapsedSeconds = _selectedMinutes * 60 - _remainingSeconds;
    final minutesToLog = elapsedSeconds >= 60
        ? (elapsedSeconds / 60).round()
        : _selectedMinutes;
    _reset();
    widget.onLogMinutes(minutesToLog);
  }

  String _formatRemaining() {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: AppColors.accentAmber),
                  SizedBox(width: 6),
                  Text(
                    'Focus Timer',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Text(
                '${widget.totalMinutesLogged}m logged',
                style: const TextStyle(
                  color: AppColors.veteranAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                _formatRemaining(),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Oxanium',
                ),
              ),
              const Spacer(),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: _running
                      ? AppColors.surfaceElevated
                      : AppColors.accentOrange,
                ),
                tooltip: _running ? 'Pause' : 'Start',
                onPressed: _toggleRunning,
                icon: Icon(
                  _running ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Reset',
                onPressed: _reset,
                icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final preset in _presets)
                ChoiceChip(
                  label: Text('${preset}m'),
                  selected: _selectedMinutes == preset,
                  selectedColor: AppColors.accentOrange.withValues(alpha: 0.4),
                  backgroundColor: AppColors.backgroundDark,
                  labelStyle: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                  onSelected: (_) => _selectPreset(preset),
                ),
              ActionChip(
                avatar: const Icon(
                  Icons.check,
                  size: 14,
                  color: AppColors.veteranRing,
                ),
                backgroundColor: AppColors.backgroundDark,
                label: Text(
                  _selectedMinutes * 60 - _remainingSeconds >= 60
                      ? 'Log elapsed'
                      : 'Log ${_selectedMinutes}m',
                  style: const TextStyle(
                    color: AppColors.veteranRing,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _logElapsed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
