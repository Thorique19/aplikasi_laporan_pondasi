// functions/src/index.ts

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

// Interface untuk mendefinisikan bentuk data yang kita harapkan
interface RegistrationData {
  email: string;
  nama: string;
  lokasiPondasi: string;
  requestId: string;
}

// Inisialisasi Firebase Admin SDK
admin.initializeApp();

// Helper function untuk generate password acak
const generateRandomPassword = (length: number): string => {
  const chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  let password = "";
  for (let i = 0; i < length; i++) {
    password += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return password;
};


// --- INI FUNGSI UTAMA KITA ---
export const processRegistration = functions.https.onCall(async (data, context) => {

  // Beri tahu TypeScript bahwa 'data' memiliki bentuk seperti 'RegistrationData'
  const requestData = data as unknown as RegistrationData;

  // 1. Ambil data yang dikirim dari aplikasi Flutter (sekarang dari requestData)
  const email = requestData.email;
  const nama = requestData.nama;
  const lokasiPondasi = requestData.lokasiPondasi;
  const requestId = requestData.requestId;


  // Validasi sederhana
  if (!email || !nama || !lokasiPondasi || !requestId) {
    throw new functions.https.HttpsError("invalid-argument", "Data tidak lengkap.");
  }

  // 2. Buat password acak
  const password = generateRandomPassword(10);

  try {
    // 3. Buat user baru di Firebase Authentication
    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
      displayName: nama,
    });

    // 4. Simpan data profil user di Firestore
    await admin.firestore().collection("users").doc(userRecord.uid).set({
      email: email,
      nama: nama,
      lokasiPondasi: lokasiPondasi,
      role: "guru", // Set role sebagai guru
      status: "Aktif",
    });

    // 5. Hapus data dari koleksi pendaftaran
    await admin.firestore().collection("registration_requests").doc(requestId).delete();

    // TODO: Tambahkan logika pengiriman email berisi password di sini
    // (Menggunakan layanan seperti SendGrid atau Nodemailer)

    // 6. Kirim kembali pesan sukses ke aplikasi Flutter
    return { 
      status: "success", 
      message: `Akun untuk ${nama} berhasil dibuat.`,
      // JANGAN PERNAH KIRIM PASSWORD KEMBALI KE APLIKASI
    };

  } catch (error: any) {
    console.error("Error creating user:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});