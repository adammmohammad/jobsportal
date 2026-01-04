import 'dart:convert' as convert;
import 'job_details.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String _baseURL = 'jobsportal.onlinewebshop.net';

class Job {
  final int job_id;
  final String title;
  final String category;
  final String city;

  Job(this.job_id, this.title, this.category, this.city);

  @override
  String toString() {
    return 'Name: $title \nCategory: $category City name: $city';
  }
}

List<Job> _jobs = [];

// Function to fetch cities for the filter
List<Map<String, dynamic>> _cities = [];

Future<void> fetchCities() async {
  try {
    final url = Uri.http(_baseURL, 'getCities.php');
    final response = await http.get(url).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final jsonResponse = convert.jsonDecode(response.body);
      _cities.clear();
      for (var row in jsonResponse) {
        _cities.add({
          'city_id': int.parse(row['city_id'].toString()),
          'city_name': row['city_name'].toString(),
        });
      }
    }
  } catch (e) {
  }
}

List<Map<String, dynamic>> getCities() {
  return _cities;
}
void updateProducts(Function(bool success) update, int cityId) async { // Update jobs with optional city filter
  try {
    Uri url;
    if (cityId > 0) {
      url = Uri.http(_baseURL, 'getJobs.php', {'city_id': '$cityId'});
    } else {
      url = Uri.http(_baseURL, 'getJobs.php');
    }
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    _jobs.clear();

    if (response.statusCode == 200) {
      final jsonResponse = convert.jsonDecode(response.body);
      for (var row in jsonResponse) {
        Job p = Job(
          int.parse(row['job_id'].toString()),
          row['title'].toString(),
          row['category'].toString(),
          row['city_name'].toString(),
        );
        _jobs.add(p);
      }
      update(true);
    } else {
      update(false);
    }
  } catch (e) {
    update(false);
  }
}

class ShowProducts extends StatelessWidget {
  const ShowProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _jobs.length,
      itemBuilder: (context, index) {
        final job = _jobs[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.work, color: Colors.green),
            title: Text(
              job.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Category: ${job.category}',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14),
                    const SizedBox(width: 4),
                    Text(job.city, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => JobDetailsPage(job: _jobs[index]),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
