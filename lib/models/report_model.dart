class ReportData {
  final String? report;
  final String? typeOfIssue;
  final String? image; // URL or path
  final String? address;

  ReportData({
    this.report,
    this.typeOfIssue,
    this.image,
    this.address,
  });

  ReportData copyWith({
    String? report,
    String? typeOfIssue,
    String? image,
    String? address,
  }) {
    return ReportData(
      report: report ?? this.report,
      typeOfIssue: typeOfIssue ?? this.typeOfIssue,
      image: image ?? this.image,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toJson() => {
        'report': report,
        'typeOfIssue': typeOfIssue,
        'image': image,
        'address': address,
      };

  factory ReportData.fromJson(Map<String, dynamic> json) => ReportData(
        report: json['report'] as String?,
        typeOfIssue: json['typeOfIssue'] as String?,
        image: json['image'] as String?,
        address: json['address'] as String?,
      );
}
