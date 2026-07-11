import '../../../../core/data/models/database_model.dart';

class RepoModel implements DatabaseModel {
  final int? id;
  final String name;
  final String description;
  final String ownerName;
  final bool fork;
  final String repoUrl;
  final String ownerUrl;

  RepoModel({
    this.id,
    required this.name,
    required this.description,
    required this.ownerName,
    required this.fork,
    required this.repoUrl,
    required this.ownerUrl,
  });

  /// Factory constructor to parse RepoModel from GitHub API JSON response
  factory RepoModel.fromJson(Map<String, dynamic> json) {
    final ownerMap = json['owner'] as Map<String, dynamic>? ?? {};
    return RepoModel(
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? 'No description available',
      ownerName: ownerMap['login'] as String? ?? '',
      fork: json['fork'] as bool? ?? false,
      repoUrl: json['html_url'] as String? ?? '',
      ownerUrl: ownerMap['html_url'] as String? ?? '',
    );
  }

  /// Convert RepoModel to a Map for SQLite insertion
  @override
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'ownerName': ownerName,
      'fork': fork ? 1 : 0,
      'repoUrl': repoUrl,
      'ownerUrl': ownerUrl,
    };
  }

  /// Create RepoModel from SQLite Database Map
  factory RepoModel.fromMap(Map<String, dynamic> map) {
    return RepoModel(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      fork: (map['fork'] as int? ?? 0) == 1,
      repoUrl: map['repoUrl'] as String? ?? '',
      ownerUrl: map['ownerUrl'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepoModel &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          description == other.description &&
          ownerName == other.ownerName &&
          fork == other.fork &&
          repoUrl == other.repoUrl &&
          ownerUrl == other.ownerUrl;

  @override
  int get hashCode =>
      name.hashCode ^
      description.hashCode ^
      ownerName.hashCode ^
      fork.hashCode ^
      repoUrl.hashCode ^
      ownerUrl.hashCode;
}
