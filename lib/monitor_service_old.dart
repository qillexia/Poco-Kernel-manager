import 'dart:async';
import 'package:process_run/shell.dart';

class MonitorService {
  final Shell _shell = Shell();

  // Cek apakah user punya akses Root (KSU)
  Future<bool> checkRoot() async {
    try {
      await _shell.run('su -c "id"');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Fungsi sakti untuk membaca file sistem via Root
  Future<String> _readSysFile(String path) async {
    try {
      // Menggunakan 'cat' untuk membaca isi file
      var result = await _shell.run('su -c "cat $path"');
      return result.outText.trim();
    } catch (e) {
      return "0";
    }
  }

  // --- 1. MONITOR CPU (Snapdragon 8s Gen 3: 1+4+3 Cores) ---
  // Kita ambil sample 1 core dari tiap cluster saja biar ringan
  Future<Map<String, String>> getCpuFreqs() async {
    // Prime Core (cpu7), Perf Core (cpu4), Eff Core (cpu0)
    String prime = await _readSysFile(
      '/sys/devices/system/cpu/cpu7/cpufreq/scaling_cur_freq',
    );
    String perf = await _readSysFile(
      '/sys/devices/system/cpu/cpu4/cpufreq/scaling_cur_freq',
    );
    String eff = await _readSysFile(
      '/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq',
    );

    // Convert kHz ke GHz (bagi 1000000) dan ambil 1 desimal
    double pVal = (double.tryParse(prime) ?? 0) / 1000000;
    double pfVal = (double.tryParse(perf) ?? 0) / 1000000;
    double eVal = (double.tryParse(eff) ?? 0) / 1000000;

    return {
      "prime": pVal.toStringAsFixed(1),
      "perf": pfVal.toStringAsFixed(1),
      "eff": eVal.toStringAsFixed(1),
    };
  }

  // --- 2. MONITOR BATERAI ---
  Future<Map<String, String>> getBatteryStatus() async {
    // Path standar Android untuk baterai
    String tempRaw = await _readSysFile('/sys/class/power_supply/battery/temp');
    String currentRaw = await _readSysFile(
      '/sys/class/power_supply/battery/current_now',
    );

    // Temp biasanya dikali 10 (340 = 34.0C). Current dalam uA (mikro ampere)
    double temp = (double.tryParse(tempRaw) ?? 0) / 10;
    int current = (int.tryParse(currentRaw) ?? 0) ~/ 1000; // ubah ke mA

    // Di Xiaomi, kalau charging nilainya negatif, discharging positif (atau sebaliknya).
    // Kita absolutkan saja biar angkanya bagus.
    return {
      "temp": temp.toStringAsFixed(1),
      "current": current.abs().toString(),
    };
  }

  // --- 3. MONITOR GPU (Adreno) ---
  Future<String> getGpuFreq() async {
    // Path umum Snapdragon Adreno
    String freq = await _readSysFile('/sys/class/kgsl/kgsl-3d0/gpuclk');
    // Hasilnya biasanya Hz, kita ubah ke MHz
    int val = (int.tryParse(freq) ?? 0) ~/ 1000000;
    return val.toString();
  }
}
