class VisitContact {
  final String? id;
  final String name;
  final String category;
  final String? companyName;
  final String? contactNumber;
  final String? alternateContactNumber;
  final String? email;
  final DateTime? dob;
  final String? primaryCrop;

  const VisitContact({
    this.id,
    required this.name,
    required this.category,
    this.companyName,
    this.contactNumber,
    this.alternateContactNumber,
    this.email,
    this.dob,
    this.primaryCrop,
  });
}
