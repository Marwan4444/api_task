import 'package:flutter/material.dart';
import '../../data/models/repo_model.dart';
import 'repo_dialog_widget.dart';

class RepoItemWidget extends StatelessWidget {
  final RepoModel repo;

  const RepoItemWidget({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    // Light green background if fork is false, white background otherwise
    final backgroundColor = !repo.fork ? const Color(0xFFE8F5E9) : Colors.white;

    return Card(
      color: backgroundColor,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade200,
          width: 0.8,
        ),
      ),
      child: InkWell(
        onLongPress: () {
          showDialog(
            context: context,
            builder: (ctx) => RepoDialogWidget(
              repoName: repo.name,
              repoUrl: repo.repoUrl,
              ownerName: repo.ownerName,
              ownerUrl: repo.ownerUrl,
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      repo.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  if (repo.fork)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        border: Border.all(color: Colors.amber.shade200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Forked',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                repo.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.account_circle,
                      size: 16, color: Colors.blueGrey),
                  const SizedBox(width: 4),
                  Text(
                    repo.ownerName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
