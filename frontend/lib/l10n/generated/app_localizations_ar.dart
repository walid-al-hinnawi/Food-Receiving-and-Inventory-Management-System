// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'SOL & SMOKER';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get products => 'المواد';

  @override
  String get suppliers => 'المجهزون';

  @override
  String get receipts => 'السندات';

  @override
  String get quality => 'الجودة';

  @override
  String get reports => 'التقارير';

  @override
  String get receiptHistory => 'سجل السندات';

  @override
  String get users => 'المستخدمون';

  @override
  String get settings => 'الإعدادات';

  @override
  String get inventory => 'المخزون';

  @override
  String get warehouse => 'المستودع';

  @override
  String get addWarehouse => 'إضافة مستودع';

  @override
  String get warehouseName => 'اسم المستودع';

  @override
  String get stockBalances => 'أرصدة المخزون';

  @override
  String get movementHistory => 'سجل الحركات';

  @override
  String get issueStock => 'صرف مخزون';

  @override
  String get adjustStock => 'تسوية المخزون';

  @override
  String get transferStock => 'نقل المخزون';

  @override
  String get destinationWarehouse => 'المستودع الوجهة';

  @override
  String get adjustmentDirection => 'اتجاه التسوية';

  @override
  String get increase => 'زيادة';

  @override
  String get decrease => 'نقصان';

  @override
  String get product => 'المادة';

  @override
  String get quantity => 'الكمية';

  @override
  String get reason => 'السبب';

  @override
  String get noInventoryBalances => 'لا توجد أرصدة لهذا المستودع.';

  @override
  String get noInventoryMovements => 'لا توجد حركات مخزون حتى الآن.';

  @override
  String get inventoryLoadFailed => 'تعذر تحميل المخزون.';

  @override
  String get inventoryActionFailed => 'فشلت عملية المخزون';

  @override
  String get enterPositiveQuantity => 'أدخل كمية أكبر من صفر.';

  @override
  String get home => 'الرئيسية';

  @override
  String get toggleTheme => 'تغيير المظهر';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get accessDenied => 'تم رفض الوصول';

  @override
  String get pageNotFound => 'تعذر العثور على هذه الصفحة.';

  @override
  String get accessDeniedMessage => 'ليس لحسابك صلاحية الوصول إلى هذه الصفحة.';

  @override
  String get returnToDashboard => 'العودة إلى لوحة التحكم';

  @override
  String get signInToContinue => 'سجّل الدخول للمتابعة';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameEmail => 'اسم المستخدم (البريد الإلكتروني)';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get enterUsername => 'أدخل اسم المستخدم.';

  @override
  String get enterPassword => 'أدخل كلمة المرور.';

  @override
  String get signInFailed => 'تعذر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get productSaveFailed => 'تعذر حفظ المادة. حاول مرة أخرى.';

  @override
  String get productLoadFailed => 'تعذر تحميل المادة.';

  @override
  String get productsLoadFailed =>
      'تعذر تحميل المواد أو تحديثها. حاول مرة أخرى.';

  @override
  String get suppliersLoadFailed =>
      'تعذر تحميل المجهزين أو تحديثهم. حاول مرة أخرى.';

  @override
  String get supplierLoadFailed => 'تعذر تحميل المجهز.';

  @override
  String get supplierSaveFailed => 'تعذر حفظ المجهز. حاول مرة أخرى.';

  @override
  String get userLoadFailed => 'تعذر تحميل المستخدم.';

  @override
  String get usersLoadFailed =>
      'تعذر تحميل المستخدمين أو تحديثهم. حاول مرة أخرى.';

  @override
  String get userSaveFailed => 'تعذر حفظ المستخدم. حاول مرة أخرى.';

  @override
  String get receiptLoadFailed => 'تعذر تحميل معلومات السند المطلوبة.';

  @override
  String get receiptsLoadFailed => 'تعذر تحميل السندات.';

  @override
  String get receiptSaveFailed => 'تعذر حفظ السند. حاول مرة أخرى.';

  @override
  String draftSubmissionFailed(String receiptNumber, String message) {
    return 'تم حفظ المسودة $receiptNumber، لكن تعذر إرسالها: $message';
  }

  @override
  String get catalogLoadFailed => 'تعذر تحميل الدليل.';

  @override
  String get inspectionLoadFailed => 'تعذر تحميل بيانات الفحوصات المعلّقة.';

  @override
  String get inspectionActionFailed => 'تعذر تحميل هذا الفحص أو إرساله.';

  @override
  String get reportsLoadFailed => 'تعذر تحميل التقارير. حاول مرة أخرى.';

  @override
  String get imageUnavailable => 'تعذر تحميل الصورة.';

  @override
  String get sessionExpired => 'انتهت صلاحية جلستك. يرجى تسجيل الدخول مجدداً.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get enterWorkspace => 'الدخول إلى مساحة العمل';

  @override
  String get welcomeHeadline => 'الطعام الشهي يبدأ\nبنارٍ متقنة.';

  @override
  String get welcomeEyebrow => 'إلهام من النار. جاهزون للمخزون.';

  @override
  String get welcomeDescription =>
      'مكونات طازجة تصل، وجودة تُقدَّم. تابع كل شحنة وكل تفصيل.';

  @override
  String get welcomeCapabilities => 'الاستلام · المخزون · الجودة';

  @override
  String get videoCredit => 'الفيديو: Pexels';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get languageSaveFailed => 'تعذر حفظ تفضيل اللغة. حاول مرة أخرى.';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get restoringSession => 'جارٍ استعادة جلستك…';

  @override
  String get openingWorkspace => 'جارٍ فتح مساحة العمل…';

  @override
  String get sessionRestoreFailed => 'تعذرت استعادة جلستك. تحقق من اتصالك.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get close => 'إغلاق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get search => 'بحث';

  @override
  String get filter => 'تصفية';

  @override
  String get refresh => 'تحديث';

  @override
  String get confirm => 'تأكيد';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get all => 'الكل';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get status => 'الحالة';

  @override
  String get actions => 'الإجراءات';

  @override
  String get clear => 'مسح';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get firstPage => 'الصفحة الأولى';

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String get lastPage => 'الصفحة الأخيرة';

  @override
  String resultsPageOf(int results, int page, int totalPages) {
    return '$results نتيجة · الصفحة $page من $totalPages';
  }

  @override
  String pageOf(int page, int totalPages) {
    return 'الصفحة $page من $totalPages';
  }

  @override
  String get addProduct => 'إضافة مادة';

  @override
  String get createProduct => 'إنشاء مادة';

  @override
  String get editProduct => 'تعديل المادة';

  @override
  String get deleteProduct => 'حذف المادة';

  @override
  String get productCode => 'رمز المادة';

  @override
  String get productName => 'اسم المادة';

  @override
  String get enterProductCode => 'أدخل رمز المادة.';

  @override
  String get enterProductName => 'أدخل اسم المادة.';

  @override
  String get defaultUnit => 'الوحدة الافتراضية';

  @override
  String get defaultMeasurementUnit => 'وحدة القياس الافتراضية';

  @override
  String get category => 'الفئة';

  @override
  String get categoryOptional => 'الفئة (اختياري)';

  @override
  String get description => 'الوصف';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get optional => 'اختياري';

  @override
  String get searchName => 'البحث بالاسم';

  @override
  String get searchCode => 'البحث بالرمز';

  @override
  String get code => 'الرمز';

  @override
  String get activate => 'تفعيل';

  @override
  String get deactivate => 'إلغاء التفعيل';

  @override
  String get activateProduct => 'تفعيل المادة';

  @override
  String get deactivateProduct => 'إلغاء تفعيل المادة';

  @override
  String viewNamed(String name) {
    return 'عرض $name';
  }

  @override
  String editNamed(String name) {
    return 'تعديل $name';
  }

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get activateProductConfirm => 'هل تريد تفعيل المادة؟';

  @override
  String get deactivateProductConfirm => 'هل تريد إلغاء تفعيل المادة؟';

  @override
  String get tryAdjustProductFilters => 'جرّب تعديل عوامل التصفية أو أضف مادة.';

  @override
  String get loadingProducts => 'جارٍ تحميل المواد…';

  @override
  String get loadingProduct => 'جارٍ تحميل المادة…';

  @override
  String get addSupplier => 'إضافة مجهز';

  @override
  String get editSupplier => 'تعديل المجهز';

  @override
  String get supplierName => 'اسم المجهز';

  @override
  String get enterSupplierName => 'أدخل اسم المجهز.';

  @override
  String get enterPhoneNumber => 'أدخل رقم الهاتف.';

  @override
  String get enterValidEmail => 'أدخل بريداً إلكترونياً صالحاً.';

  @override
  String get emailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get createSupplier => 'إنشاء مجهز';

  @override
  String get activateSupplier => 'تفعيل المجهز';

  @override
  String get deactivateSupplier => 'إلغاء تفعيل المجهز';

  @override
  String get activateSupplierConfirm => 'هل تريد تفعيل المجهز؟';

  @override
  String get deactivateSupplierConfirm => 'هل تريد إلغاء تفعيل المجهز؟';

  @override
  String get noSuppliersFound => 'لم يتم العثور على مجهزين';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get address => 'العنوان';

  @override
  String get notes => 'ملاحظات';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get searchSupplier => 'البحث بالاسم أو الهاتف أو البريد الإلكتروني';

  @override
  String get tryAdjustSupplierFilters =>
      'جرّب تعديل عوامل التصفية أو أضف مجهزاً.';

  @override
  String get loadingSuppliers => 'جارٍ تحميل المجهزين…';

  @override
  String get loadingSupplier => 'جارٍ تحميل المجهز…';

  @override
  String get enterAddress => 'أدخل العنوان.';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get userManagement => 'إدارة المستخدمين';

  @override
  String get noUsersYet => 'لا يوجد مستخدمون بعد';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get enterUsernameValidation => 'أدخل اسم المستخدم.';

  @override
  String get enterDisplayName => 'أدخل الاسم الظاهر.';

  @override
  String get passwordMinimumRule => 'يجب ألا تقل كلمة المرور عن 12 حرفاً.';

  @override
  String get passwordMinimumError => 'استخدم 12 حرفاً على الأقل.';

  @override
  String get selectRoleError => 'اختر دوراً واحداً على الأقل.';

  @override
  String get deactivateUser => 'إلغاء تفعيل المستخدم';

  @override
  String get activateUser => 'تفعيل المستخدم';

  @override
  String get name => 'الاسم';

  @override
  String get administrator => 'مدير النظام';

  @override
  String get qualityInspector => 'مفتش الجودة';

  @override
  String get viewer => 'مشاهد';

  @override
  String get displayName => 'الاسم الظاهر';

  @override
  String get temporaryPassword => 'كلمة مرور مؤقتة';

  @override
  String get roles => 'الأدوار';

  @override
  String get createUser => 'إنشاء مستخدم';

  @override
  String get loadingUsers => 'جارٍ تحميل المستخدمين…';

  @override
  String get createUserForAccess =>
      'أنشئ مستخدماً لمنحه صلاحية الوصول إلى النظام.';

  @override
  String get goodsReceipts => 'سندات استلام البضائع';

  @override
  String get newReceipt => 'سند جديد';

  @override
  String get receiptNumber => 'رقم السند';

  @override
  String get receipt => 'السند';

  @override
  String get receiptDate => 'تاريخ السند';

  @override
  String get receivingDate => 'تاريخ الاستلام';

  @override
  String receivingDateValue(String date) {
    return 'تاريخ الاستلام: $date';
  }

  @override
  String supplierValue(String supplier) {
    return 'المجهز: $supplier';
  }

  @override
  String itemsValue(int count) {
    return 'المواد: $count';
  }

  @override
  String employeeValue(String employee) {
    return 'الموظف: $employee';
  }

  @override
  String get employee => 'الموظف';

  @override
  String get supplier => 'المجهز';

  @override
  String get items => 'المواد';

  @override
  String get allSuppliers => 'كل المجهزين';

  @override
  String get allStatuses => 'كل الحالات';

  @override
  String get receiptItems => 'مواد السند';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get selectProduct => 'اختر مادة';

  @override
  String get selectProductForItem => 'اختر مادة لهذا البند.';

  @override
  String get enterWeight => 'أدخل الوزن.';

  @override
  String get weightPrecision => 'استخدم حتى 9 أرقام و3 منازل عشرية.';

  @override
  String get minimumWeight => 'الحد الأدنى للوزن هو 0.001.';

  @override
  String get dateRange => 'الفترة الزمنية';

  @override
  String get any => 'أي';

  @override
  String datesValue(String dates) {
    return 'التواريخ: $dates';
  }

  @override
  String monthValue(String month) {
    return 'الشهر: $month';
  }

  @override
  String get chooseDateInMonth => 'اختر تاريخاً ضمن الشهر';

  @override
  String get selectActiveProductError => 'اختر مادة نشطة.';

  @override
  String get noProductsFound => 'لم يتم العثور على مواد';

  @override
  String get noActiveProductsFound => 'لم يتم العثور على مواد نشطة';

  @override
  String get draft => 'مسودة';

  @override
  String get approved => 'تمت الموافقة';

  @override
  String get rejected => 'مرفوض';

  @override
  String get cancelled => 'ملغى';

  @override
  String get searchReceiptNumber => 'البحث برقم السند';

  @override
  String get newGoodsReceipt => 'سند استلام بضائع جديد';

  @override
  String get receiptNotesOptional => 'ملاحظات السند (اختياري)';

  @override
  String get noSupplier => 'لا يوجد مجهز';

  @override
  String get weight => 'الوزن';

  @override
  String get unit => 'الوحدة';

  @override
  String get exampleWeight => 'مثال: 12.5';

  @override
  String get pendingInspection => 'بانتظار الفحص';

  @override
  String get itemNotesOptional => 'ملاحظات المادة (اختياري)';

  @override
  String get selectActiveProduct => 'اختر مادة نشطة';

  @override
  String get searchProducts => 'البحث عن المواد';

  @override
  String itemNumber(int number) {
    return 'المادة $number';
  }

  @override
  String removeItem(int number) {
    return 'إزالة المادة $number';
  }

  @override
  String get saveAsDraft => 'حفظ كمسودة';

  @override
  String get submitForInspection => 'إرسال للفحص';

  @override
  String get submitReceiptConfirm => 'هل تريد إرسال السند للفحص؟';

  @override
  String get receiptLockWarning =>
      'سيتم قفل مواد السند وأوزانها أمام المستلمين العاديين.';

  @override
  String get draftSubmissionNotice =>
      'تم حفظ السند كمسودة، لكن لم يكتمل الإرسال. راجع المسودة وحاول مرة أخرى.';

  @override
  String get keepAsDraft => 'الاحتفاظ كمسودة';

  @override
  String get submit => 'إرسال';

  @override
  String get addPhotograph => 'التقاط صورة';

  @override
  String get deletePhotographConfirm => 'هل تريد حذف الصورة؟';

  @override
  String get keep => 'إبقاء';

  @override
  String get photographDeleted => 'تم حذف الصورة.';

  @override
  String get noPhotographs => 'لا توجد صور مرفقة.';

  @override
  String get view => 'عرض';

  @override
  String get retryLoadingImages => 'إعادة محاولة تحميل الصور';

  @override
  String get retryImageDownload => 'إعادة محاولة تنزيل الصورة';

  @override
  String get deletePhotograph => 'حذف الصورة';

  @override
  String imageLoadFailed(String error) {
    return 'تعذر تحميل الصورة: $error';
  }

  @override
  String get imageDisplayFailed => 'تعذر عرض الصورة';

  @override
  String get qualityInspection => 'فحص الجودة';

  @override
  String get inspectionStatus => 'حالة الفحص';

  @override
  String get passed => 'ناجح';

  @override
  String get failed => 'فاشل';

  @override
  String get conditional => 'مشروط';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get inspector => 'الفاحص';

  @override
  String get inspectionNotes => 'ملاحظات الفحص';

  @override
  String get inspectionInstructions =>
      'افحص كل مادة في السند على حدة. قرار فحص مادة لا يؤثر في المواد الأخرى.';

  @override
  String get noPendingInspections => 'لا توجد فحوصات معلّقة';

  @override
  String get reviewItem => 'مراجعة المادة';

  @override
  String get inspectItem => 'فحص المادة';

  @override
  String get receiptInspectionProgress => 'تقدم فحص السند';

  @override
  String get inspectionResult => 'نتيجة الفحص';

  @override
  String receiptNumberValue(String receiptNumber) {
    return 'السند $receiptNumber';
  }

  @override
  String get inspectionNotesOptional => 'ملاحظات الفحص (اختياري)';

  @override
  String get quantityShort => 'الكمية';

  @override
  String get requiresReview => 'يتطلب مراجعة إضافية';

  @override
  String submittedResult(String status) {
    return 'تم تسجيل $status.';
  }

  @override
  String get quantityVerification => 'التحقق من الكمية';

  @override
  String get quantityVerificationHelp => 'قارن الكمية المستلمة بالوزن المسجل.';

  @override
  String get selectQuantityResult => 'اختر نتيجة الكمية';

  @override
  String get quantityCorrect => 'الكمية صحيحة';

  @override
  String get quantityIncorrect => 'الكمية غير صحيحة';

  @override
  String get quantityReview => 'الكمية بحاجة إلى مراجعة إضافية';

  @override
  String get confirmQuantity => 'أكد نتيجة التحقق من الكمية.';

  @override
  String get productQuality => 'جودة المادة';

  @override
  String get productQualityHelp => 'سجّل ما إذا كانت جودة المادة مقبولة.';

  @override
  String get selectQualityResult => 'اختر نتيجة الجودة';

  @override
  String get qualityAcceptable => 'الجودة مقبولة';

  @override
  String get qualityUnacceptable => 'الجودة غير مقبولة';

  @override
  String get qualityReview => 'الجودة بحاجة إلى مراجعة إضافية';

  @override
  String get recordQuality => 'سجّل نتيجة الجودة.';

  @override
  String get submitInspection => 'إرسال الفحص';

  @override
  String get submitting => 'جارٍ الإرسال…';

  @override
  String get inspectionUnavailable =>
      'هذه المادة ليست متاحة للفحص حالياً. يمكنك مراجعة تفاصيلها وسجل فحصها.';

  @override
  String inspectionRecorded(String product, String result) {
    return '$product: تم تسجيل النتيجة $result.';
  }

  @override
  String get inspectionHistory => 'سجل الفحص';

  @override
  String get noInspectionHistory => 'لم يتم تسجيل نتائج فحص بعد.';

  @override
  String get resultDetermined => 'تُحدَّد النتيجة بناءً على اختياراتك:';

  @override
  String get receivedWeight => 'الوزن المستلم';

  @override
  String get receiverNotes => 'ملاحظات المستلم';

  @override
  String get inspectionRecordedError => 'تعذر تحميل هذا الفحص أو إرساله.';

  @override
  String get pendingInspections => 'الفحوصات المعلّقة';

  @override
  String get loadingPendingInspections => 'جارٍ تحميل الفحوصات المعلّقة…';

  @override
  String get itemsAwaitingInspection => 'ستظهر هنا المواد المرسلة للفحص.';

  @override
  String get receiver => 'المستلم';

  @override
  String finalizedProgress(int inspected, int total) {
    return 'اكتمل فحص $inspected من أصل $total';
  }

  @override
  String get itemNotInReceipt => 'هذه المادة غير مدرجة في السند.';

  @override
  String get loadingReceiptItem => 'جارٍ تحميل مادة السند…';

  @override
  String get reportsMonthly => 'التقارير الشهرية';

  @override
  String get year => 'السنة';

  @override
  String get month => 'الشهر';

  @override
  String get allProducts => 'كل المواد';

  @override
  String get allEmployees => 'كل الموظفين';

  @override
  String get receiptStatus => 'حالة السند';

  @override
  String get receiptsCount => 'السندات';

  @override
  String get weightByUnit => 'الوزن حسب الوحدة';

  @override
  String get date => 'التاريخ';

  @override
  String itemsCount(int count) {
    return '$count مواد';
  }

  @override
  String inspectedItemsValue(int count) {
    return 'المواد التي تم فحصها: $count';
  }

  @override
  String get loadingReports => 'جارٍ تحميل التقارير…';

  @override
  String get loadingReportFilters => 'جارٍ تحميل عوامل تصفية التقارير…';

  @override
  String get noProductTotalsMatch =>
      'لا توجد إجماليات للمواد تطابق عوامل التصفية.';

  @override
  String get noReceiptHistoryMatch => 'لا يوجد سجل سندات يطابق عوامل التصفية.';

  @override
  String get noInspectionResultsMatch =>
      'لا توجد نتائج فحص جودة تطابق عوامل التصفية.';

  @override
  String get loadingDashboard => 'جارٍ تحميل لوحة التحكم…';

  @override
  String get dashboardLoadFailed =>
      'تعذر تحميل بيانات لوحة التحكم. حاول مرة أخرى.';

  @override
  String get noInspectionResults => 'لا توجد نتائج فحص';

  @override
  String get warehouseOverview => 'نظرة عامة على المستودع';

  @override
  String todayMonthReceiving(String month) {
    return 'نشاط الاستلام اليوم وخلال $month';
  }

  @override
  String get totalProducts => 'إجمالي المواد';

  @override
  String get totalSuppliers => 'إجمالي المجهزين';

  @override
  String get rejectedReceipts => 'السندات المرفوضة';

  @override
  String get receiptsToday => 'سندات اليوم';

  @override
  String get weightReceivedToday => 'الوزن المستلم اليوم';

  @override
  String get awaitingInspection => 'بانتظار الفحص';

  @override
  String approvedReceiptsMonth(String month) {
    return 'السندات المعتمدة · $month';
  }

  @override
  String rejectedItemsMonth(String month) {
    return 'المواد المرفوضة · $month';
  }

  @override
  String receiptsMonth(String month) {
    return 'السندات · $month';
  }

  @override
  String weightReceivedMonth(String month) {
    return 'الوزن المستلم · $month';
  }

  @override
  String get dailyReceivingActivity => 'نشاط الاستلام اليومي';

  @override
  String get receiptCountByDate => 'عدد السندات حسب تاريخ الاستلام';

  @override
  String get monthlyReceivingTrends => 'اتجاهات الاستلام الشهرية';

  @override
  String get receiptsPerMonth => 'السندات لكل شهر';

  @override
  String get weightReceivedByProduct => 'الوزن المستلم حسب المادة';

  @override
  String get mostFrequentlyReceivedProducts => 'المواد الأكثر استلاماً';

  @override
  String get mostFrequentlyReceivedProductsSubtitle =>
      'مرتبة حسب عدد السندات هذا الشهر';

  @override
  String get recentReceivingActivity => 'أحدث نشاط للاستلام';

  @override
  String get contactPerson => 'الشخص المسؤول';

  @override
  String get unitsStaySeparate => 'تُعرض الوحدات منفصلة عند تعذر التحويل بينها';

  @override
  String get qualityInspectionResults => 'نتائج فحص الجودة';

  @override
  String get currentMonthOutcomes => 'نتائج فحص المواد خلال الشهر الحالي';

  @override
  String get noReceivingActivity => 'لا يوجد نشاط استلام';

  @override
  String get noProductWeights => 'لا توجد أوزان للمواد';

  @override
  String get totalReceipts => 'إجمالي السندات';

  @override
  String get receivedItems => 'المواد المستلمة';

  @override
  String get productReceivingTotals => 'إجماليات استلام المواد';

  @override
  String get selectedProductHistory => 'سجل استلام المادة المحددة';

  @override
  String get noProductTotals => 'لا توجد إجماليات للمواد';

  @override
  String get qualityInspectionSummary => 'ملخص فحص الجودة';

  @override
  String get rejectedConditionalItems => 'المواد المرفوضة والمقبولة بشروط';

  @override
  String get noExceptionItems => 'لا توجد مواد استثنائية';

  @override
  String get noExceptionItemsMatch =>
      'لا توجد مواد مرفوضة أو مقبولة بشروط تطابق عوامل التصفية.';

  @override
  String productReceiptsCount(int count) {
    return '$count سند';
  }

  @override
  String get noReceiptRecords => 'لم تُرجع هذه الفترة أي سجلات استلام.';

  @override
  String get noProductTotalsThisMonth =>
      'لم تُرجع المواد أي إجماليات لهذا الشهر.';

  @override
  String get noInspectionRecords =>
      'لم تُرجع بيانات هذا الشهر أي مواد مفحوصة أو معلّقة.';

  @override
  String get noReceiptsFound => 'لم يتم العثور على سندات';

  @override
  String get tryAdjustReceiptFilters =>
      'جرّب تعديل عوامل التصفية أو أنشئ سنداً.';

  @override
  String get weightMustBePositive => 'يجب أن يكون الوزن أكبر من صفر.';

  @override
  String get saveFailed => 'تعذر الحفظ. حاول مرة أخرى.';

  @override
  String get deleteFailed => 'تعذر الحذف. حاول مرة أخرى.';

  @override
  String get networkError =>
      'تعذر الوصول إلى الخدمة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get timeoutError => 'انتهت مهلة الطلب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get unauthorizedError => 'جلسة الدخول غير صالحة أو منتهية.';

  @override
  String get forbiddenError => 'ليست لديك صلاحية تنفيذ هذا الإجراء.';

  @override
  String get notFoundError => 'تعذر العثور على المعلومات المطلوبة.';

  @override
  String get conflictError => 'يتعارض هذا الطلب مع بيانات موجودة.';

  @override
  String get serverError => 'الخدمة غير متاحة مؤقتاً. حاول مرة أخرى لاحقاً.';

  @override
  String get genericError => 'تعذر إكمال الطلب.';

  @override
  String get serverLogoutFailed => 'تعذر تسجيل الخروج من الخادم.';

  @override
  String signedOutLocally(String message) {
    return 'تم تسجيل الخروج محلياً. $message';
  }

  @override
  String get auditHistory => 'سجل التدقيق';

  @override
  String get loadingAuditHistory => 'جارٍ تحميل سجل التدقيق…';

  @override
  String get noAuditEvents => 'لم يتم تسجيل أحداث تدقيق.';

  @override
  String get attachedImages => 'الصور المرفقة';

  @override
  String get itemNotes => 'ملاحظات المادة';

  @override
  String get uploadReady => 'جاهزة للرفع';

  @override
  String get uploading => 'جارٍ الرفع…';

  @override
  String get uploadImages => 'رفع الصور';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get chooseImages => 'اختيار الصور';

  @override
  String get removeImage => 'إزالة الصورة';

  @override
  String get retryUpload => 'إعادة محاولة الرفع';

  @override
  String get chooseJpegPng => 'اختر صورة بصيغة JPEG أو PNG.';

  @override
  String get emptyImage => 'الصورة المحددة فارغة.';

  @override
  String get imageSizeLimit =>
      'يجب ألا يتجاوز حجم الصورة 10 ميغابايت. اختر صورة أصغر.';

  @override
  String get imageOperationFailed =>
      'تعذرت معالجة الصورة. يرجى المحاولة مرة أخرى.';

  @override
  String imagesUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم رفع # صورة',
      many: 'تم رفع # صورة',
      few: 'تم رفع # صور',
      two: 'تم رفع صورتين',
      one: 'تم رفع صورة واحدة',
      zero: 'لم يتم رفع أي صورة',
    );
    return '$_temp0';
  }

  @override
  String imageUploadsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فشل رفع # صورة؛ أعد المحاولة أو أزلها',
      many: 'فشل رفع # صورة؛ أعد المحاولة أو أزلها',
      few: 'فشل رفع # صور؛ أعد المحاولة أو أزلها',
      two: 'فشل رفع صورتين؛ أعد المحاولة أو أزلهما',
      one: 'فشل رفع صورة واحدة؛ أعد المحاولة أو أزلها',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get logoDescription => 'شعار سول آند سموكر';

  @override
  String get videoPreviewUnavailable =>
      'تعذر تشغيل معاينة الفيديو. تحقق من اتصالك.';

  @override
  String get placeholderDescription =>
      'أساس التطبيق جاهز. ستتم إضافة وظائف مساحة العمل في مرحلة لاحقة.';

  @override
  String get loginBrandTitle => 'إدارة المخزون';

  @override
  String get loginBrandHeadline => 'رؤية أوضح لكل شحنة واردة.';

  @override
  String get loginBrandDescription =>
      'أدر البضائع الواردة والمجهزين وفحوصات الجودة والتقارير من مساحة عمل موثوقة واحدة.';

  @override
  String get loginBrandFooter => 'الاستلام  ·  الجودة  ·  التقارير';

  @override
  String get loginWelcomeBack => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول للمتابعة إلى مساحة إدارة المخزون.';
}
