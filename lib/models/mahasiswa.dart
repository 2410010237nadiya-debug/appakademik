class Mahasiswa {
  final int? id;
  final String npm;
  final String nama;
  final String tempatLahir;
  final String tanggalLahir;
  final String sex;
  final String alamat;
  final String telp;
  final String email;
  final String? photo;

  Mahasiswa({
    this.id,
    required this.npm,
    required this.nama,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.sex,
    required this.alamat,
    required this.telp,
    required this.email,
    this.photo,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      id: json['id'],
      npm: (json['NPM'] ?? json['npm'] ?? '').toString(),
      nama: (json['Nama'] ?? json['nama'] ?? '').toString(),
      tempatLahir: (json['tempat_lahir'] ?? '').toString(),
      tanggalLahir: (json['tanggal_lahir'] ?? '').toString(),
      sex: (json['sex'] ?? '').toString(),
      alamat: (json['alamat'] ?? '').toString(),
      telp: (json['telp'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      photo: json['photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'npm': npm,
      'nama': nama,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir,
      'sex': sex,
      'alamat': alamat,
      'telp': telp,
      'email': email,
      'photo': photo,
    };
  }
}