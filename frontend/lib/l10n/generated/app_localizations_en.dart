// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SOL & SMOKER';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get products => 'Products';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get receipts => 'Receipts';

  @override
  String get quality => 'Quality';

  @override
  String get reports => 'Reports';

  @override
  String get receiptHistory => 'Receipt history';

  @override
  String get users => 'Users';

  @override
  String get settings => 'Settings';

  @override
  String get inventory => 'Inventory';

  @override
  String get warehouse => 'Warehouse';

  @override
  String get addWarehouse => 'Add warehouse';

  @override
  String get warehouseName => 'Warehouse name';

  @override
  String get stockBalances => 'Stock balances';

  @override
  String get movementHistory => 'Movement history';

  @override
  String get issueStock => 'Issue stock';

  @override
  String get adjustStock => 'Adjust stock';

  @override
  String get transferStock => 'Transfer stock';

  @override
  String get destinationWarehouse => 'Destination warehouse';

  @override
  String get adjustmentDirection => 'Adjustment direction';

  @override
  String get increase => 'Increase';

  @override
  String get decrease => 'Decrease';

  @override
  String get product => 'Product';

  @override
  String get quantity => 'Quantity';

  @override
  String get reason => 'Reason';

  @override
  String get noInventoryBalances => 'No stock balances for this warehouse.';

  @override
  String get noInventoryMovements => 'No inventory movements yet.';

  @override
  String get inventoryLoadFailed => 'Unable to load inventory.';

  @override
  String get inventoryActionFailed => 'Inventory operation failed';

  @override
  String get enterPositiveQuantity => 'Enter a quantity greater than zero.';

  @override
  String get home => 'Home';

  @override
  String get toggleTheme => 'Toggle theme';

  @override
  String get signOut => 'Sign out';

  @override
  String get accessDenied => 'Access denied';

  @override
  String get pageNotFound => 'This page could not be found.';

  @override
  String get accessDeniedMessage =>
      'Your account does not have permission to access this page.';

  @override
  String get returnToDashboard => 'Return to dashboard';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get username => 'Username';

  @override
  String get usernameEmail => 'Username (email)';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get enterUsername => 'Enter your username.';

  @override
  String get enterPassword => 'Enter your password.';

  @override
  String get signInFailed => 'Sign-in failed. Please try again.';

  @override
  String get productSaveFailed =>
      'Unable to save the product. Please try again.';

  @override
  String get productLoadFailed => 'Unable to load this product.';

  @override
  String get productsLoadFailed =>
      'Unable to load or update products. Please try again.';

  @override
  String get suppliersLoadFailed =>
      'Unable to load or update suppliers. Please try again.';

  @override
  String get supplierLoadFailed => 'Unable to load this supplier.';

  @override
  String get supplierSaveFailed =>
      'Unable to save the supplier. Please try again.';

  @override
  String get userLoadFailed => 'Unable to load this user.';

  @override
  String get usersLoadFailed =>
      'Unable to load or update users. Please try again.';

  @override
  String get userSaveFailed => 'Unable to save the user. Please try again.';

  @override
  String get receiptLoadFailed =>
      'Unable to load the requested receipt information.';

  @override
  String get receiptsLoadFailed => 'Unable to load receipts.';

  @override
  String get receiptSaveFailed =>
      'Unable to save the receipt. Please try again.';

  @override
  String draftSubmissionFailed(String receiptNumber, String message) {
    return 'Draft $receiptNumber was saved, but submission failed: $message';
  }

  @override
  String get catalogLoadFailed => 'Unable to load the catalog.';

  @override
  String get inspectionLoadFailed => 'Unable to load pending inspection data.';

  @override
  String get inspectionActionFailed =>
      'Unable to load or submit this inspection.';

  @override
  String get reportsLoadFailed => 'Unable to load reports. Please try again.';

  @override
  String get imageUnavailable => 'Unable to load the image.';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get enterWorkspace => 'Enter your workspace';

  @override
  String get welcomeHeadline => 'Good food starts\nwith great fire.';

  @override
  String get welcomeEyebrow => 'FIRE-INSPIRED. STOCK-READY.';

  @override
  String get welcomeDescription =>
      'Fresh ingredients in. Quality on the table. Keep every delivery and every detail in check.';

  @override
  String get welcomeCapabilities => 'RECEIVING  ·  INVENTORY  ·  QUALITY';

  @override
  String get videoCredit => 'Film: Pexels';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get languageSaveFailed =>
      'Unable to save your language preference. Please try again.';

  @override
  String get loading => 'Loading…';

  @override
  String get restoringSession => 'Restoring your session…';

  @override
  String get openingWorkspace => 'Opening workspace…';

  @override
  String get sessionRestoreFailed =>
      'Your session could not be restored. Check your connection.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noData => 'No data available';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get refresh => 'Refresh';

  @override
  String get confirm => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get all => 'All';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get status => 'Status';

  @override
  String get actions => 'Actions';

  @override
  String get clear => 'Clear';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get firstPage => 'First page';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get lastPage => 'Last page';

  @override
  String resultsPageOf(int results, int page, int totalPages) {
    return '$results results · Page $page of $totalPages';
  }

  @override
  String pageOf(int page, int totalPages) {
    return 'Page $page of $totalPages';
  }

  @override
  String get addProduct => 'Add product';

  @override
  String get createProduct => 'Create product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String get productCode => 'Product code';

  @override
  String get productName => 'Product name';

  @override
  String get enterProductCode => 'Enter a product code.';

  @override
  String get enterProductName => 'Enter a product name.';

  @override
  String get defaultUnit => 'Default unit';

  @override
  String get defaultMeasurementUnit => 'Default measurement unit';

  @override
  String get category => 'Category';

  @override
  String get categoryOptional => 'Category (optional)';

  @override
  String get description => 'Description';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get optional => 'Optional';

  @override
  String get searchName => 'Search name';

  @override
  String get searchCode => 'Search code';

  @override
  String get code => 'Code';

  @override
  String get activate => 'Activate';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get activateProduct => 'Activate product';

  @override
  String get deactivateProduct => 'Deactivate product';

  @override
  String viewNamed(String name) {
    return 'View $name';
  }

  @override
  String editNamed(String name) {
    return 'Edit $name';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get activateProductConfirm => 'Activate product?';

  @override
  String get deactivateProductConfirm => 'Deactivate product?';

  @override
  String get tryAdjustProductFilters =>
      'Try adjusting the filters or add a product.';

  @override
  String get loadingProducts => 'Loading products…';

  @override
  String get loadingProduct => 'Loading product…';

  @override
  String get addSupplier => 'Add supplier';

  @override
  String get editSupplier => 'Edit supplier';

  @override
  String get supplierName => 'Supplier name';

  @override
  String get enterSupplierName => 'Enter a supplier name.';

  @override
  String get enterPhoneNumber => 'Enter a phone number.';

  @override
  String get enterValidEmail => 'Enter a valid email address.';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get createSupplier => 'Create supplier';

  @override
  String get activateSupplier => 'Activate supplier';

  @override
  String get deactivateSupplier => 'Deactivate supplier';

  @override
  String get activateSupplierConfirm => 'Activate supplier?';

  @override
  String get deactivateSupplierConfirm => 'Deactivate supplier?';

  @override
  String get noSuppliersFound => 'No suppliers found';

  @override
  String get phone => 'Phone';

  @override
  String get email => 'Email';

  @override
  String get address => 'Address';

  @override
  String get notes => 'Notes';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get searchSupplier => 'Search name, phone, or email';

  @override
  String get tryAdjustSupplierFilters =>
      'Try adjusting the filters or add a supplier.';

  @override
  String get loadingSuppliers => 'Loading suppliers…';

  @override
  String get loadingSupplier => 'Loading supplier…';

  @override
  String get enterAddress => 'Enter an address.';

  @override
  String get addUser => 'Add user';

  @override
  String get userManagement => 'User management';

  @override
  String get noUsersYet => 'No users yet';

  @override
  String get editUser => 'Edit user';

  @override
  String get enterUsernameValidation => 'Enter a username.';

  @override
  String get enterDisplayName => 'Enter a display name.';

  @override
  String get passwordMinimumRule => 'Must be at least 12 characters.';

  @override
  String get passwordMinimumError => 'Use at least 12 characters.';

  @override
  String get selectRoleError => 'Select at least one role.';

  @override
  String get deactivateUser => 'Deactivate user';

  @override
  String get activateUser => 'Activate user';

  @override
  String get name => 'Name';

  @override
  String get administrator => 'Administrator';

  @override
  String get qualityInspector => 'Quality inspector';

  @override
  String get viewer => 'Viewer';

  @override
  String get displayName => 'Display name';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get roles => 'Roles';

  @override
  String get createUser => 'Create user';

  @override
  String get loadingUsers => 'Loading users…';

  @override
  String get createUserForAccess =>
      'Create a user to grant access to the system.';

  @override
  String get goodsReceipts => 'Goods receipts';

  @override
  String get newReceipt => 'New receipt';

  @override
  String get receiptNumber => 'Receipt number';

  @override
  String get receipt => 'Receipt';

  @override
  String get receiptDate => 'Receipt date';

  @override
  String get receivingDate => 'Receiving date';

  @override
  String receivingDateValue(String date) {
    return 'Receiving date: $date';
  }

  @override
  String supplierValue(String supplier) {
    return 'Supplier: $supplier';
  }

  @override
  String itemsValue(int count) {
    return 'Items: $count';
  }

  @override
  String employeeValue(String employee) {
    return 'Employee: $employee';
  }

  @override
  String get employee => 'Employee';

  @override
  String get supplier => 'Supplier';

  @override
  String get items => 'Items';

  @override
  String get allSuppliers => 'All suppliers';

  @override
  String get allStatuses => 'All statuses';

  @override
  String get receiptItems => 'Receipt items';

  @override
  String get saving => 'Saving…';

  @override
  String get selectProduct => 'Select product';

  @override
  String get selectProductForItem => 'Select a product for this item.';

  @override
  String get enterWeight => 'Enter a weight.';

  @override
  String get weightPrecision => 'Use up to 9 digits and 3 decimals.';

  @override
  String get minimumWeight => 'Minimum weight is 0.001.';

  @override
  String get dateRange => 'Date range';

  @override
  String get any => 'Any';

  @override
  String datesValue(String dates) {
    return 'Dates: $dates';
  }

  @override
  String monthValue(String month) {
    return 'Month: $month';
  }

  @override
  String get chooseDateInMonth => 'Choose a date in the month';

  @override
  String get selectActiveProductError => 'Select an active product.';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get noActiveProductsFound => 'No active products found';

  @override
  String get draft => 'Draft';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get searchReceiptNumber => 'Search receipt number';

  @override
  String get newGoodsReceipt => 'New goods receipt';

  @override
  String get receiptNotesOptional => 'Receipt notes (optional)';

  @override
  String get noSupplier => 'No supplier';

  @override
  String get weight => 'Weight';

  @override
  String get unit => 'Unit';

  @override
  String get exampleWeight => 'e.g. 12.5';

  @override
  String get pendingInspection => 'Pending inspection';

  @override
  String get itemNotesOptional => 'Item notes (optional)';

  @override
  String get selectActiveProduct => 'Select active product';

  @override
  String get searchProducts => 'Search products';

  @override
  String itemNumber(int number) {
    return 'Item $number';
  }

  @override
  String removeItem(int number) {
    return 'Remove item $number';
  }

  @override
  String get saveAsDraft => 'Save as draft';

  @override
  String get submitForInspection => 'Submit for inspection';

  @override
  String get submitReceiptConfirm => 'Submit receipt for inspection?';

  @override
  String get receiptLockWarning =>
      'Receipt items and weights will be locked for ordinary receivers.';

  @override
  String get draftSubmissionNotice =>
      'The receipt was saved as a draft, but submission did not complete. Review the draft and try again.';

  @override
  String get keepAsDraft => 'Keep as draft';

  @override
  String get submit => 'Submit';

  @override
  String get addPhotograph => 'Take photo';

  @override
  String get deletePhotographConfirm => 'Delete photograph?';

  @override
  String get keep => 'Keep';

  @override
  String get photographDeleted => 'Photograph deleted.';

  @override
  String get noPhotographs => 'No photographs attached.';

  @override
  String get view => 'View';

  @override
  String get retryLoadingImages => 'Retry loading images';

  @override
  String get retryImageDownload => 'Retry image download';

  @override
  String get deletePhotograph => 'Delete photograph';

  @override
  String imageLoadFailed(String error) {
    return 'Unable to load image: $error';
  }

  @override
  String get imageDisplayFailed => 'Image could not be displayed';

  @override
  String get qualityInspection => 'Quality inspection';

  @override
  String get inspectionStatus => 'Inspection status';

  @override
  String get passed => 'Passed';

  @override
  String get failed => 'Failed';

  @override
  String get conditional => 'Conditional';

  @override
  String get pending => 'Pending';

  @override
  String get inspector => 'Inspector';

  @override
  String get inspectionNotes => 'Inspection notes';

  @override
  String get inspectionInstructions =>
      'Inspect each receipt item independently. A decision on one item does not affect the others.';

  @override
  String get noPendingInspections => 'No pending inspections';

  @override
  String get reviewItem => 'Review item';

  @override
  String get inspectItem => 'Inspect item';

  @override
  String get receiptInspectionProgress => 'Receipt inspection progress';

  @override
  String get inspectionResult => 'Inspection result';

  @override
  String receiptNumberValue(String receiptNumber) {
    return 'Receipt $receiptNumber';
  }

  @override
  String get inspectionNotesOptional => 'Inspection notes (optional)';

  @override
  String get quantityShort => 'Quantity';

  @override
  String get requiresReview => 'Requires further review';

  @override
  String submittedResult(String status) {
    return '$status recorded.';
  }

  @override
  String get quantityVerification => 'Quantity verification';

  @override
  String get quantityVerificationHelp =>
      'Compare the received amount with the recorded weight.';

  @override
  String get selectQuantityResult => 'Select quantity result';

  @override
  String get quantityCorrect => 'Quantity is correct';

  @override
  String get quantityIncorrect => 'Quantity is incorrect';

  @override
  String get quantityReview => 'Quantity requires further review';

  @override
  String get confirmQuantity => 'Confirm the quantity result.';

  @override
  String get productQuality => 'Product quality';

  @override
  String get productQualityHelp =>
      'Record whether the item quality is acceptable.';

  @override
  String get selectQualityResult => 'Select quality result';

  @override
  String get qualityAcceptable => 'Quality is acceptable';

  @override
  String get qualityUnacceptable => 'Quality is unacceptable';

  @override
  String get qualityReview => 'Quality requires further review';

  @override
  String get recordQuality => 'Record the quality result.';

  @override
  String get submitInspection => 'Submit inspection';

  @override
  String get submitting => 'Submitting…';

  @override
  String get inspectionUnavailable =>
      'This item is not currently open for inspection. You can review its details and inspection history.';

  @override
  String inspectionRecorded(String product, String result) {
    return '$product: $result recorded.';
  }

  @override
  String get inspectionHistory => 'Inspection history';

  @override
  String get noInspectionHistory => 'No inspection results recorded yet.';

  @override
  String get resultDetermined => 'Result determined by your selections:';

  @override
  String get receivedWeight => 'Received weight';

  @override
  String get receiverNotes => 'Receiver notes';

  @override
  String get inspectionRecordedError =>
      'Unable to load or submit this inspection.';

  @override
  String get pendingInspections => 'Pending inspections';

  @override
  String get loadingPendingInspections => 'Loading pending inspections…';

  @override
  String get itemsAwaitingInspection =>
      'Items submitted for inspection will appear here.';

  @override
  String get receiver => 'Receiver';

  @override
  String finalizedProgress(int inspected, int total) {
    return '$inspected of $total finalized';
  }

  @override
  String get itemNotInReceipt => 'This item is not part of the receipt.';

  @override
  String get loadingReceiptItem => 'Loading receipt item…';

  @override
  String get reportsMonthly => 'Monthly reports';

  @override
  String get year => 'Year';

  @override
  String get month => 'Month';

  @override
  String get allProducts => 'All products';

  @override
  String get allEmployees => 'All employees';

  @override
  String get receiptStatus => 'Receipt status';

  @override
  String get receiptsCount => 'Receipts';

  @override
  String get weightByUnit => 'Weight by unit';

  @override
  String get date => 'Date';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String inspectedItemsValue(int count) {
    return 'Inspected items: $count';
  }

  @override
  String get loadingReports => 'Loading reports…';

  @override
  String get loadingReportFilters => 'Loading report filters…';

  @override
  String get noProductTotalsMatch =>
      'No product totals match these report filters.';

  @override
  String get noReceiptHistoryMatch =>
      'No receipt history matches these filters.';

  @override
  String get noInspectionResultsMatch =>
      'No quality inspection results match these filters.';

  @override
  String get loadingDashboard => 'Loading dashboard…';

  @override
  String get dashboardLoadFailed =>
      'Unable to load dashboard data. Please try again.';

  @override
  String get noInspectionResults => 'No inspection results';

  @override
  String get warehouseOverview => 'Warehouse overview';

  @override
  String todayMonthReceiving(String month) {
    return 'Today and $month receiving activity';
  }

  @override
  String get totalProducts => 'Total products';

  @override
  String get totalSuppliers => 'Total suppliers';

  @override
  String get rejectedReceipts => 'Rejected receipts';

  @override
  String get receiptsToday => 'Receipts today';

  @override
  String get weightReceivedToday => 'Weight received today';

  @override
  String get awaitingInspection => 'Awaiting inspection';

  @override
  String approvedReceiptsMonth(String month) {
    return 'Approved receipts · $month';
  }

  @override
  String rejectedItemsMonth(String month) {
    return 'Rejected items · $month';
  }

  @override
  String receiptsMonth(String month) {
    return 'Receipts · $month';
  }

  @override
  String weightReceivedMonth(String month) {
    return 'Weight received · $month';
  }

  @override
  String get dailyReceivingActivity => 'Daily receiving activity';

  @override
  String get receiptCountByDate => 'Receipt count by receiving date';

  @override
  String get monthlyReceivingTrends => 'Monthly receiving trends';

  @override
  String get receiptsPerMonth => 'Receipts per month';

  @override
  String get weightReceivedByProduct => 'Weight received by product';

  @override
  String get mostFrequentlyReceivedProducts =>
      'Most frequently received products';

  @override
  String get mostFrequentlyReceivedProductsSubtitle =>
      'Ranked by receipts this month';

  @override
  String get recentReceivingActivity => 'Recent receiving activity';

  @override
  String get contactPerson => 'Contact person';

  @override
  String get unitsStaySeparate =>
      'Units stay separate when conversion is not valid';

  @override
  String get qualityInspectionResults => 'Quality inspection results';

  @override
  String get currentMonthOutcomes => 'Current month item inspection outcomes';

  @override
  String get noReceivingActivity => 'No receiving activity';

  @override
  String get noProductWeights => 'No product weights';

  @override
  String get totalReceipts => 'Total receipts';

  @override
  String get receivedItems => 'Received items';

  @override
  String get productReceivingTotals => 'Product receiving totals';

  @override
  String get selectedProductHistory => 'Selected product receiving history';

  @override
  String get noProductTotals => 'No product totals';

  @override
  String get qualityInspectionSummary => 'Quality inspection summary';

  @override
  String get rejectedConditionalItems =>
      'Rejected and conditionally accepted items';

  @override
  String get noExceptionItems => 'No exception items';

  @override
  String get noExceptionItemsMatch =>
      'No rejected or conditionally accepted items match these filters.';

  @override
  String productReceiptsCount(int count) {
    return '$count receipts';
  }

  @override
  String get noReceiptRecords =>
      'No receipt records were returned for this period.';

  @override
  String get noProductTotalsThisMonth =>
      'No product totals were returned for this month.';

  @override
  String get noInspectionRecords =>
      'No inspected or pending items were returned this month.';

  @override
  String get noReceiptsFound => 'No receipts found';

  @override
  String get tryAdjustReceiptFilters =>
      'Try adjusting the filters or create a receipt.';

  @override
  String get weightMustBePositive => 'Weight must be greater than zero.';

  @override
  String get saveFailed => 'Unable to save. Please try again.';

  @override
  String get deleteFailed => 'Unable to delete. Please try again.';

  @override
  String get networkError =>
      'Unable to reach the service. Check your connection and try again.';

  @override
  String get timeoutError =>
      'The request timed out. Check your connection and try again.';

  @override
  String get unauthorizedError => 'Your session is invalid or has expired.';

  @override
  String get forbiddenError =>
      'You do not have permission to perform this action.';

  @override
  String get notFoundError => 'The requested information could not be found.';

  @override
  String get conflictError => 'This request conflicts with existing data.';

  @override
  String get serverError =>
      'The service is temporarily unavailable. Try again later.';

  @override
  String get genericError => 'The request could not be completed.';

  @override
  String get serverLogoutFailed => 'Server logout failed.';

  @override
  String signedOutLocally(String message) {
    return 'Signed out locally. $message';
  }

  @override
  String get auditHistory => 'Audit history';

  @override
  String get loadingAuditHistory => 'Loading audit history…';

  @override
  String get noAuditEvents => 'No audit events recorded.';

  @override
  String get attachedImages => 'Attached images';

  @override
  String get itemNotes => 'Item notes';

  @override
  String get uploadReady => 'Ready to upload';

  @override
  String get uploading => 'Uploading…';

  @override
  String get uploadImages => 'Upload images';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get chooseImages => 'Choose images';

  @override
  String get removeImage => 'Remove image';

  @override
  String get retryUpload => 'Retry upload';

  @override
  String get chooseJpegPng => 'Choose a JPEG or PNG image.';

  @override
  String get emptyImage => 'The selected image is empty.';

  @override
  String get imageSizeLimit =>
      'Each image must be 10 MB or smaller. Try a smaller image.';

  @override
  String get imageOperationFailed =>
      'The image operation failed. Please retry.';

  @override
  String imagesUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# images uploaded',
      one: '# image uploaded',
    );
    return '$_temp0';
  }

  @override
  String imageUploadsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# failed; retry or remove them',
      one: '# failed; retry or remove it',
    );
    return '$_temp0';
  }

  @override
  String get logoDescription => 'SOL & SMOKER logo';

  @override
  String get videoPreviewUnavailable =>
      'Video preview unavailable. Check your connection.';

  @override
  String get placeholderDescription =>
      'The application foundation is ready. This workspace will be implemented in a later phase.';

  @override
  String get loginBrandTitle => 'Food Inventory';

  @override
  String get loginBrandHeadline => 'A clearer view of every delivery.';

  @override
  String get loginBrandDescription =>
      'Manage incoming goods, supplier relationships, inspections, and reports from one trusted workspace.';

  @override
  String get loginBrandFooter => 'RECEIVING  ·  QUALITY  ·  REPORTING';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Sign in to continue to your inventory workspace.';
}
