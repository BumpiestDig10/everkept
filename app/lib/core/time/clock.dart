/// A source of the current time, so tests can fix it.
abstract interface class Clock {
  /// The current moment.
  DateTime now();
}

/// The real device clock. The only place in `lib/` that reads the device time.
class SystemClock implements Clock {
  /// Creates the real clock.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock for tests whose time is set by hand.
class FakeClock implements Clock {
  /// Creates a clock that starts at [start].
  FakeClock(DateTime start) : _now = start;

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves the clock to [value].
  void set(DateTime value) => _now = value;

  /// Moves the clock forward by [duration].
  void advance(Duration duration) => _now = _now.add(duration);
}
