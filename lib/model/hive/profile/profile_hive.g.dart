// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_hive.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProfileHiveAdapter extends TypeAdapter<ProfileHive> {
  @override
  final int typeId = 3;

  @override
  ProfileHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProfileHive(
      idUser: fields[0] as int?,
      username: fields[1] as String?,
      pin2: fields[2] as String?,
      empName: fields[3] as String?,
      email: fields[4] as String?,
      resignDate: fields[5] as dynamic,
      position: fields[6] as String?,
      office: fields[7] as String?,
      telegramId: fields[8] as int?,
      company: fields[9] as String?,
      pathPhoto: fields[10] as String?,
      officeDesc: fields[11] as dynamic,
      regional: fields[12] as String?,
      idEmployee: fields[13] as int?,
      locationPermissionRequired: fields[14] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, ProfileHive obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.idUser)
      ..writeByte(1)
      ..write(obj.username)
      ..writeByte(2)
      ..write(obj.pin2)
      ..writeByte(3)
      ..write(obj.empName)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.resignDate)
      ..writeByte(6)
      ..write(obj.position)
      ..writeByte(7)
      ..write(obj.office)
      ..writeByte(8)
      ..write(obj.telegramId)
      ..writeByte(9)
      ..write(obj.company)
      ..writeByte(10)
      ..write(obj.pathPhoto)
      ..writeByte(11)
      ..write(obj.officeDesc)
      ..writeByte(12)
      ..write(obj.regional)
      ..writeByte(13)
      ..write(obj.idEmployee)
      ..writeByte(14)
      ..write(obj.locationPermissionRequired);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
