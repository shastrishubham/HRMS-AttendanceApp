class LoginResponse {
  final String id;
  final String compId;
  final String companyName;
  final String branchCode;
  final String branchName;
  final String branchAddress;
  final int msBranchId;

  LoginResponse({
    required this.id,
    required this.compId,
    required this.companyName,
    required this.branchCode,
    required this.branchName,
    required this.branchAddress,
    required this.msBranchId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      id: json["Id"] ?? "",
      compId: json["CompId"] ?? "",
      companyName: json["CompanyName"] ?? "",
      branchCode: json["BranchCode"] ?? "",
      branchName: json["BranchName"] ?? "",
      branchAddress: json["BranchAddress"] ?? "",
      msBranchId: json["MS_Branch_Id"] ?? 0,
    );
  }
}
