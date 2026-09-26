import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';
import '../services/config_service.dart';
import '../widgets/home_top_nav_bar.dart';
import '../widgets/home_bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ConfigService.fetchConfigList();
    } catch (e) {
      _error = e.toString();
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allConfigs = ConfigService.all;

    return Scaffold(
      appBar: HomeTopNavBar(
        onSearchTap: () {
          Navigator.pushNamed(context, AppRoutes.search);
        },
        onProfileTap: () {
          Navigator.pushNamed(context, AppRoutes.profile);
        },
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home view
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Error: $_error',
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : allConfigs.isEmpty
              ? const Center(child: Text('No configs found'))
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: allConfigs.length,
                    itemBuilder: (context, index) {
                      final entry = allConfigs.entries.elementAt(index);
                      final key = entry.key;
                      final value = entry.value ?? '—';
                      final group = ConfigService.getGroup(key);
                      final isGroup = group.isNotEmpty;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: ExpansionTile(
                          title: Text(
                            key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: isGroup
                              ? Text('${group.length} fields')
                              : Text(
                                  value.length > 60
                                      ? '${value.substring(0, 60)}...'
                                      : value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                          children: [
                            if (isGroup)
                              ...group.entries.map((e) {
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    e.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  subtitle: Text(e.value),
                                );
                              })
                            else
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: SelectableText(
                                  value,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

          // Tab 1 Placeholder (Handled by bottom sheet intercept)
          const Center(
            child: Text(
              'Create Screen',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),

          // Tab 2: Collection View Placeholder
          const Center(
            child: Text(
              'Collection Screen',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
