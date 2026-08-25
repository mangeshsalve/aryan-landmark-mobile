/// Matches openapi.yaml `components.schemas.UploadUrlResponse.data`
/// exactly — the short-lived R2 upload authorization returned by
/// `POST /attachments/upload-url`.
class UploadAuthorization {
  const UploadAuthorization({required this.uploadUrl, required this.r2ObjectKey, required this.expiresIn});

  final String uploadUrl;
  final String r2ObjectKey;
  final int expiresIn;

  factory UploadAuthorization.fromJson(Map<String, dynamic> json) {
    return UploadAuthorization(
      uploadUrl: json['uploadUrl'] as String,
      r2ObjectKey: json['r2ObjectKey'] as String,
      expiresIn: (json['expiresIn'] as num).toInt(),
    );
  }
}
