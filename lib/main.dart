import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bible_vision/core/app_constants.dart';
import 'package:bible_vision/data/datasources/bible_local_datasource.dart';
import 'package:bible_vision/data/datasources/ocr_service.dart';
import 'package:bible_vision/data/repositories/bible_repository_impl.dart';
import 'package:bible_vision/data/repositories/ocr_repository_impl.dart';
import 'package:bible_vision/domain/use_cases/extract_references_use_case.dart';
import 'package:bible_vision/domain/use_cases/get_verses_use_case.dart';
import 'package:bible_vision/domain/use_cases/scan_image_use_case.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const BibleVisionApp());
}

class BibleVisionApp extends StatefulWidget {
  const BibleVisionApp({super.key});

  @override
  State<BibleVisionApp> createState() => _BibleVisionAppState();
}

class _BibleVisionAppState extends State<BibleVisionApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: HomeScreen(
        themeMode: _themeMode,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ScanImageUseCase _scanImageUseCase;
  String _status = AppConstants.statusReadyToScan;
  final List<dynamic> _detectedReferences = [];
  final List<dynamic> _verses = [];
  bool _isLoading = false;
  Uint8List? _selectedImageBytes;
  final String _translationCode = AppConstants.translationCode;

  @override
  void initState() {
    super.initState();
    _initDependencies();
  }

  void _initDependencies() {
    final bibleDatasource = BibleLocalDatasource();
    final ocrService = OcrServiceFactory.create();

    final bibleRepository = BibleRepositoryImpl(datasource: bibleDatasource);
    final ocrRepository = OcrRepositoryImpl(service: ocrService);

    final extractReferencesUseCase = ExtractReferencesUseCase();
    final getVersesUseCase = GetVersesUseCase(repository: bibleRepository);

    _scanImageUseCase = ScanImageUseCase(
      ocrRepository: ocrRepository,
      extractReferencesUseCase: extractReferencesUseCase,
      getVersesUseCase: getVersesUseCase,
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    final screenWidth = MediaQuery.of(context).size.width;
    final snackBarWidth = screenWidth * 0.4;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppConstants.snackbarVerseCopied,
          textAlign: TextAlign.center,
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          left: (screenWidth - snackBarWidth) / 2,
          right: (screenWidth - snackBarWidth) / 2,
          bottom: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) {
      return;
    }

    setState(() {
      _isLoading = true;
      _status = AppConstants.statusProcessing;
      _detectedReferences.clear();
      _verses.clear();
    });

    try {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });

      final result = await _scanImageUseCase.execute(
        imagePath: pickedFile.path,
        translationCode: _translationCode,
      );

      setState(() {
        _detectedReferences.clear();
        _detectedReferences.addAll(result.references);
        _verses.clear();
        _verses.addAll(result.verses);
        _isLoading = false;
        _status = result.references.isEmpty
            ? AppConstants.statusNoReferencesFound
            : 'Found ${result.references.length} reference${result.references.length > 1 ? 's' : ''}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _status = '${AppConstants.statusError}$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isInitialState = _selectedImageBytes == null && !_isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        backgroundColor: colorScheme.surface,
        actions: [
          IconButton(
            icon: Icon(
              widget.themeMode == ThemeMode.light
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            onPressed: widget.onThemeToggle,
            tooltip: widget.themeMode == ThemeMode.light
                ? AppConstants.tooltipSwitchToDarkMode
                : AppConstants.tooltipSwitchToLightMode,
          ),
        ],
      ),
      floatingActionButton: !isInitialState
          ? Padding(
              padding: const EdgeInsets.only(bottom: 32, right: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton(
                    heroTag: 'camera',
                    onPressed: () => _pickImage(ImageSource.camera),
                    tooltip: AppConstants.tooltipCaptureNewImage,
                    child: const Icon(Icons.camera_alt),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'gallery',
                    onPressed: () => _pickImage(ImageSource.gallery),
                    tooltip: AppConstants.tooltipUploadNewImage,
                    child: const Icon(Icons.photo_library),
                  ),
                ],
              ),
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: isInitialState
                ? _buildInitialScreen(colorScheme)
                : _buildResultsScreen(colorScheme),
          ),
          _buildFooter(colorScheme),
        ],
      ),
    );
  }

  Widget _buildInitialScreen(ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _status,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCircularButton(
                  icon: Icons.camera_alt,
                  label: AppConstants.buttonCapture,
                  onPressed: () => _pickImage(ImageSource.camera),
                  colorScheme: colorScheme,
                ),
                const SizedBox(width: 24),
                _buildCircularButton(
                  icon: Icons.photo_library,
                  label: AppConstants.buttonUpload,
                  onPressed: () => _pickImage(ImageSource.gallery),
                  colorScheme: colorScheme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsScreen(ColorScheme colorScheme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = constraints.maxHeight * 0.4;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selectedImageBytes != null)
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: imageHeight,
                      maxWidth: constraints.maxWidth,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              if (_selectedImageBytes != null) const SizedBox(height: 16),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(AppConstants.statusProcessingImage),
                      ],
                    ),
                  ),
                )
              else ...[
                Center(
                  child: Text(
                    _status,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _status.contains('Error')
                          ? Colors.red
                          : colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_verses.isNotEmpty)
                  ..._verses
                      .map((verse) => _buildVerseCard(verse, colorScheme)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildVerseCard(dynamic verse, ColorScheme colorScheme) {
    final reference =
        '${verse.book} ${verse.chapter}:${verse.verse} $_translationCode';
    final verseText = verse.text ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    reference,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.copy,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => _copyToClipboard('$reference\n$verseText'),
                  tooltip: AppConstants.tooltipCopyVerse,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              verseText,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(ColorScheme colorScheme) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _openGitHub(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            border: Border(
              top: BorderSide(
                color: colorScheme.outlineVariant,
                width: 1,
              ),
            ),
          ),
          child: Text(
            AppConstants.footerCredit,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircularButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required ColorScheme colorScheme,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          onPressed: onPressed,
          heroTag: label,
          child: Icon(icon),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Future<void> _openGitHub() async {
    final url = AppConstants.githubUrl;
    if (kIsWeb) {
      html.window.open(url, '');
    } else {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }
}
