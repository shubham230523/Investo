import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';

class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: 10,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.grey.shade200,
              child: const Text('S'),
            ),
            title: Text('Stock Name $index'),
            subtitle: Text('Sector $index'),
            trailing: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹1,234.56', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('+1.2%', style: TextStyle(color: Colors.green, fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }
}
