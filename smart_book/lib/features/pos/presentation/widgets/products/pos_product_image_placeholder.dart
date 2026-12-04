import 'package:smart_book/features/pos/auth_exports.dart';

class POSProductImagePlaceholder extends StatelessWidget {
  const POSProductImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, color: Colors.grey, size: 32),
          SizedBox(height: 4),
          SmartText(
            LanguageKeys.addImage,
            fontSize: 10,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}