import 'package:flutter/material.dart';

class RoundedEventTile extends StatelessWidget {
  final String title;
  final String? description;
  final Color backgroundColor;
  final int totalEvents;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final BorderRadius borderRadius;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final int? checkIn;
  final int? checkOut;
  final String? inPatientDetails;
  final String? apptType;
  final String? appointmentStatus;
  final int? outstandingBalance;
  final int? totalPaidAmount;
  final String? apptParameterValues;
  final String? currencySymbol;
  final DateTime? startTime;
  final DateTime? endTime;

  const RoundedEventTile({
    super.key,
    required this.title,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.description,
    this.borderRadius = BorderRadius.zero,
    this.totalEvents = 1,
    this.backgroundColor = Colors.blue,
    this.titleStyle,
    this.descriptionStyle,
    this.checkIn,
    this.checkOut,
    this.apptType,
    this.inPatientDetails,
    this.appointmentStatus,
    this.outstandingBalance,
    this.totalPaidAmount,
    this.apptParameterValues,
    this.currencySymbol,
    this.startTime,
    this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    final Color onBackground = _bestOnColor(backgroundColor);

    String checkInText = checkIn != null
        ? 'Check IN: ${getTimeFormat1(DateTime.fromMillisecondsSinceEpoch(checkIn!).toString())}'
        : '';
    String checkOutText = checkOut != null
        ? 'Check OUT: ${getTimeFormat1(DateTime.fromMillisecondsSinceEpoch(checkOut!).toString())}'
        : '';
    String apptValues = apptParameterValues ?? '';

    final String tooltipMsg = (appointmentStatus == 'Block' ||
            appointmentStatus == 'DCANCEL' ||
            appointmentStatus == 'NOSHOW' ||
            appointmentStatus == 'PCANCEL')
        ? '''\n$title\nStatus: $appointmentStatus\nTime: ${formatTime(startTime)} - ${formatTime(endTime)}\n'''
        : '''\nPatient: $title\nTime: ${formatTime(startTime)} - ${formatTime(endTime)}\nStatus: $appointmentStatus\nOutstanding Balance: ${currencySymbol ?? ''} ${outstandingBalance ?? 0}\nTotal Paid Amount: ${currencySymbol ?? ''} ${totalPaidAmount ?? 0}\nAppointment Parameters : $apptValues\n$checkInText\n$checkOutText\n''';

    final TextStyle resolvedTitleStyle = (titleStyle ?? const TextStyle(fontSize: 14))
        .copyWith(color: titleStyle?.color ?? onBackground);
    final TextStyle resolvedDescStyle = (descriptionStyle ?? const TextStyle(fontSize: 13))
        .copyWith(color: descriptionStyle?.color ?? onBackground.withOpacity(0.9));

    return Tooltip(
      message: tooltipMsg,
      preferBelow: false,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: Colors.white),
      child: Container(
        padding: padding,
        margin: margin,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
        ),
        child: _buildContent(resolvedTitleStyle, resolvedDescStyle, onBackground),
      ),
    );
  }

  Widget _buildContent(TextStyle titleStyle, TextStyle descStyle, Color onBackground) {
    final bool hasCancel = appointmentStatus == 'DCANCEL' ||
        appointmentStatus == 'NOSHOW' ||
        appointmentStatus == 'PCANCEL';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title.isNotEmpty && checkIn != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _statusCircle(onBackground, hasCancel: false),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if ((outstandingBalance ?? 0) > 0)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                  ),
              ],
            ),
          ] else if (title.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasCancel) ...[
                  _statusCircle(onBackground, hasCancel: true),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if ((outstandingBalance ?? 0) > 0)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                  ),
                if (hasCancel) ...[
                  const SizedBox(width: 6),
                  _statusCircle(onBackground, hasCancel: true),
                ],
              ],
            ),
          ],
          if (apptType == 'In Patient' && (inPatientDetails?.isNotEmpty ?? false)) ...[
            const SizedBox(height: 4),
            Text(
              inPatientDetails!,
              textAlign: TextAlign.center,
              style: titleStyle.copyWith(fontSize: 12),
              softWrap: true,
              maxLines: 2,
            ),
          ],
          if (description?.isNotEmpty ?? false) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              style: descStyle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (totalEvents > 1) ...[
            const SizedBox(height: 4),
            Text(
              "+${totalEvents - 1} more",
              style: descStyle.copyWith(fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusCircle(Color onBackground, {required bool hasCancel}) {
    final Color iconColor = onBackground;
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!hasCancel && checkIn != null)
            const Positioned(
              top: 2,
              child: Icon(Icons.check, color: Colors.green, size: 16),
            ),
          if (!hasCancel && checkOut != null)
            const Positioned(
              bottom: 2,
              child: Icon(Icons.check, color: Colors.green, size: 16),
            ),
          if (hasCancel)
            Icon(Icons.close, color: iconColor, size: 18),
        ],
      ),
    );
  }

  String formatTime(DateTime? time) {
    if (time == null) return '--:--';
    final String mm = time.minute.toString().padLeft(2, '0');
    final String hh = time.hour.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String getTimeFormat1(String date) {
    final DateTime dateTime = DateTime.parse(date);
    final int hour = dateTime.hour;
    final int minute = dateTime.minute;

    final String amPm = hour >= 12 ? 'PM' : 'AM';
    final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final String formattedMinute = minute.toString().padLeft(2, '0');

    return '$hour12:$formattedMinute $amPm';
  }

  Color _bestOnColor(Color bg) {
    // Choose black/white based on luminance for readability
    return bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}
