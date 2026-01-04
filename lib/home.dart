import 'package:flutter/material.dart';
import 'job.dart';
import 'filter.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool _load = false;
  int _selectedCityId = 0;

  void update(bool success) {
    setState(() {
      _load = true; // show job list
      if (!success) { // API request failed
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('failed to load data')));
      }
    });
  }

  void updateCity(int cityId) {
    setState(() {
      _selectedCityId = cityId;
      _load = false;
    });
    updateProducts(update, cityId);
  }

  @override
  void initState() {
    super.initState();
    fetchCities().then((_) {
      updateProducts(update, _selectedCityId);
    }); // Load cities first then jobs
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply for Jobs'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => Filter(
                  updateCity: updateCity,
                  cities: getCities(), // Pass cities to filter
                ),
              );
            },
          ),
          IconButton(onPressed: !_load ? null : () {
            setState(() {
              _load = false; // show progress bar
              updateProducts(update, _selectedCityId); // update data asynchronously
            });
          }, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _load
          ? const ShowProducts()
          : const Center(
              child: SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(),
              ),
            ),
    );
  }
}
