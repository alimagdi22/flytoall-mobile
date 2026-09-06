class ApiResponse<T> {
  final int status;
  final String? message;
  final T? data;

  ApiResponse({
    required this.status,
    this.message,
    this.data,
  });

  bool get isSuccess => status == 0;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? create,
  ) {
    return ApiResponse<T>(
      status: json['status'] ?? -1,
      message: json['message'] as String?,
      data: json['returnObject'] != null && create != null
          ? create(json['returnObject'])
          : null,
    );
  }
}
