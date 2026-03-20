import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final int stretchDuration;
  final int switchDuration;

  const SettingsScreen({
    super.key,
    required this.stretchDuration,
    required this.switchDuration,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _stretchController;
  late TextEditingController _switchController;

  @override
  void initState() {
    super.initState();
    _stretchController =
        TextEditingController(text: widget.stretchDuration.toString());
    _switchController =
        TextEditingController(text: widget.switchDuration.toString());
  }

  @override
  void dispose() {
    _stretchController.dispose();
    _switchController.dispose();
    super.dispose();
  }

  void _save() async {
    final stretch = int.tryParse(_stretchController.text);
    final switchDur = int.tryParse(_switchController.text);

    if (stretch == null || stretch < 1 || switchDur == null || switchDur < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('enter valid seconds (min 1)'),
          backgroundColor: Colors.white.withOpacity(0.1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('stretch', stretch);
    await prefs.setInt('switch', switchDur);

    if (mounted) {
      Navigator.pop(context, {'stretch': stretch, 'switch': switchDur});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white.withOpacity(0.3),
                      size: 20,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 48),

              Text(
                'settings',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 13,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w300,
                ),
              ),

              const SizedBox(height: 56),

              _buildField(
                'stretch time',
                _stretchController,
                const Color(0xFF4ADE80),
              ),

              const SizedBox(height: 40),

              _buildField(
                'switch time',
                _switchController,
                const Color(0xFFFB923C),
              ),

              const Spacer(),

              GestureDetector(
                onTap: _save,
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'SAVE',
                      style: TextStyle(
                        color: Color(0xFF0A0A0A),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    Color accentColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 11,
            letterSpacing: 4,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                style: TextStyle(
                  color: accentColor,
                  fontSize: 40,
                  fontWeight: FontWeight.w200,
                  letterSpacing: -1,
                ),
                cursorColor: accentColor,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: '—',
                  hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.1),
                    fontSize: 40,
                    fontWeight: FontWeight.w200,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            Text(
              'sec',
              style: TextStyle(
                color: Colors.white.withOpacity(0.2),
                fontSize: 14,
                fontWeight: FontWeight.w300,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.06),
        ),
      ],
    );
  }
}
