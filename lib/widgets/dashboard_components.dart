import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:poco_kernel_manager/utils/constants.dart';
import 'package:poco_kernel_manager/widgets/glass_widgets.dart';

class HeaderSection extends StatelessWidget {
  final bool isRooted;
  const HeaderSection({super.key, required this.isRooted});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user, color: kColorPrimary, size: 16),
                const SizedBox(width: 8),
                Text(
                  "SYSTEM STATUS",
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.5,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isRooted ? kColorPrimary : Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: isRooted ? kColorPrimary : Colors.red,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isRooted ? "Rooted (KSU Access)" : "No Root Access",
                  style: TextStyle(
                    color: isRooted ? kColorPrimary : Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            const GlassIconButton(icon: Icons.terminal),
            const SizedBox(width: 12),
            const GlassIconButton(icon: Icons.settings),
          ],
        ),
      ],
    );
  }
}

class ClusterBar extends StatelessWidget {
  final String label, freq;
  final double percent;
  final Color color;
  const ClusterBar({
    super.key,
    required this.label,
    required this.freq,
    required this.percent,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.6),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              freq,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: percent.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: child,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.5), blurRadius: 6),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SoCMonitorCard extends StatelessWidget {
  final String prime, perf, eff, chipsetName, deviceName, androidVer;
  final VoidCallback? onTap;
  const SoCMonitorCard({
    super.key,
    required this.prime,
    required this.perf,
    required this.eff,
    required this.chipsetName,
    required this.deviceName,
    required this.androidVer,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chipsetName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          "$androidVer • Tap for Details",
                          style: TextStyle(
                            fontSize: 12,
                            color: kColorPrimary.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: kColorSecondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      deviceName,
                      style: const TextStyle(
                        color: kColorSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(100, 100),
                          painter: DashedCirclePainter(color: kColorPrimary),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              prime,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: kColorPrimary,
                              ),
                            ),
                            Text(
                              "GHz",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      children: [
                        ClusterBar(
                          label: "Performance",
                          freq: "$perf GHz",
                          percent: (double.tryParse(perf) ?? 0) / 3.0,
                          color: kColorPrimary,
                        ),
                        const SizedBox(height: 12),
                        ClusterBar(
                          label: "Efficiency",
                          freq: "$eff GHz",
                          percent: (double.tryParse(eff) ?? 0) / 2.5,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GPUMonitorCard extends StatelessWidget {
  final String freq, gpuName;
  const GPUMonitorCard({super.key, required this.freq, required this.gpuName});
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kColorPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.memory,
                        color: kColorPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gpuName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Freq Monitor",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      freq,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kColorPrimary,
                      ),
                    ),
                    Text(
                      " MHz",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ThermalBatteryGrid extends StatelessWidget {
  final String temp, current, status;
  const ThermalBatteryGrid({
    super.key,
    required this.temp,
    required this.current,
    required this.status,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GaugeCard(
            title: "TEMP",
            value: "$temp°C",
            icon: Icons.thermostat,
            color: kColorPrimary,
            subText: "OPTIMAL",
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GaugeCard(
            title: "CHARGING",
            value: "${current}mA",
            icon: Icons.bolt,
            color: kColorSecondary,
            subText: status,
          ),
        ),
      ],
    );
  }
}

class GaugeCard extends StatelessWidget {
  final String title, value, subText;
  final String? unit;
  final IconData icon;
  final Color color;
  const GaugeCard({
    super.key,
    required this.title,
    required this.value,
    this.unit,
    required this.icon,
    required this.color,
    required this.subText,
  });
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subText,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileSection extends StatelessWidget {
  final String currentProfile;
  final Function(String) onProfileChanged;
  const ProfileSection({
    super.key,
    required this.currentProfile,
    required this.onProfileChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            "PERFORMANCE PROFILE",
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: ProfileItem(
                icon: Icons.bolt,
                label: "Gaming",
                isActive: currentProfile == "Gaming",
                onTap: () => onProfileChanged("Gaming"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ProfileItem(
                icon: Icons.eco,
                label: "Battery",
                isActive: currentProfile == "Battery",
                onTap: () => onProfileChanged("Battery"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ProfileItem(
                icon: Icons.restart_alt,
                label: "Default",
                isActive: currentProfile == "Default",
                onTap: () => onProfileChanged("Default"),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const ProfileItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isActive
              ? kColorPrimary.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? kColorPrimary.withOpacity(0.4)
                : Colors.transparent,
            width: isActive ? 1.5 : 0,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: kColorPrimary.withOpacity(0.15),
                    blurRadius: 8,
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(icon, color: isActive ? kColorPrimary : Colors.white60),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({super.key});
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const NavButton(icon: Icons.dashboard, isActive: true),
            const NavButton(icon: Icons.tune, isActive: false),
            Container(
              height: 48,
              width: 48,
              decoration: const BoxDecoration(
                color: kColorSecondary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kColorSecondary,
                    blurRadius: 10,
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: const Icon(Icons.restart_alt, color: Colors.black),
            ),
            const NavButton(icon: Icons.description, isActive: false),
            const NavButton(icon: Icons.person, isActive: false),
          ],
        ),
      ),
    );
  }
}

class NavButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  const NavButton({super.key, required this.icon, required this.isActive});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
      decoration: isActive
          ? BoxDecoration(
              color: kColorPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            )
          : null,
      child: Icon(
        icon,
        color: isActive ? kColorPrimary : Colors.white.withOpacity(0.4),
      ),
    );
  }
}
