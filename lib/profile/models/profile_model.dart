class ProfileModel {
  String? name;
  String? mobileNumber;
  String? email;
  String? password;

  ProfileModel({this.name, this.mobileNumber, this.email, this.password});

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    name: json['name'],
    mobileNumber: json['mobile_number'],
    email: json['email'],
    password: json['password'],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "mobile_number": mobileNumber,
    "email": email,
    "password": password,
  };
}
