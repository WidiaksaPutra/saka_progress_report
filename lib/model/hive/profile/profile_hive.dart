import 'package:hive/hive.dart';

part 'profile_hive.g.dart';

//  flutter packages pub run build_runner build
@HiveType(typeId: 3)
class ProfileHive extends HiveObject {
  @HiveField(0)
  final int? idUser;
  @HiveField(1)
  final String? username;
  @HiveField(2)
  final String? pin2;
  @HiveField(3)
  final String? empName;
  @HiveField(4)
  final String? email;
  @HiveField(5)
  final dynamic resignDate;
  @HiveField(6)
  final String? position;
  @HiveField(7)
  final String? office;
  @HiveField(8)
  final int? telegramId;
  @HiveField(9)
  final String? company;
  @HiveField(10)
  final String? pathPhoto;
  @HiveField(11)
  final dynamic officeDesc;
  @HiveField(12)
  final String? regional;
  @HiveField(13)
  final int? idEmployee;
  @HiveField(14)
  final bool? locationPermissionRequired;

  ProfileHive({
    required this.idUser,
    required this.username,
    required this.pin2,
    required this.empName,
    required this.email,
    required this.resignDate,
    required this.position,
    required this.office,
    required this.telegramId,
    required this.company,
    required this.pathPhoto,
    required this.officeDesc,
    required this.regional,
    required this.idEmployee,
    required this.locationPermissionRequired,
  });
}
