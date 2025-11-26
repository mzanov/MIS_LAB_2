import 'package:flutter/material.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final MealDetail? mealDetail;
  const MealDetailScreen({super.key, this.mealId, this.mealDetail});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  MealDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.mealDetail != null) {
      _detail = widget.mealDetail;
      _loading = false;
    } else {
      _fetch();
    }
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    if (widget.mealId != null) {
      final d = await ApiService.lookupMeal(widget.mealId!);
      setState(() {
        _detail = d;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_detail?.name ?? 'Recipe')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null
          ? const Center(child: Text('Not found'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_detail!.thumb.isNotEmpty) Image.network(_detail!.thumb),
                  const SizedBox(height: 8),
                  Text(
                    _detail!.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Category: ${_detail!.category}  •  Area: ${_detail!.area}',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ingredients',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  ..._detail!.ingredients.entries.map(
                    (e) => Text('${e.key} — ${e.value}'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Instructions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(_detail!.instructions),
                  const SizedBox(height: 12),
                  if (_detail!.youtube.isNotEmpty) ...[
                    const Text(
                      'YouTube',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _detail!.youtube,
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
