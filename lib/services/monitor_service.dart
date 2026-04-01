import 'dart:async';
import 'dart:io';
import 'package:process_run/shell.dart';

class MonitorService {
  final Shell _shell = Shell();
  int _cachedCoreCount = -1;
  final Map<int, List<int>> _freqCache = {};

  Future<bool> checkRoot() async {
    try {
      await _shell.run('su -c "id"');
      return true;
    } catch (_) {
      return false;
    }
  }

  String _safeCat(String path, {String fallback = "0"}) {
    return "if [ -f $path ]; then cat $path; else echo \"$fallback\"; fi";
  }

  // --- 1. AMBIL LIST FREKUENSI (DENGAN CACHE) ---
  Future<List<int>> getFreqsForCore(int coreIndex) async {
    if (_freqCache.containsKey(coreIndex)) return _freqCache[coreIndex]!;
    try {
      final List<ProcessResult> result = await _shell.run(
        'su -c "cat /sys/devices/system/cpu/cpu$coreIndex/cpufreq/scaling_available_frequencies"',
      );
      final String raw = result.outText.trim();
      if (raw.isEmpty) return [];
      final List<int> freqs = raw
          .split(RegExp(r'\s+'))
          .map((e) => int.tryParse(e) ?? 0)
          .where((e) => e > 0)
          .toList();
      freqs.sort();
      _freqCache[coreIndex] = freqs;
      return freqs;
    } catch (_) {
      return [];
    }
  }

  // --- 2. BACA SEMUA LIMIT SEKALIGUS (SUPER BATCH) ---
  Future<Map<String, int>> getAllClusterLimits() async {
    try {
      final String cmd =
          'cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq '
          '/sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq '
          '/sys/devices/system/cpu/cpu4/cpufreq/scaling_min_freq '
          '/sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq '
          '/sys/devices/system/cpu/cpu7/cpufreq/scaling_min_freq '
          '/sys/devices/system/cpu/cpu7/cpufreq/scaling_max_freq';

      final List<ProcessResult> result = await _shell.run('su -c "$cmd"');
      final List<String> values = result.outText.trim().split(RegExp(r'\s+'));

      if (values.length < 6) return {};

      return {
        "min0": int.tryParse(values[0]) ?? 0,
        "max0": int.tryParse(values[1]) ?? 0,
        "min4": int.tryParse(values[2]) ?? 0,
        "max4": int.tryParse(values[3]) ?? 0,
        "min7": int.tryParse(values[4]) ?? 0,
        "max7": int.tryParse(values[5]) ?? 0,
      };
    } catch (_) {
      return {};
    }
  }

  // --- 3. BACA SEMUA FREQ REALTIME SEKALIGUS ---
  Future<List<String>> getAllCoreFreqs() async {
    final int c = await getCoreCount();
    try {
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < c; i++) {
        sb.write('/sys/devices/system/cpu/cpu$i/cpufreq/scaling_cur_freq ');
      }
      final List<ProcessResult> res = await _shell.run(
        'su -c "cat ${sb.toString()}"',
      );
      return res.outText.trim().split(RegExp(r'\s+'));
    } catch (_) {
      return List.filled(c, "0");
    }
  }

  // --- 4. APPLY FREQ ---
  Future<void> setClusterFreq(int coreIndex, int minFreq, int maxFreq) async {
    unawaited(
      _shell.run(
        'su -c "echo $minFreq > /sys/devices/system/cpu/cpu$coreIndex/cpufreq/scaling_min_freq && echo $maxFreq > /sys/devices/system/cpu/cpu$coreIndex/cpufreq/scaling_max_freq"',
      ),
    );
  }

  Future<String> detectCurrentProfile() async {
    try {
      final List<ProcessResult> res = await _shell.run(
        'su -c "cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"',
      );
      final String gov = res.outText.trim();
      if (gov.contains("performance")) return "Gaming";
      if (gov.contains("powersave")) return "Battery";
      return "Default";
    } catch (_) {
      return "Default";
    }
  }

  Future<bool> setCPUProfile(String mode) async {
    String gov = "walt";
    if (mode == "Gaming") {
      gov = "performance";
    } else if (mode == "Battery") {
      gov = "powersave";
    }
    try {
      final int c = await getCoreCount();
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < c; i++) {
        sb.write(
          'echo "$gov" > /sys/devices/system/cpu/cpu$i/cpufreq/scaling_governor; ',
        );
      }
      await _shell.run('su -c "$sb"');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<int> getCoreCount() async {
    if (_cachedCoreCount != -1) return _cachedCoreCount;
    try {
      final List<ProcessResult> res = await _shell.run(
        'su -c "cat /sys/devices/system/cpu/present"',
      );
      final String t = res.outText.trim();
      if (t.contains("-")) {
        _cachedCoreCount = (int.tryParse(t.split("-")[1]) ?? 7) + 1;
      } else {
        _cachedCoreCount = 8;
      }
      return _cachedCoreCount;
    } catch (_) {
      return 8;
    }
  }

  Future<Map<String, String>> getSafeDeviceInfo() async {
    try {
      final String cmd =
          'getprop ro.product.marketname; getprop ro.soc.model; getprop ro.board.platform; getprop ro.build.version.release; ${_safeCat("/sys/class/kgsl/kgsl-3d0/gpu_model", fallback: "Unknown GPU")}';
      final List<ProcessResult> res = await _shell.run('su -c "$cmd"');
      final List<String> l = res.outText.trim().split('\n');
      l.removeWhere((i) => i.isEmpty);
      String dev = l.isNotEmpty ? l[0] : "Device";
      String soc = (l.length > 1) ? l[1] : "";
      if (soc.isEmpty && l.length > 2) soc = l[2];
      return {
        "device": dev,
        "chipset": _translateSoC(soc),
        "gpu": "Adreno",
        "android": (l.length > 3 ? "Android ${l[3]}" : ""),
      };
    } catch (_) {
      return {
        "device": "Unknown",
        "chipset": "Unknown",
        "gpu": "GPU",
        "android": "",
      };
    }
  }

  Future<Map<String, String>> fetchSafeStats() async {
    try {
      final String cmd =
          '${_safeCat("/sys/devices/system/cpu/cpu7/cpufreq/scaling_cur_freq")}; ${_safeCat("/sys/devices/system/cpu/cpu4/cpufreq/scaling_cur_freq")}; ${_safeCat("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq")}; ${_safeCat("/sys/class/power_supply/battery/temp")}; ${_safeCat("/sys/class/power_supply/battery/current_now")}; ${_safeCat("/sys/class/power_supply/battery/voltage_now")}; ${_safeCat("/sys/class/power_supply/battery/status")}; ${_safeCat("/sys/class/kgsl/kgsl-3d0/gpuclk")}; ${_safeCat("/sys/kernel/gpu/gpu_freq")}';
      final List<ProcessResult> res = await _shell.run('su -c "$cmd"');
      final List<String> l = res.outText.trim().split('\n');
      if (l.length < 6) return {};
      final double prime = (double.tryParse(l[0]) ?? 0) / 1000000;
      final double perf = (double.tryParse(l[1]) ?? 0) / 1000000;
      final double eff = (double.tryParse(l[2]) ?? 0) / 1000000;
      final double temp = (double.tryParse(l[3]) ?? 0) / 10;
      final int curr = (int.tryParse(l[4]) ?? 0).abs();
      final int volt = (int.tryParse(l[5]) ?? 0);
      final double watt = (volt / 1000000) * (curr / 1000000);
      final String status = l[6].toUpperCase();
      final String lbl =
          (status.contains("CHARGING") && !status.contains("DIS"))
          ? "${watt.toStringAsFixed(1)} W"
          : "DISCHARGING";
      int gpu = 0;
      final int a = (int.tryParse(l[7]) ?? 0) ~/ 1000000;
      int m = 0;
      if (l.length > 8) m = (int.tryParse(l[8]) ?? 0) ~/ 1000;
      gpu = a > 0 ? a : m;
      return {
        "prime": prime.toStringAsFixed(1),
        "perf": perf.toStringAsFixed(1),
        "eff": eff.toStringAsFixed(1),
        "batTemp": temp.toStringAsFixed(1),
        "batCurrent": (curr ~/ 1000).toString(),
        "batStatus": lbl,
        "gpu": gpu.toString(),
      };
    } catch (_) {
      return {};
    }
  }

  String _translateSoC(String c) {
    if (c.toLowerCase().contains("sm8635")) return "Snapdragon 8s Gen 3";
    return "SoC: ${c.toUpperCase()}";
  }
}
