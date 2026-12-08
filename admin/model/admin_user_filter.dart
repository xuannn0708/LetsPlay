enum AdminUserFilter {
  all('All'),
  customers('Customers'),
  playmates('Playmates'),
  administrators('Admin');

  const AdminUserFilter(this.label);

  final String label;

  bool matches(List<String> roles) => switch (this) {
    AdminUserFilter.all => true,
    AdminUserFilter.customers =>
      roles.contains('customer') && !roles.contains('playmate'),
    AdminUserFilter.playmates => roles.contains('playmate'),
    AdminUserFilter.administrators => roles.contains('admin'),
  };
}
