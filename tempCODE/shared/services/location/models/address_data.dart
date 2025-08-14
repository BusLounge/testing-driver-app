class AddressData {
  final String? name;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final String? formattedAddress;

  AddressData({
    this.name,
    this.street,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.formattedAddress,
  });

  factory AddressData.fromMap(Map<String, dynamic> map) {
    return AddressData(
      name: map['name'],
      street: map['street'],
      city: map['city'],
      state: map['state'],
      country: map['country'],
      postalCode: map['postalCode'],
      formattedAddress: map['formattedAddress'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'formattedAddress': formattedAddress,
    };
  }
}