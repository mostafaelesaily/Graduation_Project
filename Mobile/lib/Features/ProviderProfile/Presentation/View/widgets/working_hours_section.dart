import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';

class WorkingHoursSummary extends StatelessWidget {
  final List<WorkingHours> hours;

  const WorkingHoursSummary({super.key, required this.hours});

  static const _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) return const SizedBox.shrink();

    // DateTime counts Monday as 1 and Sunday as 7.
    final isOpenToday = hours.any((h) => h.day == DateTime.now().weekday % 7);

    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorsManager.softBlue,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 18.sp, color: ColorsManager.primaryColor),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              _lines(context).join('\n'),
              style: TextStyle(color: ColorsManager.textDark, fontSize: 13.sp),
            ),
          ),
          Text(
            isOpenToday ? 'Open Today'.tr : 'Closed Today'.tr,
            style: TextStyle(
              color: isOpenToday
                  ? ColorsManager.primaryColor
                  : ColorsManager.fadedText,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Consecutive days with the same hours share a line, like "Mon - Fri".
  List<String> _lines(BuildContext context) {
    final byDay = <int, String>{};
    final sorted = [...hours]..sort((a, b) => a.start.compareTo(b.start));

    for (final slot in sorted) {
      final range =
          '${_time(context, slot.start)} - ${_time(context, slot.end)}';
      final previous = byDay[slot.day % 7];
      byDay[slot.day % 7] = previous == null ? range : '$previous, $range';
    }

    final lines = <String>[];
    var day = 0;

    while (day < 7) {
      final ranges = byDay[day];
      if (ranges == null) {
        day++;
        continue;
      }

      var last = day;
      while (byDay[last + 1] == ranges) {
        last++;
      }

      final name = last == day ? _days[day].tr : '${_days[day].tr} - ${_days[last].tr}';
      lines.add('$name: $ranges');
      day = last + 1;
    }

    return lines;
  }

  /// The backend sends times as "HH:mm:ss".
  String _time(BuildContext context, String value) {
    final parts = value.split(':');

    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    ).format(context);
  }
}
