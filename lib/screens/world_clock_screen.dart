import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/world_city.dart';
import '../services/app_controller.dart';
import '../widgets/world_clock_tile.dart';

class WorldClockScreen extends StatelessWidget {
  const WorldClockScreen({super.key});

  Future<void> _showAddCityDialog(BuildContext context, AppController controller) async {
    final TextEditingController cityController = TextEditingController();
    final TextEditingController countryController = TextEditingController();
    final TextEditingController hourController = TextEditingController(text: '0');
    final TextEditingController minuteController = TextEditingController(text: '0');
    bool positiveOffset = true;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: const Text('Add Time Zone'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: cityController,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                    TextField(
                      controller: countryController,
                      decoration: const InputDecoration(labelText: 'Country'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: DropdownButtonFormField<bool>(
                            initialValue: positiveOffset,
                            decoration: const InputDecoration(labelText: 'UTC Sign'),
                            items: const <DropdownMenuItem<bool>>[
                              DropdownMenuItem<bool>(value: true, child: Text('+')),
                              DropdownMenuItem<bool>(value: false, child: Text('-')),
                            ],
                            onChanged: (bool? value) {
                              if (value != null) {
                                setState(() {
                                  positiveOffset = value;
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: hourController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Hours'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: minuteController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Minutes'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final String city = cityController.text.trim();
                    final String country = countryController.text.trim();
                    final int hours = int.tryParse(hourController.text.trim()) ?? 0;
                    final int minutes = int.tryParse(minuteController.text.trim()) ?? 0;

                    if (city.isEmpty || country.isEmpty || minutes < 0 || minutes > 59) {
                      return;
                    }

                    final int totalMinutes = (hours.abs() * 60) + minutes;
                    final int signedMinutes = positiveOffset ? totalMinutes : -totalMinutes;

                    await controller.addWorldCity(
                      WorldCity(
                        name: city,
                        country: country,
                        utcOffsetMinutes: signedMinutes,
                      ),
                    );

                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    cityController.dispose();
    countryController.dispose();
    hourController.dispose();
    minuteController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              await Future<void>.delayed(const Duration(milliseconds: 300));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: controller.worldCities.length,
              itemBuilder: (BuildContext context, int index) {
                final WorldCity city = controller.worldCities[index];
                return WorldClockTile(
                  city: city,
                  languageCode: controller.settings.languageCode,
                  onRemove: () => controller.removeWorldCity(city),
                );
              },
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddCityDialog(context, controller),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add Time Zone'),
          ),
        );
      },
    );
  }
}
