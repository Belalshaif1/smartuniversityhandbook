import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import * as nodemailer from "nodemailer";

admin.initializeApp();

// إعداد بيانات البريد الذي سيُرسل OTP
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "your-email@gmail.com", // بريد الإرسال
    pass: "your-app-password", // كلمة مرور تطبيق Gmail (App Password)
  },
});

export const sendOtpToEmail = functions.https.onCall(async (data, context) => {
  const email = (data as any).email;
  if (!email) {
    throw new functions.https.HttpsError("invalid-argument", "Email is required");
  }

  // توليد كود OTP عشوائي من 4 أرقام
  const otp = Math.floor(1000 + Math.random() * 9000).toString();

  // حفظ الكود في Firestore مع وقت الإنشاء
  await admin.firestore().collection("emailOtps").doc(email).set({
    otp: otp,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // إرسال البريد
  const mailOptions = {
    from: "Your App <your-email@gmail.com>",
    to: email,
    subject: "رمز التحقق لحسابك",
    text: `رمز التحقق الخاص بك هو: ${otp}`,
    html: `<h3>رمز التحقق الخاص بك هو:</h3><h1>${otp}</h1>`,
  };

  await transporter.sendMail(mailOptions);

  return { success: true, message: "OTP sent successfully" };
});
