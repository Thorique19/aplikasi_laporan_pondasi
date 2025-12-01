// functions/src/index.ts

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import * as nodemailer from "nodemailer";

// Inisialisasi admin HANYA di global scope
admin.initializeApp();

// Interface dan helper Boleh di global scope
interface RegistrationData {
  email: string;
  nama: string;
  username: string;
  lokasiPondasi: string;
  requestId: string;
  provinsi: string;
  tahunDimulai: string;
  koordinator: string;
}

// Tambahkan : string untuk return type
const generateRandomPassword = (length: number): string => { 
  const chars = "abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let password = "";
  for (let i = 0; i < length; i++) {
    password += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return password; // Pastikan ada return value
};


// --- FUNGSI UTAMA DENGAN PERBAIKAN FINAL ---
export const processRegistrationAndSendEmail = functions.https.onCall(async (data, context) => {
  
  // 1. Cek Autentikasi Admin (Gunakan 'as any' untuk bypass linter)
  const auth = (context as any).auth;
  if (!auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Fungsi ini harus dipanggil saat sudah login.');
  }

  // 2. Cek Role Admin dari Firestore (Logika yang benar)
  const adminUid = auth.uid;
  const adminDoc = await admin.firestore().collection('users').doc(adminUid).get();
  
  if (!adminDoc.exists || adminDoc.data()?.role !== 'admin') {
    throw new functions.https.HttpsError('permission-denied', 'Hanya admin yang dapat menjalankan fungsi ini.');
  }

  // 3. Inisialisasi Email Transporter DI DALAM FUNGSI (Anti-crash)
  const emailConfig = functions.config().email;
  if (!emailConfig || !emailConfig.user || !emailConfig.pass) {
    console.error("Konfigurasi email (email.user, email.pass) tidak ditemukan.");
    throw new functions.https.HttpsError('internal', 'Konfigurasi server email tidak lengkap.');
  }

  const mailTransport = nodemailer.createTransport({
    service: "gmail",
    auth: {
      user: emailConfig.user,
      pass: emailConfig.pass,
    },
  });

  // 4. Ambil data (Gunakan 'as any as' untuk bypass linter)
  const requestData = data as any as RegistrationData;
  const { email, nama, username, lokasiPondasi, requestId, provinsi, tahunDimulai, koordinator } = requestData;

  if (!email || !nama || !username || !requestId) {
    throw new functions.https.HttpsError("invalid-argument", "Data penting tidak lengkap.");
  }

  const password = generateRandomPassword(8);

  // 5. Jalankan Logika Utama
  try {
    const userRecord = await admin.auth().createUser({ email, password, displayName: nama });
    const userProfile = { uid: userRecord.uid, nama, username, email, role: "guru", status: "Aktif", lokasiPondasi, provinsi, tahunDimulai, koordinator };
    
    const batch = admin.firestore().batch();
    const userDocRef = admin.firestore().collection("users").doc(userRecord.uid);
    batch.set(userDocRef, userProfile);
    const requestDocRef = admin.firestore().collection("registration_requests").doc(requestId);
    batch.delete(requestDocRef);
    await batch.commit();

    // 6. Kirim Email
    const mailOptions = {
        from: '"Yayasan APII PAUD" <noreply@firebase.com>',
        to: email,
        subject: 'Selamat! Akun Anda Telah Diaktifkan',
        html: `<h2>Selamat Datang, ${nama}!</h2><p>Admin telah menyetujui pendaftaran Anda. Anda sekarang dapat login menggunakan kredensial berikut:</p><p><b>Username:</b> ${username}</p><p><b>Password Sementara:</b> ${password}</p><p>Harap segera ganti password Anda setelah login pertama kali demi keamanan.</p><br><p>Terima kasih,</p><p><b>Tim Yayasan APII PAUD</b></p>`,
    };

    await mailTransport.sendMail(mailOptions);
    console.log(`Email berhasil dikirim ke: ${email}`);
    
    return { status: "success", message: `Akun untuk ${nama} berhasil dibuat dan email telah dikirim.` };

  } catch (error: any) {
    console.error("Error saat memproses pendaftaran:", error);
    const errorMessage = (error as Error).message || 'Terjadi error internal.';
    throw new functions.https.HttpsError("internal", errorMessage);
  }
});