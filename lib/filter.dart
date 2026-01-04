import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Filter extends StatefulWidget {
  final Function(int) updateCity;
  final List<Map<String, dynamic>> cities;

  const Filter({super.key, required this.updateCity, required this.cities});

  @override
  State<Filter> createState() => _FilterState();
}

class _FilterState extends State<Filter> {
  int _selectedCityId = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Filter by City',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),


          if (widget.cities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),// Show loading if cities are empty
            )
          else
            DropdownButtonFormField<int>(
              initialValue: _selectedCityId,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                labelText: 'Select a city',
                prefixIcon: const Icon(Icons.location_city),
              ),
              items: [
                const DropdownMenuItem(value: 0, child: Text('All Cities')),
                ...widget.cities.map<DropdownMenuItem<int>>((city) {
                  return DropdownMenuItem<int>(
                    value: city['city_id'] as int, // Cast to int
                    child: Text(city['city_name'].toString()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCityId = value ?? 0;
                });
              },
            ),

          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.updateCity(_selectedCityId);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
