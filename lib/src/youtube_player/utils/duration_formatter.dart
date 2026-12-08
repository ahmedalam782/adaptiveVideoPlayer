/// Formats milliseconds as MM:SS, or HH:MM:SS from one hour up.
///
/// [padHours] and [padMinutes] add the leading zero to the first number.
/// A negative length (a stream with no end) reads as zero.
String durationFormatter(
  int milliSeconds, {
  bool padHours = true,
  bool padMinutes = true,
}) {
  final duration = Duration(milliseconds: milliSeconds < 0 ? 0 : milliSeconds);
  String two(int value) => value.toString().padLeft(2, '0');
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = two(duration.inSeconds.remainder(60));

  if (hours > 0) {
    return '${padHours ? two(hours) : hours}:${two(minutes)}:$seconds';
  }
  return '${padMinutes ? two(minutes) : minutes}:$seconds';
}
