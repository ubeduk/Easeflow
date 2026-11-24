import 'dart:math' as math;

/// ============================================================
/// PERIOD CALCULATOR
/// ============================================================
///
/// Central calculation engine for EaseFlow.
///
/// Calculates:
/// - Current cycle day
/// - Next period date
/// - Estimated ovulation date
/// - Estimated fertile window
/// - Current cycle phase
/// - Fertility status
/// - Energy status
/// - Mood status
/// - Days until next period
/// - Period-day detection
/// - Fertile-day detection
/// - Cycle-length prediction from period history
///
/// NOTE:
/// These calculations are calendar-based estimates.
/// They are not medical measurements.
/// ============================================================

class PeriodCalculationResult {
  final DateTime lastPeriodDate;
  final DateTime nextPeriodDate;
  final DateTime ovulationDate;
  final DateTime fertileWindowStart;
  final DateTime fertileWindowEnd;

  final int cycleDay;
  final int cycleLength;
  final int periodLength;
  final int daysUntilNextPeriod;

  final String phase;
  final String fertility;
  final String energy;
  final String mood;

  final bool periodLate;
  final bool currentlyOnPeriod;

  const PeriodCalculationResult({
    required this.lastPeriodDate,
    required this.nextPeriodDate,
    required this.ovulationDate,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.cycleDay,
    required this.cycleLength,
    required this.periodLength,
    required this.daysUntilNextPeriod,
    required this.phase,
    required this.fertility,
    required this.energy,
    required this.mood,
    required this.periodLate,
    required this.currentlyOnPeriod,
  });
}

class PeriodCalculator {
  // Prevent creating instances.
  PeriodCalculator._();

  // ============================================================
  // DATE ONLY
  // ============================================================

  static DateTime dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  // ============================================================
  // DAYS BETWEEN TWO DATES
  // ============================================================

  static int daysBetween(
      DateTime start,
      DateTime end,
      ) {
    return dateOnly(end)
        .difference(
      dateOnly(start),
    )
        .inDays;
  }

  // ============================================================
  // SANITIZE CYCLE LENGTH
  // ============================================================

  static int sanitizeCycleLength(
      int value,
      ) {
    return value
        .clamp(
      18,
      60,
    )
        .toInt();
  }

  // ============================================================
  // SANITIZE PERIOD LENGTH
  // ============================================================

  static int sanitizePeriodLength(
      int value,
      ) {
    return value
        .clamp(
      1,
      15,
    )
        .toInt();
  }

  // ============================================================
  // CURRENT CYCLE DAY
  // ============================================================

  static int calculateCycleDay({
    required DateTime lastPeriodDate,
    DateTime? today,
  }) {
    final DateTime start =
    dateOnly(lastPeriodDate);

    final DateTime current =
    dateOnly(
      today ?? DateTime.now(),
    );

    final int difference =
        current
            .difference(start)
            .inDays;

    if (difference < 0) {
      return 0;
    }

    return difference + 1;
  }

  // ============================================================
  // NEXT PERIOD DATE
  // ============================================================

  static DateTime calculateNextPeriod({
    required DateTime lastPeriodDate,
    required int cycleLength,
  }) {
    final int safeCycleLength =
    sanitizeCycleLength(
      cycleLength,
    );

    return dateOnly(
      lastPeriodDate,
    ).add(
      Duration(
        days: safeCycleLength,
      ),
    );
  }

  // ============================================================
  // ESTIMATED OVULATION DATE
  // ============================================================
  //
  // Calendar estimate:
  // approximately 14 days before expected next period.
  //
  // This is only an estimate.
  // ============================================================

  static DateTime calculateOvulation({
    required DateTime nextPeriodDate,
  }) {
    return dateOnly(
      nextPeriodDate,
    ).subtract(
      const Duration(
        days: 14,
      ),
    );
  }

  // ============================================================
  // FERTILE WINDOW
  // ============================================================

  static Map<String, DateTime>
  calculateFertileWindow({
    required DateTime ovulationDate,
  }) {
    final DateTime ovulation =
    dateOnly(
      ovulationDate,
    );

    return {
      'start': ovulation.subtract(
        const Duration(
          days: 5,
        ),
      ),
      'end': ovulation.add(
        const Duration(
          days: 1,
        ),
      ),
    };
  }

  // ============================================================
  // IS PERIOD DAY
  // ============================================================
  //
  // Example:
  //
  // periodStart = 2 Oct
  // periodLength = 5
  //
  // 2 Oct → Period
  // 3 Oct → Period
  // 4 Oct → Period
  // 5 Oct → Period
  // 6 Oct → Period
  //
  // 7 Oct → Not Period
  // ============================================================

  static bool isPeriodDay({
    required DateTime date,
    required DateTime periodStart,
    required int periodLength,
  }) {
    final int safePeriodLength =
    sanitizePeriodLength(
      periodLength,
    );

    final int difference =
    daysBetween(
      periodStart,
      date,
    );

    return difference >= 0 &&
        difference < safePeriodLength;
  }

  // ============================================================
  // IS FERTILE DAY
  // ============================================================

  static bool isFertileDay({
    required DateTime date,
    required DateTime fertileStart,
    required DateTime fertileEnd,
  }) {
    final DateTime current =
    dateOnly(date);

    final DateTime start =
    dateOnly(fertileStart);

    final DateTime end =
    dateOnly(fertileEnd);

    return !current.isBefore(start) &&
        !current.isAfter(end);
  }

  // ============================================================
  // CURRENT PHASE
  // ============================================================

  static String calculatePhase({
    required int cycleDay,
    required int cycleLength,
    required int periodLength,
  }) {
    final int safeCycleLength =
    sanitizeCycleLength(
      cycleLength,
    );

    final int safePeriodLength =
    sanitizePeriodLength(
      periodLength,
    );

    if (cycleDay <= 0) {
      return 'Unknown';
    }

    // Period phase.
    if (cycleDay <= safePeriodLength) {
      return 'Menstruation';
    }

    // Approximate ovulation day.
    final int ovulationDay =
    math.max(
      1,
      safeCycleLength - 14,
    ).toInt();

    // Follicular phase.
    if (cycleDay <
        ovulationDay - 2) {
      return 'Follicular';
    }

    // Ovulation phase.
    if (cycleDay <=
        ovulationDay + 1) {
      return 'Ovulation';
    }

    // Luteal phase.
    return 'Luteal';
  }

  // ============================================================
  // FERTILITY STATUS
  // ============================================================

  static String calculateFertility({
    required int cycleDay,
    required int cycleLength,
  }) {
    final int safeCycleLength =
    sanitizeCycleLength(
      cycleLength,
    );

    if (cycleDay <= 0) {
      return 'Unknown';
    }

    final int ovulationDay =
    math.max(
      1,
      safeCycleLength - 14,
    ).toInt();

    final int fertileStart =
    math.max(
      1,
      ovulationDay - 5,
    ).toInt();

    final int fertileEnd =
        ovulationDay + 1;

    if (cycleDay >= fertileStart &&
        cycleDay <= fertileEnd) {
      return 'High';
    }

    return 'Low';
  }

  // ============================================================
  // ENERGY
  // ============================================================

  static String calculateEnergy(
      String phase,
      ) {
    switch (phase) {
      case 'Menstruation':
        return 'Low';

      case 'Follicular':
        return 'Good';

      case 'Ovulation':
        return 'High';

      case 'Luteal':
        return 'Moderate';

      default:
        return 'Pending';
    }
  }

  // ============================================================
  // MOOD
  // ============================================================

  static String calculateMood(
      String phase,
      ) {
    switch (phase) {
      case 'Menstruation':
        return 'Sensitive';

      case 'Follicular':
        return 'Calm';

      case 'Ovulation':
        return 'Positive';

      case 'Luteal':
        return 'Reflective';

      default:
        return 'Not logged';
    }
  }

  // ============================================================
  // PHASE COLOR
  // ============================================================

  static int getPhaseColorValue(
      String phase,
      ) {
    switch (phase) {
      case 'Menstruation':
        return 0xFFFFB3B3;

      case 'Follicular':
        return 0xFFC8E6C9;

      case 'Ovulation':
        return 0xFFB3E5FC;

      case 'Luteal':
        return 0xFFFFF9C4;

      default:
        return 0xFF805253;
    }
  }

  // ============================================================
  // DAYS UNTIL NEXT PERIOD
  // ============================================================

  static int calculateDaysUntilNextPeriod({
    required DateTime nextPeriodDate,
    DateTime? today,
  }) {
    final DateTime current =
    dateOnly(
      today ?? DateTime.now(),
    );

    final DateTime next =
    dateOnly(
      nextPeriodDate,
    );

    final int difference =
        next
            .difference(current)
            .inDays;

    return math.max(
      0,
      difference,
    ).toInt();
  }

  // ============================================================
  // IS PERIOD LATE
  // ============================================================

  static bool isPeriodLate({
    required DateTime nextPeriodDate,
    DateTime? today,
  }) {
    final DateTime current =
    dateOnly(
      today ?? DateTime.now(),
    );

    final DateTime next =
    dateOnly(
      nextPeriodDate,
    );

    return current.isAfter(next);
  }

  // ============================================================
  // PREDICT CYCLE LENGTH FROM HISTORY
  // ============================================================
  //
  // Example:
  //
  // Period dates:
  // 1 Jan
  // 29 Jan
  // 26 Feb
  // 25 Mar
  //
  // Cycle lengths:
  // 28
  // 28
  // 27
  //
  // Recent cycles receive more weight.
  // ============================================================

  static int predictCycleLength({
    required List<DateTime> periodHistory,
    required int fallbackCycleLength,
  }) {
    final int fallback =
    sanitizeCycleLength(
      fallbackCycleLength,
    );

    if (periodHistory.length < 2) {
      return fallback;
    }

    final List<DateTime> dates =
    periodHistory
        .map(
      dateOnly,
    )
        .toSet()
        .toList()
      ..sort();

    final List<int> cycleLengths = [];

    for (int i = 1;
    i < dates.length;
    i++) {
      final int length =
      daysBetween(
        dates[i - 1],
        dates[i],
      );

      // Ignore unrealistic cycle lengths.
      if (length >= 18 &&
          length <= 60) {
        cycleLengths.add(
          length,
        );
      }
    }

    if (cycleLengths.isEmpty) {
      return fallback;
    }

    // Only use the latest four cycles.
    final List<int> recent =
    cycleLengths.length > 4
        ? cycleLengths.sublist(
      cycleLengths.length - 4,
    )
        : cycleLengths;

    // Weight recent cycles more heavily.
    const List<double> weights = [
      0.10,
      0.20,
      0.30,
      0.40,
    ];

    double weightedSum = 0;
    double totalWeight = 0;

    for (int i = 0;
    i < recent.length;
    i++) {
      final int weightIndex =
          weights.length -
              recent.length +
              i;

      final double weight =
      weights[weightIndex];

      weightedSum +=
          recent[i] * weight;

      totalWeight += weight;
    }

    if (totalWeight == 0) {
      return fallback;
    }

    final int predicted =
    (weightedSum /
        totalWeight)
        .round();

    return sanitizeCycleLength(
      predicted,
    );
  }

  // ============================================================
  // FULL CALCULATION
  // ============================================================

  static PeriodCalculationResult calculate({
    required DateTime lastPeriodDate,
    required int cycleLength,
    required int periodLength,
    DateTime? today,
  }) {
    final int safeCycleLength =
    sanitizeCycleLength(
      cycleLength,
    );

    final int safePeriodLength =
    sanitizePeriodLength(
      periodLength,
    );

    final DateTime lastPeriod =
    dateOnly(
      lastPeriodDate,
    );

    final DateTime currentDate =
    dateOnly(
      today ?? DateTime.now(),
    );

    // ----------------------------------------------------------
    // CURRENT CYCLE DAY
    // ----------------------------------------------------------

    final int cycleDay =
    calculateCycleDay(
      lastPeriodDate:
      lastPeriod,
      today:
      currentDate,
    );

    // ----------------------------------------------------------
    // NEXT PERIOD
    // ----------------------------------------------------------

    final DateTime nextPeriod =
    calculateNextPeriod(
      lastPeriodDate:
      lastPeriod,
      cycleLength:
      safeCycleLength,
    );

    // ----------------------------------------------------------
    // OVULATION
    // ----------------------------------------------------------

    final DateTime ovulation =
    calculateOvulation(
      nextPeriodDate:
      nextPeriod,
    );

    // ----------------------------------------------------------
    // FERTILE WINDOW
    // ----------------------------------------------------------

    final Map<String, DateTime>
    fertileWindow =
    calculateFertileWindow(
      ovulationDate:
      ovulation,
    );

    // ----------------------------------------------------------
    // PHASE
    // ----------------------------------------------------------

    final String phase =
    calculatePhase(
      cycleDay:
      cycleDay,
      cycleLength:
      safeCycleLength,
      periodLength:
      safePeriodLength,
    );

    // ----------------------------------------------------------
    // FERTILITY
    // ----------------------------------------------------------

    final String fertility =
    calculateFertility(
      cycleDay:
      cycleDay,
      cycleLength:
      safeCycleLength,
    );

    // ----------------------------------------------------------
    // ENERGY
    // ----------------------------------------------------------

    final String energy =
    calculateEnergy(
      phase,
    );

    // ----------------------------------------------------------
    // MOOD
    // ----------------------------------------------------------

    final String mood =
    calculateMood(
      phase,
    );

    // ----------------------------------------------------------
    // DAYS UNTIL NEXT PERIOD
    // ----------------------------------------------------------

    final int daysUntilNext =
    calculateDaysUntilNextPeriod(
      nextPeriodDate:
      nextPeriod,
      today:
      currentDate,
    );

    // ----------------------------------------------------------
    // LATE
    // ----------------------------------------------------------

    final bool periodLate =
    isPeriodLate(
      nextPeriodDate:
      nextPeriod,
      today:
      currentDate,
    );

    // ----------------------------------------------------------
    // CURRENTLY ON PERIOD
    // ----------------------------------------------------------

    final bool currentlyOnPeriod =
    isPeriodDay(
      date:
      currentDate,
      periodStart:
      lastPeriod,
      periodLength:
      safePeriodLength,
    );

    // ----------------------------------------------------------
    // RESULT
    // ----------------------------------------------------------

    return PeriodCalculationResult(
      lastPeriodDate:
      lastPeriod,

      nextPeriodDate:
      nextPeriod,

      ovulationDate:
      ovulation,

      fertileWindowStart:
      fertileWindow['start']!,

      fertileWindowEnd:
      fertileWindow['end']!,

      cycleDay:
      cycleDay,

      cycleLength:
      safeCycleLength,

      periodLength:
      safePeriodLength,

      daysUntilNextPeriod:
      daysUntilNext,

      phase:
      phase,

      fertility:
      fertility,

      energy:
      energy,

      mood:
      mood,

      periodLate:
      periodLate,

      currentlyOnPeriod:
      currentlyOnPeriod,
    );
  }
}