import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ColorMixerApp());

class ColorMixerApp extends StatelessWidget {
  const ColorMixerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Mixer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF5C35BE),
        useMaterial3: true,
      ),
      home: const ColorMixerHome(),
    );
  }
}

class ColorMixerHome extends StatefulWidget {
  const ColorMixerHome({super.key});

  @override
  State<ColorMixerHome> createState() => _ColorMixerHomeState();
}

class _ColorMixerHomeState extends State<ColorMixerHome> {
  double _r = 255;
  double _g = 107;
  double _b = 53;
  String? _snackMessage;

  Color get _currentColor => Color.fromRGBO(_r.round(), _g.round(), _b.round(), 1.0);

  String get _hexCode {
    return '#${_r.round().toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${_g.round().toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${_b.round().toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }

  double _luminance(double r, double g, double b) =>
      0.299 * r + 0.587 * g + 0.114 * b;

  Color get _labelColor =>
      _luminance(_r, _g, _b) > 140 ? Colors.black87 : Colors.white;

  void _mixComplement() {
    setState(() {
      _r = 255 - _r;
      _g = 255 - _g;
      _b = 255 - _b;
    });
  }

  void _mixRandom() {
    setState(() {
      _r = (255 * (DateTime.now().millisecond / 1000)).roundToDouble() % 256;
      _g = (255 * ((DateTime.now().microsecond % 500) / 500)).roundToDouble();
      _b = (255 * ((DateTime.now().microsecondsSinceEpoch % 300) / 300)).roundToDouble();
    });
  }

  void _reset() {
    setState(() {
      _r = 255;
      _g = 107;
      _b = 53;
    });
  }

  void _pastelify() {
    setState(() {
      _r = ((_r + 255) / 2).roundToDouble();
      _g = ((_g + 255) / 2).roundToDouble();
      _b = ((_b + 255) / 2).roundToDouble();
    });
    _showSnack('Pastelified ✨');
  }

  void _copyHex() {
    Clipboard.setData(ClipboardData(text: _hexCode));
    _showSnack('Copied $_hexCode!');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildSlider(String label, double value, Color trackColor, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: trackColor, fontSize: 13)),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(activeTrackColor: trackColor, thumbColor: trackColor),
            child: Slider(min: 0, max: 255, value: value, onChanged: onChanged),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(value.round().toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Color Mixer'),
        backgroundColor: const Color(0xFF5C35BE),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Color preview canvas
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: 140,
              decoration: BoxDecoration(
                color: _currentColor,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                _hexCode,
                style: TextStyle(
                  color: _labelColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // RGB sliders card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE0E0E0))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: [
                    _buildSlider('R', _r, const Color(0xFFE24B4A), (v) => setState(() => _r = v)),
                    _buildSlider('G', _g, const Color(0xFF3B6D11), (v) => setState(() => _g = v)),
                    _buildSlider('B', _b, const Color(0xFF185FA5), (v) => setState(() => _b = v)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons row 1
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _mixComplement,
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Complement'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFF5C35BE)),
                      foregroundColor: const Color(0xFF5C35BE),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _mixRandom,
                    icon: const Icon(Icons.casino_outlined),
                    label: const Text('Random'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFF5C35BE),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Action buttons row 2
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFFE24B4A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copyHex,
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy HEX'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFF5C35BE)),
                      foregroundColor: const Color(0xFF5C35BE),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // FAB — Pastelify
      floatingActionButton: FloatingActionButton(
        onPressed: _pastelify,
        backgroundColor: const Color(0xFF5C35BE),
        foregroundColor: Colors.white,
        tooltip: 'Pastelify',
        child: const Icon(Icons.auto_awesome),
      ),
    );
  }
}