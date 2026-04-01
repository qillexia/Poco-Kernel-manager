import 'dart:async';
import 'package:flutter/material.dart';
import 'package:poco_kernel_manager/services/monitor_service.dart';
import 'package:poco_kernel_manager/utils/constants.dart';

class CpuDetailSheet extends StatefulWidget {
  const CpuDetailSheet({super.key});
  @override
  State<CpuDetailSheet> createState() => _CpuDetailSheetState();
}

class _CpuDetailSheetState extends State<CpuDetailSheet> {
  final MonitorService _monitor = MonitorService();
  Timer? _refreshTimer;
  List<String> coreFreqs = [];

  // Data Slider
  List<int> littleFreqs = [];
  RangeValues littleRange = const RangeValues(0, 0);
  List<int> bigFreqs = [];
  RangeValues bigRange = const RangeValues(0, 0);
  List<int> primeFreqs = [];
  RangeValues primeRange = const RangeValues(0, 0);

  bool isFreqLoaded = false;
  bool isAnimating = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => isAnimating = false);
        _loadClusterData();
        _startLiveMonitoring();
      }
    });
  }

  Future<void> _loadClusterData() async {
    final List<Object> futures = await Future.wait([
      _monitor.getFreqsForCore(0),
      _monitor.getFreqsForCore(4),
      _monitor.getFreqsForCore(7),
      _monitor.getAllClusterLimits(),
    ]);

    final List<int> lF = futures[0] as List<int>;
    final List<int> bF = futures[1] as List<int>;
    final List<int> pF = futures[2] as List<int>;
    final Map<String, int> limits = futures[3] as Map<String, int>;

    if (mounted && limits.isNotEmpty) {
      setState(() {
        littleFreqs = lF;
        littleRange = _findRange(lF, [limits["min0"]!, limits["max0"]!]);

        bigFreqs = bF;
        bigRange = _findRange(bF, [limits["min4"]!, limits["max4"]!]);

        primeFreqs = pF;
        primeRange = _findRange(pF, [limits["min7"]!, limits["max7"]!]);

        isFreqLoaded = true;
      });
    }
  }

  RangeValues _findRange(List<int> freqs, List<int> current) {
    if (freqs.isEmpty) return const RangeValues(0, 0);
    int minIdx = 0, maxIdx = freqs.length - 1;
    for (int i = 0; i < freqs.length; i++) {
      if (freqs[i] <= current[0]) minIdx = i;
      if (freqs[i] <= current[1]) maxIdx = i;
    }
    return RangeValues(minIdx.toDouble(), maxIdx.toDouble());
  }

  void _resetToDefault() {
    if (!isFreqLoaded) return;

    final RangeValues littleDefault = RangeValues(
      0,
      (littleFreqs.length - 1).toDouble(),
    );
    final RangeValues bigDefault = RangeValues(
      0,
      (bigFreqs.length - 1).toDouble(),
    );
    final RangeValues primeDefault = RangeValues(
      0,
      (primeFreqs.length - 1).toDouble(),
    );

    _applyClusterFreq(0, littleFreqs, littleDefault);
    _applyClusterFreq(4, bigFreqs, bigDefault);
    _applyClusterFreq(7, primeFreqs, primeDefault);

    setState(() {
      littleRange = littleDefault;
      bigRange = bigDefault;
      primeRange = primeDefault;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("All Frequencies Reset!"),
        backgroundColor: kColorPrimary,
      ),
    );
  }

  void _applyClusterFreq(int coreRep, List<int> freqs, RangeValues val) {
    final int min = freqs[val.start.round()];
    final int max = freqs[val.end.round()];
    _monitor.setClusterFreq(coreRep, min, max);
  }

  void _startLiveMonitoring() {
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 1500), (
      _,
    ) async {
      final List<String> freqs = await _monitor.getAllCoreFreqs();
      if (mounted) setState(() => coreFreqs = freqs);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  String _fmtFreq(int khz) => khz >= 1000000
      ? "${(khz / 1000000).toStringAsFixed(2)} GHz"
      : "${(khz / 1000).toStringAsFixed(0)} MHz";

  Widget _buildClusterSlider(
    String title,
    List<int> freqs,
    RangeValues currentRange,
    Function(RangeValues) onChange,
  ) {
    if (freqs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: kColorPrimary,
              ),
            ),
            Text(
              "${_fmtFreq(freqs[currentRange.start.round()])} - ${_fmtFreq(freqs[currentRange.end.round()])}",
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        RangeSlider(
          values: currentRange,
          min: 0,
          max: (freqs.length - 1).toDouble(),
          divisions: freqs.length - 1,
          onChanged: (val) => onChange(val),
          onChangeEnd: (val) {
            if (title.contains("Little")) _applyClusterFreq(0, freqs, val);
            if (title.contains("Big")) _applyClusterFreq(4, freqs, val);
            if (title.contains("Prime")) _applyClusterFreq(7, freqs, val);
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 700,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A).withOpacity(0.95),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        border: Border(
          top: BorderSide(color: kColorPrimary.withOpacity(0.3), width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.developer_board, color: kColorPrimary),
                    SizedBox(width: 10),
                    Text(
                      "CPU MANAGER",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _resetToDefault,
                      icon: const Icon(
                        Icons.restart_alt,
                        color: kColorSecondary,
                      ),
                      tooltip: "Reset Frequencies",
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            // Logic Loading: Jika isAnimating (lagi buka) atau Data belum siap -> Tampilkan Spinner
            child: (isAnimating || !isFreqLoaded)
                ? const Center(
                    child: CircularProgressIndicator(color: kColorPrimary),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      // SLIDERS
                      const Text(
                        "FREQUENCY LIMITER",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _buildClusterSlider(
                              "Little Cluster (Efficiency)",
                              littleFreqs,
                              littleRange,
                              (val) => setState(() => littleRange = val),
                            ),
                            _buildClusterSlider(
                              "Big Cluster (Performance)",
                              bigFreqs,
                              bigRange,
                              (val) => setState(() => bigRange = val),
                            ),
                            _buildClusterSlider(
                              "Prime Cluster (Extreme)",
                              primeFreqs,
                              primeRange,
                              (val) => setState(() => primeRange = val),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Adjust Min & Max frequencies per cluster.",
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white30,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // CORE LIST
                      const Text(
                        "REALTIME CORES",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (coreFreqs.isEmpty)
                        const SizedBox(
                          height: 50,
                          child: Center(child: Text("Waiting for monitor...")),
                        )
                      else
                        ...List.generate(coreFreqs.length, (index) {
                          final String rawFreq = coreFreqs[index];
                          final double freqGhz =
                              ((double.tryParse(rawFreq) ?? 0) / 1000) / 1000;
                          final double progress = (freqGhz / 3.5).clamp(
                            0.0,
                            1.0,
                          );
                          Color barColor = freqGhz > 2.5
                              ? Colors.redAccent
                              : (freqGhz > 1.8
                                    ? kColorPrimary
                                    : Colors.white54);
                          if (freqGhz == 0)
                            barColor = Colors.grey.withOpacity(0.2);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 50,
                                  child: Text(
                                    "CPU $index",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: Colors.white10,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: progress,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 400,
                                        ),
                                        curve: Curves.fastOutSlowIn,
                                        builder: (context, val, child) =>
                                            FractionallySizedBox(
                                              alignment: Alignment.centerLeft,
                                              widthFactor: val,
                                              child: Container(
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: barColor,
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 60,
                                  child: Text(
                                    freqGhz == 0
                                        ? "OFF"
                                        : "${freqGhz.toStringAsFixed(2)}",
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      const SizedBox(height: 40),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
