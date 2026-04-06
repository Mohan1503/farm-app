import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
//import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class SoilTestPage extends StatefulWidget {
  const SoilTestPage({super.key});

  @override
  State<SoilTestPage> createState() => _SoilTestPageState();
}

class _SoilTestPageState extends State<SoilTestPage> {
  bool _hasReport = false;
  bool _isUploading = false;
  bool _isAnalyzing = false;
  double _uploadProgress = 0.0;
  Map<String, dynamic>? _currentAnalysis;
  File? _selectedFile;
  final ImagePicker _imagePicker = ImagePicker();

  final List<Map<String, dynamic>> _previousReports = [
    {
      'date': DateTime(2024, 3, 15),
      'location': 'Field A - North Plot',
      'ph': 6.8,
      'nitrogen': 0.45, // percentage
      'phosphorus': 0.25, // percentage
      'potassium': 0.15, // percentage
      'status': 'Good',
      'recommendations': [
        'Add potassium-rich fertilizer',
        'Monitor phosphorus levels',
        'Maintain current nitrogen levels',
      ],
      'recommended_crops': [
        {
          'name': 'Wheat',
          'description':
              'Thrives in slightly acidic soil with moderate nitrogen',
          'image_url': 'assets/images/crops/wheat.jpg',
          'suitability': 85,
        },
        {
          'name': 'Soybean',
          'description': 'Performs well with current phosphorus levels',
          'image_url': 'assets/images/crops/soybean.webp',
          'suitability': 78,
        },
        {
          'name': 'Cotton',
          'description':
              'Tolerates current potassium levels with supplementation',
          'image_url': 'assets/images/crops/cotton.webp',
          'suitability': 65,
        },
      ],
    },
    {
      'date': DateTime(2024, 2, 20),
      'location': 'Field B - South Plot',
      'ph': 7.2,
      'nitrogen': 0.35,
      'phosphorus': 0.4,
      'potassium': 0.3,
      'status': 'Excellent',
      'recommendations': [
        'Continue current fertilization',
        'Test soil every 3 months',
        'Consider crop rotation',
      ],
      'recommended_crops': [
        {
          'name': 'Rice',
          'description': 'Ideal for neutral pH and high phosphorus soil',
          'image_url': 'assets/images/crops/rice.jpg',
          'suitability': 92,
        },
        {
          'name': 'Maize',
          'description': 'Excellent growth potential with current nutrients',
          'image_url': 'assets/images/crops/maize.webp',
          'suitability': 88,
        },
        {
          'name': 'Chickpea',
          'description': 'Well-suited for balanced soil conditions',
          'image_url': 'assets/images/crops/chickpeas.png',
          'suitability': 83,
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soil Test Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildUploadSection(context),
            if (_isUploading) _buildUploadProgress(context),
            if (_isAnalyzing) _buildAnalyzingIndicator(context),
            if (_hasReport && _currentAnalysis != null)
              _buildAnalysisSection(context),
            const SizedBox(height: 24),
            _buildPreviousReports(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soil Health Analysis',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload your soil test report for detailed analysis, nutrient visualization, and crop recommendations',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.science, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload Soil Test',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _isUploading ? null : _pickFile,
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).dividerColor,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).colorScheme.surfaceVariant,
                ),
                child: _selectedFile != null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getFileIcon(_selectedFile!.path),
                            size: 48,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _selectedFile!.path.split('/').last,
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _processSelectedFile,
                            child: const Text('Analyze Report'),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 48,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tap to upload report',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Text(
                            'Supports: PDF, JPG, PNG',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isUploading ? null : _takePhoto,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isUploading ? null : _pickFile,
                    icon: const Icon(Icons.insert_drive_file_outlined),
                    label: const Text('Choose File'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadProgress(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: _uploadProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.cloud_upload_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Uploading report... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _cancelUpload,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyzingIndicator(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analyzing soil test...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Extracting nutrient levels and generating recommendations',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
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

  Widget _buildAnalysisSection(BuildContext context) {
    final analysis = _currentAnalysis!;
    final nutrients = {
      'pH Level': analysis['ph'],
      'Nitrogen': analysis['nitrogen'],
      'Phosphorus': analysis['phosphorus'],
      'Potassium': analysis['potassium'],
      'Organic Matter': analysis['organic_matter'],
      'Sulfur': analysis['sulfur'],
      'Zinc': analysis['zinc'],
      'Iron': analysis['iron'],
    };

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Soil Analysis Report',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text(analysis['status']),
                      backgroundColor: analysis['status'] == 'Excellent'
                          ? Colors.green.shade100
                          : analysis['status'] == 'Good'
                          ? Colors.blue.shade100
                          : Colors.orange.shade100,
                      labelStyle: TextStyle(
                        color: analysis['status'] == 'Excellent'
                            ? Colors.green.shade800
                            : analysis['status'] == 'Good'
                            ? Colors.blue.shade800
                            : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Primary Nutrients',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                ...['pH Level', 'Nitrogen', 'Phosphorus', 'Potassium'].map((
                  nutrient,
                ) {
                  final value = nutrients[nutrient] is double
                      ? nutrients[nutrient]
                      : 0.0;
                  return _buildNutrientProgress(
                    context,
                    nutrient,
                    value,
                    _getNutrientDescription(nutrient, value),
                    _getNutrientColor(nutrient, value),
                  );
                }).toList(),
                const SizedBox(height: 16),
                Text(
                  'Secondary Nutrients & Micronutrients',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                ...['Organic Matter', 'Sulfur', 'Zinc', 'Iron'].map((nutrient) {
                  final value = nutrients[nutrient] is double
                      ? nutrients[nutrient]
                      : 0.0;
                  return _buildNutrientProgress(
                    context,
                    nutrient,
                    value,
                    _getNutrientDescription(nutrient, value),
                    _getNutrientColor(nutrient, value),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Recommendations',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...analysis['recommendations'].map<Widget>((rec) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.circle, size: 8),
                        const SizedBox(width: 8),
                        Expanded(child: Text(rec)),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.agriculture_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Recommended Crops',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Based on your soil analysis, these crops would grow best:',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ...analysis['recommended_crops'].map<Widget>((crop) {
                  return _buildCropRecommendation(context, crop);
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNutrientProgress(
    BuildContext context,
    String label,
    double value,
    String description,
    Color color,
  ) {
    double percentage;
    String displayValue;

    if (label == 'pH Level') {
      percentage = value / 14.0;
      displayValue = value.toStringAsFixed(1);
    } else if (label == 'Organic Matter') {
      percentage = value / 10.0; // Scale to 0-10%
      displayValue = '${value.toStringAsFixed(1)}%';
    } else if (label == 'Sulfur' || label == 'Zinc' || label == 'Iron') {
      percentage = value / 100.0; // Scale to 0-100 ppm
      displayValue = '${value.toStringAsFixed(0)} ppm';
    } else {
      percentage = value / 100.0;
      displayValue = '${(value * 100).toStringAsFixed(1)}%';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getParameterIcon(label), size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                displayValue,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.1),
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropRecommendation(
    BuildContext context,
    Map<String, dynamic> crop,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.asset(
              crop['image_url'],
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  height: 150,
                  child: const Icon(Icons.image_not_supported_outlined),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      crop['name'],
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text('${crop['suitability']}% match'),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(crop['description']),
                const SizedBox(height: 8),
                if (crop['suitability'] > 80)
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber.shade600, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Best fit for this soil',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.amber.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousReports(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Previous Reports',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _previousReports.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildReportCard(context, _previousReports[index]);
          },
        ),
      ],
    );
  }

  Widget _buildReportCard(BuildContext context, Map<String, dynamic> report) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final isExcellent = report['status'] == 'Excellent';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showReportDetails(report),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isExcellent
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: isExcellent ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report['location'],
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'pH: ${report['ph']} • N: ${(report['nitrogen'] * 100).toStringAsFixed(1)}% • '
                      'P: ${(report['phosphorus'] * 100).toStringAsFixed(1)}% • '
                      'K: ${(report['potassium'] * 100).toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateFormat.format(report['date']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isExcellent
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  report['status'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isExcellent ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getParameterIcon(String parameter) {
    switch (parameter) {
      case 'pH Level':
        return Icons.water_drop_outlined;
      case 'Nitrogen':
        return Icons.grass_outlined;
      case 'Phosphorus':
        return Icons.eco_outlined;
      case 'Potassium':
        return Icons.energy_savings_leaf_outlined;
      case 'Organic Matter':
        return Icons.compost_outlined;
      case 'Sulfur':
        return Icons.science_outlined;
      case 'Zinc':
        return Icons.scatter_plot_outlined;
      case 'Iron':
        return Icons.circle_outlined;
      default:
        return Icons.science_outlined;
    }
  }

  IconData _getFileIcon(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getNutrientColor(String nutrient, double value) {
    if (nutrient == 'pH Level') {
      if (value < 5.5) return Colors.red; // Too acidic
      if (value > 7.5) return Colors.orange; // Too alkaline
      return Colors.green; // Optimal
    } else if (nutrient == 'Organic Matter') {
      if (value < 2.0) return Colors.red; // Low
      if (value < 4.0) return Colors.orange; // Medium
      return Colors.green; // High
    } else if (nutrient == 'Sulfur') {
      if (value < 10) return Colors.red; // Low
      if (value < 20) return Colors.orange; // Medium
      return Colors.green; // Sufficient
    } else if (nutrient == 'Zinc') {
      if (value < 0.5) return Colors.red; // Deficient
      if (value < 1.0) return Colors.orange; // Low
      return Colors.green; // Adequate
    } else if (nutrient == 'Iron') {
      if (value < 2.5) return Colors.red; // Deficient
      if (value < 4.5) return Colors.orange; // Low
      return Colors.green; // Adequate
    } else {
      // For N, P, K
      if (value < 0.2) return Colors.red; // Low
      if (value < 0.4) return Colors.orange; // Medium
      return Colors.green; // High
    }
  }

  String _getNutrientDescription(String nutrient, double value) {
    if (nutrient == 'pH Level') {
      if (value < 5.5) return 'Too acidic - consider adding lime';
      if (value < 6.5) return 'Slightly acidic - good for most crops';
      if (value < 7.5) return 'Neutral - ideal for plant growth';
      return 'Alkaline - may need sulfur or acidifiers';
    } else if (nutrient == 'Nitrogen') {
      if (value < 0.2) return 'Low - plants may show stunted growth';
      if (value < 0.4) return 'Medium - adequate for most crops';
      return 'High - excellent for leafy vegetables';
    } else if (nutrient == 'Phosphorus') {
      if (value < 0.2) return 'Low - important for root development';
      if (value < 0.4) return 'Medium - supports flowering and fruiting';
      return 'High - excellent for flowering plants';
    } else if (nutrient == 'Potassium') {
      if (value < 0.2) return 'Low - plants may be more disease prone';
      if (value < 0.4) return 'Medium - supports overall plant health';
      return 'High - enhances fruit quality and drought resistance';
    } else if (nutrient == 'Organic Matter') {
      if (value < 2.0) return 'Low - add compost or organic fertilizers';
      if (value < 4.0) return 'Medium - beneficial for soil structure';
      return 'High - excellent soil health indicator';
    } else if (nutrient == 'Sulfur') {
      if (value < 10) return 'Deficient - add sulfur fertilizer';
      if (value < 20) return 'Low - monitor for deficiency symptoms';
      return 'Sufficient - supports protein synthesis';
    } else if (nutrient == 'Zinc') {
      if (value < 0.5) return 'Deficient - apply zinc fertilizer';
      if (value < 1.0) return 'Low - consider zinc supplementation';
      return 'Adequate - supports enzyme function';
    } else if (nutrient == 'Iron') {
      if (value < 2.5) return 'Deficient - may cause chlorosis';
      if (value < 4.5) return 'Low - monitor plant health';
      return 'Adequate - supports chlorophyll production';
    }
    return '';
  }

  Future<void> _pickFile() async {}

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _selectedFile = File(photo.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error taking photo: $e')));
    }
  }

  Future<void> _processSelectedFile() async {
    if (_selectedFile == null) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    // Simulate upload progress
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() {
        _uploadProgress = i / 100.0;
      });
    }

    setState(() {
      _isUploading = false;
      _isAnalyzing = true;
    });

    // Simulate analysis delay
    await Future.delayed(const Duration(seconds: 3));

    // Generate mock analysis results
    final mockAnalysis = {
      'date': DateTime.now(),
      'location': 'Current Field Analysis',
      'ph': 6.5 + (DateTime.now().millisecond % 20) / 10.0,
      'nitrogen': 0.3 + (DateTime.now().millisecond % 30) / 100.0,
      'phosphorus': 0.2 + (DateTime.now().millisecond % 25) / 100.0,
      'potassium': 0.15 + (DateTime.now().millisecond % 20) / 100.0,
      'organic_matter': 2.5 + (DateTime.now().millisecond % 30) / 10.0,
      'sulfur': 15.0 + (DateTime.now().millisecond % 20).toDouble(),
      'zinc': 0.8 + (DateTime.now().millisecond % 15) / 10.0,
      'iron': 3.5 + (DateTime.now().millisecond % 25) / 10.0,
      'status': _getOverallStatus(),
      'recommendations': _generateRecommendations(),
      'recommended_crops': _generateCropRecommendations(),
    };

    setState(() {
      _isAnalyzing = false;
      _hasReport = true;
      _currentAnalysis = mockAnalysis;
    });

    // Auto-scroll to results
    Future.delayed(const Duration(milliseconds: 300), () {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  String _getOverallStatus() {
    final statuses = ['Excellent', 'Good', 'Fair', 'Poor'];
    final random = DateTime.now().millisecond % 4;
    return statuses[random];
  }

  List<String> _generateRecommendations() {
    final allRecommendations = [
      'Increase organic matter content with compost',
      'Apply balanced NPK fertilizer (10-10-10)',
      'Consider lime application to adjust pH',
      'Add sulfur to improve nutrient availability',
      'Implement crop rotation for soil health',
      'Monitor moisture levels regularly',
      'Consider cover crops during off-season',
      'Apply micronutrient supplements as needed',
      'Improve drainage if waterlogging occurs',
      'Test soil again in 6 months',
    ];

    // Return 3-4 random recommendations
    final random = DateTime.now().millisecond;
    final startIndex = random % (allRecommendations.length - 4);
    return allRecommendations.sublist(startIndex, startIndex + 4);
  }

  List<Map<String, dynamic>> _generateCropRecommendations() {
    final allCrops = [
      {
        'name': 'Tomatoes',
        'description': 'Excellent for current soil pH and nutrient levels',
        'image_url': 'assets/images/crops/tomato.webp',
        'suitability': 85 + (DateTime.now().millisecond % 15),
      },
      {
        'name': 'Lettuce',
        'description': 'Thrives in well-balanced soil conditions',
        'image_url': 'assets/images/crops/lettuce.jpg',
        'suitability': 80 + (DateTime.now().millisecond % 20),
      },
      {
        'name': 'Carrots',
        'description': 'Good match for current phosphorus levels',
        'image_url': 'assets/images/crops/carrot.webp',
        'suitability': 75 + (DateTime.now().millisecond % 20),
      },
      {
        'name': 'Peppers',
        'description': 'Suitable for current nutrient profile',
        'image_url': 'assets/images/crops/pepper.webp',
        'suitability': 70 + (DateTime.now().millisecond % 25),
      },
      {
        'name': 'Spinach',
        'description': 'Benefits from current nitrogen levels',
        'image_url': 'assets/images/crops/spinach.jpg',
        'suitability': 82 + (DateTime.now().millisecond % 18),
      },
    ];

    // Return 3 random crops
    final random = DateTime.now().millisecond;
    final startIndex = random % (allCrops.length - 3);
    return allCrops.sublist(startIndex, startIndex + 3);
  }

  void _cancelUpload() {
    setState(() {
      _isUploading = false;
      _uploadProgress = 0.0;
      _selectedFile = null;
    });
  }

  void _showReportDetails(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(report['location']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Date: ${DateFormat('MMM dd, yyyy').format(report['date'])}',
              ),
              const SizedBox(height: 8),
              Text('Status: ${report['status']}'),
              const SizedBox(height: 16),
              const Text(
                'Nutrient Levels:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('pH: ${report['ph']}'),
              Text(
                'Nitrogen: ${(report['nitrogen'] * 100).toStringAsFixed(1)}%',
              ),
              Text(
                'Phosphorus: ${(report['phosphorus'] * 100).toStringAsFixed(1)}%',
              ),
              Text(
                'Potassium: ${(report['potassium'] * 100).toStringAsFixed(1)}%',
              ),
              const SizedBox(height: 16),
              const Text(
                'Recommendations:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...report['recommendations']
                  .map<Widget>(
                    (rec) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $rec'),
                    ),
                  )
                  .toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // You can add functionality to view full report or export
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Full report feature coming soon!'),
                ),
              );
            },
            child: const Text('View Full Report'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Soil Test Help'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How to use:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '1. Take a photo of your soil test report or upload a PDF/image file',
              ),
              SizedBox(height: 4),
              Text(
                '2. Our AI will analyze the document and extract nutrient information',
              ),
              SizedBox(height: 4),
              Text('3. Review the detailed analysis and recommendations'),
              SizedBox(height: 4),
              Text('4. Check suggested crops based on your soil conditions'),
              SizedBox(height: 16),
              Text(
                'Supported formats:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• PDF documents'),
              Text('• JPEG/JPG images'),
              Text('• PNG images'),
              SizedBox(height: 16),
              Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• Ensure the document is clear and well-lit'),
              Text('• Make sure all nutrient values are visible'),
              Text('• For best results, use official lab reports'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
