/// 비교 가능한 앱 버전 (major.minor.patch)
///
///   AppVersion.parse('1.10.0') > AppVersion.parse('1.9.0')   // true (문자열 비교와 다름)
///   AppVersion.parse('1.2')       → 1.2.0 (빠진 자리는 0)
///   AppVersion.parse('1.2.3+45')  → 1.2.3 (빌드 번호는 무시)
class AppVersion implements Comparable<AppVersion> {
  final int major;
  final int minor;
  final int patch;

  const AppVersion(this.major, [this.minor = 0, this.patch = 0]);

  /// 숫자가 아닌 값이 있으면 [FormatException]
  factory AppVersion.parse(String value) {
    final core = value.trim().split('+').first.split('-').first;
    final parts = core.split('.');
    if (core.isEmpty || parts.length > 3) {
      throw FormatException('잘못된 버전 형식', value);
    }

    final numbers = parts.map((part) {
      final number = int.tryParse(part);
      if (number == null || number < 0)
        throw FormatException('잘못된 버전 형식', value);
      return number;
    }).toList();

    while (numbers.length < 3) {
      numbers.add(0);
    }
    return AppVersion(numbers[0], numbers[1], numbers[2]);
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;
  bool operator >(AppVersion other) => compareTo(other) > 0;
  bool operator <=(AppVersion other) => compareTo(other) <= 0;
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
