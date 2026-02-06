import 'package:flutter/material.dart';
import '../../../../features/help/data/user_guide_data.dart';
import '../../../../features/help/domain/user_guide_model.dart';

class UserGuideScreen extends StatefulWidget {
  const UserGuideScreen({super.key});

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> {
  String _searchQuery = "";
  List<UserGuideModel> _filteredGuides = UserGuideData.allGuides;

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredGuides = UserGuideData.allGuides;
      } else {
        _filteredGuides = UserGuideData.allGuides.where((g) {
          final q = query.toLowerCase();
          return g.title.toLowerCase().contains(q) ||
              g.category.toLowerCase().contains(q) ||
              g.purpose.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Fuelmate Pro - User Guide"),
        backgroundColor: const Color(0xFF1F3C88),
        elevation: 0,
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1F3C88),
            child: TextField(
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: "Search topic (e.g., 'Add MPD', 'Daily Sale')...",
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              ),
            ),
          ),
          
          // LIST
          Expanded(
            child: _filteredGuides.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.search_off, size: 60, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No topics found", style: TextStyle(color: Colors.grey, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredGuides.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final guide = _filteredGuides[index];
                      return _buildTopicCard(guide);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicCard(UserGuideModel guide) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1F3C88).withValues(alpha: 0.1),
          child: const Icon(Icons.menu_book, color: Color(0xFF1F3C88), size: 20),
        ),
        title: Text(
          guide.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          guide.category,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          // PURPOSE
          Text(
            "Purpose:",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800]),
          ),
          Text(guide.purpose, style: TextStyle(color: Colors.grey[700])),
          const SizedBox(height: 12),

          // STEPS
          Text(
            "Steps:",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800]),
          ),
          ...guide.steps.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text("${entry.key + 1}. ", style: const TextStyle(fontWeight: FontWeight.bold)),
                   Expanded(child: Text(entry.value)),
                ],
              ),
            );
          }),

          // WARNINGS
          if (guide.warnings.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: guide.warnings.map((w) => Text(w, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
