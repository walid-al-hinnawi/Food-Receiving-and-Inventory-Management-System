import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SOL & SMOKER'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receipts;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @receiptHistory.
  ///
  /// In en, this message translates to:
  /// **'Receipt history'**
  String get receiptHistory;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @addWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Add warehouse'**
  String get addWarehouse;

  /// No description provided for @warehouseName.
  ///
  /// In en, this message translates to:
  /// **'Warehouse name'**
  String get warehouseName;

  /// No description provided for @stockBalances.
  ///
  /// In en, this message translates to:
  /// **'Stock balances'**
  String get stockBalances;

  /// No description provided for @movementHistory.
  ///
  /// In en, this message translates to:
  /// **'Movement history'**
  String get movementHistory;

  /// No description provided for @issueStock.
  ///
  /// In en, this message translates to:
  /// **'Issue stock'**
  String get issueStock;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get adjustStock;

  /// No description provided for @transferStock.
  ///
  /// In en, this message translates to:
  /// **'Transfer stock'**
  String get transferStock;

  /// No description provided for @destinationWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Destination warehouse'**
  String get destinationWarehouse;

  /// No description provided for @adjustmentDirection.
  ///
  /// In en, this message translates to:
  /// **'Adjustment direction'**
  String get adjustmentDirection;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @noInventoryBalances.
  ///
  /// In en, this message translates to:
  /// **'No stock balances for this warehouse.'**
  String get noInventoryBalances;

  /// No description provided for @noInventoryMovements.
  ///
  /// In en, this message translates to:
  /// **'No inventory movements yet.'**
  String get noInventoryMovements;

  /// No description provided for @inventoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load inventory.'**
  String get inventoryLoadFailed;

  /// No description provided for @inventoryActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Inventory operation failed'**
  String get inventoryActionFailed;

  /// No description provided for @enterPositiveQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than zero.'**
  String get enterPositiveQuantity;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get toggleTheme;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get accessDenied;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page could not be found.'**
  String get pageNotFound;

  /// No description provided for @accessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account does not have permission to access this page.'**
  String get accessDeniedMessage;

  /// No description provided for @returnToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Return to dashboard'**
  String get returnToDashboard;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameEmail.
  ///
  /// In en, this message translates to:
  /// **'Username (email)'**
  String get usernameEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get enterUsername;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get enterPassword;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get signInFailed;

  /// No description provided for @productSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the product. Please try again.'**
  String get productSaveFailed;

  /// No description provided for @productLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this product.'**
  String get productLoadFailed;

  /// No description provided for @productsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load or update products. Please try again.'**
  String get productsLoadFailed;

  /// No description provided for @suppliersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load or update suppliers. Please try again.'**
  String get suppliersLoadFailed;

  /// No description provided for @supplierLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this supplier.'**
  String get supplierLoadFailed;

  /// No description provided for @supplierSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the supplier. Please try again.'**
  String get supplierSaveFailed;

  /// No description provided for @userLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this user.'**
  String get userLoadFailed;

  /// No description provided for @usersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load or update users. Please try again.'**
  String get usersLoadFailed;

  /// No description provided for @userSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the user. Please try again.'**
  String get userSaveFailed;

  /// No description provided for @receiptLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the requested receipt information.'**
  String get receiptLoadFailed;

  /// No description provided for @receiptsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load receipts.'**
  String get receiptsLoadFailed;

  /// No description provided for @receiptSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the receipt. Please try again.'**
  String get receiptSaveFailed;

  /// No description provided for @draftSubmissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Draft {receiptNumber} was saved, but submission failed: {message}'**
  String draftSubmissionFailed(String receiptNumber, String message);

  /// No description provided for @catalogLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the catalog.'**
  String get catalogLoadFailed;

  /// No description provided for @inspectionLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load pending inspection data.'**
  String get inspectionLoadFailed;

  /// No description provided for @inspectionActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load or submit this inspection.'**
  String get inspectionActionFailed;

  /// No description provided for @reportsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reports. Please try again.'**
  String get reportsLoadFailed;

  /// No description provided for @imageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the image.'**
  String get imageUnavailable;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @enterWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Enter your workspace'**
  String get enterWorkspace;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Good food starts\nwith great fire.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'FIRE-INSPIRED. STOCK-READY.'**
  String get welcomeEyebrow;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Fresh ingredients in. Quality on the table. Keep every delivery and every detail in check.'**
  String get welcomeDescription;

  /// No description provided for @welcomeCapabilities.
  ///
  /// In en, this message translates to:
  /// **'RECEIVING  ·  INVENTORY  ·  QUALITY'**
  String get welcomeCapabilities;

  /// No description provided for @videoCredit.
  ///
  /// In en, this message translates to:
  /// **'Film: Pexels'**
  String get videoCredit;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @languageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save your language preference. Please try again.'**
  String get languageSaveFailed;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @restoringSession.
  ///
  /// In en, this message translates to:
  /// **'Restoring your session…'**
  String get restoringSession;

  /// No description provided for @openingWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Opening workspace…'**
  String get openingWorkspace;

  /// No description provided for @sessionRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Your session could not be restored. Check your connection.'**
  String get sessionRestoreFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @firstPage.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get firstPage;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @lastPage.
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get lastPage;

  /// No description provided for @resultsPageOf.
  ///
  /// In en, this message translates to:
  /// **'{results} results · Page {page} of {totalPages}'**
  String resultsPageOf(int results, int page, int totalPages);

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {totalPages}'**
  String pageOf(int page, int totalPages);

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create product'**
  String get createProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProduct;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product code'**
  String get productCode;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @enterProductCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a product code.'**
  String get enterProductCode;

  /// No description provided for @enterProductName.
  ///
  /// In en, this message translates to:
  /// **'Enter a product name.'**
  String get enterProductName;

  /// No description provided for @defaultUnit.
  ///
  /// In en, this message translates to:
  /// **'Default unit'**
  String get defaultUnit;

  /// No description provided for @defaultMeasurementUnit.
  ///
  /// In en, this message translates to:
  /// **'Default measurement unit'**
  String get defaultMeasurementUnit;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get categoryOptional;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @searchName.
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get searchName;

  /// No description provided for @searchCode.
  ///
  /// In en, this message translates to:
  /// **'Search code'**
  String get searchCode;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @activateProduct.
  ///
  /// In en, this message translates to:
  /// **'Activate product'**
  String get activateProduct;

  /// No description provided for @deactivateProduct.
  ///
  /// In en, this message translates to:
  /// **'Deactivate product'**
  String get deactivateProduct;

  /// No description provided for @viewNamed.
  ///
  /// In en, this message translates to:
  /// **'View {name}'**
  String viewNamed(String name);

  /// No description provided for @editNamed.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editNamed(String name);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @activateProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Activate product?'**
  String get activateProductConfirm;

  /// No description provided for @deactivateProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate product?'**
  String get deactivateProductConfirm;

  /// No description provided for @tryAdjustProductFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting the filters or add a product.'**
  String get tryAdjustProductFilters;

  /// No description provided for @loadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Loading products…'**
  String get loadingProducts;

  /// No description provided for @loadingProduct.
  ///
  /// In en, this message translates to:
  /// **'Loading product…'**
  String get loadingProduct;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplier;

  /// No description provided for @supplierName.
  ///
  /// In en, this message translates to:
  /// **'Supplier name'**
  String get supplierName;

  /// No description provided for @enterSupplierName.
  ///
  /// In en, this message translates to:
  /// **'Enter a supplier name.'**
  String get enterSupplierName;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number.'**
  String get enterPhoneNumber;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterValidEmail;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @createSupplier.
  ///
  /// In en, this message translates to:
  /// **'Create supplier'**
  String get createSupplier;

  /// No description provided for @activateSupplier.
  ///
  /// In en, this message translates to:
  /// **'Activate supplier'**
  String get activateSupplier;

  /// No description provided for @deactivateSupplier.
  ///
  /// In en, this message translates to:
  /// **'Deactivate supplier'**
  String get deactivateSupplier;

  /// No description provided for @activateSupplierConfirm.
  ///
  /// In en, this message translates to:
  /// **'Activate supplier?'**
  String get activateSupplierConfirm;

  /// No description provided for @deactivateSupplierConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate supplier?'**
  String get deactivateSupplierConfirm;

  /// No description provided for @noSuppliersFound.
  ///
  /// In en, this message translates to:
  /// **'No suppliers found'**
  String get noSuppliersFound;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @searchSupplier.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, or email'**
  String get searchSupplier;

  /// No description provided for @tryAdjustSupplierFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting the filters or add a supplier.'**
  String get tryAdjustSupplierFilters;

  /// No description provided for @loadingSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Loading suppliers…'**
  String get loadingSuppliers;

  /// No description provided for @loadingSupplier.
  ///
  /// In en, this message translates to:
  /// **'Loading supplier…'**
  String get loadingSupplier;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an address.'**
  String get enterAddress;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get addUser;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User management'**
  String get userManagement;

  /// No description provided for @noUsersYet.
  ///
  /// In en, this message translates to:
  /// **'No users yet'**
  String get noUsersYet;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @enterUsernameValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a username.'**
  String get enterUsernameValidation;

  /// No description provided for @enterDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name.'**
  String get enterDisplayName;

  /// No description provided for @passwordMinimumRule.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 12 characters.'**
  String get passwordMinimumRule;

  /// No description provided for @passwordMinimumError.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters.'**
  String get passwordMinimumError;

  /// No description provided for @selectRoleError.
  ///
  /// In en, this message translates to:
  /// **'Select at least one role.'**
  String get selectRoleError;

  /// No description provided for @deactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Deactivate user'**
  String get deactivateUser;

  /// No description provided for @activateUser.
  ///
  /// In en, this message translates to:
  /// **'Activate user'**
  String get activateUser;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administrator;

  /// No description provided for @qualityInspector.
  ///
  /// In en, this message translates to:
  /// **'Quality inspector'**
  String get qualityInspector;

  /// No description provided for @viewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get viewer;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @temporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get temporaryPassword;

  /// No description provided for @roles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get roles;

  /// No description provided for @createUser.
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get createUser;

  /// No description provided for @loadingUsers.
  ///
  /// In en, this message translates to:
  /// **'Loading users…'**
  String get loadingUsers;

  /// No description provided for @createUserForAccess.
  ///
  /// In en, this message translates to:
  /// **'Create a user to grant access to the system.'**
  String get createUserForAccess;

  /// No description provided for @goodsReceipts.
  ///
  /// In en, this message translates to:
  /// **'Goods receipts'**
  String get goodsReceipts;

  /// No description provided for @newReceipt.
  ///
  /// In en, this message translates to:
  /// **'New receipt'**
  String get newReceipt;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get receiptNumber;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @receiptDate.
  ///
  /// In en, this message translates to:
  /// **'Receipt date'**
  String get receiptDate;

  /// No description provided for @receivingDate.
  ///
  /// In en, this message translates to:
  /// **'Receiving date'**
  String get receivingDate;

  /// No description provided for @receivingDateValue.
  ///
  /// In en, this message translates to:
  /// **'Receiving date: {date}'**
  String receivingDateValue(String date);

  /// No description provided for @supplierValue.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {supplier}'**
  String supplierValue(String supplier);

  /// No description provided for @itemsValue.
  ///
  /// In en, this message translates to:
  /// **'Items: {count}'**
  String itemsValue(int count);

  /// No description provided for @employeeValue.
  ///
  /// In en, this message translates to:
  /// **'Employee: {employee}'**
  String employeeValue(String employee);

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @allSuppliers.
  ///
  /// In en, this message translates to:
  /// **'All suppliers'**
  String get allSuppliers;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @receiptItems.
  ///
  /// In en, this message translates to:
  /// **'Receipt items'**
  String get receiptItems;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get selectProduct;

  /// No description provided for @selectProductForItem.
  ///
  /// In en, this message translates to:
  /// **'Select a product for this item.'**
  String get selectProductForItem;

  /// No description provided for @enterWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight.'**
  String get enterWeight;

  /// No description provided for @weightPrecision.
  ///
  /// In en, this message translates to:
  /// **'Use up to 9 digits and 3 decimals.'**
  String get weightPrecision;

  /// No description provided for @minimumWeight.
  ///
  /// In en, this message translates to:
  /// **'Minimum weight is 0.001.'**
  String get minimumWeight;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @datesValue.
  ///
  /// In en, this message translates to:
  /// **'Dates: {dates}'**
  String datesValue(String dates);

  /// No description provided for @monthValue.
  ///
  /// In en, this message translates to:
  /// **'Month: {month}'**
  String monthValue(String month);

  /// No description provided for @chooseDateInMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a date in the month'**
  String get chooseDateInMonth;

  /// No description provided for @selectActiveProductError.
  ///
  /// In en, this message translates to:
  /// **'Select an active product.'**
  String get selectActiveProductError;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noActiveProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No active products found'**
  String get noActiveProductsFound;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @searchReceiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Search receipt number'**
  String get searchReceiptNumber;

  /// No description provided for @newGoodsReceipt.
  ///
  /// In en, this message translates to:
  /// **'New goods receipt'**
  String get newGoodsReceipt;

  /// No description provided for @receiptNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Receipt notes (optional)'**
  String get receiptNotesOptional;

  /// No description provided for @noSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get noSupplier;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @exampleWeight.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12.5'**
  String get exampleWeight;

  /// No description provided for @pendingInspection.
  ///
  /// In en, this message translates to:
  /// **'Pending inspection'**
  String get pendingInspection;

  /// No description provided for @itemNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Item notes (optional)'**
  String get itemNotesOptional;

  /// No description provided for @selectActiveProduct.
  ///
  /// In en, this message translates to:
  /// **'Select active product'**
  String get selectActiveProduct;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// No description provided for @itemNumber.
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String itemNumber(int number);

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item {number}'**
  String removeItem(int number);

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveAsDraft;

  /// No description provided for @submitForInspection.
  ///
  /// In en, this message translates to:
  /// **'Submit for inspection'**
  String get submitForInspection;

  /// No description provided for @submitReceiptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Submit receipt for inspection?'**
  String get submitReceiptConfirm;

  /// No description provided for @receiptLockWarning.
  ///
  /// In en, this message translates to:
  /// **'Receipt items and weights will be locked for ordinary receivers.'**
  String get receiptLockWarning;

  /// No description provided for @draftSubmissionNotice.
  ///
  /// In en, this message translates to:
  /// **'The receipt was saved as a draft, but submission did not complete. Review the draft and try again.'**
  String get draftSubmissionNotice;

  /// No description provided for @keepAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Keep as draft'**
  String get keepAsDraft;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @addPhotograph.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get addPhotograph;

  /// No description provided for @deletePhotographConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete photograph?'**
  String get deletePhotographConfirm;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @photographDeleted.
  ///
  /// In en, this message translates to:
  /// **'Photograph deleted.'**
  String get photographDeleted;

  /// No description provided for @noPhotographs.
  ///
  /// In en, this message translates to:
  /// **'No photographs attached.'**
  String get noPhotographs;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @retryLoadingImages.
  ///
  /// In en, this message translates to:
  /// **'Retry loading images'**
  String get retryLoadingImages;

  /// No description provided for @retryImageDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry image download'**
  String get retryImageDownload;

  /// No description provided for @deletePhotograph.
  ///
  /// In en, this message translates to:
  /// **'Delete photograph'**
  String get deletePhotograph;

  /// No description provided for @imageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load image: {error}'**
  String imageLoadFailed(String error);

  /// No description provided for @imageDisplayFailed.
  ///
  /// In en, this message translates to:
  /// **'Image could not be displayed'**
  String get imageDisplayFailed;

  /// No description provided for @qualityInspection.
  ///
  /// In en, this message translates to:
  /// **'Quality inspection'**
  String get qualityInspection;

  /// No description provided for @inspectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Inspection status'**
  String get inspectionStatus;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passed;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @conditional.
  ///
  /// In en, this message translates to:
  /// **'Conditional'**
  String get conditional;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @inspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get inspector;

  /// No description provided for @inspectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Inspection notes'**
  String get inspectionNotes;

  /// No description provided for @inspectionInstructions.
  ///
  /// In en, this message translates to:
  /// **'Inspect each receipt item independently. A decision on one item does not affect the others.'**
  String get inspectionInstructions;

  /// No description provided for @noPendingInspections.
  ///
  /// In en, this message translates to:
  /// **'No pending inspections'**
  String get noPendingInspections;

  /// No description provided for @reviewItem.
  ///
  /// In en, this message translates to:
  /// **'Review item'**
  String get reviewItem;

  /// No description provided for @inspectItem.
  ///
  /// In en, this message translates to:
  /// **'Inspect item'**
  String get inspectItem;

  /// No description provided for @receiptInspectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Receipt inspection progress'**
  String get receiptInspectionProgress;

  /// No description provided for @inspectionResult.
  ///
  /// In en, this message translates to:
  /// **'Inspection result'**
  String get inspectionResult;

  /// No description provided for @receiptNumberValue.
  ///
  /// In en, this message translates to:
  /// **'Receipt {receiptNumber}'**
  String receiptNumberValue(String receiptNumber);

  /// No description provided for @inspectionNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Inspection notes (optional)'**
  String get inspectionNotesOptional;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityShort;

  /// No description provided for @requiresReview.
  ///
  /// In en, this message translates to:
  /// **'Requires further review'**
  String get requiresReview;

  /// No description provided for @submittedResult.
  ///
  /// In en, this message translates to:
  /// **'{status} recorded.'**
  String submittedResult(String status);

  /// No description provided for @quantityVerification.
  ///
  /// In en, this message translates to:
  /// **'Quantity verification'**
  String get quantityVerification;

  /// No description provided for @quantityVerificationHelp.
  ///
  /// In en, this message translates to:
  /// **'Compare the received amount with the recorded weight.'**
  String get quantityVerificationHelp;

  /// No description provided for @selectQuantityResult.
  ///
  /// In en, this message translates to:
  /// **'Select quantity result'**
  String get selectQuantityResult;

  /// No description provided for @quantityCorrect.
  ///
  /// In en, this message translates to:
  /// **'Quantity is correct'**
  String get quantityCorrect;

  /// No description provided for @quantityIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Quantity is incorrect'**
  String get quantityIncorrect;

  /// No description provided for @quantityReview.
  ///
  /// In en, this message translates to:
  /// **'Quantity requires further review'**
  String get quantityReview;

  /// No description provided for @confirmQuantity.
  ///
  /// In en, this message translates to:
  /// **'Confirm the quantity result.'**
  String get confirmQuantity;

  /// No description provided for @productQuality.
  ///
  /// In en, this message translates to:
  /// **'Product quality'**
  String get productQuality;

  /// No description provided for @productQualityHelp.
  ///
  /// In en, this message translates to:
  /// **'Record whether the item quality is acceptable.'**
  String get productQualityHelp;

  /// No description provided for @selectQualityResult.
  ///
  /// In en, this message translates to:
  /// **'Select quality result'**
  String get selectQualityResult;

  /// No description provided for @qualityAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Quality is acceptable'**
  String get qualityAcceptable;

  /// No description provided for @qualityUnacceptable.
  ///
  /// In en, this message translates to:
  /// **'Quality is unacceptable'**
  String get qualityUnacceptable;

  /// No description provided for @qualityReview.
  ///
  /// In en, this message translates to:
  /// **'Quality requires further review'**
  String get qualityReview;

  /// No description provided for @recordQuality.
  ///
  /// In en, this message translates to:
  /// **'Record the quality result.'**
  String get recordQuality;

  /// No description provided for @submitInspection.
  ///
  /// In en, this message translates to:
  /// **'Submit inspection'**
  String get submitInspection;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @inspectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This item is not currently open for inspection. You can review its details and inspection history.'**
  String get inspectionUnavailable;

  /// No description provided for @inspectionRecorded.
  ///
  /// In en, this message translates to:
  /// **'{product}: {result} recorded.'**
  String inspectionRecorded(String product, String result);

  /// No description provided for @inspectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Inspection history'**
  String get inspectionHistory;

  /// No description provided for @noInspectionHistory.
  ///
  /// In en, this message translates to:
  /// **'No inspection results recorded yet.'**
  String get noInspectionHistory;

  /// No description provided for @resultDetermined.
  ///
  /// In en, this message translates to:
  /// **'Result determined by your selections:'**
  String get resultDetermined;

  /// No description provided for @receivedWeight.
  ///
  /// In en, this message translates to:
  /// **'Received weight'**
  String get receivedWeight;

  /// No description provided for @receiverNotes.
  ///
  /// In en, this message translates to:
  /// **'Receiver notes'**
  String get receiverNotes;

  /// No description provided for @inspectionRecordedError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load or submit this inspection.'**
  String get inspectionRecordedError;

  /// No description provided for @pendingInspections.
  ///
  /// In en, this message translates to:
  /// **'Pending inspections'**
  String get pendingInspections;

  /// No description provided for @loadingPendingInspections.
  ///
  /// In en, this message translates to:
  /// **'Loading pending inspections…'**
  String get loadingPendingInspections;

  /// No description provided for @itemsAwaitingInspection.
  ///
  /// In en, this message translates to:
  /// **'Items submitted for inspection will appear here.'**
  String get itemsAwaitingInspection;

  /// No description provided for @receiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiver;

  /// No description provided for @finalizedProgress.
  ///
  /// In en, this message translates to:
  /// **'{inspected} of {total} finalized'**
  String finalizedProgress(int inspected, int total);

  /// No description provided for @itemNotInReceipt.
  ///
  /// In en, this message translates to:
  /// **'This item is not part of the receipt.'**
  String get itemNotInReceipt;

  /// No description provided for @loadingReceiptItem.
  ///
  /// In en, this message translates to:
  /// **'Loading receipt item…'**
  String get loadingReceiptItem;

  /// No description provided for @reportsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly reports'**
  String get reportsMonthly;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get allProducts;

  /// No description provided for @allEmployees.
  ///
  /// In en, this message translates to:
  /// **'All employees'**
  String get allEmployees;

  /// No description provided for @receiptStatus.
  ///
  /// In en, this message translates to:
  /// **'Receipt status'**
  String get receiptStatus;

  /// No description provided for @receiptsCount.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsCount;

  /// No description provided for @weightByUnit.
  ///
  /// In en, this message translates to:
  /// **'Weight by unit'**
  String get weightByUnit;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @inspectedItemsValue.
  ///
  /// In en, this message translates to:
  /// **'Inspected items: {count}'**
  String inspectedItemsValue(int count);

  /// No description provided for @loadingReports.
  ///
  /// In en, this message translates to:
  /// **'Loading reports…'**
  String get loadingReports;

  /// No description provided for @loadingReportFilters.
  ///
  /// In en, this message translates to:
  /// **'Loading report filters…'**
  String get loadingReportFilters;

  /// No description provided for @noProductTotalsMatch.
  ///
  /// In en, this message translates to:
  /// **'No product totals match these report filters.'**
  String get noProductTotalsMatch;

  /// No description provided for @noReceiptHistoryMatch.
  ///
  /// In en, this message translates to:
  /// **'No receipt history matches these filters.'**
  String get noReceiptHistoryMatch;

  /// No description provided for @noInspectionResultsMatch.
  ///
  /// In en, this message translates to:
  /// **'No quality inspection results match these filters.'**
  String get noInspectionResultsMatch;

  /// No description provided for @loadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Loading dashboard…'**
  String get loadingDashboard;

  /// No description provided for @dashboardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load dashboard data. Please try again.'**
  String get dashboardLoadFailed;

  /// No description provided for @noInspectionResults.
  ///
  /// In en, this message translates to:
  /// **'No inspection results'**
  String get noInspectionResults;

  /// No description provided for @warehouseOverview.
  ///
  /// In en, this message translates to:
  /// **'Warehouse overview'**
  String get warehouseOverview;

  /// No description provided for @todayMonthReceiving.
  ///
  /// In en, this message translates to:
  /// **'Today and {month} receiving activity'**
  String todayMonthReceiving(String month);

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total products'**
  String get totalProducts;

  /// No description provided for @totalSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Total suppliers'**
  String get totalSuppliers;

  /// No description provided for @rejectedReceipts.
  ///
  /// In en, this message translates to:
  /// **'Rejected receipts'**
  String get rejectedReceipts;

  /// No description provided for @receiptsToday.
  ///
  /// In en, this message translates to:
  /// **'Receipts today'**
  String get receiptsToday;

  /// No description provided for @weightReceivedToday.
  ///
  /// In en, this message translates to:
  /// **'Weight received today'**
  String get weightReceivedToday;

  /// No description provided for @awaitingInspection.
  ///
  /// In en, this message translates to:
  /// **'Awaiting inspection'**
  String get awaitingInspection;

  /// No description provided for @approvedReceiptsMonth.
  ///
  /// In en, this message translates to:
  /// **'Approved receipts · {month}'**
  String approvedReceiptsMonth(String month);

  /// No description provided for @rejectedItemsMonth.
  ///
  /// In en, this message translates to:
  /// **'Rejected items · {month}'**
  String rejectedItemsMonth(String month);

  /// No description provided for @receiptsMonth.
  ///
  /// In en, this message translates to:
  /// **'Receipts · {month}'**
  String receiptsMonth(String month);

  /// No description provided for @weightReceivedMonth.
  ///
  /// In en, this message translates to:
  /// **'Weight received · {month}'**
  String weightReceivedMonth(String month);

  /// No description provided for @dailyReceivingActivity.
  ///
  /// In en, this message translates to:
  /// **'Daily receiving activity'**
  String get dailyReceivingActivity;

  /// No description provided for @receiptCountByDate.
  ///
  /// In en, this message translates to:
  /// **'Receipt count by receiving date'**
  String get receiptCountByDate;

  /// No description provided for @monthlyReceivingTrends.
  ///
  /// In en, this message translates to:
  /// **'Monthly receiving trends'**
  String get monthlyReceivingTrends;

  /// No description provided for @receiptsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Receipts per month'**
  String get receiptsPerMonth;

  /// No description provided for @weightReceivedByProduct.
  ///
  /// In en, this message translates to:
  /// **'Weight received by product'**
  String get weightReceivedByProduct;

  /// No description provided for @mostFrequentlyReceivedProducts.
  ///
  /// In en, this message translates to:
  /// **'Most frequently received products'**
  String get mostFrequentlyReceivedProducts;

  /// No description provided for @mostFrequentlyReceivedProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranked by receipts this month'**
  String get mostFrequentlyReceivedProductsSubtitle;

  /// No description provided for @recentReceivingActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent receiving activity'**
  String get recentReceivingActivity;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPerson;

  /// No description provided for @unitsStaySeparate.
  ///
  /// In en, this message translates to:
  /// **'Units stay separate when conversion is not valid'**
  String get unitsStaySeparate;

  /// No description provided for @qualityInspectionResults.
  ///
  /// In en, this message translates to:
  /// **'Quality inspection results'**
  String get qualityInspectionResults;

  /// No description provided for @currentMonthOutcomes.
  ///
  /// In en, this message translates to:
  /// **'Current month item inspection outcomes'**
  String get currentMonthOutcomes;

  /// No description provided for @noReceivingActivity.
  ///
  /// In en, this message translates to:
  /// **'No receiving activity'**
  String get noReceivingActivity;

  /// No description provided for @noProductWeights.
  ///
  /// In en, this message translates to:
  /// **'No product weights'**
  String get noProductWeights;

  /// No description provided for @totalReceipts.
  ///
  /// In en, this message translates to:
  /// **'Total receipts'**
  String get totalReceipts;

  /// No description provided for @receivedItems.
  ///
  /// In en, this message translates to:
  /// **'Received items'**
  String get receivedItems;

  /// No description provided for @productReceivingTotals.
  ///
  /// In en, this message translates to:
  /// **'Product receiving totals'**
  String get productReceivingTotals;

  /// No description provided for @selectedProductHistory.
  ///
  /// In en, this message translates to:
  /// **'Selected product receiving history'**
  String get selectedProductHistory;

  /// No description provided for @noProductTotals.
  ///
  /// In en, this message translates to:
  /// **'No product totals'**
  String get noProductTotals;

  /// No description provided for @qualityInspectionSummary.
  ///
  /// In en, this message translates to:
  /// **'Quality inspection summary'**
  String get qualityInspectionSummary;

  /// No description provided for @rejectedConditionalItems.
  ///
  /// In en, this message translates to:
  /// **'Rejected and conditionally accepted items'**
  String get rejectedConditionalItems;

  /// No description provided for @noExceptionItems.
  ///
  /// In en, this message translates to:
  /// **'No exception items'**
  String get noExceptionItems;

  /// No description provided for @noExceptionItemsMatch.
  ///
  /// In en, this message translates to:
  /// **'No rejected or conditionally accepted items match these filters.'**
  String get noExceptionItemsMatch;

  /// No description provided for @productReceiptsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} receipts'**
  String productReceiptsCount(int count);

  /// No description provided for @noReceiptRecords.
  ///
  /// In en, this message translates to:
  /// **'No receipt records were returned for this period.'**
  String get noReceiptRecords;

  /// No description provided for @noProductTotalsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No product totals were returned for this month.'**
  String get noProductTotalsThisMonth;

  /// No description provided for @noInspectionRecords.
  ///
  /// In en, this message translates to:
  /// **'No inspected or pending items were returned this month.'**
  String get noInspectionRecords;

  /// No description provided for @noReceiptsFound.
  ///
  /// In en, this message translates to:
  /// **'No receipts found'**
  String get noReceiptsFound;

  /// No description provided for @tryAdjustReceiptFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting the filters or create a receipt.'**
  String get tryAdjustReceiptFilters;

  /// No description provided for @weightMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Weight must be greater than zero.'**
  String get weightMustBePositive;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save. Please try again.'**
  String get saveFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete. Please try again.'**
  String get deleteFailed;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the service. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and try again.'**
  String get timeoutError;

  /// No description provided for @unauthorizedError.
  ///
  /// In en, this message translates to:
  /// **'Your session is invalid or has expired.'**
  String get unauthorizedError;

  /// No description provided for @forbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get forbiddenError;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'The requested information could not be found.'**
  String get notFoundError;

  /// No description provided for @conflictError.
  ///
  /// In en, this message translates to:
  /// **'This request conflicts with existing data.'**
  String get conflictError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again later.'**
  String get serverError;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed.'**
  String get genericError;

  /// No description provided for @serverLogoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Server logout failed.'**
  String get serverLogoutFailed;

  /// No description provided for @signedOutLocally.
  ///
  /// In en, this message translates to:
  /// **'Signed out locally. {message}'**
  String signedOutLocally(String message);

  /// No description provided for @auditHistory.
  ///
  /// In en, this message translates to:
  /// **'Audit history'**
  String get auditHistory;

  /// No description provided for @loadingAuditHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading audit history…'**
  String get loadingAuditHistory;

  /// No description provided for @noAuditEvents.
  ///
  /// In en, this message translates to:
  /// **'No audit events recorded.'**
  String get noAuditEvents;

  /// No description provided for @attachedImages.
  ///
  /// In en, this message translates to:
  /// **'Attached images'**
  String get attachedImages;

  /// No description provided for @itemNotes.
  ///
  /// In en, this message translates to:
  /// **'Item notes'**
  String get itemNotes;

  /// No description provided for @uploadReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to upload'**
  String get uploadReady;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @uploadImages.
  ///
  /// In en, this message translates to:
  /// **'Upload images'**
  String get uploadImages;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseImages.
  ///
  /// In en, this message translates to:
  /// **'Choose images'**
  String get chooseImages;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @retryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get retryUpload;

  /// No description provided for @chooseJpegPng.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPEG or PNG image.'**
  String get chooseJpegPng;

  /// No description provided for @emptyImage.
  ///
  /// In en, this message translates to:
  /// **'The selected image is empty.'**
  String get emptyImage;

  /// No description provided for @imageSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Each image must be 10 MB or smaller. Try a smaller image.'**
  String get imageSizeLimit;

  /// No description provided for @imageOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The image operation failed. Please retry.'**
  String get imageOperationFailed;

  /// No description provided for @imagesUploaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{# image uploaded} other{# images uploaded}}'**
  String imagesUploaded(int count);

  /// No description provided for @imageUploadsFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{# failed; retry or remove it} other{# failed; retry or remove them}}'**
  String imageUploadsFailed(int count);

  /// No description provided for @logoDescription.
  ///
  /// In en, this message translates to:
  /// **'SOL & SMOKER logo'**
  String get logoDescription;

  /// No description provided for @videoPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video preview unavailable. Check your connection.'**
  String get videoPreviewUnavailable;

  /// No description provided for @placeholderDescription.
  ///
  /// In en, this message translates to:
  /// **'The application foundation is ready. This workspace will be implemented in a later phase.'**
  String get placeholderDescription;

  /// No description provided for @loginBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'Food Inventory'**
  String get loginBrandTitle;

  /// No description provided for @loginBrandHeadline.
  ///
  /// In en, this message translates to:
  /// **'A clearer view of every delivery.'**
  String get loginBrandHeadline;

  /// No description provided for @loginBrandDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage incoming goods, supplier relationships, inspections, and reports from one trusted workspace.'**
  String get loginBrandDescription;

  /// No description provided for @loginBrandFooter.
  ///
  /// In en, this message translates to:
  /// **'RECEIVING  ·  QUALITY  ·  REPORTING'**
  String get loginBrandFooter;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to your inventory workspace.'**
  String get loginSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
