class ServiceRequest {
  final int id;
  final int client;
  final String clientEmail;
  final int? provider;
  final String? providerEmail;
  final String address;
  final String scheduledTime;
  final String status;
  final double totalPrice;
  final String createdAt;

  ServiceRequest({
    required this.id,
    required this.client,
    required this.clientEmail,
    this.provider,
    this.providerEmail,
    required this.address,
    required this.scheduledTime,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'],
      client: json['client'],
      clientEmail: json['client_email'] ?? '',
      provider: json['provider'],
      providerEmail: json['provider_email'],
      address: json['address'],
      scheduledTime: json['scheduled_time'],
      status: json['status'],
      totalPrice: double.parse(json['total_price'].toString()),
      createdAt: json['created_at'],
    );
  }
}