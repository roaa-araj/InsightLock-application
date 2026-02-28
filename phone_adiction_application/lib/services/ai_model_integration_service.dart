import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:math';

class AIModelIntegrationService extends GetxService {
  static const String _modelPath = 'models/ai_model.tflite';
  static const String _scalerParamsPath = 'models/scaler_params.json';

  Interpreter? _interpreter;
  List<List<double>>? _clusterCenters;

  bool _modelAvailable = false;

  // Global or in your class
  Map<String, dynamic>? _scalerParams;
  List<String>? _featureNames;

  Map<String, dynamic>? get scalerParams => _scalerParams;

  @override
  void onInit() {
    super.onInit();
    _initializeModels();
  }

  Future<void> loadScalerParams() async {
    try {
      final jsonString = await rootBundle.loadString(
        _scalerParamsPath,
      );
      _scalerParams = jsonDecode(jsonString);
      _featureNames = List<String>.from(_scalerParams!['feature_names']);
      print(
        'Scaler params loaded: ${_scalerParams!['scaler_type']} with ${_featureNames!.length} features',
      );
    } catch (e) {
      print('Failed to load scaler params: $e');
    }
  }

  // New normalization function (call this instead of old _normalizeFeatures)

  Future<void> _initializeModels() async {
    try {
      _modelAvailable = await _loadTensorFlowLiteModel();

      print('AI Model Integration Service initialized');
      print('TensorFlow Lite Model available: $_modelAvailable');
    } catch (e) {
      print('Error initializing TensorFlow Lite model: $e');
      _modelAvailable = false;
    }
  }

  // Future<bool> _loadTensorFlowLiteModelOld() async {
  //   try {
  //     _interpreter = await Interpreter.fromAsset(_modelPath);
  //
  //     // Initialize predefined cluster centers for K-means with 33 features to match model expectations
  //     _clusterCenters = [
  //       _generateExpandedClusterCenter("Light User", [2.0, 15.0, 30.0, 0.1, 0.2, 0.4, 0.3, 0.1, 0.1, 0.3]),
  //       _generateExpandedClusterCenter("Moderate User", [4.0, 20.0, 35.0, 0.15, 0.25, 0.35, 0.25, 0.2, 0.15, 0.25]),
  //       _generateExpandedClusterCenter("Heavy User", [7.0, 30.0, 45.0, 0.2, 0.3, 0.3, 0.2, 0.3, 0.25, 0.15]),
  //       _generateExpandedClusterCenter("Addictive User", [10.0, 40.0, 60.0, 0.25, 0.35, 0.25, 0.15, 0.4, 0.35, 0.1]),
  //     ];
  //
  //     print('TensorFlow Lite model loaded successfully with ${_clusterCenters![0].length} features');
  //     return true;
  //   } catch (e) {
  //     print('Failed to load TensorFlow Lite model: $e');
  //     return false;
  //   }
  // }

  Future<bool> _loadTensorFlowLiteModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(_modelPath);

      // Log shapes for debugging (run once)
      final inputTensor = _interpreter?.getInputTensor(0);
      final outputTensor = _interpreter?.getOutputTensor(0);

      print('Model loaded');
      print('Input shape: ${inputTensor?.shape} | type: ${inputTensor?.type}');
      print(
        'Output shape: ${outputTensor?.shape} | type: ${outputTensor?.type}',
      );

      // Expected: input e.g. [1, 28] or [1, 33]
      // Output should be [1] or [1,1] → single int (cluster index 0-3)
      // More distinct cluster centers to reduce bias toward index 0
      _clusterCenters = [
        _generateExpandedClusterCenter(
            "Light User", [1.5, 12.0, 20.0, 0.05, 0.15, 0.6, 0.2, 0.05, 0.05, 0.4]),
        _generateExpandedClusterCenter("Moderate User",
            [4.5, 25.0, 40.0, 0.2, 0.3, 0.35, 0.15, 0.25, 0.2, 0.3]),
        _generateExpandedClusterCenter("Heavy User",
            [8.0, 35.0, 55.0, 0.25, 0.35, 0.25, 0.15, 0.4, 0.35, 0.15]),
        _generateExpandedClusterCenter("Heavy User",
            [12.0, 45.0, 75.0, 0.3, 0.4, 0.2, 0.1, 0.5, 0.4, 0.05]),
      ];

      // Print cluster centers for debugging
      for (int i = 0; i < _clusterCenters!.length; i++) {
        final center = _clusterCenters![i];
        print('Cluster $i (${["Light", "Moderate", "Heavy", "Heavy"][i]}): core features = ${center.take(10).toList()}');
      }

      return true;
    } catch (e) {
      print('Model load failed: $e');
      return false;
    }
  }

  /// Generate expanded 33-feature cluster center from 10 core features
  List<double> _generateExpandedClusterCenter(
    String userType,
    List<double> coreFeatures,
  ) {
    final expanded = <double>[];

    // Add original 10 core features
    expanded.addAll(coreFeatures);

    // Generate 23 additional features based on core features
    final screenTime = coreFeatures[0];
    final appCount = coreFeatures[1];
    final sessionLength = coreFeatures[2];
    final morningUsage = coreFeatures[3];
    final afternoonUsage = coreFeatures[4];
    final eveningUsage = coreFeatures[5];
    final nightUsage = coreFeatures[6];
    final socialMediaTime = coreFeatures[7];
    final entertainmentTime = coreFeatures[8];
    final productivityTime = coreFeatures[9];

    // Additional derived features (total 23 more = 33 total)
    expanded.addAll([
      // Usage patterns (5 features)
      screenTime / max(1, appCount),
      // avg usage per app
      sessionLength * appCount,
      // total session time
      (morningUsage + afternoonUsage) / 2,
      // day usage average
      (eveningUsage + nightUsage) / 2,
      // night usage average
      max(morningUsage, max(afternoonUsage, max(eveningUsage, nightUsage))),
      // peak usage time

      // Category ratios (6 features)
      socialMediaTime / max(0.1, screenTime),
      // social media ratio
      entertainmentTime / max(0.1, screenTime),
      // entertainment ratio
      productivityTime / max(0.1, screenTime),
      // productivity ratio
      (socialMediaTime + entertainmentTime) / max(0.1, screenTime),
      // leisure ratio
      socialMediaTime / max(0.1, entertainmentTime + socialMediaTime),
      // social vs entertainment
      productivityTime / max(0.1, socialMediaTime + entertainmentTime),
      // productive vs leisure

      // Usage intensity indicators (6 features)
      screenTime > 6 ? 1.0 : 0.0,
      // high usage flag
      appCount > 30 ? 1.0 : 0.0,
      // high app count flag
      nightUsage > 0.2 ? 1.0 : 0.0,
      // night owl flag
      morningUsage > 0.3 ? 1.0 : 0.0,
      // early bird flag
      socialMediaTime > screenTime * 0.4 ? 1.0 : 0.0,
      // social media heavy flag
      entertainmentTime > screenTime * 0.5 ? 1.0 : 0.0,
      // entertainment heavy flag

      // Variability and balance features (6 features)
      _calculateUsageVariance([
        morningUsage,
        afternoonUsage,
        eveningUsage,
        nightUsage,
      ]),
      _calculateUsageBalance([
        socialMediaTime,
        entertainmentTime,
        productivityTime,
      ]),
      sessionLength / max(1.0, screenTime / appCount),
      // session consistency
      1.0 - max(0.0, min(1.0, nightUsage)),
      // healthy timing score
      1.0 -
          max(
            0.0,
            min(
              1.0,
              (socialMediaTime + entertainmentTime) / max(0.1, screenTime),
            ),
          ),
      // productivity balance
      screenTime / 24.0,
      // screen time as fraction of day
    ]);

    return expanded;
  }

  double _calculateUsageVariance(List<double> values) {
    if (values.isEmpty) return 0.0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((v) => math.pow(v - mean, 2)).reduce((a, b) => a + b) /
        values.length;
    return math.sqrt(variance);
  }

  double _calculateUsageBalance(List<double> values) {
    if (values.isEmpty) return 0.0;
    final total = values.reduce((a, b) => a + b);
    if (total <= 0) return 1.0;
    final normalized = values.map((v) => v / total).toList();
    final entropy = normalized
        .where((v) => v > 0)
        .map((v) => v * math.log(v))
        .reduce((a, b) => a + b);
    return -entropy /
        math.log(values.length); // Normalized entropy as balance measure
  }

  /// Expand 10 core features to 33 features expected by the model
  List<double> _expandFeaturesToMatch(List<double> coreFeatures) {
    if (coreFeatures.length < 10) {
      // Pad with zeros if less than 10 features
      coreFeatures = [
        ...coreFeatures,
        ...List.filled(10 - coreFeatures.length, 0.0),
      ];
    }

    return _generateExpandedClusterCenter(
      "Unknown",
      coreFeatures.take(10).toList(),
    );
  }

  @override
  void onClose() {
    _interpreter?.close();
    super.onClose();
  }

  /// Classify user behavior using the TensorFlow Lite K-means model
  Future<String> classifyBehavior(
    List<double> features, [
    String? modelType,
  ]) async {
    print('→ classifyBehavior called | features length = ${features.length}');

    if (!_modelAvailable || _interpreter == null || _clusterCenters == null) {
      print('  → Model not available → using fallback');
      return _getFallbackClassification(features);
    }

    try {
      print('  → Attempting TensorFlow Lite classification...');
      final classification = await _runTensorFlowLiteInference(features);
      print('  ✓ Classification succeeded: "$classification"');
     // final classification2 = _performDartKMeansClassification(features);
     // print('  ✓ Dart KMeans succeeded: "$classification2"');
      return classification;
    } catch (e, stack) {
      print('  ✗ TensorFlow Lite classification failed: $e');
      print('  → Falling back to pure Dart KMeans implementation...');
      try {
        final classification = _performDartKMeansClassification(features);
        print('  ✓ Dart KMeans succeeded: "$classification"');
        return classification;
      } catch (dartError) {
        print('  ✗ Dart KMeans also failed: $dartError');
        return _getFallbackClassification(features);
      }
    }
  }

  /// Pure Dart implementation of KMeans classification
  String _performDartKMeansClassification(List<double> features) {
    if (_clusterCenters == null || _clusterCenters!.isEmpty) {
      throw Exception('No cluster centers available');
    }

    print('  → Dart KMeans: Input features (${features.length}): ${features}');

    // Expand features to match model expectations (10 → 33 features)
   final expandedFeatures = _expandFeaturesToMatch(features);
    print(
      '  → Dart KMeans: Expanded ${features.length} → ${expandedFeatures.length} features',
    );
   //  print('    Core expanded features: ${expandedFeatures.take(10).toList()}');

    // Normalize features
    final normalizedFeatures = _normalizeFeaturesOld(features);
    print('    Normalized core features: ${normalizedFeatures.take(10).toList()}');

    // Find closest cluster center
    // final addictiveUserSample = <double>[
    //   18500.0,                   // total_app_interactions (extremely high)
    //   100.0,                     // unique_apps
    //   280.0,                    // phone_unlocks (compulsive checking)
    //   2.4,                      // avg_lock_duration (short checks)
    //   45.0,                     // morning_unlocks
    //   70.0,                     // afternoon_unlocks
    //   90.0,                     // evening_unlocks
    //   75.0,                     // night_unlocks (very high night usage)
    //   4.0,                      // long_lock_periods
    //   0.6,                      // physical_activity_duration (low activity)
    //   0.4,                      // walking_duration
    //   0.02,                     // running_duration
    //   0.18,                     // stationary_duration
    //   1.4,                      // activity_diversity
    //   23.0,                     // most_active_hour (late night)
    //   60.0,                     // walking_count
    //   4.0,                      // running_count
    //   90.0,                     // stationary_count
    //   125800.0,                 // total_app_interactions_unique_apps_interaction
    //   27.206,                   // total_app_interactions_unique_apps_ratio
    //   53200.0,                  // phone_unlocks_estimated_screen_time_interaction
    //   168.0,                    // physical_activity_duration_estimated_screen_time_interaction
    //   0.032,                    // physical_activity_duration_estimated_screen_time_ratio
    //   0.008,                    // walking_duration_running_duration_interaction
    //   20.0,                     // walking_duration_running_duration_ratio
    //   7.523,                    // total_app_interactions_log
    //   0.8755,                   // avg_lock_duration_log
    //   3.8067,                   // morning_unlocks_log
    //   -0.5108,                  // physical_activity_duration_log
    //   -0.9163,                  // walking_duration_log
    //   -3.9120,                  // running_duration_log
    //   -1.715,                   // stationary_duration_log
    //   3.1355,                   // most_active_hour_log
    //   4.0943,                   // walking_count_log
    //   1.3863,                   // running_count_log
    //   4.4998,                   // stationary_count_log
    //   3422500.0,                // total_app_interactions_squared
    //   43.0116,                  // total_app_interactions_sqrt
    //   78400.0,                  // phone_unlocks_squared
    //   16.7332,                  // phone_unlocks_sqrt
    //   0.36,                     // physical_activity_duration_squared
    //   0.7746,                   // physical_activity_duration_sqrt
    // ];
    final clusterIndex = _findClosestCluster(expandedFeatures);

    // Calculate a simple confidence based on distance
    final distances = _clusterCenters!
        .map(
          (center) => _calculateEuclideanDistance(normalizedFeatures, center),
        )
        .toList();

    final minDistance = distances[clusterIndex];
    final maxDistance = distances.reduce(math.max);
    final confidence = maxDistance > minDistance
        ? 1.0 - (minDistance / maxDistance)
        : 0.5;

    final classification = _mapClusterToClassification(clusterIndex);
    print(
      '  → Dart KMeans → cluster $clusterIndex → $classification (conf: ${confidence.toStringAsFixed(2)})',
    );

    return classification;
  }

  // Future<String> _runTensorFlowLiteInferenceOld(List<double> features) async {
  //   print('  → Running TensorFlow Lite inference');
  //   print('  → Original features (${features.length}): $features');
  //
  //   try {
  //     // Expand features to match model expectations (10 → 33 features)
  //     final expandedFeatures = _expandFeaturesToMatch(features);
  //     print('  → Expanded features (${expandedFeatures.length}): $expandedFeatures');
  //
  //     // Normalize features (simple min-max normalization)
  //     final normalizedFeatures = _normalizeFeatures(expandedFeatures);
  //     print('  → Normalized features: ${normalizedFeatures.take(10).toList()}... (showing first 10)');
  //
  //     // Get model input/output tensor info
  //     final inputTensors = _interpreter!.getInputTensors();
  //     final outputTensors = _interpreter!.getOutputTensors();
  //
  //     print('  → Input tensor info: ${inputTensors.map((t) => 'shape: ${t.shape}, type: ${t.type}')}');
  //     print('  → Output tensor info: ${outputTensors.map((t) => 'shape: ${t.shape}, type: ${t.type}')}');
  //
  //     // Prepare input tensor with correct shape based on model requirements
  //     final inputShape = inputTensors[0].shape;
  //     final outputShape = outputTensors[0].shape;
  //
  //     // Ensure features match expected input size
  //     final expectedFeatureCount = inputShape.last;
  //     if (normalizedFeatures.length != expectedFeatureCount) {
  //       throw Exception('Feature count mismatch: got ${normalizedFeatures.length}, expected $expectedFeatureCount');
  //     }
  //
  //     // Create input tensor with correct shape [1, feature_count]
  //     final input = [normalizedFeatures];
  //
  //     // Create output tensor with correct shape
  //     final outputData = List.generate(
  //       outputShape.reduce((a, b) => a * b),
  //       (_) => 0.0,
  //     ).reshape(outputShape);
  //
  //     print('  → Input shape: ${input.length}x${normalizedFeatures.length}');
  //     print('  → Output shape: $outputShape');
  //
  //     // Run inference
  //     _interpreter!.run(input, outputData);
  //
  //     // Extract predictions from output
  //     final predictions = _flattenOutput(outputData);
  //     print('  → Raw predictions: $predictions');
  //
  //     // Find the cluster with minimum distance (or maximum probability)
  //     final clusterIndex = _findClosestCluster(normalizedFeatures);
  //
  //     // Map cluster to classification
  //     final classification = _mapClusterToClassification(clusterIndex);
  //     final confidence = _calculateConfidence(predictions, clusterIndex);
  //
  //     print('  → Success → cluster $clusterIndex → $classification (conf: ${confidence.toStringAsFixed(2)})');
  //     return classification;
  //
  //   } catch (e) {
  //     throw Exception('TensorFlow Lite inference failed: $e');
  //   }
  // }

  Future<String> _runTensorFlowLiteInference(List<double> rawFeatures) async {
    // 1. Expand features (your existing logic)
    final expanded = _expandFeaturesToMatch(rawFeatures);

    // 2. Normalize using saved params (replaces old _normalizeFeatures)
    final normalized = await _normalizeFeatures(expanded);

    // 3. Run model (rest same as previous recommendation)
    final input = [normalized];
    var outputBuffer = [0]; // assuming output shape [1] → int index
    // final addictiveUserSample = <double>[
    //   1850.0,                   // total_app_interactions (extremely high)
    //   68.0,                     // unique_apps
    //   280.0,                    // phone_unlocks (compulsive checking)
    //   2.4,                      // avg_lock_duration (short checks)
    //   45.0,                     // morning_unlocks
    //   70.0,                     // afternoon_unlocks
    //   90.0,                     // evening_unlocks
    //   75.0,                     // night_unlocks (very high night usage)
    //   4.0,                      // long_lock_periods
    //   0.6,                      // physical_activity_duration (low activity)
    //   0.4,                      // walking_duration
    //   0.02,                     // running_duration
    //   0.18,                     // stationary_duration
    //   1.4,                      // activity_diversity
    //   23.0,                     // most_active_hour (late night)
    //   60.0,                     // walking_count
    //   4.0,                      // running_count
    //   90.0,                     // stationary_count
    //   125800.0,                 // total_app_interactions_unique_apps_interaction
    //   27.206,                   // total_app_interactions_unique_apps_ratio
    //   53200.0,                  // phone_unlocks_estimated_screen_time_interaction
    //   168.0,                    // physical_activity_duration_estimated_screen_time_interaction
    //   0.032,                    // physical_activity_duration_estimated_screen_time_ratio
    //   0.008,                    // walking_duration_running_duration_interaction
    //   20.0,                     // walking_duration_running_duration_ratio
    //   7.523,                    // total_app_interactions_log
    //   0.8755,                   // avg_lock_duration_log
    //   3.8067,                   // morning_unlocks_log
    //   -0.5108,                  // physical_activity_duration_log
    //   -0.9163,                  // walking_duration_log
    //   -3.9120,                  // running_duration_log
    //   -1.715,                   // stationary_duration_log
    //   3.1355,                   // most_active_hour_log
    //   4.0943,                   // walking_count_log
    //   1.3863,                   // running_count_log
    //   4.4998,                   // stationary_count_log
    //   3422500.0,                // total_app_interactions_squared
    //   43.0116,                  // total_app_interactions_sqrt
    //   78400.0,                  // phone_unlocks_squared
    //   16.7332,                  // phone_unlocks_sqrt
    //   0.36,                     // physical_activity_duration_squared
    //   0.7746,                   // physical_activity_duration_sqrt
    // ];
    _interpreter?.run(input, outputBuffer);

    final rawOutput = outputBuffer[0] as num;
    var clusterIndex = rawOutput.round().toInt();

    // Validate cluster index is in valid range
    if (clusterIndex < 0 || clusterIndex >= 4) {
      print('TFLite invalid output: $rawOutput → clamping to valid range');
      clusterIndex = clusterIndex.clamp(0, 3);
    }

    // If TensorFlow always returns 0, fall back to Dart K-means
    if (clusterIndex == 0 && rawOutput < 0.1) {
      print('TFLite suspicious output (${rawOutput}) → using Dart fallback');
      throw Exception('TFLite output appears invalid');
    }

    print('TFLite success → cluster $clusterIndex (raw: ${rawOutput})');
    return _mapClusterToClassification(clusterIndex);
  }

  /// Flatten TensorFlow Lite output of arbitrary nesting into a 1D list
  List<double> _flattenOutput(dynamic output) {
    if (output is List) {
      return output.expand((element) => _flattenOutput(element)).toList();
    } else if (output is num) {
      return [output.toDouble()];
    } else {
      return [];
    }
  }

  Future<List<double>> _normalizeFeatures(List<double> inputValues) async {
    if (_scalerParams == null) {
      await loadScalerParams();
      if (_scalerParams == null) {
        throw Exception('Scaler parameters not loaded');
      }
    }

    final scalerType = _scalerParams!['scaler_type'] as String;
    final nExpected = _scalerParams!['n_features'] as int;

    // Basic check
    if (inputValues.length != nExpected) {
      throw Exception(
        'Input has ${inputValues.length} values, but model expects $nExpected',
      );
    }

    List<double> normalized = [];

    if (scalerType == 'robust' || scalerType == 'standard') {
      final centers = List<double>.from(
        _scalerParams![scalerType == 'robust' ? 'medians' : 'mean'],
      );
      final scales = List<double>.from(
        _scalerParams![scalerType == 'robust' ? 'iqrs' : 'std'],
      );

      for (int i = 0; i < inputValues.length; i++) {
        final value = (inputValues[i] - centers[i]) / (scales[i] + 1e-8);
        normalized.add(value.clamp(-5.0, 5.0)); // prevent extreme outliers
      }
    } else if (scalerType == 'minmax') {
      final minVals = List<double>.from(_scalerParams!['data_min']);
      final maxVals = List<double>.from(_scalerParams!['data_max']);

      for (int i = 0; i < inputValues.length; i++) {
        final range = maxVals[i] - minVals[i];
        final value = range > 0 ? (inputValues[i] - minVals[i]) / range : 0.0;
        normalized.add(value.clamp(0.0, 1.0));
      }
    } else {
      throw Exception('Unsupported scaler type: $scalerType');
    }

    return normalized;
  }

  List<double> _normalizeFeaturesOld(List<double> features) {
    // Improved normalization ranges with better distribution
    final ranges = [
      // Original 10 core features - adjusted ranges to reduce bias
      [0.0, 18.0],    // 0: Screen Time (hours) - increased max
      [5.0, 60.0],    // 1: App Count - increased max
      [10.0, 150.0],  // 2: Session Length (minutes) - increased max
      [0.0, 1.0],     // 3: Morning Usage
      [0.0, 1.0],     // 4: Afternoon Usage
      [0.0, 1.0],     // 5: Evening Usage
      [0.0, 1.0],     // 6: Night Usage
      [0.0, 1.0],     // 7: Social Media Time
      [0.0, 1.0],     // 8: Entertainment Time
      [0.0, 1.0],     // 9: Productivity Time

      // Additional 23 derived features
      [0.0, 6.0],     // 10: Avg usage per app - increased
      [0.0, 2000.0],  // 11: Total session time - increased
      [0.0, 1.0],     // 12: Day usage average
      [0.0, 1.0],     // 13: Night usage average
      [0.0, 1.0],     // 14: Peak usage time

      [0.0, 1.0],     // 15: Social media ratio
      [0.0, 1.0],     // 16: Entertainment ratio
      [0.0, 1.0],     // 17: Productivity ratio
      [0.0, 1.0],     // 18: Leisure ratio
      [0.0, 1.0],     // 19: Social vs entertainment
      [0.0, 1.0],     // 20: Productive vs leisure

      [0.0, 1.0],     // 21: High usage flag
      [0.0, 1.0],     // 22: High app count flag
      [0.0, 1.0],     // 23: Night owl flag
      [0.0, 1.0],     // 24: Early bird flag
      [0.0, 1.0],     // 25: Social media heavy flag
      [0.0, 1.0],     // 26: Entertainment heavy flag

      [0.0, 1.0],     // 27: Usage variance
      [0.0, 1.0],     // 28: Usage balance
      [0.0, 6.0],     // 29: Session consistency - increased
      [0.0, 1.0],     // 30: Healthy timing score
      [0.0, 1.0],     // 31: Productivity balance
      [0.0, 1.0],     // 32: Screen time fraction of day
    ];

    final normalized = <double>[];
    print('  → Normalizing ${features.length} features...');

    for (int i = 0; i < features.length; i++) {
      if (i < ranges.length) {
        final min = ranges[i][0];
        final max = ranges[i][1];
        final range = max - min;

        // Avoid division by zero and use more robust normalization
        final normalizedValue = range > 0
            ? ((features[i] - min) / range).clamp(0.0, 1.0)
            : 0.5; // Default to middle value for zero range

        normalized.add(normalizedValue);

        // Debug first few features
        if (i < 5) {
          print('    Feature $i: ${features[i]} → ${normalizedValue.toStringAsFixed(3)} (range: $min-$max)');
        }
      } else {
        // For any additional features beyond our defined ranges, use simple 0-1 normalization
        normalized.add(features[i].clamp(0.0, 1.0));
      }
    }

    // Ensure we always return exactly the expected number of features
    while (normalized.length < features.length) {
      normalized.add(0.0);
    }

    print('  → Normalization complete: avg = ${normalized.fold(0.0, (a, b) => a + b) / normalized.length}');
    return normalized;
  }

  int _findClosestCluster(List<double> features) {
    double minDistance = double.infinity;
    int closestCluster = 0;

    print('  → Finding closest cluster for features: ${features.take(5).toList()}...');

    final distances = <double>[];
    for (int i = 0; i < _clusterCenters!.length; i++) {
      final distance = _calculateEuclideanDistance(
        features,
        _clusterCenters![i],
      );
      distances.add(distance);
      print('    Distance to cluster $i: ${distance.toStringAsFixed(4)}');

      if (distance < minDistance) {
        minDistance = distance;
        closestCluster = i;
      }
    }

    print('  → Selected cluster: $closestCluster (min distance: ${minDistance.toStringAsFixed(4)})');

    // Add bias correction: if distances are very close, prefer non-zero clusters
    final sortedDistances = [...distances]..sort();
    final minDist = sortedDistances[0];
    final secondMinDist = sortedDistances.length > 1 ? sortedDistances[1] : double.infinity;

    // If the difference between min and second min is < 10%, and min is cluster 0, choose second min
    if (closestCluster == 0 && secondMinDist < double.infinity) {
      final diff = (secondMinDist - minDist) / minDist;
      if (diff < 0.15) { // 15% tolerance
        final secondClosestIndex = distances.indexOf(secondMinDist);
        print('  → Bias correction: switching from cluster 0 to cluster $secondClosestIndex (diff: ${(diff * 100).toStringAsFixed(1)}%)');
        return secondClosestIndex;
      }
    }

    return closestCluster;
  }

  double _calculateEuclideanDistance(List<double> point1, List<double> point2) {
    double sum = 0.0;
    final length = math.min(point1.length, point2.length);

    for (int i = 0; i < length; i++) {
      final diff = point1[i] - point2[i];
      sum += diff * diff;
    }

    return math.sqrt(sum);
  }

  String _mapClusterToClassification(int clusterIndex) {
    switch (clusterIndex) {
      case 0:
        return "Light User";
      case 1:
        return "Moderate User";
      case 2:
        return "Heavy User";
      case 3:
        return "Heavy User";
      default:
        return "Moderate User";
    }
  }

  double _calculateConfidence(List<double> predictions, int selectedCluster) {
    if (predictions.isEmpty ||
        selectedCluster < 0 ||
        selectedCluster >= predictions.length) {
      return 0.5; // Default confidence for fallback cases
    }

    final maxPrediction = predictions.reduce(math.max);
    final minPrediction = predictions.reduce(math.min);

    if (maxPrediction == minPrediction) return 0.5;

    return (predictions[selectedCluster] - minPrediction) /
        (maxPrediction - minPrediction);
  }

  String _getFallbackClassification(List<double> features) {
    if (features.isEmpty) return "Moderate User";

    final screenTime = features.isNotEmpty ? features[0] : 0.0;
    final appCount = features.length > 1 ? features[1] : 0.0;
    final sessionLength = features.length > 2 ? features[2] : 0.0;

    // Simple rule-based classification
    if (screenTime < 3.0 && appCount < 20) {
      return "Light User";
    } else if (screenTime < 6.0 && appCount < 30) {
      return "Moderate User";
    } else if (screenTime < 10.0) {
      return "Heavy User";
    } else {
      return "Heavy User";
    }
  }

  /// Get feature importance scores from the model
  Future<Map<String, double>> getFeatureImportance() async {
    if (!_modelAvailable || _clusterCenters == null) {
      return _getDefaultFeatureImportance();
    }

    try {
      // Calculate variance across cluster centers for each feature
      final featureCount = _clusterCenters![0].length;
      final importance = List<double>.filled(featureCount, 0.0);

      for (int featureIdx = 0; featureIdx < featureCount; featureIdx++) {
        final featureValues = _clusterCenters!
            .map((center) => center[featureIdx])
            .toList();
        final mean =
            featureValues.reduce((a, b) => a + b) / featureValues.length;

        // Calculate variance
        final variance =
            featureValues
                .map((value) => math.pow(value - mean, 2))
                .reduce((a, b) => a + b) /
            featureValues.length;

        importance[featureIdx] = variance;
      }

      // Normalize importance scores
      final totalImportance = importance.reduce((a, b) => a + b);
      if (totalImportance > 0) {
        for (int i = 0; i < importance.length; i++) {
          importance[i] /= totalImportance;
        }
      }

      final featureNames = [
        "Screen Time",
        "App Count",
        "Session Length",
        "Morning Usage",
        "Afternoon Usage",
        "Evening Usage",
        "Night Usage",
        "Social Media",
        "Entertainment",
        "Productivity",
      ];

      final importanceMap = <String, double>{};
      for (
        int i = 0;
        i < math.min(featureNames.length, importance.length);
        i++
      ) {
        importanceMap[featureNames[i]] = importance[i];
      }

      return importanceMap;
    } catch (e) {
      print('Error calculating feature importance: $e');
      return _getDefaultFeatureImportance();
    }
  }

  Map<String, double> _getDefaultFeatureImportance() {
    return {
      "Screen Time": 0.25,
      "App Count": 0.15,
      "Session Length": 0.15,
      "Morning Usage": 0.08,
      "Afternoon Usage": 0.08,
      "Evening Usage": 0.08,
      "Night Usage": 0.08,
      "Social Media": 0.05,
      "Entertainment": 0.04,
      "Productivity": 0.04,
    };
  }

  /// Predict risk score for given features
  Future<double> predictRiskScore(List<double> features) async {
    try {
      final classification = await classifyBehavior(features);

      // Map classification to risk score
      switch (classification) {
        case "Light User":
        case "Minimal User":
          return 20.0 + (features[0] * 5); // Base 20 + screen time factor
        case "Moderate User":
          return 40.0 + (features[0] * 8);
        case "Heavy User":
          return 85.0 + (features[0] * 5);
        // case "Heavy User":
        //   return 85.0 + (features[0] * 2);
        default:
          return 50.0; // Default moderate risk
      }
    } catch (e) {
      print('Error predicting risk score: $e');
      return 50.0;
    }
  }

  /// Test model availability and performance
  Future<Map<String, dynamic>> testModel() async {
    final testFeatures = [
      6.5,
      25.0,
      45.0,
      0.2,
      0.3,
      0.3,
      0.2,
      0.25,
      0.20,
      0.15,
    ];

    final result = <String, dynamic>{
      'available': _modelAvailable,
      'model_path': _modelPath,
      'model_type': 'TensorFlow Lite',
      'interpreter_loaded': _interpreter != null,
      'cluster_centers_available': _clusterCenters != null,
      'cluster_centers_count': _clusterCenters?.length ?? 0,
    };

    if (_interpreter != null) {
      try {
        // Add tensor shape information
        final inputTensors = _interpreter!.getInputTensors();
        final outputTensors = _interpreter!.getOutputTensors();

        result['input_tensors'] = inputTensors
            .map((t) => {'shape': t.shape, 'type': t.type.toString()})
            .toList();

        result['output_tensors'] = outputTensors
            .map((t) => {'shape': t.shape, 'type': t.type.toString()})
            .toList();
      } catch (e) {
        result['tensor_info_error'] = e.toString();
      }
    }

    try {
      // Test TensorFlow Lite inference
      final startTime = DateTime.now();
      final classification = await classifyBehavior(testFeatures);
      final endTime = DateTime.now();
      final processingTime = endTime.difference(startTime).inMilliseconds;

      result.addAll({
        'test_classification': classification,
        'processing_time_ms': processingTime,
        'test_successful': true,
      });

      // Test Dart KMeans fallback
      try {
        final dartClassification = _performDartKMeansClassification(
          testFeatures,
        );
        result['dart_kmeans_classification'] = dartClassification;
        result['dart_kmeans_available'] = true;
      } catch (e) {
        result['dart_kmeans_error'] = e.toString();
        result['dart_kmeans_available'] = false;
      }
    } catch (e) {
      result.addAll({'test_successful': false, 'error': e.toString()});
    }

    return result;
  }

  /// Get model information
  Map<String, dynamic> getModelInfo() {
    return {
      'model_type': 'TensorFlow Lite K-Means Clustering',
      'model_path': _modelPath,
      'available': _modelAvailable,
      'interpreter_loaded': _interpreter != null,
      'cluster_count': _clusterCenters?.length ?? 0,
      'supported_features': [
        'Screen Time (hours)',
        'App Count',
        'Session Length (minutes)',
        'Time Distribution (4 periods)',
        'Category Usage (3 categories)',
      ],
      'output_classes': [
        'Light User',
        'Moderate User',
        'Heavy User',
        'Heavy User',
      ],
    };
  }

  /// Batch classify multiple feature sets
  Future<List<String>> batchClassify(List<List<double>> featureSets) async {
    final results = <String>[];

    for (final features in featureSets) {
      try {
        final classification = await classifyBehavior(features);
        results.add(classification);
      } catch (e) {
        results.add('Error');
      }
    }

    return results;
  }

  /// Check if model needs retraining based on new data patterns
  bool needsRetraining(List<List<double>> recentFeatures) {
    // Simple heuristic - in production would be more sophisticated
    if (recentFeatures.length < 10) return false;

    // Check for significant distribution changes
    final avgScreenTime =
        recentFeatures
            .map((f) => f.isNotEmpty ? f[0] : 0.0)
            .reduce((a, b) => a + b) /
        recentFeatures.length;

    // If average screen time changes significantly, suggest retraining
    return avgScreenTime > 12.0 || avgScreenTime < 1.0;
  }
}
