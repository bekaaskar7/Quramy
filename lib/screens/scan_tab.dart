import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../utils/context_ext.dart';
import '../utils/validators.dart';
import '../widgets/scan_frame.dart';
import 'product_screen.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key, required this.active});

  /// Камера работает только на открытой вкладке.
  final bool active;

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final _form = GlobalKey<FormState>();
  final _digits = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  Future<void> _check(String barcode) async {
    if (_open) return;
    setState(() => _open = true);
    await openProduct(context, barcode);
    if (mounted) setState(() => _open = false);
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes
        .map((b) => b.rawValue ?? '')
        .where(isBarcode)
        .firstOrNull;
    if (code != null) _check(code);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _check(_digits.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.scanTitle)),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.active && !_open)
                    MobileScanner(
                      onDetect: _onDetect,
                      errorBuilder: (context, _) => _CameraOff(l.cameraOff),
                    ),
                  const IgnorePointer(child: ScanFrame()),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _form,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _digits,
                      keyboardType: TextInputType.number,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(labelText: l.scanManual),
                      validator: (v) =>
                          isBarcode(v!.trim()) ? null : l.errBarcode,
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(onPressed: _submit, child: Text(l.check)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraOff extends StatelessWidget {
  const _CameraOff(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      );
}
