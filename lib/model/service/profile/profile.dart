import 'dart:convert';

class Profile {
    final Meta? meta;
    final Data? data;

    Profile({
        this.meta,
        this.data,
    });

    factory Profile.fromJson(String str) => Profile.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Profile.fromMap(Map<String, dynamic> json) => Profile(
        meta: json["meta"] == null ? null : Meta.fromMap(json["meta"]),
        data: json["data"] == null ? null : Data.fromMap(json["data"]),
    );

    Map<String, dynamic> toMap() => {
        "meta": meta?.toMap(),
        "data": data?.toMap(),
    };
}

class Data {
    final int? idUser;
    final String? username;
    final String? pin2;
    final String? empName;
    final String? email;
    final dynamic resignDate;
    final String? position;
    final String? office;
    final int? telegramId;
    final String? company;
    final String? pathPhoto;
    final dynamic officeDesc;
    final String? regional;
    final int? idEmployee;
    final bool? locationPermissionRequired;

    Data({
        this.idUser,
        this.username,
        this.pin2,
        this.empName,
        this.email,
        this.resignDate,
        this.position,
        this.office,
        this.telegramId,
        this.company,
        this.pathPhoto,
        this.officeDesc,
        this.regional,
        this.idEmployee,
        this.locationPermissionRequired,
    });

    factory Data.fromJson(String str) => Data.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Data.fromMap(Map<String, dynamic> json) => Data(
        idUser: json["id_user"],
        username: json["username"],
        pin2: json["pin2"],
        empName: json["emp_name"],
        email: json["email"],
        resignDate: json["resign_date"],
        position: json["position"],
        office: json["office"],
        telegramId: json["telegram_id"],
        company: json["company"],
        pathPhoto: json["path_photo"],
        officeDesc: json["office_desc"],
        regional: json["regional"],
        idEmployee: json["id_employee"],
        locationPermissionRequired: json["location_permission_required"],
    );

    Map<String, dynamic> toMap() => {
        "id_user": idUser,
        "username": username,
        "pin2": pin2,
        "emp_name": empName,
        "email": email,
        "resign_date": resignDate,
        "position": position,
        "office": office,
        "telegram_id": telegramId,
        "company": company,
        "path_photo": pathPhoto,
        "office_desc": officeDesc,
        "regional": regional,
        "id_employee": idEmployee,
        "location_permission_required": locationPermissionRequired,
    };
}

class Meta {
    final int? code;
    final String? status;
    final String? message;

    Meta({
        this.code,
        this.status,
        this.message,
    });

    factory Meta.fromJson(String str) => Meta.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Meta.fromMap(Map<String, dynamic> json) => Meta(
        code: json["code"],
        status: json["status"],
        message: json["message"],
    );

    Map<String, dynamic> toMap() => {
        "code": code,
        "status": status,
        "message": message,
    };
}