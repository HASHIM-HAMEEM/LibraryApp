const { initializeApp } = require('firebase/app');
const { getFirestore, collection, doc, setDoc, addDoc, serverTimestamp } = require('firebase/firestore');

// Your web app's Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyDhZEmFLE7K50uKX1a0dDOuQy2iSmbxbVQ",
  authDomain: "iqralibrary2025.firebaseapp.com",
  projectId: "iqralibrary2025",
  storageBucket: "iqralibrary2025.firebasestorage.app",
  messagingSenderId: "572676592022",
  appId: "1:572676592022:web:fade189e19a7a3bec1cdb7",
  measurementId: "G-6NWJKSPY51"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

async function createTestData() {
  try {
    // Create test admin user
    await setDoc(doc(collection(db, 'user_profiles'), 'admin_001'), {
      email: 'admin@iqralibrary.com',
      name: 'Library Admin',
      phone: '+1234567890',
      role: 'admin',
      status: 'verified',
      is_active: true,
      profile_picture_url: null,
      subscription_status: 'active',
      subscription_type: 'monthly',
      subscription_start: serverTimestamp(),
      subscription_end: serverTimestamp(),
      qr_token: null,
      qr_token_expires_at: null,
      last_qr_generated_at: null,
      created_at: serverTimestamp(),
      updated_at: serverTimestamp(),
    });
    
    console.log('Admin user created successfully');
    
    // Create test student user
    await setDoc(doc(collection(db, 'user_profiles'), 'student_001'), {
      email: 'student@iqralibrary.com',
      name: 'Test Student',
      phone: '+1987654321',
      role: 'student',
      status: 'verified',
      is_active: true,
      profile_picture_url: null,
      subscription_status: 'active',
      subscription_type: 'weekly',
      subscription_start: serverTimestamp(),
      subscription_end: serverTimestamp(),
      qr_token: 'qr_1234567890_student_001',
      qr_token_expires_at: serverTimestamp(),
      last_qr_generated_at: serverTimestamp(),
      created_at: serverTimestamp(),
      updated_at: serverTimestamp(),
    });
    
    console.log('Student user created successfully');
    
    // Create sample attendance logs
    await addDoc(collection(db, 'attendance_logs'), {
      user_id: 'student_001',
      visit_type: 'entry',
      timestamp: serverTimestamp(),
      scanned_by: 'admin_001',
    });
    
    await addDoc(collection(db, 'attendance_logs'), {
      user_id: 'student_001',
      visit_type: 'exit',
      timestamp: serverTimestamp(),
      scanned_by: 'admin_001',
    });
    
    console.log('Attendance logs created successfully');
    
    // Create sample notifications
    await addDoc(collection(db, 'notifications'), {
      user_id: 'student_001',
      title: 'Welcome to Iqra Library',
      message: 'Your account has been approved. You can now access all library services.',
      type: 'info',
      is_read: false,
      created_at: serverTimestamp(),
    });
    
    await addDoc(collection(db, 'notifications'), {
      user_id: 'student_001',
      title: 'Subscription Expiring Soon',
      message: 'Your weekly subscription will expire in 2 days. Please renew to continue accessing library services.',
      type: 'warning',
      is_read: false,
      created_at: serverTimestamp(),
    });
    
    console.log('Notifications created successfully');
    console.log('All test data has been created in Firebase!');
  } catch (error) {
    console.error('Error creating test data:', error);
  }
}

createTestData();
