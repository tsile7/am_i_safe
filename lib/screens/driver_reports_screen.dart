import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';
import '../theme.dart';

class DriverReportsScreen extends StatelessWidget {
  final DriverSummary driver;
  const DriverReportsScreen({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
    final sorted = [...driver.reports]
      ..sort((a, b) => b.dateReported.compareTo(a.dateReported));

    return Scaffold(
      appBar: AppBar(
        title: Text('${driver.driverFirstName} ${driver.driverSurname}'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    _StatChip(
                      label: 'Plate',
                      value: driver.plateNumber,
                    ),
                    const SizedBox(width: 10),
                    _StatChip(
                      label: 'Reports',
                      value: '${driver.reportCount}',
                    ),
                  ],
                ),
                if (driver.vehicleDescription.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StatChip(
                        label: 'Vehicle',
                        value: driver.vehicleDescription,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final r = sorted[index];
                return _ReportCard(report: r);
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              'Reports are community-submitted and unverified. '
              'Use judgment, and consider corroborating with official '
              'platform support before drawing conclusions.',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Report report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(report.category.label);
    final dateStr = DateFormat('d MMM yyyy').format(report.dateReported);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    report.category.label,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
                const Spacer(),
                Text(dateStr,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            Text(report.description,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('Platform: ${report.platformService}',
                style: Theme.of(context).textTheme.bodySmall),
            if (report.vehicleDescription.trim().isNotEmpty)
              Text('Vehicle: ${report.vehicleDescription}',
                  style: Theme.of(context).textTheme.bodySmall),
            if (report.reporterContact != null &&
                report.reporterContact!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Reported by: ${report.reporterContact}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
