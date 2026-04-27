@Deprecated(
  'Do not use this file directly. Use import package:lighthouse_infra/resource/resource.dart; instead.',
)
library;

class ApiEndpoint {
  /// Base URL
  static const String baseUrl = "https://tracivo.shivap.in/mobileapp/";

  // Auth
  static const String login = "${baseUrl}login";
  static const String sendOTP = "${baseUrl}sendOTP";
  static const String resetPassword = "${baseUrl}resetPassword";
  static const String changePassword = "${baseUrl}changePassword";
  static const String logout = "${baseUrl}logout";

  /// Visit
  static const String state = "${baseUrl}getStates";
  static const String district = "${baseUrl}getDistricts/";
  static const String tehsiles = "${baseUrl}getTehsiles/";
  static const String villages = "${baseUrl}getVillages/";
  static const String visitTypes = "${baseUrl}getVisitTypes/";
  static const String searchFarmer = "${baseUrl}searchFarmer/";
  static const String searchDistributor = "${baseUrl}searchDistributor";
  static const String saveVisitData = "${baseUrl}addVisit";
  static const String addNewLedger = "${baseUrl}addLedger";
  static const String getVisits = "${baseUrl}getVisits";

  /// Collection
  static const String addCollection = "${baseUrl}addCollection";
  static const String getCollections = "${baseUrl}getCollections";

  /// Home
  static const String home = "${baseUrl}home/";
  static const String punchAttendance = "${baseUrl}markAttendance";
  static const String getAttendance = "${baseUrl}getAttendance";
  static const String getProductCatlog = "${baseUrl}getProducts";
  static const String getDistributors = "${baseUrl}allDistributor/";

  /// Expense
  static const String getExpenseTypes = "${baseUrl}getExpenseTypes";
  static const String saveExpense = "${baseUrl}addExpense";
  static const String getExpense = "${baseUrl}getExpenses";
  static const String deleteExpense = "${baseUrl}deleteExpense";

  /// Order
  static const String searchProduct = "${baseUrl}searchProduct/";
  static const String submitOrder = "${baseUrl}saveOrder";
  static const String getOrders = "${baseUrl}getOrders";
  static const String getStocks = "${baseUrl}getStocks";

  /// Profile
  static const String changeProfile = "${baseUrl}changeProfile";
  static const String getProfile = "${baseUrl}getProfile";
}
