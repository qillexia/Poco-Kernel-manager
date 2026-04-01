import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:poco_kernel_manager/services/monitor_service.dart';
import 'package:poco_kernel_manager/utils/constants.dart';
import 'package:poco_kernel_manager/widgets/cpu_manager_sheet.dart';
import 'package:poco_kernel_manager/widgets/dashboard_components.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final MonitorService _monitor = MonitorService();
  Timer? _timer;
  static const String _defaultProfile = "Default";

  String batStatus = "ANALYZING...";
  String deviceName = "Scanning...";
  String chipsetName = "Detecting...";
  String gpuName = "Detecting...";
  String androidVer = "";

  String primeFreq = "0.0";
  String perfFreq = "0.0";
  String effFreq = "0.0";
  String batTemp = "0.0";
  String batCurrent = "0";
  String gpuFreq = "0";
  bool isRooted = false;
  String activeProfile = _defaultProfile;

  @override
  void initState() {
    super.initState();
    _setHighRefreshRate();
    _initDeviceData();
    _startMonitoring();
  }

  Future<void> _setHighRefreshRate() async {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (_) {}
  }

  Future<void> _applyProfile(String profileName) async {
    if (!isRooted) {
      _showRootRequiredSnackBar();
      return;
    }

    setState(() => activeProfile = profileName);
    final bool success = await _monitor.setCPUProfile(profileName);

    if (mounted) {
      final String msg = profileName == _defaultProfile
          ? "(WALT/Standard)"
          : "Mode Applied";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Applied $profileName $msg"),
          backgroundColor: success ? kColorPrimary : Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showRootRequiredSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Root access required!"),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showCpuManager(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const CpuDetailSheet(),
    );
  }

  Future<void> _initDeviceData() async {
    final bool hasRoot = await _monitor.checkRoot();
    if (mounted) setState(() => isRooted = hasRoot);

    if (hasRoot) {
      final Map<String, String> info = await _monitor.getSafeDeviceInfo();
      final String currentGovMode = await _monitor.detectCurrentProfile();
      if (mounted) {
        setState(() {
          deviceName = info['device']!;
          chipsetName = info['chipset']!;
          gpuName = info['gpu']!;
          androidVer = info['android']!;
          activeProfile = currentGovMode;
        });
      }
    } else {
      if (mounted) {
        setState(() => deviceName = "Root Needed");
      }
    }
  }

  void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!isRooted) return;

      final Map<String, String> data = await _monitor.fetchSafeStats();
      if (mounted && data.isNotEmpty) {
        setState(() {
          primeFreq = data['prime'] ?? "0.0";
          perfFreq = data['perf'] ?? "0.0";
          effFreq = data['eff'] ?? "0.0";
          batTemp = data['batTemp'] ?? "0.0";
          batCurrent = data['batCurrent'] ?? "0";
          batStatus = data['batStatus'] ?? "IDLE";
          gpuFreq = data['gpu'] ?? "0";
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: kColorBgDark,
        resizeToAvoidBottomInset: false,
        extendBody: true,
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kColorPrimary.withOpacity(0.15),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderSection(isRooted: isRooted),
                  const SizedBox(height: 24),
                  SoCMonitorCard(
                    prime: primeFreq,
                    perf: perfFreq,
                    eff: effFreq,
                    chipsetName: chipsetName,
                    deviceName: deviceName,
                    androidVer: androidVer,
                    onTap: () => _showCpuManager(context),
                  ),
                  const SizedBox(height: 20),
                  GPUMonitorCard(freq: gpuFreq, gpuName: gpuName),
                  const SizedBox(height: 20),
                  ThermalBatteryGrid(
                    temp: batTemp,
                    current: batCurrent,
                    status: batStatus,
                  ),
                  const SizedBox(height: 20),
                  ProfileSection(
                    currentProfile: activeProfile,
                    onProfileChanged: _applyProfile,
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 16,
              left: 24,
              right: 24,
              child: FloatingBottomNav(),
            ),
          ],
        ),
      ),
    );
  }
}
