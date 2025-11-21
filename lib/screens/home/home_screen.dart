import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/magic_slides_services.dart';
import '../auth/login_screen.dart';
import '../result/result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _topicController = TextEditingController();
  final _extraInfoController = TextEditingController();
  String _selectedMode = 'default';
  bool _showAdvanced = false;
  bool _isLoading = false;
  bool _isDarkMode = false;

  late AnimationController _headerAnimController;
  late Animation<double> _headerAnimation;

  // Advanced options
  int _slideCount = 10;
  String _language = 'en';
  String _selectedTemplate = 'bullet-point1';
  bool _aiImages = false;
  bool _imageForEachSlide = true;
  bool _googleImage = false;
  bool _googleText = false;
  String _model = 'gpt-4';
  String _presentationFor = 'business';

  // Watermark options
  String _watermarkWidth = '48';
  String _watermarkHeight = '48';
  String _watermarkURL = '';
  String _watermarkPosition = 'BottomRight';

  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
    _loadThemePreference();

    _headerAnimController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _headerAnimation = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeInOut,
    );

    _headerAnimController.forward();
  }

  Future<void> _loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userEmail = prefs.getString('userEmail');
    });
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    await prefs.setBool('darkMode', _isDarkMode);
  }

  @override
  void dispose() {
    _topicController.dispose();
    _extraInfoController.dispose();
    _headerAnimController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _generatePresentation() async {
    if (_topicController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a topic')),
      );
      return;
    }

    if (_userEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User email not found')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await MagicSlidesService.generatePresentation(
        topic: _topicController.text.trim(),
        email: _userEmail!,
        extraInfo: _extraInfoController.text.trim(),
        template: _selectedTemplate,
        language: _language,
        slideCount: _slideCount,
        aiImages: _aiImages,
        imageForEachSlide: _imageForEachSlide,
        googleImage: _googleImage,
        googleText: _googleText,
        model: _model,
        presentationFor: _presentationFor,
        watermarkWidth: _watermarkWidth,
        watermarkHeight: _watermarkHeight,
        watermarkURL: _watermarkURL,
        watermarkPosition: _watermarkPosition,
      );

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ResultScreen(presentationUrl: result['url']),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<String> get _templates {
    if (_selectedMode == 'editable') {
      return [
        'ed-bullet-point1', 'ed-bullet-point2', 'ed-bullet-point4',
        'ed-bullet-point5', 'ed-bullet-point6', 'ed-bullet-point7',
        'ed-bullet-point9', 'custom gold 1', 'custom Dark 1',
        'custom sync 1', 'custom sync 2', 'custom sync 3',
        'pitchdeckorignal', 'pitch-deck-2', 'pitch-deck-3',
      ];
    } else {
      return [
        'bullet-point1', 'bullet-point2', 'bullet-point4',
        'bullet-point5', 'bullet-point6', 'bullet-point7',
        'bullet-point8', 'bullet-point9', 'bullet-point10',
        'custom2', 'custom3', 'custom4', 'custom5',
        'verticalBulletPoint1', 'verticalCustom1',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDarkMode ? ThemeData.dark() : ThemeData.light();

    return Theme(
      data: theme.copyWith(
        primaryColor: const Color(0xFF6366F1),
        colorScheme: theme.colorScheme.copyWith(
          primary: const Color(0xFF6366F1),
          secondary: const Color(0xFF8B5CF6),
        ),
      ),
      child: Scaffold(
        backgroundColor: _isDarkMode ? const Color(0xFF1A1A2E) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'MagicSlides',
                style: TextStyle(
                  color: _isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: _isDarkMode ? Colors.amber : Colors.grey[700],
              ),
              onPressed: _toggleTheme,
              tooltip: 'Toggle Theme',
            ),
            IconButton(
              icon: Icon(
                Icons.logout,
                color: _isDarkMode ? Colors.white : Colors.grey[700],
              ),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
          ],
        ),
        body: _isLoading
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  strokeWidth: 6,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _isDarkMode ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Creating your presentation...',
                style: TextStyle(
                  fontSize: 16,
                  color: _isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAnimatedHeader(),
              const SizedBox(height: 24),
              _buildTopicInput(),
              const SizedBox(height: 16),
              _buildExtraInfoInput(),
              const SizedBox(height: 24),
              _buildModeSelector(),
              const SizedBox(height: 16),
              _buildAdvancedToggle(),
              if (_showAdvanced) ...[
                const SizedBox(height: 16),
                _buildAdvancedOptions(),
              ],
              const SizedBox(height: 24),
              _buildGenerateButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHeader() {
    return FadeTransition(
      opacity: _headerAnimation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isDarkMode
                ? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]
                : [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.slideshow,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create Amazing Presentations',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI-powered slides in seconds',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicInput() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: TextField(
        controller: _topicController,
        style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          labelText: 'Enter your topic...',
          labelStyle: TextStyle(color: _isDarkMode ? Colors.white70 : Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _isDarkMode ? Colors.white24 : Colors.grey[300]!,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
          ),
          prefixIcon: Icon(
            Icons.topic,
            color: _isDarkMode ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
          ),
          filled: true,
          fillColor: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
        ),
        maxLines: 2,
      ),
    );
  }

  Widget _buildExtraInfoInput() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: TextField(
        controller: _extraInfoController,
        style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          labelText: 'Additional information (optional)',
          labelStyle: TextStyle(color: _isDarkMode ? Colors.white70 : Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _isDarkMode ? Colors.white24 : Colors.grey[300]!,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
          ),
          prefixIcon: Icon(
            Icons.info_outline,
            color: _isDarkMode ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
          ),
          filled: true,
          fillColor: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
        ),
        maxLines: 3,
      ),
    );
  }

  Widget _buildModeSelector() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isDarkMode ? Colors.white24 : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Template Mode',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildModeOption('Default', 'default', Icons.widgets),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeOption('Editable', 'editable', Icons.edit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeOption(String title, String value, IconData icon) {
    final isSelected = _selectedMode == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMode = value;
          _selectedTemplate = value == 'default' ? 'bullet-point1' : 'ed-bullet-point1';
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          )
              : null,
          color: isSelected ? null : (_isDarkMode ? const Color(0xFF1A1A2E) : Colors.grey[100]),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : (_isDarkMode ? Colors.white24 : Colors.grey[300]!),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : (_isDarkMode ? Colors.white70 : Colors.grey[700]),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : (_isDarkMode ? Colors.white70 : Colors.grey[700]),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedToggle() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isDarkMode ? Colors.white24 : Colors.grey[300]!,
        ),
      ),
      child: CheckboxListTile(
        title: Text(
          'Show Advanced Options',
          style: TextStyle(
            color: _isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        value: _showAdvanced,
        onChanged: (value) => setState(() => _showAdvanced = value!),
        activeColor: const Color(0xFF6366F1),
      ),
    );
  }

  Widget _buildAdvancedOptions() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isDarkMode ? Colors.white24 : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Settings',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Slide Count: $_slideCount',
            style: TextStyle(color: _isDarkMode ? Colors.white70 : Colors.grey[700]),
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: const Color(0xFF6366F1),
              inactiveTrackColor: _isDarkMode ? Colors.white24 : Colors.grey[300],
              thumbColor: const Color(0xFF8B5CF6),
              overlayColor: const Color(0xFF8B5CF6).withOpacity(0.2),
            ),
            child: Slider(
              value: _slideCount.toDouble(),
              min: 1,
              max: 50,
              divisions: 49,
              label: _slideCount.toString(),
              onChanged: (value) => setState(() => _slideCount = value.toInt()),
            ),
          ),
          const SizedBox(height: 12),
          _buildDropdown('Template', _selectedTemplate, _templates),
          const SizedBox(height: 12),
          _buildDropdown('AI Model', _model, ['gpt-4', 'gpt-3.5']),
          const SizedBox(height: 16),
          _buildSwitch('AI Generated Images', _aiImages, (v) => setState(() => _aiImages = v)),
          _buildSwitch('Image on Each Slide', _imageForEachSlide, (v) => setState(() => _imageForEachSlide = v)),
          _buildSwitch('Google Images', _googleImage, (v) => setState(() => _googleImage = v)),
          _buildSwitch('Google Text', _googleText, (v) => setState(() => _googleText = v)),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items) {
    return DropdownButtonFormField<String>(
      value: value,
      style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black87),
      dropdownColor: _isDarkMode ? const Color(0xFF16213E) : Colors.white,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _isDarkMode ? Colors.white70 : Colors.grey[600]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _isDarkMode ? Colors.white24 : Colors.grey[300]!),
        ),
        filled: true,
        fillColor: _isDarkMode ? const Color(0xFF1A1A2E) : Colors.grey[50],
      ),
      items: items.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
      onChanged: (value) => setState(() {
        if (label == 'Template') _selectedTemplate = value!;
        if (label == 'AI Model') _model = value!;
      }),
    );
  }

  Widget _buildSwitch(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black87),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF8B5CF6),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _generatePresentation,
          icon: const Icon(Icons.auto_awesome, color: Colors.white),
          label: const Text(
            'Generate Presentation',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}