import 'package:hive/hive.dart';

part 'quote_model.g.dart'; // agar build_runner use karna ho

@HiveType(typeId: 0)
class Quote extends HiveObject {
  @HiveField(0)
  String text;

  @HiveField(1)
  String author;

  Quote({required this.text, required this.author});
}
