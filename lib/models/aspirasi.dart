class Aspirasi {
  final int? id;
  final String nama_mahasiswa;
  final String fakultas;
  final String jurusan;
  final String aspirasi;
  final String status;

  Aspirasi({this.id, required this.nama_mahasiswa, required this.fakultas, required this.jurusan, required this.aspirasi, required this.status});

  Map<String, dynamic> toMap() {
    return {'id': id, 'nama_mahasiswa': nama_mahasiswa, 'fakultas': fakultas, 'jurusan': jurusan, 'aspirasi': aspirasi, 'status': status};
  }

  factory Aspirasi.fromMap(Map<String, dynamic> map) {
    return Aspirasi(id: map['id'], nama_mahasiswa: map['nama_mahasiswa'], fakultas: map['fakultas'], jurusan: map['jurusan'], aspirasi: map['aspirasi'], status: map['status']);
  }
}
