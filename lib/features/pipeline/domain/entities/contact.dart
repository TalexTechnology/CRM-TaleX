import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  const Contact({
    required this.name,
    this.company = '',
    this.phone = '',
    this.email = '',
  });

  final String name;
  final String company;
  final String phone;
  final String email;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  Contact copyWith({String? name, String? company, String? phone, String? email}) =>
      Contact(
        name: name ?? this.name,
        company: company ?? this.company,
        phone: phone ?? this.phone,
        email: email ?? this.email,
      );

  @override
  List<Object?> get props => [name, company, phone, email];
}
