Nama : Raditya Disna
NIM  : 2401010147

import 'package:flutter/material.dart';

void main() {

  String nama = "Raditya Disna";
  String jurusan = "MDI";
  int semester = 4;

  int umur = 96;
  double ipk = 2.90;
  bool status = true;

  DateTime sekarang = DateTime.now();
  double pi = 3.14159;

  print("Nama      : $nama");
  print("Jurusan   : $jurusan");
  print("Semester  : $semester");
  print("Umur      : $umur");
  print("IPK       : $ipk");
  print("Status    : $status");
  print("pi : $pi");
  print("Waktu sekarang : $sekarang");

  // NULL Safety
  String? alamat = null;
  print("alamat : ${alamat ?? "Belum diisi"}");

  alamat = "Jl. Sudirman No. 123";
  
  print("alamat lengkap : $alamat");
  print("panjang string alamat : ${alamat?.length}");

  int a = 22;
  int b = 15;

  print("a + b = ${a + b}");
  print("a - b = ${a - b}");
  print("a * b = ${a * b}");
  print("a / b = ${a / b}");
  print("a % b = ${a % b}");

  String text = "app flutter app";

  print("Text asli : $text");

  print("Lowercase : ${text.toLowerCase()}");

  print("Length : ${text.length}");

  print("Contains flutter : ${text.contains("flutter")}");

  print("Substring : ${text.substring(4,11)}");

  print("Replace : ${text.replaceAll("dart","app")}");

  print("Split : ${text.split(",")}");

  

  double nilai = 85.5;
  String grade;

  if (nilai >= 85) {
    grade = "A";
  } 
  else if (nilai >= 70) {
    grade = "B";
  } 
  else if (nilai >= 60) {
    grade = "C";
  } 
  else {
    grade = "D";
  }

  print("Nilai : $nilai");
  print("Grade : $grade");

  int hari = 3;

  switch (hari) {
    case 1:
      print("Hari : Senin");
      break;

    case 2:
      print("Hari : Selasa");
      break;

    case 3:
      print("Hari : Rabu");
      break;

    case 4:
      print("Hari : Kamis");
      break;

    case 5:
      print("Hari : Jumat");
      break;

    case 6:
      print("Hari : Sabtu");
      break;

    case 7:
      print("Hari : Minggu");
      break;

    default:
      print("Hari tidak valid");
  }

}
