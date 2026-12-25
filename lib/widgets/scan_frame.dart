import 'package:material_ui/material_ui.dart';

/// Рамка сканера с бегущей линией.
class ScanFrame extends StatefulWidget {
  const ScanFrame({super.key});

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: FractionallySizedBox(
          widthFactor: 0.78,
          child: AspectRatio(
            aspectRatio: 1.7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) => Align(
                  alignment: Alignment(
                    0,
                    Curves.easeInOut.transform(_controller.value) * 1.7 - 0.85,
                  ),
                  child: const FractionallySizedBox(
                    widthFactor: 0.92,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xFFFF3B4E),
                        boxShadow: [
                          BoxShadow(color: Color(0x99FF3B4E), blurRadius: 14),
                        ],
                      ),
                      child: SizedBox(height: 3, width: double.infinity),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
