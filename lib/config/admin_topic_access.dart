/// 管理者用トピックの行を出してよいか。K-Web と同じく role が admin / developer のときだけ。
/// role が分からない（null・空・未知）ときは出さない。
bool canSeeAdminTopic(String? role) => role == 'admin' || role == 'developer';
