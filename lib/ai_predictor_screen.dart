import 'package:flutter/material.dart';

class AIPredictorScreen extends StatefulWidget {
  const AIPredictorScreen({super.key});

  @override
  State<AIPredictorScreen> createState() => _AIPredictorScreenState();
}

class _AIPredictorScreenState extends State<AIPredictorScreen> {
  final TextEditingController _rainfallController = TextEditingController(
    text: '100',
  );

  final TextEditingController _soilMoistureController = TextEditingController(
    text: '65',
  );

  final TextEditingController _slopeController = TextEditingController(
    text: '70',
  );

  String _surveyObservation = 'No visible instability';

  bool _isAnalyzing = false;
  bool _hasResult = false;

  double _riskScore = 0;
  String _riskLevel = 'LOW RISK';
  Color _riskColor = Colors.green;

  String _explanation = '';
  String _recommendation = '';

  // =========================================================
  // DEMO AI PREDICTION MODEL
  //
  // Future version:
  // This logic can be replaced with a real trained ML model.
  // =========================================================

  Future<void> _predictRisk() async {
    final rainfall = double.tryParse(_rainfallController.text) ?? 0;

    final soilMoisture = double.tryParse(_soilMoistureController.text) ?? 0;

    final slope = double.tryParse(_slopeController.text) ?? 0;

    if (rainfall < 0 || soilMoisture < 0 || slope < 0) {
      _showError('Please enter valid positive values.');
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _hasResult = false;
    });

    // Demo AI analysis animation
    await Future.delayed(const Duration(seconds: 2));

    // =======================================================
    // NORMALIZED ENVIRONMENTAL SCORES
    // =======================================================

    final rainfallScore = (rainfall / 250 * 100).clamp(0.0, 100.0);

    final moistureScore = soilMoisture.clamp(0.0, 100.0);

    final slopeScore = slope.clamp(0.0, 100.0);

    // =======================================================
    // SURVEY OBSERVATION SCORE
    // =======================================================

    double observationScore = 0;

    switch (_surveyObservation) {
      case 'No visible instability':
        observationScore = 5;
        break;

      case 'Minor cracks observed':
        observationScore = 35;
        break;

      case 'Soil movement observed':
        observationScore = 65;
        break;

      case 'Severe instability observed':
        observationScore = 95;
        break;
    }

    // =======================================================
    // DEMO PREDICTIVE FORMULA
    //
    // Rainfall:       30%
    // Soil Moisture:  25%
    // Terrain Slope:  25%
    // Survey Data:    20%
    //
    // In the future this can be replaced by:
    //
    // TensorFlow Lite
    // Python API
    // Firebase ML
    // Custom trained ML model
    // =======================================================

    final calculatedScore =
        (rainfallScore * 0.30) +
        (moistureScore * 0.25) +
        (slopeScore * 0.25) +
        (observationScore * 0.20);

    setState(() {
      _riskScore = calculatedScore;

      if (calculatedScore < 30) {
        _riskLevel = 'LOW RISK';
        _riskColor = Colors.green;

        _recommendation =
            'Current environmental conditions indicate a relatively low landslide risk. Continue routine monitoring.';
      } else if (calculatedScore < 55) {
        _riskLevel = 'MODERATE RISK';
        _riskColor = Colors.orange;

        _recommendation =
            'Environmental conditions indicate moderate risk. Increased monitoring and field inspection are recommended.';
      } else if (calculatedScore < 75) {
        _riskLevel = 'HIGH RISK';
        _riskColor = Colors.deepOrange;

        _recommendation =
            'Multiple environmental indicators suggest elevated landslide risk. Authorities and researchers should monitor the area closely.';
      } else {
        _riskLevel = 'CRITICAL RISK';
        _riskColor = Colors.red;

        _recommendation =
            'Environmental and survey indicators suggest a critical risk level. Immediate monitoring and precautionary action should be considered.';
      }

      _explanation = _generateExplanation(
        rainfall: rainfall,
        soilMoisture: soilMoisture,
        slope: slope,
      );

      _isAnalyzing = false;
      _hasResult = true;
    });
  }

  // =========================================================
  // GENERATE DEMO AI EXPLANATION
  // =========================================================

  String _generateExplanation({
    required double rainfall,
    required double soilMoisture,
    required double slope,
  }) {
    final factors = <String>[];

    if (rainfall >= 150) {
      factors.add('high rainfall levels');
    } else if (rainfall >= 80) {
      factors.add('moderate rainfall levels');
    }

    if (soilMoisture >= 70) {
      factors.add('high soil moisture');
    } else if (soilMoisture >= 50) {
      factors.add('moderate soil moisture');
    }

    if (slope >= 70) {
      factors.add('steep terrain slope');
    } else if (slope >= 45) {
      factors.add('moderately steep terrain');
    }

    if (_surveyObservation != 'No visible instability') {
      factors.add('field survey observations');
    }

    if (factors.isEmpty) {
      return 'The demo predictive model detected relatively stable environmental conditions based on the provided data.';
    }

    return 'The predicted risk is influenced primarily by ${factors.join(', ')}.';
  }

  // =========================================================
  // ERROR MESSAGE
  // =========================================================

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // =========================================================
  // INPUT FIELD
  // =========================================================

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    String suffix = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: hint,

            prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),

            suffixText: suffix,

            filled: true,

            fillColor: const Color(0xFFF8FAFC),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // RESULT FACTOR
  // =========================================================

  Widget _buildFactorRow({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB)),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _rainfallController.dispose();
    _soilMoistureController.dispose();
    _slopeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      appBar: AppBar(
        elevation: 0,

        backgroundColor: const Color(0xFF2563EB),

        foregroundColor: Colors.white,

        title: const Text(
          'AI Landslide Predictor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==========================================
                // INTRODUCTION
                // ==========================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x11000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),

                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.smart_toy,
                            color: Color(0xFF2563EB),
                            size: 30,
                          ),

                          SizedBox(width: 10),

                          Text(
                            'Landslide Risk Predictor',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      Text(
                        'Enter environmental and field survey data to generate a demo landslide risk prediction.',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 16,
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: 12),

                      Text(
                        'Prototype Note: This version uses a simulated predictive model. Future versions can use trained machine learning models with historical rainfall, soil, terrain and landslide datasets.',
                        style: TextStyle(
                          color: Color(0xFF2563EB),
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ==========================================
                // INPUT CARD
                // ==========================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x11000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Environmental Input Data',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Input the environmental values collected from monitoring systems or field research.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),

                      const SizedBox(height: 22),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 800;

                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: 'Rainfall',
                                    hint: 'Enter rainfall',
                                    icon: Icons.water_drop,
                                    controller: _rainfallController,
                                    suffix: 'mm',
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: _buildInputField(
                                    label: 'Soil Moisture',
                                    hint: 'Enter moisture',
                                    icon: Icons.opacity,
                                    controller: _soilMoistureController,
                                    suffix: '%',
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: _buildInputField(
                                    label: 'Terrain Slope',
                                    hint: 'Enter slope',
                                    icon: Icons.terrain,
                                    controller: _slopeController,
                                    suffix: '%',
                                  ),
                                ),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              _buildInputField(
                                label: 'Rainfall',
                                hint: 'Enter rainfall',
                                icon: Icons.water_drop,
                                controller: _rainfallController,
                                suffix: 'mm',
                              ),

                              const SizedBox(height: 16),

                              _buildInputField(
                                label: 'Soil Moisture',
                                hint: 'Enter moisture',
                                icon: Icons.opacity,
                                controller: _soilMoistureController,
                                suffix: '%',
                              ),

                              const SizedBox(height: 16),

                              _buildInputField(
                                label: 'Terrain Slope',
                                hint: 'Enter slope',
                                icon: Icons.terrain,
                                controller: _slopeController,
                                suffix: '%',
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Survey Observation',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<String>(
                        value: _surveyObservation,

                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.visibility,
                            color: Color(0xFF2563EB),
                          ),

                          filled: true,

                          fillColor: const Color(0xFFF8FAFC),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        items: const [
                          DropdownMenuItem(
                            value: 'No visible instability',
                            child: Text('No visible instability'),
                          ),

                          DropdownMenuItem(
                            value: 'Minor cracks observed',
                            child: Text('Minor cracks observed'),
                          ),

                          DropdownMenuItem(
                            value: 'Soil movement observed',
                            child: Text('Soil movement observed'),
                          ),

                          DropdownMenuItem(
                            value: 'Severe instability observed',
                            child: Text('Severe instability observed'),
                          ),
                        ],

                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _surveyObservation = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 25),

                      // ======================================
                      // PREDICT BUTTON
                      // ======================================
                      SizedBox(
                        width: double.infinity,
                        height: 58,

                        child: ElevatedButton.icon(
                          onPressed: _isAnalyzing ? null : _predictRisk,

                          icon: _isAnalyzing
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Icon(Icons.smart_toy),

                          label: Text(
                            _isAnalyzing
                                ? 'Analyzing Environmental Data...'
                                : 'Predict Landslide Risk',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),

                            foregroundColor: Colors.white,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ==========================================
                // RESULT
                // ==========================================
                if (_hasResult)
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(16),

                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x11000000),

                          blurRadius: 12,

                          offset: Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Row(
                          children: [
                            Icon(Icons.satellite_alt, color: Color(0xFF2563EB)),

                            SizedBox(width: 8),

                            Text(
                              'Prediction Result',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        // ====================================
                        // RISK SCORE
                        // ====================================
                        Center(
                          child: Container(
                            width: 230,

                            padding: const EdgeInsets.symmetric(vertical: 25),

                            decoration: BoxDecoration(
                              color: _riskColor.withOpacity(0.12),

                              borderRadius: BorderRadius.circular(20),

                              border: Border.all(
                                color: _riskColor.withOpacity(0.5),

                                width: 2,
                              ),
                            ),

                            child: Column(
                              children: [
                                Text(
                                  _riskScore.toStringAsFixed(1),

                                  style: TextStyle(
                                    fontSize: 58,

                                    fontWeight: FontWeight.bold,

                                    color: _riskColor,
                                  ),
                                ),

                                const Text(
                                  'RISK SCORE / 100',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),

                                  decoration: BoxDecoration(
                                    color: _riskColor,

                                    borderRadius: BorderRadius.circular(20),
                                  ),

                                  child: Text(
                                    _riskLevel,

                                    style: const TextStyle(
                                      color: Colors.white,

                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // ====================================
                        // PROGRESS BAR
                        // ====================================
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),

                          child: LinearProgressIndicator(
                            value: _riskScore / 100,

                            minHeight: 12,

                            backgroundColor: const Color(0xFFE2E8F0),

                            color: _riskColor,
                          ),
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          'Prediction Explanation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),

                            borderRadius: BorderRadius.circular(12),
                          ),

                          child: Text(
                            _explanation,
                            style: const TextStyle(height: 1.5),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Input Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        _buildFactorRow(
                          label: 'Rainfall',
                          value: '${_rainfallController.text} mm',
                          icon: Icons.water_drop,
                        ),

                        _buildFactorRow(
                          label: 'Soil Moisture',
                          value: '${_soilMoistureController.text}%',
                          icon: Icons.opacity,
                        ),

                        _buildFactorRow(
                          label: 'Terrain Slope',
                          value: '${_slopeController.text}%',
                          icon: Icons.terrain,
                        ),

                        _buildFactorRow(
                          label: 'Survey Observation',
                          value: _surveyObservation,
                          icon: Icons.visibility,
                        ),

                        const SizedBox(height: 15),

                        // ====================================
                        // RECOMMENDATION
                        // ====================================
                        Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: _riskColor.withOpacity(0.10),

                            borderRadius: BorderRadius.circular(12),

                            border: Border.all(
                              color: _riskColor.withOpacity(0.35),
                            ),
                          ),

                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Icon(Icons.recommend, color: _riskColor),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    const Text(
                                      'Recommended Action',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      _recommendation,
                                      style: const TextStyle(height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
