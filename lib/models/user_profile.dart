import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({this.name = '', this.city = '', this.phone = ''});

  final String name;
  final String city;
  final String phone;

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        name: map['name'] as String? ?? '',
        city: map['city'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'name': name, 'city': city, 'phone': phone};

  @override
  List<Object?> get props => [name, city, phone];
}
