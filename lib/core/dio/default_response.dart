class DefaultResponse {
  final dynamic data;
  final int status;
  final String message;

  DefaultResponse({
    this.data,
    required this.status,
    required this.message,
  });

  factory DefaultResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return DefaultResponse(
        data: json['data'] ?? json,
        status: int.tryParse(
              (json['status'] ?? json['statusCode'] ?? '0').toString(),
            ) ??
            0,
        message: json['message']?.toString() ?? 'Operation completed.',
      );
    } else {
      return DefaultResponse(
        data: json,
        status: 200,
        message: 'Success',
      );
    }
  }
}
