import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/database_service.dart';
import '../theme.dart';
import 'driver_reports_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _firstNameCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();

  bool _hasSearched = false;
  bool _loading = false;
  List<DriverSummary> _results = [];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _surnameCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final firstName = _firstNameCtrl.text;
    final surname = _surnameCtrl.text;
    final plate = _plateCtrl.text;

    if (firstName.trim().isEmpty &&
        surname.trim().isEmpty &&
        plate.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enter at least a name, surname, or plate number')),
      );
      return;
    }

    setState(() => _loading = true);

    final reports = await DatabaseService.instance.searchReports(
      firstName: firstName,
      surname: surname,
      plateNumber: plate,
    );
    final grouped = DatabaseService.instance.groupByDriver(reports);

    setState(() {
      _results = grouped;
      _hasSearched = true;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Look up a driver or a suspicious individual',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Search by name, surname, and/or number plate to see community-submitted reports.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _firstNameCtrl,
            decoration: const InputDecoration(
              labelText: 'First name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _surnameCtrl,
            decoration: const InputDecoration(
              labelText: 'Surname',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _plateCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Number plate',
              prefixIcon: Icon(Icons.directions_car_outlined),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _runSearch,
              icon: const Icon(Icons.search),
              label: Text(_loading ? 'Searching…' : 'Search'),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (!_hasSearched) {
      return _EmptyState(
        icon: Icons.manage_search,
        title: 'No search yet',
        subtitle: 'Results will appear here once you search for a driver.',
      );
    }
    if (_results.isEmpty) {
      return const _EmptyState(
        icon: Icons.verified_outlined,
        title: 'No reports found',
        subtitle:
            'No community reports match that driver. That\'s a good sign — but always stay alert.',
      );
    }

    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final driver = _results[index];
        return _DriverResultCard(driver: driver);
      },
    );
  }
}

class _DriverResultCard extends StatelessWidget {
  final DriverSummary driver;
  const _DriverResultCard({required this.driver});

  @override
  Widget build(BuildContext context) {
    final worstCount = driver.reportCount;
    final riskColor = worstCount >= 3
        ? AppColors.danger
        : worstCount == 2
            ? AppColors.warning
            : AppColors.primaryLight;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DriverReportsScreen(driver: driver),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: riskColor.withOpacity(0.15),
                child: Text(
                  driver.driverFirstName.isNotEmpty
                      ? driver.driverFirstName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${driver.driverFirstName} ${driver.driverSurname}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text('Plate: ${driver.plateNumber}',
                        style: Theme.of(context).textTheme.bodySmall),
                    if (driver.vehicleDescription.trim().isNotEmpty)
                      Text(driver.vehicleDescription,
                          style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${driver.reportCount} report${driver.reportCount == 1 ? '' : 's'}',
                  style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textMuted.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
