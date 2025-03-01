import 'package:flutter/material.dart';
import 'package:gearguard/models/maintenance_model.dart';

class MaintenanceHeatmap extends StatelessWidget {
  final List<MaintenanceModel> maintenances;
  final ScrollController _scrollController = ScrollController();

  MaintenanceHeatmap({required this.maintenances, super.key});

  Map<DateTime, int> _groupMaintenancesByDate() {
    final Map<DateTime, int> maintenanceCounts = {};
    for (var maintenance in maintenances) {
      final date = DateTime(
          maintenance.date.year, maintenance.date.month, maintenance.date.day);
      maintenanceCounts[date] = (maintenanceCounts[date] ?? 0) + 1;
    }
    return maintenanceCounts;
  }

  Color _getColor(int count, BuildContext context) {
    if (count == 0) {
      return Theme.of(context).colorScheme.surfaceContainer;
    } else if (count <= 1) {
      return Theme.of(context).colorScheme.primary.withOpacity(0.33);
    } else if (count <= 2) {
      return Theme.of(context).colorScheme.primary.withOpacity(0.66);
    } else {
      return Theme.of(context).colorScheme.primary;
    }
  }

  DateTime _getStartDate() {
    final today = DateTime.now();
    return DateTime(today.year, today.month - 1, today.day);
  }

  int _getNumberOfWeeks(DateTime startDate, DateTime endDate) {
    final duration = endDate.difference(startDate);
    return (duration.inDays / 7).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final maintenanceCounts = _groupMaintenancesByDate();
    final startDate = _getStartDate();
    final today = DateTime.now();
    final numberOfWeeks = _getNumberOfWeeks(startDate, today);

    return LayoutBuilder(
      builder: (context, constraints) {
        Future.microtask(() => _scrollController
            .jumpTo(_scrollController.position.maxScrollExtent));

        return Row(
          children: [
            Text(
              "må\n\non\n\nfr\n\nsö",
              textAlign: TextAlign.right,
            ),
            SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: numberOfWeeks * 20,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: numberOfWeeks,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: 7 * numberOfWeeks,
                    itemBuilder: (context, index) {
                      final firstWeekday =
                          startDate.weekday - 1; // Monday = 0, Sunday = 6
                      final week =
                          index % numberOfWeeks; // Column index (week number)
                      final dayOfWeek = index ~/
                          numberOfWeeks; // Row index (Monday = 0, Sunday = 6)

                      // Calculate the actual date, considering the first week offset
                      final date = startDate.add(Duration(
                          days: (week * 7) + dayOfWeek - firstWeekday));

                      // Ensure we don’t render dates before `startDate`
                      if (date.isBefore(startDate)) {
                        return Container(); // Empty space for alignment
                      }

                      final count = maintenanceCounts[date] ?? 0;

                      return Container(
                        margin: const EdgeInsets.all(2.0),
                        decoration: BoxDecoration(
                          color: (date.isBefore(DateTime.now()))
                              ? _getColor(count, context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
