import 'dart:math' as math;

import 'package:flutter/material.dart';

/// タイルが「シャラララン」と消えて下の child が現れる演出
class TileRevealOverlay extends StatefulWidget {
  const TileRevealOverlay({
    super.key,
    required this.child,
    this.onCompleted,
    this.rows = 40,
    this.cols = 20,
    this.duration = const Duration(milliseconds: 1200),
    this.fadeSpan = 0.10,
    this.withScale = true,
    this.tileColor = const Color.fromRGBO(255, 255, 255, 0.4),
    this.startAlignment = Alignment.bottomLeft, // ★ 開始位置を指定
  });

  final Widget child;
  final VoidCallback? onCompleted;
  final int rows;
  final int cols;
  final Duration duration;
  final double fadeSpan;
  final bool withScale;
  final Color tileColor;

  /// シャララランの開始位置
  /// - Alignment.bottomLeft（デフォルト）
  /// - Alignment.topLeft
  /// - Alignment.bottomRight
  /// - Alignment.topRight
  /// - Alignment.center（中央から外に広がる）
  final Alignment startAlignment;

  @override
  State<TileRevealOverlay> createState() => _TileRevealOverlayState();
}

class _TileRevealOverlayState extends State<TileRevealOverlay> with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onCompleted?.call();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 各タイルの開始タイミング（0..1）
  double _startOffset01(int row, int col) {
    // 行列を標準化（0..1）
    final nx = col / (widget.cols - 1);
    final ny = row / (widget.rows - 1);

    double dist;
    if (widget.startAlignment == Alignment.bottomLeft) {
      dist = (1 - ny) + nx; // 左下
    } else if (widget.startAlignment == Alignment.topLeft) {
      dist = ny + nx; // 左上
    } else if (widget.startAlignment == Alignment.bottomRight) {
      dist = (1 - ny) + (1 - nx); // 右下
    } else if (widget.startAlignment == Alignment.topRight) {
      dist = ny + (1 - nx); // 右上
    } else if (widget.startAlignment == Alignment.center) {
      // 中央からの距離で決定
      final cx = 0.5, cy = 0.5;
      dist = ((nx - cx) * (nx - cx) + (ny - cy) * (ny - cy)).sqrt();
    } else {
      dist = (1 - ny) + nx; // fallback: 左下
    }

    // 最大値で割って 0..1 に正規化
    return dist / 2.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.cols),
            itemCount: widget.rows * widget.cols,
            itemBuilder: (context, index) {
              final row = index ~/ widget.cols;
              final col = index % widget.cols;

              return AnimatedBuilder(
                animation: _controller,
                child: Container(color: widget.tileColor),
                builder: (context, child) {
                  final start = _startOffset01(row, col);
                  final local = ((_controller.value - start) / widget.fadeSpan).clamp(0.0, 1.0);

                  final curved = Curves.easeInOutCubic.transform(local);
                  final opacity = 1.0 - curved;
                  final scale = widget.withScale ? (1.0 + 0.25 * curved) : 1.0;

                  if (local <= 0) return child!;
                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

extension _Sqrt on double {
  double sqrt() => (this >= 0) ? math.sqrt(this) : 0;
}
