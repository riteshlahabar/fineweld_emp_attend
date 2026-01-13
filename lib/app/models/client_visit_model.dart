class ClientVisit {
  final String? id;
  final String clientName;
  final String address;
  final String time;

  ClientVisit({
    this.id,
    required this.clientName,
    required this.address,
    required this.time,
  });

  // Convert to JSON for API
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'client_name': clientName,
      'address': address,
      'time': time,
    };
  }

  // Create from JSON
  factory ClientVisit.fromJson(Map<String, dynamic> json) {
    return ClientVisit(
      id: json['id']?.toString(),
      clientName: json['client_name'] ?? '',
      address: json['address'] ?? '',
      time: json['time'] ?? '',
    );
  }

  // Create empty visit
  factory ClientVisit.empty() {
    return ClientVisit(
      clientName: '',
      address: '',
      time: '',
    );
  }

  // Copy with
  ClientVisit copyWith({
    String? id,
    String? clientName,
    String? address,
    String? time,
  }) {
    return ClientVisit(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      address: address ?? this.address,
      time: time ?? this.time,
    );
  }

  // Validation
  bool isValid() {
    return clientName.trim().isNotEmpty &&
        address.trim().isNotEmpty &&
        time.trim().isNotEmpty;
  }
}
