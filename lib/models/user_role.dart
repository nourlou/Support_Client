enum UserRole {
  client,
  support;

  String get label => this == UserRole.client ? 'Client' : 'Support';
}