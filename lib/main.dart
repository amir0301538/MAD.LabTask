import 'package:flutter/material.dart';

void main() => runApp(InteractiveWidgetsDemo());

class InteractiveWidgetsDemo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interactive Widgets Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: InteractiveHomePage(),
    );
  }
}

class InteractiveHomePage extends StatefulWidget {
  @override
  State<InteractiveHomePage> createState() => _InteractiveHomePageState();
}

class _InteractiveHomePageState extends State<InteractiveHomePage> {
  // Data for ListView items (tap counts)
  final List<String> listItems = List.generate(8, (i) => 'Item ${i + 1}');
  final Map<int, int> listTapCounts = {}; // index -> taps

  // Data for GridView tiles (selected or not)
  final List<String> gridItems = List.generate(8, (i) => 'Tile ${i + 1}');
  final Set<int> selectedGrid = {};

  // Helper getters
  int get totalListTaps => listTapCounts.values.fold(0, (a, b) => a + b);
  int get totalGridSelected => selectedGrid.length;

  // When a list item is tapped: increment its count and show a SnackBar
  void _onListItemTap(int index) {
    setState(() {
      listTapCounts[index] = (listTapCounts[index] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${listItems[index]} tapped • total taps: ${listTapCounts[index]}'),
        duration: Duration(milliseconds: 1000),
      ),
    );
  }

  // When a grid tile is tapped: toggle selection
  void _onGridTileTap(int index) {
    setState(() {
      if (selectedGrid.contains(index)) selectedGrid.remove(index);
      else selectedGrid.add(index);
    });
  }

  // Show summary dialog (floating action)
  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Summary'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total list taps: $totalListTaps'),
              SizedBox(height: 8),
              Text('Selected grid tiles: $totalGridSelected'),
              SizedBox(height: 8),
              if (totalListTaps > 0)
                ...listTapCounts.entries.map((e) => Text('${listItems[e.key]}: ${e.value} taps')),
              if (selectedGrid.isNotEmpty) SizedBox(height: 8),
              if (selectedGrid.isNotEmpty)
                Text('Selected tiles: ${selectedGrid.map((i) => gridItems[i]).join(", ")}'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
          ],
        );
      },
    );
  }

  // Build a small card showing a count; used inside Stack as an overlay badge
  Widget _buildBadge(int value) {
    return value == 0
        ? SizedBox.shrink()
        : Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.redAccent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Text(
        '$value',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // CustomScrollView with slivers to control scrolling
      body: CustomScrollView(
        slivers: [
          // Collapsing app bar
          SliverAppBar(
            pinned: true,
            expandedHeight: 160,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Interactive: Card · ListView · GridView · Stack · Slivers'),
              background: Container(color: Colors.indigoAccent),
            ),
          ),

          // SliverList containing a descriptive Card + horizontal ListView Card + Stack demo
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Card that groups info
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'This demo uses the exact widgets you specified. '
                          'Tap items in the horizontal list to increase counts. '
                          'Tap tiles in the grid to select/deselect them. '
                          'Use the floating action button for a quick summary.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ),
                SizedBox(height: 12),

                // Card with horizontal ListView (interactive)
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    height: 150,
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Horizontal ListView — tap items'),
                        SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: listItems.length,
                            itemBuilder: (ctx, i) {
                              final taps = listTapCounts[i] ?? 0;
                              return GestureDetector(
                                onTap: () => _onListItemTap(i),
                                child: Container(
                                  width: 120,
                                  margin: EdgeInsets.symmetric(horizontal: 8),
                                  child: Card(
                                    color: Colors.white,
                                    elevation: 4,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(listItems[i], textAlign: TextAlign.center),
                                          SizedBox(height: 8),
                                          Text('Taps: $taps', style: TextStyle(fontSize: 12)),
                                          SizedBox(height: 6),
                                          ElevatedButton(
                                            onPressed: () => _onListItemTap(i),
                                            style: ElevatedButton.styleFrom(minimumSize: Size(80, 30)),
                                            child: Text('Tap'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 12),

                // Card demonstrating Stack: background, text, and an overlay badge showing total taps
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    height: 140,
                    padding: EdgeInsets.all(8),
                    child: Stack(
                      children: [
                        // background box with description
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.all(12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Stack example: badge (top-right) shows total taps from the ListView.\nTap list items to change it.',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),

                        // Positioned circular icon (top-left)
                        Positioned(
                          left: 12,
                          top: 12,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.indigo,
                            child: Icon(Icons.touch_app, color: Colors.white),
                          ),
                        ),

                        // Badge in top-right showing total list taps (overlapping)
                        Positioned(
                          right: 12,
                          top: 12,
                          child: _buildBadge(totalListTaps),
                        ),

                        // Small button overlapping bottom-right that shows a quick message
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final message = 'Taps: $totalListTaps • Selected tiles: $totalGridSelected';
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), duration: Duration(milliseconds: 900)));
                            },
                            icon: Icon(Icons.info_outline),
                            label: Text('Quick'),
                            style: ElevatedButton.styleFrom(minimumSize: Size(90, 36)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 10),
                Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('GridView tiles — tap to select/deselect')),
                SizedBox(height: 8),
              ]),
            ),
          ),

          // GridView inside a sliver adapter (so it scrolls together)
          SliverToBoxAdapter(
            child: Container(
              height: 360, // fixed so GridView can layout inside sliver
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: GridView.builder(
                    physics: BouncingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: gridItems.length,
                    itemBuilder: (ctx, i) {
                      final selected = selectedGrid.contains(i);
                      return GestureDetector(
                        onTap: () => _onGridTileTap(i),
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: selected ? Colors.indigo.shade50 : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 4),
                            ],
                            border: selected ? Border.all(color: Colors.indigo, width: 2) : null,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(selected ? Icons.check_circle : Icons.crop_square, size: 36, color: selected ? Colors.indigo : Colors.grey),
                                SizedBox(height: 8),
                                Text(gridItems[i], style: TextStyle(fontWeight: FontWeight.bold)),
                                SizedBox(height: 6),
                                Text(selected ? 'Selected' : 'Tap to select', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Sliver list of summary tiles (shows counts)
          SliverPadding(
            padding: EdgeInsets.all(12),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(Icons.analytics)),
                    title: Text('Totals'),
                    subtitle: Text('List taps: $totalListTaps • Selected tiles: $totalGridSelected'),
                    trailing: ElevatedButton(
                      child: Text('Reset'),
                      onPressed: () {
                        // Reset all data
                        setState(() {
                          listTapCounts.clear();
                          selectedGrid.clear();
                        });
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reset done'), duration: Duration(milliseconds: 900)));
                      },
                    ),
                  ),
                ),
                SizedBox(height: 80), // give space at bottom for FAB
              ]),
            ),
          ),
        ],
      ),

      // Floating action shows the summary dialog
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSummaryDialog,
        icon: Icon(Icons.summarize),
        label: Text('Summary'),
      ),
    );
  }
}
