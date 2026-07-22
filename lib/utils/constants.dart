// API Configuration
const String apiBaseUrl = 'http://192.168.160.150:3000/api';
// For real device or emulator, change to your machine IP:
// const String apiBaseUrl = 'http://192.168.1.100:3000/api';

// App Information
const String appName = 'DesaGo';
const String appVersion = '1.0.0';
const String appDescription = 'Aplikasi Pemesanan Tiket Desa Wisata';

// Storage Keys
const String keyToken = 'token';
const String keyIsLoggedIn = 'isLoggedIn';
const String keyUserId = 'userId';
const String keyUserRole = 'userRole';
const String keyUserData = 'userData';

// Firestore Collections
const String collectionUsers = 'users';
const String collectionDesa = 'desa_wisata';
const String collectionBookings = 'bookings';
const String collectionReviews = 'reviews';
const String collectionCarts = 'carts';

// User Roles
const String roleAdmin = 'admin';
const String roleUser = 'user';
const String roleOperator = 'operator';

// Development-only admin registration code.
// For production, create/promote admins from a trusted backend or Firebase Console.
const String adminRegistrationCode = 'ARUNIKA-ADMIN-2026';

// Booking Status
const String bookingStatusPending = 'pending';
const String bookingStatusProcessing = 'processing';
const String bookingStatusConfirmed = 'confirmed';
const String bookingStatusCompleted = 'completed';
const String bookingStatusCancelled = 'cancelled';

// Payment Status
const String paymentStatusUnpaid = 'unpaid';
const String paymentStatusPaid = 'paid';
const String paymentStatusRefunded = 'refunded';

// Pagination
const int defaultPageSize = 10;
const int maxPageSize = 50;

// Time Durations
const Duration connectTimeout = Duration(seconds: 30);
const Duration receiveTimeout = Duration(seconds: 30);
