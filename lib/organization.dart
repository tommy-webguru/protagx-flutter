class Organization {
  final String id;
  final String name;
  final String domain;
  final String website;
  final String status;
  final String taxId;
  final String taxIdType;
  final String legalEntityType;
  final String legalRegistrationNumber;
  final String legalJurisdiction;
  final String nonProfitStatus;
  final bool discountEligibilityVerified;
  final String verificationDate;
  final String verificationDocuments;
  final String description;
  final String aboutUs;
  final String industry;
  final int annualRevenue;
  final int numberOfEmployees;
  final String foundedYear;
  final String closeDate;
  final int daysToClose;
  final String salesStage;
  final String type;
  final String contactAddressId;

  Organization({
    required this.id,
    required this.name,
    required this.domain,
    required this.website,
    required this.status,
    required this.taxId,
    required this.taxIdType,
    required this.legalEntityType,
    required this.legalRegistrationNumber,
    required this.legalJurisdiction,
    required this.nonProfitStatus,
    required this.discountEligibilityVerified,
    required this.verificationDate,
    required this.verificationDocuments,
    required this.description,
    required this.aboutUs,
    required this.industry,
    required this.annualRevenue,
    required this.numberOfEmployees,
    required this.foundedYear,
    required this.closeDate,
    required this.daysToClose,
    required this.salesStage,
    required this.type,
    required this.contactAddressId,
  });

  factory Organization.fromJSON(Map<String, dynamic> json) {
    return Organization(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      domain: json['domain'] ?? '',
      website: json['website'] ?? '',
      status: json['status'] ?? 'active',
      taxId: json['tax_id'] ?? '',
      taxIdType: json['tax_id_type'] ?? 'USt-IdNr',
      legalEntityType: json['legal_entity_type'] ?? 'GmbH',
      legalRegistrationNumber: json['legal_registration_number'] ?? '',
      legalJurisdiction: json['legal_jurisdiction'] ?? '',
      nonProfitStatus: json['non_profit_status'] ?? 'gewerblich',
      discountEligibilityVerified:
          json['discount_eligibility_verified'] ?? true,
      verificationDate: json['verification_date'] ?? '2025-07-15T05:08:04.184Z',
      verificationDocuments: json['verification_documents'] ?? '',
      description: json['description'] ?? '',
      aboutUs: json['about_us'] ?? '',
      industry: json['industry'] ?? '',
      annualRevenue: int.parse("${json['annualrevenue'] ?? 0}"),
      numberOfEmployees: int.parse("${json['numberofemployees'] ?? 0}"),
      foundedYear: json['founded_year'] ?? '2025-07-15T05:08:04.184Z',
      closeDate: json['closedate'] ?? '2025-07-15T05:08:04.184Z',
      daysToClose: int.parse("${json['days_to_close'] ?? 0}"),
      salesStage: json['salesstage'] ?? 'new',
      type: json['type'] ?? 'Y',
      contactAddressId: json['contact_address_id'] ?? '',
    );
  }

  Organization copyWith({
    String? id,
    String? name,
    String? domain,
    String? website,
    String? status,
    String? taxId,
    String? taxIdType,
    String? legalEntityType,
    String? legalRegistrationNumber,
    String? legalJurisdiction,
    String? nonProfitStatus,
    bool? discountEligibilityVerified,
    String? verificationDate,
    String? verificationDocuments,
    String? description,
    String? aboutUs,
    String? industry,
    int? annualRevenue,
    int? numberOfEmployees,
    String? foundedYear,
    String? closeDate,
    int? daysToClose,
    String? salesStage,
    String? type,
    String? contactAddressId,
  }) {
    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      domain: domain ?? this.domain,
      website: website ?? this.website,
      status: status ?? this.status,
      taxId: taxId ?? this.taxId,
      taxIdType: taxIdType ?? this.taxIdType,
      legalEntityType: legalEntityType ?? this.legalEntityType,
      legalRegistrationNumber:
          legalRegistrationNumber ?? this.legalRegistrationNumber,
      legalJurisdiction: legalJurisdiction ?? this.legalJurisdiction,
      nonProfitStatus: nonProfitStatus ?? this.nonProfitStatus,
      discountEligibilityVerified:
          discountEligibilityVerified ?? this.discountEligibilityVerified,
      verificationDate: verificationDate ?? this.verificationDate,
      verificationDocuments:
          verificationDocuments ?? this.verificationDocuments,
      description: description ?? this.description,
      aboutUs: aboutUs ?? this.aboutUs,
      industry: industry ?? this.industry,
      annualRevenue: annualRevenue ?? this.annualRevenue,
      numberOfEmployees: numberOfEmployees ?? this.numberOfEmployees,
      foundedYear: foundedYear ?? this.foundedYear,
      closeDate: closeDate ?? this.closeDate,
      daysToClose: daysToClose ?? this.daysToClose,
      salesStage: salesStage ?? this.salesStage,
      type: type ?? this.type,
      contactAddressId: contactAddressId ?? this.contactAddressId,
    );
  }

  Map<String, dynamic> toJson() => {
    "name": name,
    "domain": domain,
    "website": website,
    "status": status,
    "tax_id": taxId,
    "tax_id_type": taxIdType,
    "legal_entity_type": legalEntityType,
    "legal_registration_number": legalRegistrationNumber,
    "legal_jurisdiction": legalJurisdiction,
    "non_profit_status": nonProfitStatus,
    "discount_eligibility_verified": discountEligibilityVerified,
    "verification_date": verificationDate,
    "verification_documents": verificationDocuments,
    "description": description,
    "about_us": aboutUs,
    "industry": industry,
    "annualrevenue": annualRevenue,
    "numberofemployees": numberOfEmployees,
    "founded_year": foundedYear,
    "closedate": closeDate,
    "days_to_close": daysToClose,
    "salesstage": salesStage,
    "type": type,
    "contact_address_id": contactAddressId,
  };
}
