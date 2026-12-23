/// One local person using Hobby Hunt. Each profile has its own artwork gallery.
class UserProfile {
  final String id;
  final String name;

  const UserProfile({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    return UserProfile(id: id, name: name.trim().isEmpty ? id : name.trim());
  }
}
