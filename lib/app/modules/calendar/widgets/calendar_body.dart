import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../util/exports.dart';

class CalendarBody extends StatelessWidget {
  const CalendarBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /*Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        controller.tapChangeView(0);
                      },
                      child: Text(
                        "Nurse",
                        style:
                            (controller.calendarConnections.indexBodyView == 1)
                                ? MyStyles.instance.red8C5C5C_16W500
                                : MyStyles.instance.black_16W500,
                      ),
                    ),
                    const SizedBox(width: 20),
                    GestureDetector(
                      onTap: () {
                        controller.tapChangeView(1);
                      },
                      child: Text(
                        "Admins",
                        style:
                            (controller.calendarConnections.indexBodyView == 1)
                                ? MyStyles.instance.black_16W500
                                : MyStyles.instance.red8C5C5C_16W500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Divider(color: MyColors.instance.greyD9D9D9),
                const SizedBox(height: 15),*/
                /*(_.availabilityConnections.indexBodyView == 0)
                    ? const AvailabilityMyData()
                    : const AvailabilityHoliday(),*/
                SfDateRangePicker(
                  onSelectionChanged:
                      controller.selectionChangedCalendarHolidays,
                  todayHighlightColor: MyColors.instance.redEA132D,
                  backgroundColor: MyColors.instance.white,
                  selectionShape: DateRangePickerSelectionShape.rectangle,
                  selectionMode: DateRangePickerSelectionMode.single,
                  selectionColor: MyColors.instance.redEA132D,
                  startRangeSelectionColor: MyColors.instance.redEA132D,
                  endRangeSelectionColor: MyColors.instance.redEA132D,
                  showNavigationArrow: true,
                  rangeSelectionColor: MyColors.instance.redEA132D.withValues(
                    red: MyColors.instance.redEA132D.r.toDouble(),
                    green: MyColors.instance.redEA132D.g.toDouble(),
                    blue: MyColors.instance.redEA132D.b.toDouble(),
                    alpha: (0.20 * 255).toDouble(),
                  ),
                  headerStyle: DateRangePickerHeaderStyle(
                    backgroundColor: MyColors.instance.white,
                    textAlign: TextAlign.center,
                    textStyle: MyStyles.instance.black_18W700,
                  ),
                  monthViewSettings: DateRangePickerMonthViewSettings(
                    showTrailingAndLeadingDates: true,
                    dayFormat: "EEE",
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      textStyle: MyStyles.instance.black_16W700,
                    ),
                  ),
                  initialSelectedRange: PickerDateRange(
                    DateTime.now().subtract(const Duration(days: 0)),
                    DateTime.now().add(const Duration(days: 1)),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.calendar_month,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Appointment with Liam",
                          style: MyStyles.instance.black_14W500,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "10:00 AM",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.calendar_month,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Follow-up with Noah",
                          style: MyStyles.instance.black_14W500,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "02:00 PM",
                          style: MyStyles.instance.red8C5C5C_14W500,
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
