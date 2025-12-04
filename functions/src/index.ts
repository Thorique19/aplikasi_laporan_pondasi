// functions/src/index.ts

import * as functions from "firebase-functions/v1"; 
import * as admin from "firebase-admin";
import * as nodemailer from "nodemailer";

admin.initializeApp();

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

const generateRandomPassword = (length: number): string => { 
  const chars = "abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let password = "";
  for (let i = 0; i < length; i++) {
    password += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return password;
};

// --- FUNGSI 1: PROSES PENDAFTARAN, KIRIM EMAIL & UPDATE MASTER DATA ---

export const processRegistrationAndSendEmail = functions
  .region('asia-southeast2') 
  .https.onCall(async (data: any, context: functions.https.CallableContext) => {
  
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Wajib login.');
  }

  const adminUid = context.auth.uid;
  const adminDoc = await admin.firestore().collection('users').doc(adminUid).get();
  
  if (!adminDoc.exists || adminDoc.data()?.role !== 'admin') {
    throw new functions.https.HttpsError('permission-denied', 'Hanya admin.');
  }

  const emailConfig = functions.config().email;
  // Pastikan config email sudah diset di Firebase Functions Environment
  // firebase functions:config:set email.user="..." email.pass="..."
  
  // Jika config belum ada, skip pengiriman email tapi tetap proses akun (untuk dev)
  const mailTransport = (emailConfig && emailConfig.user && emailConfig.pass) 
    ? nodemailer.createTransport({
        service: "gmail",
        auth: { user: emailConfig.user, pass: emailConfig.pass },
      }) 
    : null;

  const requestData = data as RegistrationData;
  const { email, nama, username, lokasiPondasi, requestId, provinsi, tahunDimulai, koordinator } = requestData;

  if (!email || !nama || !username || !requestId) {
    throw new functions.https.HttpsError("invalid-argument", "Data tidak lengkap.");
  }

  const password = generateRandomPassword(8);

  try {
    // 1. Buat User di Firebase Auth
    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
      displayName: nama,
    });
    
    // 2. Siapkan Batch Write ke Firestore
    const batch = admin.firestore().batch();
    
    // A. Simpan Profil User
    const userProfile = { 
      uid: userRecord.uid, 
      nama, username, email, 
      role: "guru", status: "Aktif", 
      lokasiPondasi, provinsi, tahunDimulai, koordinator,
      createdAt: admin.firestore.FieldValue.serverTimestamp()
    };
    const userDocRef = admin.firestore().collection("users").doc(userRecord.uid);
    batch.set(userDocRef, userProfile);
    
    // B. Hapus Request Pendaftaran
    const requestDocRef = admin.firestore().collection("registration_requests").doc(requestId);
    batch.delete(requestDocRef);

    // C. --- UPDATE OTOMATIS MASTER DATA ---
    // Tambahkan Lokasi ke Master Data (Array Union mencegah duplikat)
    if (lokasiPondasi) {
      const masterLokasiRef = admin.firestore().collection('master_data').doc('lokasi');
      batch.set(masterLokasiRef, {
        list: admin.firestore.FieldValue.arrayUnion(lokasiPondasi)
      }, { merge: true });
    }

    // Tambahkan Koordinator ke Master Data
    if (koordinator) {
      const masterKoorRef = admin.firestore().collection('master_data').doc('koordinator');
      batch.set(masterKoorRef, {
        list: admin.firestore.FieldValue.arrayUnion(koordinator)
      }, { merge: true });
    }
    // -------------------------------------
    
    // Eksekusi Batch
    await batch.commit();

    // 3. Kirim Email (Jika transporter ada)
    if (mailTransport) {
        const mailOptions = {
            from: '"Pondasi Data" <noreply@pondasi.id>',
            to: email,
            subject: 'Akun PONDASI Anda Telah Aktif',
          html: `
          <!DOCTYPE html>
          <html>
          <head>
            <meta charset="utf-8">
            <style>
              body { font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif; background-color: #F4F6F8; margin: 0; padding: 0; }
              .container { max-width: 600px; margin: 40px auto; background-color: #ffffff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
              .header { background: linear-gradient(135deg, #004D40 0%, #00796B 100%); padding: 40px 20px; text-align: center; position: relative; }
              .header-title { color: #ffffff; font-size: 28px; font-weight: 800; margin: 0; letter-spacing: 2px; }
              .header-subtitle { color: rgba(255,255,255,0.9); font-size: 14px; margin-top: 5px; font-weight: 400; }
              .accent-line { width: 60px; height: 4px; background-color: #FFC107; margin: 20px auto 0; border-radius: 2px; }
              .content { padding: 40px 30px; color: #333333; line-height: 1.6; }
              .greeting { font-size: 22px; color: #00796B; font-weight: 700; margin-bottom: 20px; }
              .card-login { background-color: #F9FAFB; border: 1px solid #E0E0E0; border-radius: 12px; padding: 25px; margin: 30px 0; border-left: 5px solid #FFC107; }
              .label { font-size: 12px; text-transform: uppercase; color: #757575; font-weight: 600; letter-spacing: 0.5px; margin-bottom: 4px; }
              .value { font-size: 18px; font-family: 'Courier New', Courier, monospace; color: #212121; font-weight: 600; }
              .password-value { font-size: 24px; font-family: 'Courier New', Courier, monospace; color: #D32F2F; font-weight: 700; letter-spacing: 1px; }
              .divider { height: 1px; background-color: #EEEEEE; margin: 15px 0; }
              .footer { background-color: #FAFAFA; padding: 20px; text-align: center; font-size: 12px; color: #9E9E9E; border-top: 1px solid #EEEEEE; }
              .btn-link { display: inline-block; margin-top: 20px; padding: 12px 24px; background-color: #00796B; color: #ffffff; text-decoration: none; border-radius: 8px; font-weight: 600; font-size: 14px; }
            </style>
          </head>
          <body>
            <div class="container">
              <div class="header">
                <h1 class="header-title">PONDASI</h1>
                <p class="header-subtitle">Pondok Cerdas Indonesia</p>
                <div class="accent-line"></div>
              </div>

              <div class="content">
                <div class="greeting">Halo, ${nama}</div>
                <p>Selamat! Permohonan pendaftaran akun Anda sebagai Guru telah disetujui oleh Administrator.</p>
                <p>Berikut adalah kredensial akses eksklusif Anda untuk masuk ke dalam aplikasi:</p>

                <div class="card-login">
                  <div class="label">Username</div>
                  <div class="value">${username}</div>
                  
                  <div class="divider"></div>
                  
                  <div class="label">Password Sementara</div>
                  <div class="password-value">${password}</div>
                </div>

                <p style="font-size: 14px; color: #616161;">
                  <strong style="color: #D32F2F;">Penting:</strong> Demi keamanan data, mohon segera ubah password ini melalui menu <i>Pengaturan Akun</i> setelah Anda berhasil masuk untuk pertama kalinya.
                </p>
                
                <div style="text-align: center;">
                  <p style="margin-top: 30px; font-size: 14px; color: #00796B; font-weight: 600;">Selamat Mengabdi & Berkarya!</p>
                </div>
              </div>

              <div class="footer">
                &copy; ${new Date().getFullYear()} Pondasi Data. All rights reserved.<br>
                Pesan ini dikirim secara otomatis, mohon jangan membalas email ini.
              </div>
            </div>
          </body>
          </html>
          `,
        };
        await mailTransport.sendMail(mailOptions);
    }
    
    return { status: "success", message: `Akun ${nama} berhasil dibuat & Master Data diperbarui.` };

  } catch (error: any) {
    console.error("Error:", error);
    if (error.code === 'auth/email-already-exists') {
       throw new functions.https.HttpsError("already-exists", "Email sudah terdaftar.");
    }
    throw new functions.https.HttpsError("internal", error.message || "Terjadi kesalahan server");
  }
});

// --- FUNGSI 2: NOTIFIKASI ---
export const sendAnnouncementNotification = functions
  .region('asia-southeast2')
  .firestore.document('pengumuman/{docId}')
  .onCreate(async (snapshot, context) => {
    const announcement = snapshot.data();
    const judul = announcement.judul || 'Info Baru';
    const isi = announcement.isi || 'Cek aplikasi untuk detail.';

    const message = {
      notification: { title: `📢 ${judul}`, body: isi },
      android: {
        priority: 'high' as const,
        notification: {
          channelId: 'fcm_default_channel',
          defaultSound: true,
          priority: 'high' as const,
        }
      },
      topic: 'pengumuman',
    };

    try {
      await admin.messaging().send(message);
      return { success: true };
    } catch (error) {
      console.error('Gagal notif:', error);
      return { success: false };
    }
  });

// --- FUNGSI 3: HAPUS AKUN TOTAL (AUTH + FIRESTORE + STORAGE) ---
export const deleteUserAccount = functions
  .region('asia-southeast2')
  .https.onCall(async (data: any, context: functions.https.CallableContext) => {
    
    // 1. Cek Keamanan: Pastikan yang request adalah Admin
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'Wajib login.');
    }
    const adminUid = context.auth.uid;
    const adminDoc = await admin.firestore().collection('users').doc(adminUid).get();
    if (!adminDoc.exists || adminDoc.data()?.role !== 'admin') {
      throw new functions.https.HttpsError('permission-denied', 'Hanya admin yang boleh menghapus akun.');
    }

    const targetUid = data.uid;
    if (!targetUid) {
      throw new functions.https.HttpsError('invalid-argument', 'UID target tidak ditemukan.');
    }

    try {
      console.log(`Memulai penghapusan akun untuk UID: ${targetUid}`);

      // 2. Hapus User dari Firebase Authentication
      await admin.auth().deleteUser(targetUid);
      console.log('User dihapus dari Auth.');

      // 3. Hapus User Profile dari Firestore
      await admin.firestore().collection('users').doc(targetUid).delete();
      console.log('Dokumen user dihapus dari Firestore.');

      // 4. (Opsional) Hapus Foto Profil dari Storage
      // Kita coba hapus, jika gagal (misal tidak punya foto) kita abaikan errornya
      try {
        const bucket = admin.storage().bucket();
        await bucket.file(`profile_images/${targetUid}.jpg`).delete();
        console.log('Foto profil dihapus.');
      } catch (e) {
        console.log('Tidak ada foto profil atau gagal hapus foto (aman diabaikan).');
      }

      return { message: 'Akun guru berhasil dihapus permanen (Auth & Data).' };

    } catch (error: any) {
      console.error("Gagal menghapus user:", error);
      throw new functions.https.HttpsError("internal", error.message || "Gagal menghapus akun.");
    }
  });