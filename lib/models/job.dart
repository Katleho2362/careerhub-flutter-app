// The Job class models a single job listing in CareerHub.
// This is the core data entity every screen in the app will use.
class Job {
  // --- Fields ---
  // Non-nullable fields: these must ALWAYS have a value.
  // A Job cannot logically exist without these.
  final String title;
  final String company;
  final String location;
  final String employmentType;
  final bool isOpen;
  final String description;

  // Nullable fields (note the "?"): these are allowed to be missing.
  // Dart will not let you forget to handle the "null" case elsewhere,
  // which forces safe code instead of crashes.
  final String? salary; // some employers don't disclose pay
  final DateTime? closingDate; // some listings have no fixed deadline

  // --- Default constructor ---
  // "const" means: if every value passed in is a compile-time constant,
  // Dart can build this object once and reuse it (a small perf optimisation).
  // "required" means the caller MUST supply that field — it has no default.
  // Fields without "required" (salary, closingDate) can be left out,
  // and Dart automatically treats them as null.
  const Job({
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    required this.employmentType,
    required this.isOpen,
    this.closingDate,
    required this.description,
  });

  // --- Named constructor #1: Job.closed ---
  // Business case: an employer manually closes a listing early.
  // Notice "isOpen" and "closingDate" are NOT parameters here —
  // they're fixed values set after the colon (the "initializer list").
  // This makes it IMPOSSIBLE to create a "closed" job that's still
  // accidentally marked open, because the caller can't pass isOpen at all.
  Job.closed({
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    required this.employmentType,
    required this.description,
  }) : isOpen = false, // always false for this constructor
       closingDate = null; // a closed job has no future closing date

  // --- Named constructor #2: Job.remote ---
  // Business case: CareerHub treats "remote" as a first-class category,
  // so this constructor guarantees consistent spelling/formatting
  // instead of relying on whoever creates the listing to type it correctly.
  Job.remote({
    required this.title,
    required this.company,
    this.salary,
    required this.employmentType,
    required this.isOpen,
    this.closingDate,
    required this.description,
  }) : location = 'Remote'; // always "Remote" for this constructor

  // --- Getters ---
  // A getter looks like a field from the outside, but it's actually
  // a small computed function. This keeps display/business LOGIC
  // on the model, not scattered across widgets.

  // canApply: true only if the job is currently open.
  // Written as its own getter (not just using isOpen directly in the UI)
  // so that later, if status becomes more complex (e.g. an enum with
  // Draft/Expired), only this one line needs to change — not every widget.
  bool get canApply => isOpen;

  // displaySalary: the SINGLE SOURCE OF TRUTH for how salary is shown.
  // The "??" operator means: "use salary if it's not null,
  // otherwise use this fallback text instead."
  // Widgets must call this getter and never touch `salary` directly.
  String get displaySalary => salary ?? 'Market-related';

  // --- toString override ---
  // @override tells Dart we're intentionally replacing the default
  // toString() (which normally just prints something unhelpful like
  // "Instance of 'Job'"). This version prints useful debug info instead.
  @override
  String toString() {
    // "?." means "only call this if the value isn't null" (safe access).
    // "??" again supplies a fallback if the value is null.
    return 'Job(title: $title, company: $company, location: $location, '
        'isOpen: $isOpen, salary: ${salary ?? "none"}, '
        'closingDate: ${closingDate?.toIso8601String() ?? "none"})';
  }
}
