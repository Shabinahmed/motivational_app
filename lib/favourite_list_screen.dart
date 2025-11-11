import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'quote_model.dart';

class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Box<Quote> favBox;

  @override
  void initState() {
    super.initState();
    favBox = Hive.box<Quote>('favorites');
  }

  @override
  Widget build(BuildContext context) {
    final favorites = favBox.values.toList().cast<Quote>();

    return Scaffold(
      appBar: AppBar(
      title: Text(
      "Saved Quotes",
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).appBarTheme.foregroundColor, // text color dark/light mode friendly
      ),
    ),
    centerTitle: true,
    elevation: 0,
    backgroundColor: Theme.of(context).appBarTheme.backgroundColor, // theme friendly
    ),

    body: favorites.isEmpty
          ? Center(
        child: Text(
          "No favorites yet 😔",
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: favorites.length,
        itemBuilder: (_, i) {
          final q = favorites[i];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            margin: EdgeInsets.symmetric(vertical: 8),
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey[800]   // dark mode friendly tile color
                : Colors.white,       // light mode
            shadowColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.withOpacity(0.3) // subtle shadow for dark mode
                : Colors.black26,
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.blueAccent.withOpacity(0.2)
                    : Colors.blueAccent.withOpacity(0.2),
                child: Icon(Icons.format_quote,
                    color: Colors.blueAccent, size: 22),
              ),
              title: Text(
                q.text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
              subtitle: Text(
                "- ${q.author}",
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[300]
                      : Colors.grey[700],
                ),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  // 🔹 Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text("Delete Quote"),
                      content: Text("Are you sure you want to delete this quote?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop(); // dialog close
                          },
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () async {
                            await q.delete(); // delete the quote
                            setState(() {}); // refresh UI
                            Navigator.of(ctx).pop(); // close dialog
                          },
                          child: Text(
                            "Delete",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );

        },
      ),
    );
  }
}
