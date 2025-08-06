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
          (controller) => Column(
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
                Padding(
                      padding: MyMargins.instance.marginHorizontal25Vertical10,
                      child: TextFormField(
                                        onFieldSubmitted: (value) {
                      controller.getSearchCalendar(value);
                                        },
                                        controller: controller.calendarConnections.searchCalendarController,
                                        cursorColor: MyColors.instance.redEA132D,
                                        style: MyStyles.instance.redEA132D_14W500,
                                        decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search, color: MyColors.instance.redEA132D),
                      counterText: "",
                      contentPadding:
                          MyMargins.instance.marginHorizontal20Vertical15,
                      filled: true,
                      isDense: true,
                      fillColor: MyColors.instance.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: MyColors.instance.redEA132D,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: MyColors.instance.redEA132D,
                          width: 1.0,
                        ),
                      ),
                      focusColor: MyColors.instance.white,
                      hintText: "Buscar",
                      hintStyle: MyStyles.instance.redEA132D_14W500,
                                        )),
                    ),
              Padding(
                padding: MyMargins.instance.marginHorizontal25Vertical20,
                child: SfDateRangePicker(
                  onSelectionChanged: controller.selectionChangedCalendar,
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
              ),
              const SizedBox(height: 10),
              (controller.calendarConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : (controller.calendarConnections.listCalendar.isEmpty)
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: Text(
                          "No hay citas para este día",
                          style: MyStyles.instance.black_20W700,
                        ),
                      ),
                    ],
                  )
                  : /*Expanded(
                    child: Scrollbar(
                      thumbVisibility: false,
                      child: */Padding(
                        padding: MyMargins.instance.marginHorizontal25,
                        child: ListView.builder(
                          scrollDirection: Axis.vertical,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount:
                              controller
                                  .calendarConnections
                                  .listCalendar
                                  .length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: MyMargins.instance.marginOnlyBottom15,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: MyMargins.instance.marginAll10,
                                    decoration: BoxDecoration(
                                      color: MyColors.instance.redF2E8E8,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month,
                                      size: 24,
                                      color: MyColors.instance.black,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          controller
                                                  .calendarConnections
                                                  .listCalendar[index]
                                                  .title ??
                                              "",
                                          style: MyStyles.instance.black_14W500,
                                          textAlign: TextAlign.justify,
                                        ),

                                        Text(
                                          controller
                                                  .calendarConnections
                                                  .listCalendar[index]
                                                  .description ??
                                              "",
                                          style:
                                              MyStyles
                                                  .instance
                                                  .red8C5C5C_14W500,
                                          textAlign: TextAlign.justify,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      /*),
                    ),*/
                  ),
            ],
          ),
    );
  }
}
