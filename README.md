# POCO Kernel Manager

POCO Kernel Manager is a Flutter app for monitoring device performance and applying CPU governor profiles on rooted Android devices.

## Features

- Real-time monitoring for CPU cluster frequency, GPU frequency, battery temperature, and battery current.
- Quick performance profiles: `Gaming`, `Battery`, and `Default`.
- Per-cluster CPU frequency limiter (min/max) from the CPU Manager sheet.
- Root status detection with guarded actions when root is unavailable.
- Device info detection (market name, SoC, Android version) with fallback-safe reads.

## Tech Stack

- Flutter (Dart)
- `process_run` for shell command execution
- `flutter_displaymode` for high refresh rate request
- `google_fonts` for typography

## Requirements

- Flutter SDK compatible with Dart `^3.10.1`
- Android device (rooted, with `su` access) for full functionality
- Kernel/sysfs nodes exposed for CPU and GPU tuning


## Project Structure

```text
lib/
	main.dart
	pages/
		dashboard_page.dart
	services/
		monitor_service.dart
	widgets/
		dashboard_components.dart
		cpu_manager_sheet.dart
		glass_widgets.dart
	utils/
		constants.dart
```

## Getting Started

1. Install Flutter dependencies:

	 ```bash
	 flutter pub get
	 ```

2. Run on device:

	 ```bash
	 flutter run
	 ```

3. Grant root permission (`su`) when prompted by your root manager.

## Notes

- This project is intended for personal/educational use on supported devices.
- Writing to sysfs can impact system stability, thermal behavior, and battery life.
- Use tuning features carefully and always test incrementally.

## License

No license has been declared yet.
If you plan to open-source this project publicly, consider adding a `LICENSE` file (for example MIT or Apache-2.0).

