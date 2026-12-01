import '../../utils/enums/user_statuses.dart';
import '../../utils/enums/users_table_columns.dart';

class UserModel {
  final String? id;
  final String firstName;
  final String secondName;
  final String? newFirstName;
  final String? newSecondName;
  final String email;
  final String phone;
  final String? street;
  final String? building;
  final String? apartment;
  final bool hasProfileImage;
  final bool verified;
  final String status;
  final int nameRejected;
  final int verificationRejected;
  final int pictureRejected;
  final bool admin;

  UserModel({
    this.id,
    required this.firstName,
    required this.secondName,
    this.newFirstName,
    this.newSecondName,
    required this.email,
    required this.phone,
    this.street,
    this.building,
    this.apartment,
    this.hasProfileImage = false,
    this.verified = false,
    this.status = UserStatuses.nothing,
    this.nameRejected = 0,
    this.verificationRejected = 0,
    this.pictureRejected = 0,
    this.admin = false,
  });

  UserModel copyWith({
    String? id,
    String? firstName,
    String? secondName,
    String? newFirstName,
    String? newSecondName,
    String? email,
    String? phone,
    String? street,
    String? building,
    String? apartment,
    bool? hasProfileImage,
    bool? verified,
    String? status,
    int? nameRejected,
    int? verificationRejected,
    int? pictureRejected,
    bool? admin,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      secondName: secondName ?? this.secondName,
      newFirstName: newFirstName ?? this.newFirstName,
      newSecondName: newSecondName ?? this.newSecondName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      building: building ?? this.building,
      apartment: apartment ?? this.apartment,
      hasProfileImage: hasProfileImage ?? this.hasProfileImage,
      verified: verified ?? this.verified,
      status: status ?? this.status,
      nameRejected: nameRejected ?? this.nameRejected,
      verificationRejected: verificationRejected ?? this.verificationRejected,
      pictureRejected: pictureRejected ?? this.pictureRejected,
      admin: admin ?? this.admin,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) UsersTableColumns.id: id,
      UsersTableColumns.firstName: firstName,
      UsersTableColumns.secondName: secondName,
      if (newFirstName != null) UsersTableColumns.newFirstName: newFirstName,
      if (newSecondName != null) UsersTableColumns.newSecondName: newSecondName,
      UsersTableColumns.email: email,
      UsersTableColumns.phone: phone,
      if (street != null) UsersTableColumns.street: street,
      if (building != null) UsersTableColumns.building: building,
      if (apartment != null) UsersTableColumns.apartment: apartment,
      UsersTableColumns.hasProfileImage: hasProfileImage,
      UsersTableColumns.verified: verified,
      UsersTableColumns.status: status,
      UsersTableColumns.nameRejected: nameRejected,
      UsersTableColumns.verificationRejected: verificationRejected,
      UsersTableColumns.pictureRejected: pictureRejected,
      UsersTableColumns.admin: admin,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawNameRejected = json[UsersTableColumns.nameRejected];
    final int parsedNameRejected = rawNameRejected is num
        ? rawNameRejected.toInt()
        : int.tryParse(rawNameRejected?.toString() ?? '') ?? 0;

    final rawVerificationRejected = json[UsersTableColumns.verificationRejected];
    final int parsedVerificationRejected = rawVerificationRejected is num
        ? rawVerificationRejected.toInt()
        : int.tryParse(rawVerificationRejected?.toString() ?? '') ?? 0;

    final rawPictureRejected = json[UsersTableColumns.pictureRejected];
    final int parsedPictureRejected = rawPictureRejected is num
        ? rawPictureRejected.toInt()
        : int.tryParse(rawPictureRejected?.toString() ?? '') ?? 0;

    return UserModel(
      id: json[UsersTableColumns.id] as String?,
      firstName: json[UsersTableColumns.firstName] as String? ?? "",
      secondName: json[UsersTableColumns.secondName] as String? ?? "",
      newFirstName: json[UsersTableColumns.newFirstName] as String?,
      newSecondName: json[UsersTableColumns.newSecondName] as String?,
      email: json[UsersTableColumns.email] as String? ?? "",
      phone: json[UsersTableColumns.phone] as String? ?? "",
      street: json[UsersTableColumns.street] as String?,
      building: json[UsersTableColumns.building] as String?,
      apartment: json[UsersTableColumns.apartment] as String?,
      hasProfileImage: json[UsersTableColumns.hasProfileImage] as bool? ?? false,
      verified: json[UsersTableColumns.verified] as bool? ?? false,
      status: json[UsersTableColumns.status] as String? ?? UserStatuses.nothing,
      nameRejected: parsedNameRejected,
      verificationRejected: parsedVerificationRejected,
      pictureRejected: parsedPictureRejected,
      admin: json[UsersTableColumns.admin] as bool? ?? false,
    );
  }
}