class DatabaseService {
  Future<List<Map<String, dynamic>>> getAllDesaWisata() async => [];
  Future<Map<String, dynamic>?> getDesaWisataById(String id) async => null;
  Future<List<Map<String, dynamic>>> searchDesaWisata(String query) async => [];
  Future<List<Map<String, dynamic>>> getDesaWisataByLocation(String location) async => [];
  Future<bool> addDesaWisata(Map<String, dynamic> data) async => true;
  Future<bool> updateDesaWisata(String id, Map<String, dynamic> data) async => true;
  Future<bool> deleteDesaWisata(String id) async => true;
  Future<void> incrementViewCount(String desaId) async {}
  Future<List<Map<String, dynamic>>> getHargaTiketByDesaId(String desaId) async => [];
  Future<bool> addHargaTiket(Map<String, dynamic> data) async => true;
  Future<bool> updateHargaTiket(String id, int hargaBaru) async => true;
  Future<List<Map<String, dynamic>>> getReviewsByDesaId(String desaId) async => [];
  Future<Map<String, dynamic>> getAverageRating(String desaId) async => {'average': 0.0, 'total': 0};
  Future<bool> addReview({required String userId, required String desaId, required double rating, required String comment}) async => true;
  Future<bool> addToWishlist(String userId, String desaId) async => true;
  Future<bool> removeFromWishlist(String userId, String desaId) async => true;
  Future<List<Map<String, dynamic>>> getWishlist(String userId) async => [];
  Future<bool> isInWishlist(String userId, String desaId) async => false;
  Future<List<Map<String, dynamic>>> getActivePromos() async => [];
  Future<bool> applyVoucher(String code, int totalHarga) async => true;
  Future<List<Map<String, dynamic>>> getPaymentMethods() async => [];
  Future<Map<String, dynamic>> getDashboardStats() async => {
        'totalUsers': 0,
        'totalDesa': 0,
        'totalBookings': 0,
        'totalReviews': 0,
        'totalRevenue': 0,
      };
  Future<Map<String, dynamic>> getPopularDestinations(int limit) async => {'destinations': [], 'total': 0};
}
