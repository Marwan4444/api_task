import 'package:flutter/material.dart';
import '../../../../core/services/url_lancher/url_lancher_service.dart';

class RepoDialogWidget extends StatelessWidget {
  final String repoName;
  final String repoUrl;
  final String ownerName;
  final String ownerUrl;

  const RepoDialogWidget({
    super.key,
    required this.repoName,
    required this.repoUrl,
    required this.ownerName,
    required this.ownerUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        repoName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Where would you like to go?'),
          const SizedBox(height: 8),
          Text('Owner: $ownerName', style: const TextStyle(color: Colors.grey)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.of(context).pop();
            if (repoUrl.isNotEmpty) {
              await UrlLauncherService.launch(repoUrl);
            }
          },
          child: const Text('Repository Link'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(context).pop();
            if (ownerUrl.isNotEmpty) {
              await UrlLauncherService.launch(ownerUrl);
            }
          },
          child: const Text('Owner Profile Link'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}
