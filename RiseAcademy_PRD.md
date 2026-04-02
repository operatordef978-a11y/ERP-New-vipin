# RiseAcademy — Product Requirements Document (PRD)
### Flutter Mobile Application
**Version:** 1.0  
**Date:** March 2026  
**Platform:** Flutter (Android + iOS)  
**Database:** Local Hive DB (Phase 1) → Remote DB (Phase 2)  
**Builder:** Google Antigravity  

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [User Roles & Institution Types](#2-user-roles--institution-types)
3. [Design System](#3-design-system)
4. [App Architecture](#4-app-architecture)
5. [Feature List](#5-feature-list)
6. [Phase 1 — Setup & Auth](#6-phase-1--setup--auth)
7. [Phase 2 — Dashboards](#7-phase-2--dashboards)
8. [Phase 3 — Tab Screens](#8-phase-3--tab-screens)
9. [Phase 4 — Role Logic & Security](#9-phase-4--role-logic--security)
10. [Navigation Structure](#10-navigation-structure)
11. [Security Rules](#11-security-rules)

---

## 1. Project Overview

RiseAcademy is a Flutter mobile application that serves as a consumer-facing portal on top of the CampusOnClick ERP system. It provides students and parents with real-time access to academic, financial, and administrative information.

### Core Principles
- One app, two roles (Student + Parent)
- Institution type (School/College) controls feature visibility
- Clean, minimal UI — dark charcoal + amber gold + warm white theme
- Local Hive DB for Phase 1, remote ERP API for Phase 2
- Security-first approach throughout

---

## 2. User Roles & Institution Types

### Roles
| Role | Access |
|---|---|
| Student | Own academic data, fees, attendance, hostel, leave |
| Parent | Child's data (view), fees (pay), leave (apply on behalf) |

### Institution Types
| Type | Detection | Features |
|---|---|---|
| School | School name entered at signup | Student + Parent both available |
| College | Institution code entered at signup | Student only, no parent role |

### Role + Institution Logic
```
School → Student role → Full student features
School → Parent role → Full parent features (view-only hostel)
College → Student role → Full student features (no parent option)
```

---

## 3. Design System

### Color Palette
```dart
primaryDark:    Color(0xFF1A1A1A)  // Near Black
amberGold:      Color(0xFFD4A017)  // Primary Accent
warmWhite:      Color(0xFFF5F4F0)  // Background
warmGrey:       Color(0xFFF0EFEB)  // Input Fill
textPrimary:    Color(0xFF1A1A1A)  // Main Text
textSecondary:  Color(0xFF8A8880)  // Subtitle Text
borderLight:    Color(0xFFE0DFDB)  // Dividers
success:        Color(0xFF27AE60)  // Green
error:          Color(0xFFE74C3C)  // Red
warning:        Color(0xFFE67E22)  // Orange
```

### Typography
```dart
// Headings — Google Fonts Poppins
pageTitle:      Poppins SemiBold 22px
sectionHeader:  Poppins Medium 18px
cardTitle:      Poppins SemiBold 16px
buttonText:     Poppins SemiBold 15px

// Body — Google Fonts Inter
bodyText:       Inter Regular 14px
subText:        Inter Regular 12px
caption:        Inter Light 11px
label:          Inter Medium 11px (uppercase + letter-spacing 1.5)
```

### Spacing
```dart
screenPadding:      16px (horizontal)
cardPadding:        16px
cardRadius:         12px
buttonRadius:       14px
sectionGap:         24px
cardGap:            12px
bottomNavHeight:    60px
topBarHeight:       56px
```

### Component Rules
- Cards: White bg, shadow `0px 2px 8px rgba(0,0,0,0.08)`, 12px radius
- Inputs: Warm grey fill `#F0EFEB`, amber border on focus, 56px height, 12px radius
- Buttons: Primary = Near Black fill, CTA Final = Amber Gold fill
- Loading: Skeleton loaders only — no spinners
- Empty States: Icon + grey italic message centered

---

## 4. App Architecture

### Project Structure
```
lib/
├── core/
│   ├── constants/
│   │   ├── colors.dart
│   │   ├── typography.dart
│   │   └── strings.dart
│   ├── security/
│   │   ├── encryption.dart
│   │   └── validator.dart
│   └── router/
│       ├── app_router.dart
│       └── dashboard_router.dart
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── institution_model.dart
│   │   ├── student_model.dart
│   │   └── parent_model.dart
│   └── services/
│       ├── auth_service.dart
│       └── local_db_service.dart
├── features/
│   ├── auth/
│   │   ├── login/
│   │   │   ├── login_screen.dart
│   │   │   └── login_notifier.dart
│   │   └── signup/
│   │       ├── signup_screen.dart
│   │       ├── signup_success_screen.dart
│   │       └── signup_notifier.dart
│   ├── shared/
│   │   └── widgets/
│   │       ├── app_top_bar.dart
│   │       ├── stat_pill_row.dart
│   │       ├── section_header.dart
│   │       ├── info_card.dart
│   │       ├── quick_action_button.dart
│   │       ├── empty_state_widget.dart
│   │       └── bottom_nav_bar.dart
│   ├── student/
│   │   ├── dashboard/
│   │   ├── academics/
│   │   ├── fees/
│   │   ├── leave/
│   │   ├── attendance/
│   │   ├── hostel/
│   │   ├── notices/
│   │   └── profile/
│   └── parent/
│       ├── dashboard/
│       ├── academics/
│       ├── fees/
│       ├── leave/
│       ├── attendance/
│       ├── hostel/
│       ├── notices/
│       └── profile/
└── main.dart
```

### State Management
- Use **Riverpod** throughout
- Each screen has its own Notifier
- Data flows: Hive DB → Service → Notifier → UI
- No direct DB calls inside widgets

---

## 5. Feature List

### Student Side
| Screen | Tab | Features |
|---|---|---|
| Dashboard | Home | Attendance %, homework alerts, exam updates, notices, quick actions |
| Academics | Academics | Timetable, homework, study materials, exam schedule, results |
| Fees | Fees | Fee due, fee structure, online payment, payment history |
| Leave | Leave | Apply leave, leave status |
| Profile | Profile | Personal info, academic info, parent details, documents, hostel access, notices, settings |
| Attendance | Profile → Quick Access | Daily calendar, lecture-wise subject attendance |
| Hostel | Profile → Quick Access | Room details, hostel attendance, apply leave, exit pass |
| Notices | Profile → Quick Access | Notice list, notice detail |

### Parent Side
| Screen | Tab | Features |
|---|---|---|
| Dashboard | Home | Child overview, child selector, attendance, fees, notices, quick actions |
| Academics | Academics | Child's homework + submission status, exam schedule, results, study materials |
| Fees | Fees | Fee structure, due fees, online payment, payment history |
| Leave | Leave | Apply leave for child, leave status |
| Profile | Profile | Child profile, documents, attendance view, hostel (view only), notices, settings |
| Attendance | Profile → Quick Access | Daily attendance, monthly summary |
| Hostel | Profile → Quick Access | Room details (view), hostel attendance (view), leave status (view only) |

### Difference Summary
| Feature | Student | Parent |
|---|---|---|
| Hostel Leave Apply | ✅ Full form | ❌ View only |
| Exit Pass | ✅ Apply + QR | ❌ Hidden |
| Child Selector | ❌ | ✅ If multiple children |
| Submission Status | ❌ | ✅ On homework |
| Fee Structure | ✅ | ✅ + Pay |

---

## 6. Phase 1 — Setup & Auth

### Prompt 1 — Project Setup

```
Create a Flutter project called "RiseAcademy".

PROJECT STRUCTURE:
lib/
├── core/
│   ├── constants/
│   │   ├── colors.dart
│   │   ├── typography.dart
│   │   └── strings.dart
│   ├── security/
│   │   ├── encryption.dart
│   │   └── validator.dart
│   └── router/
│       └── app_router.dart
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   └── institution_model.dart
│   └── services/
│       ├── auth_service.dart
│       └── local_db_service.dart
├── features/
│   ├── auth/
│   ├── student/
│   └── parent/
└── main.dart

─────────────────────────────
LOCAL DATABASE — Hive
─────────────────────────────
Setup Hive with these boxes:
- userBox — stores logged in user session
- institutionBox — stores institution list

UserModel fields:
  String id (auto UUID)
  String name
  String email
  String username
  String phone
  String role (student/parent)
  String institutionType (school/college)
  String institutionName
  String enrollmentId
  String hashedPassword (bcrypt hashed — never plain)
  String? childEnrollmentId (parent only)
  bool rememberMe
  DateTime createdAt

InstitutionModel fields:
  String id
  String name
  String? code (college only)
  String type (school/college)

─────────────────────────────
SECURITY RULES
─────────────────────────────
- NEVER store plain text password
- Hash password using flutter_bcrypt before saving
- Use flutter_secure_storage for session token
- Validate all inputs before processing
- Sanitize all text inputs
- Auto logout after 30 days if rememberMe is false
- No sensitive data in SharedPreferences

─────────────────────────────
AUTH SERVICE METHODS
─────────────────────────────
Future<AuthResult> login(String role, String credential, String password)
Future<AuthResult> signup(UserModel user)
Future<void> logout()
Future<UserModel?> getCurrentUser()
Future<bool> isLoggedIn()
String _hashPassword(String password)
bool _verifyPassword(String input, String hash)

─────────────────────────────
NAVIGATION — GoRouter
─────────────────────────────
/splash           → SplashScreen
/login            → LoginScreen
/signup           → SignupScreen
/signup-success   → SignupSuccessScreen
/student-dashboard → StudentDashboard
/parent-dashboard  → ParentDashboard

Route Guards:
- Protected routes check isLoggedIn()
- Not logged in → redirect /login
- Logged in → correct dashboard by role

─────────────────────────────
COLORS — colors.dart
─────────────────────────────
primaryDark: Color(0xFF1A1A1A)
amberGold:   Color(0xFFD4A017)
warmWhite:   Color(0xFFF5F4F0)
warmGrey:    Color(0xFFF0EFEB)
textPrimary: Color(0xFF1A1A1A)
textSecondary: Color(0xFF8A8880)
borderLight: Color(0xFFE0DFDB)
success:     Color(0xFF27AE60)
error:       Color(0xFFE74C3C)
warning:     Color(0xFFE67E22)

─────────────────────────────
TYPOGRAPHY — typography.dart
─────────────────────────────
Headings: Google Fonts Poppins
Body: Google Fonts Inter

─────────────────────────────
SPLASH SCREEN
─────────────────────────────
On launch:
- Show app logo centered 2 seconds
- Call isLoggedIn()
- If true → DashboardRouter
- If false → /login
```

---

### Prompt 2 — Login Screen

```
Create a Flutter Login Screen for RiseAcademy app.

UI REFERENCE:
Load image from: assets/uiux/login.png
Match exact colors, layout, spacing and 
component styling from the image.

─────────────────────────────
LAYOUT
─────────────────────────────
Full screen two sections:
Top 40% — dark charcoal #1A1A1A with subtle dot texture
Bottom 60% — warm white #F5F4F0 with 24px top border radius

TOP SECTION:
- White circle 80px, graduation cap icon inside
- "RiseAcademy" Poppins Bold 26px white centered
- "Your school, in your pocket" italic Inter 13px
  white 60% opacity

BOTTOM SHEET:
- Role toggle — two pills full width
  Student | Parent side by side
  Active: #1A1A1A fill, white text, amber dot left
  Inactive: white fill, grey border, grey text
  Toggle only changes Field 1

- Section label "SIGN IN TO YOUR ACCOUNT"
  uppercase Inter 11px grey letter-spacing 1.5

- Field 1 (role dependent):
  Student → person icon amber, "Username or Email"
  Parent  → mail icon amber, "Email or Phone"
  Active border: #D4A017 1.5px
  Background: #F0EFEB, radius 12px, height 56px

- Field 2 — Password
  Lock icon left grey, eye toggle right grey
  Same styling as Field 1

- Row: checkbox "Remember me" left +
  "Forgot Password?" amber right

- "Sign In →" button
  Full width #1A1A1A, white Poppins SemiBold 16px
  Height 54px, radius 14px

- OR divider

- "Continue with Google" button
  White fill, grey border, Google G icon left

- "Don't have an account? Set Up Account"
  Set Up Account in amber — navigate to /signup

─────────────────────────────
LOGIC
─────────────────────────────
On Sign In tap:
  Validate fields (not empty)
  Call AuthService.login(role, credential, password)
  Student credentials valid → /student-dashboard
  Parent credentials valid  → /parent-dashboard
  Invalid → red snackbar "Invalid credentials"

On Remember Me checked:
  Store session in flutter_secure_storage
  Session valid for 30 days

Field Validation:
  Empty → amber border turns red +
  "This field is required" helper text

─────────────────────────────
SECURITY
─────────────────────────────
- Never log credentials
- Rate limit: 5 failed attempts →
  show "Too many attempts, try again in 30s"
- Sanitize inputs before auth call
```

---

### Prompt 3 — Signup Screen

```
Create a Flutter Signup Screen for RiseAcademy.

UI REFERENCE:
Load image from: assets/uiux/signup.png
Match exact colors, layout and component 
styling from the image.
Follow dark top 40% + warm white bottom 60%
layout consistent with login screen.

─────────────────────────────
TOP SECTION
─────────────────────────────
- Back arrow top left white → /login
- "Create Account" Poppins Bold 24px white centered
- "Set up your RiseAcademy access" italic grey

─────────────────────────────
BOTTOM SHEET — Single scrollable form
─────────────────────────────

SECTION 1 — YOUR INSTITUTION
- Label "YOUR INSTITUTION" uppercase grey 11px
- Input: building icon amber left
  Floating label "School Name or Institution Code"
  Helper text: "School? Enter name · College? Enter code"
  Active amber border

INSTITUTION DETECTION LOGIC:
  On field submit / continue tap:
  Check input against institutionBox in Hive
  
  If school name matched:
    Set institutionType = "school"
    Animate in role toggle below
  
  If institution code matched:
    Set institutionType = "college"
    Hide role toggle
    Show "STUDENT ACCOUNT" amber pill
  
  If no match:
    Red border + "Institution not found"

─────────────────────────────
SECTION 2 — ROLE (conditional)
─────────────────────────────
Animates in after Section 1 valid

If school:
  Student | Parent toggle pills
  Active: #1A1A1A fill, amber dot
  Inactive: white, grey border

If college:
  "STUDENT ACCOUNT" pill only
  Amber border, amber text
  No toggle shown

─────────────────────────────
SECTION 3 — YOUR DETAILS
─────────────────────────────
Animates in after role is set
Label "YOUR DETAILS" uppercase grey 11px

If Student (school or college):
  Field 1 — Enrollment ID
    Person icon amber
    "School Enrollment ID"
    Helper: "Provided by your admin"
  
  Field 2 — Username or Email
    Chips above: Username | Email
    Active chip: amber text + amber underline
    Username → person icon, "Enter your username"
    Email    → mail icon, "Enter your school email"

If Parent (school only):
  Field 1 — Child Enrollment ID
    Info icon amber
    "Child's Enrollment ID"
    Helper: "Links you to your child's profile"
  
  Field 2 — Email
    Mail icon amber
    "Email Address"

─────────────────────────────
SECTION 4 — SET YOUR PASSWORD
─────────────────────────────
Label "SET YOUR PASSWORD" uppercase grey 11px

Create Password field:
  Lock icon left, eye toggle right
  Amber border on focus

Password strength bar below field:
  4 segments: Red → Orange → Amber → Green
  Updates live as user types
  Label right: Weak / Fair / Strong / Very Strong

Confirm Password field:
  Same styling

Rules text grey 11px:
  ✓ 8 characters · ✓ 1 number · ✓ 1 special character

─────────────────────────────
CREATE ACCOUNT BUTTON
─────────────────────────────
Full width Amber Gold #D4A017 fill
"Create Account →" Near Black SemiBold 16px
Disabled grey until ALL sections valid

On tap:
  Validate all fields
  Hash password using bcrypt
  Create UserModel with collected data
  Save to Hive userBox
  Store session in flutter_secure_storage
  Navigate to /signup-success

"Already have an account? Sign In"
  Sign In amber → /login

─────────────────────────────
VALIDATION LOGIC
─────────────────────────────
Section 1 valid → Section 2 animates in
Section 2 set  → Section 3 animates in
Section 3 filled → Section 4 unlocks
All valid → button activates

Password mismatch → red border +
"Passwords do not match"

─────────────────────────────
SIGNUP SUCCESS SCREEN (/signup-success)
─────────────────────────────
Full dark #1A1A1A background
- Amber circle center, animated white checkmark (scale in)
- "You're All Set!" Poppins Bold 28px white
- "Your RiseAcademy account is ready" italic grey
- Role pill: amber border showing "Student" or "Parent"
- "Go to Login →" amber gold button centered

─────────────────────────────
SECURITY
─────────────────────────────
- Hash password before any storage
- Sanitize all inputs
- Enrollment ID format validation
- Email format validation
- Phone number format validation
```

---

## 7. Phase 2 — Dashboards

### Prompt 1 — Shared Dashboard Widgets

```
Create shared reusable Flutter widgets for
RiseAcademy used by both Student and Parent.

LOCATION: lib/features/shared/widgets/

UI REFERENCE:
Refer to assets/uiux/ folder for exact
colors, spacing and styling.

─────────────────────────────
WIDGETS
─────────────────────────────

1. AppTopBar
Parameters:
  String title
  bool showNotification
  int notificationCount
  Widget? leadingWidget
  VoidCallback? onNotificationTap
  VoidCallback? onAvatarTap

Layout:
  Dark charcoal #1A1A1A background
  Left: avatar circle → profile on tap
  Center: "RiseAcademy" amber text
  Right: bell icon, amber dot if count > 0

2. StatPillRow
Parameters:
  List<StatPill> pills

StatPill model:
  String label
  Color color
  IconData? icon

Layout:
  Horizontal row, colored pills
  Sits on dark background

3. SectionHeader
Parameters:
  String title
  String? actionLabel
  VoidCallback? onActionTap

Layout:
  Title Near Black SemiBold 15px left
  Action label Amber right

4. InfoCard
Parameters:
  Widget child
  Color? borderLeftColor
  VoidCallback? onTap

Layout:
  White bg, 12px radius
  Shadow: 0px 2px 8px rgba(0,0,0,0.08)
  Optional colored left border 4px

5. QuickActionButton
Parameters:
  IconData icon
  String label
  VoidCallback onTap
  Color? iconBgColor

Layout:
  Amber gold icon circle 44px
  Label below grey 11px

6. EmptyStateWidget
Parameters:
  String message
  IconData icon

Layout:
  Icon centered grey 48px
  Message grey 13px italic centered

7. BottomNavBar
Parameters:
  int currentIndex
  String role
  Function(int) onTap

Student tabs: Home, Academics, Fees, Leave, Profile
Parent tabs:  Home, Academics, Fees, Leave, Profile

Active: amber filled icon + amber label
Inactive: grey outline icon + grey label
Height 60px, dark charcoal background

─────────────────────────────
RULES
─────────────────────────────
- All widgets receive data as parameters
- No direct DB calls inside widgets
- Data fetched at screen level only
- Full null safety
```

---

### Prompt 2 — Student Dashboard

```
Create Flutter Student Dashboard Screen.

LOCATION:
lib/features/student/dashboard/student_dashboard_screen.dart

UI REFERENCE:
assets/uiux/student_dashboard.png
Match exact layout, colors and spacing.
Reuse all shared widgets.

─────────────────────────────
DATA MODEL
─────────────────────────────
StudentDashboardModel:
  String studentName
  String className
  String section
  String rollNumber
  String schoolName
  double attendancePercent
  int presentDays
  int totalDays
  int homeworkDueCount
  int daysToExam
  String? examSubject
  List<TodayPeriod> todayPeriods
  List<HomeworkItem> pendingHomework
  List<ExamItem> upcomingExams
  List<NoticeItem> latestNotices

─────────────────────────────
LAYOUT — TOP TO BOTTOM
─────────────────────────────

1. AppTopBar
   Avatar left → Profile tab
   Bell right → Notices

2. GREETING (dark bg)
   "Good Morning," grey 13px
   "{studentName} 👋" Poppins Bold 22px white
   "{class} · {section} · Roll No. {roll}" grey pill

3. WARM WHITE SHEET (24px top radius, scrollable)

4. ATTENDANCE CARD (full width InfoCard)
   Left: circular progress ring, amber fill, % center
   Right: "Attendance" label, % bold, present/total days
   If < 75%: red pill "⚠ Below Minimum"

5. QUICK ACTIONS (4 buttons)
   Pay Fees    → /student/fees
   Apply Leave → /student/leave
   Timetable   → /student/academics
   Results     → /student/academics

6. TODAY'S SCHEDULE
   SectionHeader + "See All →"
   Horizontal scrollable period cards
   Active period: amber left border
   Free period: grey dashed border
   Empty: EmptyStateWidget

7. PENDING HOMEWORK
   SectionHeader + "See All →"
   Max 2 InfoCards
   Due date: red=overdue, amber=today, grey=upcoming
   Status pill: Pending red / Submitted green
   Empty: "No pending homework 🎉"

8. UPCOMING EXAM
   SectionHeader + "View Schedule →"
   Single InfoCard amber left border
   Days pill: Today=red, Tomorrow=amber, X days=near black
   Empty: EmptyStateWidget

9. LATEST NOTICES
   SectionHeader + "View All →"
   Max 2 list rows
   Amber unread dot, title, date, preview
   Thin divider between rows

10. BottomNavBar
    currentIndex: 0, role: "student"

─────────────────────────────
STATE MANAGEMENT
─────────────────────────────
StudentDashboardNotifier (Riverpod):
  loadDashboard()
  State: loading / loaded / error

Show skeleton loader while loading

─────────────────────────────
SECURITY
─────────────────────────────
- Verify session on screen load
- Session expired → clear Hive + /login
- All data through model only
```

---

### Prompt 3 — Parent Dashboard

```
Create Flutter Parent Dashboard Screen.

LOCATION:
lib/features/parent/dashboard/parent_dashboard_screen.dart

UI REFERENCE:
assets/uiux/parent_dashboard.png
Reuse all shared widgets.

─────────────────────────────
DATA MODELS
─────────────────────────────
ParentDashboardModel:
  String parentName
  List<ChildModel> children
  ChildModel selectedChild

ChildModel:
  String childId
  String childName
  String className
  String section
  String rollNumber
  String? photoUrl
  double attendancePercent
  double feesDue
  double lastPaid
  int daysToExam
  bool isHosteller
  List<TodayPeriod> todayPeriods
  List<HomeworkItem> homework
  List<ExamItem> upcomingExams
  List<NoticeItem> latestNotices
  HostelInfo? hostelInfo

─────────────────────────────
LAYOUT — TOP TO BOTTOM
─────────────────────────────

1. AppTopBar
   Avatar left → Profile tab
   Bell right → Notices

2. GREETING + CHILD SELECTOR (dark bg)
   "Hello," grey 13px
   "{parentName} 👋" Poppins Bold 22px white
   
   Child Selector Row (if children.length > 1):
     Each child: circle photo + name
     Active: amber border + amber name
     Inactive: grey border + grey name
     On tap: switchChild() → reload data
   
   If only 1 child: hide selector

3. WARM WHITE SHEET (24px top radius)

4. CHILD OVERVIEW CARD (amber left border)
   Child photo 52px left
   Name bold, class/section/roll grey
   Right: 3 stat pills
     attendance% green
     ₹feesDue amber (hide if 0)
     X days to exam blue (hide if none)

5. QUICK ACTIONS
   Pay Fees     → /parent/fees
   View Report  → /parent/academics
   Apply Leave  → /parent/leave
   Notices      → /parent/notices

6. ATTENDANCE SUMMARY
   Circular ring + present/total + monthly bar
   Red warning if < 75%

7. FEE STATUS
   Two columns: Due Amount left / Last Paid right
   "Pay Fees →" amber outlined button bottom

8. TODAY'S SCHEDULE
   Same as student, data from selectedChild

9. HOMEWORK STATUS
   Same cards as student BUT add:
   Submission status pill (Submitted/Pending)

10. UPCOMING EXAM
    Same as student

11. HOSTEL STATUS (only if isHosteller)
    Two columns: Room details / Today attendance

12. LATEST NOTICES
    Same as student

13. BottomNavBar
    currentIndex: 0, role: "parent"

─────────────────────────────
CHILD SWITCHER LOGIC
─────────────────────────────
Store selectedChildId in memory
On child tap:
  setSelectedChild(childId)
  Reload all section data
  Animate smooth card transition

─────────────────────────────
CONDITIONAL RENDERING
─────────────────────────────
children.length > 1 → show child selector
children.length == 1 → hide selector
isHosteller == true  → show hostel card
feesDue == 0         → hide due amount pill
upcomingExams empty  → empty state

─────────────────────────────
SECURITY
─────────────────────────────
- Verify session on load
- Parent can ONLY see linked children
- Verify childId belongs to parent on every fetch
- Session expired → clear + /login
```

---

### Prompt 4 — Dashboard Role Router

```
Create DashboardRouter for RiseAcademy.

LOCATION: lib/core/router/dashboard_router.dart

─────────────────────────────
ROUTING LOGIC
─────────────────────────────
On app launch after login:

  Get currentUser from AuthService
  
  if currentUser == null
    → redirect /login
  
  if role == "student"
    → redirect /student-dashboard
  
  if role == "parent"
    → redirect /parent-dashboard
  
  if session expired (30 days, rememberMe false)
    → clear flutter_secure_storage
    → clear Hive userBox
    → redirect /login
    → snackbar "Session expired, please login again"

Called from:
- SplashScreen after 2 second delay
- After successful login
- On app resume from background

─────────────────────────────
SESSION STORAGE
─────────────────────────────
flutter_secure_storage keys:
  "session_token"   → UUID v4 generated at login
  "session_expiry"  → DateTime ISO string
  "user_role"       → student or parent

On every protected route:
  Read session_token → null? redirect /login
  Read session_expiry → expired? clear + redirect /login
  Valid → allow route

─────────────────────────────
SECURITY
─────────────────────────────
- Token is UUID v4, regenerated every login
- Old token invalidated on logout
- On logout: clear secure storage + Hive
- No back navigation after logout
- flutter_secure_storage ONLY — no SharedPreferences
```

---

## 8. Phase 3 — Tab Screens

### Prompt 5 — Student Academics Screen

```
Create Flutter Student Academics Screen.

LOCATION:
lib/features/student/academics/academics_screen.dart

UI REFERENCE:
assets/uiux/student_academics.png
Reuse shared widgets throughout.

─────────────────────────────
LAYOUT — SINGLE SCROLLABLE SCREEN
─────────────────────────────

TOP BAR (dark)
- "Academics" bold white centered
- Search icon amber right

QUICK STATS (dark bg)
- 3 pills: Subjects grey / Homework Due red / Exam amber

WARM WHITE SHEET (scrollable)

SECTION 1 — TIMETABLE
SectionHeader "Today's Timetable" + "Full View →"

Day selector: Mon Tue Wed Thu Fri Sat
  Active: near black fill white text
  Inactive: white grey border

Horizontal scrollable period cards:
  Period number grey 11px
  Subject bold 14px
  Time grey 11px
  Teacher grey 11px
  Current period: amber left border + light amber tint
  Free period: grey dashed border, "Free Period" italic

─────────────────────────────
SECTION 2 — HOMEWORK
─────────────────────────────
SectionHeader + "See All →"

Filter chips: All | Pending | Submitted
  Active: near black fill

Homework cards (2 visible, scroll for more):
  Subject bold left / Due date right
    Overdue: red / Today: amber / Upcoming: grey
  Description grey 13px one line
  Teacher grey left / Status pill right
    Pending: red / Submitted: green / Overdue: dark red
  Amber left border if due today

─────────────────────────────
SECTION 3 — STUDY MATERIALS
─────────────────────────────
SectionHeader + "Browse All →"

Subject filter chips (horizontal scroll):
  All, Maths, Science, English, Hindi, History
  Active: amber fill white text

Material rows (3 visible):
  PDF → red circle icon
  Video → blue circle icon
  Doc → green circle icon
  Title bold 13px / Subject grey 11px
  Download icon amber right / Size grey 11px

─────────────────────────────
SECTION 4 — EXAM SCHEDULE
─────────────────────────────
SectionHeader + "Full Schedule →"

Horizontal scrollable exam cards:
  Subject name bold 16px
  Date: amber calendar icon
  Time: grey clock icon
  Days remaining pill:
    Today: red / Tomorrow: amber / X days: near black
  Subtle amber top border on card

Empty: EmptyStateWidget "No upcoming exams"

─────────────────────────────
SECTION 5 — RESULTS
─────────────────────────────
SectionHeader + "Full Report →"

Exam type chips: Unit Test 1 | Mid Term | Final
  Active: near black fill

Marks table card:
  Columns: Subject | Marks | Grade
  Header: grey uppercase 11px
  Grades as colored pills:
    A+/A: green / B+/B: amber / C below: red
  Total row: amber gold bold
  Thin dividers between rows

"Download Report Card →"
  Full width amber outlined button below table

Results not published:
  Greyed table + "Results awaited" grey text

─────────────────────────────
SECURITY
─────────────────────────────
- Verify session on load
- All data through model only
```

---

### Prompt 6 — Student Fees Screen

```
Create Flutter Student Fees Screen.

LOCATION:
lib/features/student/fees/fees_screen.dart

UI REFERENCE:
assets/uiux/student_fees.png

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "My Fees" bold white centered
- Download icon amber right → download all receipts

FEE SUMMARY (dark bg)
- "Total Due" grey uppercase
- ₹{totalDue} Amber Gold Poppins Bold 32px
- "Academic Year 2025–26" grey
- Pills: "{count} Pending Installments" red /
         "Last Paid: {month}" grey

WARM WHITE SHEET

SECTION 1 — DUE PAYMENTS
SectionHeader + "Pay All →" amber

Due cards (per installment):
  Fee type bold left / Due date right (red)
  Amount bold 20px
  Breakdown grey 12px (Tuition · Sports · Library)
  "Pay Now →" full width amber outlined 40px
  Red left border

─────────────────────────────
SECTION 2 — FEE STRUCTURE
─────────────────────────────
SectionHeader + "Full View →"

Table card:
  Fee Head | Amount columns
  Header grey uppercase
  Rows near black 13px
  Total row amber gold bold
  Thin dividers

─────────────────────────────
SECTION 3 — ONLINE PAYMENT
─────────────────────────────
SectionHeader "Pay Fees"

Payment card:
  Installment chips: Term 1 | Term 2 | Term 3 | All Dues
    Active: near black fill / Inactive: white grey border

  Amount display:
    Selected amount bold 24px centered
    Breakdown grey 12px below

  Payment method pills: UPI | Card | Net Banking
    Active: amber border + amber text

  "Pay ₹{amount} →" button
    Full width Amber Gold fill
    Disabled until installment selected

  Lock icon + "Secured by SSL" grey 11px centered

─────────────────────────────
SECTION 4 — PAYMENT HISTORY
─────────────────────────────
SectionHeader + "Download All →"

Receipt rows:
  Amber circle icon left
  Fee type bold / Date grey below
  Amount bold / "Paid" green pill
  Tap → receipt detail + download

Empty: EmptyStateWidget "No payments made yet"

─────────────────────────────
STATES
─────────────────────────────
All paid: green "All Clear ✅" card, Pay button hidden
Overdue: red due date, red border, "Overdue" tag
No history: empty state illustration

─────────────────────────────
SECURITY
─────────────────────────────
- Payment integration — validate amount server-side
- Never store card details locally
- Show payment confirmation before processing
```

---

### Prompt 7 — Student Attendance Screen

```
Create Flutter Student Attendance Screen.

LOCATION:
lib/features/student/attendance/attendance_screen.dart

UI REFERENCE:
assets/uiux/student_attendance.png

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "My Attendance" bold white centered
- Filter icon amber right → filter by month

SUMMARY (dark bg)
- 3 pills: Present green / Absent red / Late amber
- Full width progress bar (green fill)
- "{percent}% Attendance" bold white 24px
- "Academic Year 2025–26" grey
- If < 75%: red "⚠ Below minimum required attendance"

WARM WHITE SHEET

SECTION 1 — MONTHLY CALENDAR
SectionHeader "Monthly View"

Month selector: ← February 2026 →
  Month text amber gold

Calendar grid (7 columns):
  Present:  Amber filled circle, white date
  Absent:   Red filled circle, white date
  Late:     Amber outline circle, amber date
  Holiday:  Grey filled circle, grey date
  Today:    Near black filled, white date
  Sunday:   No circle, light grey date
  Future:   Plain grey text

Legend row below:
  🟡 Present · 🔴 Absent · ○ Late · ⬜ Holiday

─────────────────────────────
SECTION 2 — MONTHLY SUMMARY
─────────────────────────────
Single card, 4 columns:
  Present | Absent | Late | Holidays
  Matching colors, thin vertical dividers

─────────────────────────────
SECTION 3 — SUBJECT-WISE
─────────────────────────────
SectionHeader "Subject-wise Attendance" + "Details →"

Each subject row:
  Subject name bold 14px left
  Teacher grey 11px below
  Percentage right:
    > 85%: green / 75-85%: amber / < 75%: red
  Full width thin progress bar below:
    Green if > 85% / Amber if 75-85% / Red if < 75%
  Thin divider between subjects

─────────────────────────────
SECTION 4 — ABSENCE LOG
─────────────────────────────
SectionHeader + red absent count pill

Absent rows:
  Red date circle left (bold white date)
  Day name bold / Month grey
  "Approved Leave" green / "Unexcused" red pill right

Empty: green tick + "Perfect attendance!" grey

─────────────────────────────
STATES
─────────────────────────────
> 85%: green bar, no warning
75-85%: amber bar, mild caution
< 75%: red bar, bold warning tag
```

---

### Prompt 8 — Student Leave Screen

```
Create Flutter Student Leave Screen.

LOCATION:
lib/features/student/leave/leave_screen.dart

UI REFERENCE:
assets/uiux/student_leave.png

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "Leave" bold white centered
- History icon amber right

STATS (dark bg)
- 3 pills: Allowed grey / Used amber / Remaining green

WARM WHITE SHEET

SECTION 1 — APPLY LEAVE
SectionHeader "Apply for Leave"

Form card:
  Leave type chips: Sick | Personal | Family | Other
    Active: near black fill

  Date fields (side by side):
    From Date / To Date — amber calendar icon
    Auto-calculated: "{n} days selected" grey below

  Reason multiline input (4 lines):
    "Reason for Leave" floating label
    Amber border on focus
    Character count: "0/200" grey bottom right

  Info note: amber icon + "Leave requires 
  parent and teacher approval" grey 12px

  "Submit Leave Request →"
    Full width Amber Gold fill
    Disabled until all fields valid

─────────────────────────────
SECTION 2 — LEAVE STATUS
─────────────────────────────
SectionHeader + total count grey pill

Filter chips: All | Pending | Approved | Rejected

Leave cards:
  Leave type bold left / Date range amber right
  Reason grey 13px truncated
  Days count grey / Status pill right
  Left border: amber=pending / green=approved / red=rejected

  On tap (expand):
    Full reason
    Approver name grey
    Date grey
    Rejection reason in red (if rejected)

Empty: calendar illustration + "No leave requests yet"

─────────────────────────────
STATES
─────────────────────────────
No balance: button disabled + 
  red "Leave balance exhausted"
Pending: amber border + amber pill
Approved: green border + green pill
Rejected: red border + red pill + reason shown
```

---

### Prompt 9 — Student Hostel Screen

```
Create Flutter Student Hostel Screen.

LOCATION:
lib/features/student/hostel/hostel_screen.dart

UI REFERENCE:
assets/uiux/student_hostel.png

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "My Hostel" bold white centered

IDENTITY CARD (dark bg)
- Building icon circle white 52px left
- Hostel name bold white right
- "Room {n} · Bed {n} · Floor {n}" grey pill
- "Active Hosteller" green pill

WARM WHITE SHEET

SECTION 1 — ROOM DETAILS
Two column info grid:
  Hostel Name / Room Number / Bed Number
  Floor / Room Type / Warden Name
  Warden Contact: amber tappable (call)
  Labels grey uppercase 11px, values bold 13px

SECTION 2 — TODAY'S ATTENDANCE
Wide card:
  Status circle 64px left:
    Present: amber gold fill, white tick
    Absent:  red fill, white cross
  Status bold right, date/time grey
  Bottom: Morning | Evening | Night pills
    Green tick if marked, grey cross if not

SECTION 3 — ATTENDANCE SUMMARY
3 columns: Present / Absent / Late
  Matching colors, thin dividers
  Progress bar below, amber % label

SECTION 4 — HOSTEL LEAVE (apply form)
Leave type chips: Weekend | Medical | Personal | Other
Date fields side by side: From / To
Reason multiline input
"Warden approval required" info note
"Apply Hostel Leave →" amber gold button

SECTION 5 — LEAVE STATUS
Filter chips: All | Pending | Approved | Rejected
Leave cards same styling as regular leave

SECTION 6 — EXIT PASS

Request card:
  Destination: location icon amber, "Where are you going?"
  Return time: clock icon amber
  Reason chips: Home | Medical | Shopping | Other
  "Request Exit Pass →" near black button

Active pass card (when approved, shows above form):
  Green card
  Pass number amber top right
  Destination bold / Times grey
  Active green pill / Expired grey pill
  QR code small right (for gate scanning)

─────────────────────────────
STATES
─────────────────────────────
Present today: amber circle, green check-in slots
Absent today:  red circle, empty check-in slots
Active pass:   green QR card above request form
Leave approved: green card + green pill
Leave rejected: red card + reason shown
```

---

### Prompt 10 — Student Profile Screen

```
Create Flutter Student Profile Screen.

LOCATION:
lib/features/student/profile/profile_screen.dart

UI REFERENCE:
assets/uiux/student_profile.png

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "My Profile" bold white centered
- Edit icon amber right → enable edit mode

PROFILE HERO (dark bg)
- Student photo circle 80px, amber border ring
- Student name Poppins Bold 22px white centered
- "{class} · {section} · Roll No. {roll}" grey pill
- School name grey 12px
- Amber dot + "Active Student" green text

WARM WHITE SHEET

SECTION 1 — PERSONAL DETAILS
SectionHeader + "Edit →" amber

Info grid card:
  Full Name / Date of Birth / Gender
  Blood Group / Address / Mobile / Email
  Labels grey uppercase / Values bold 13px
  Mobile + Email: amber tappable

SECTION 2 — ACADEMIC DETAILS
Info grid card:
  Class / Section / Roll Number
  Medium / Class Teacher
  Subjects: horizontal amber chips (scrollable)

SECTION 3 — PARENT DETAILS
Card with two blocks:
  Father: icon circle, name bold, mobile amber, occupation grey
  Divider
  Mother: same structure

SECTION 4 — MY DOCUMENTS
SectionHeader + "Upload →" amber

Document rows:
  ID card: near black circle icon
  Certificate: green circle icon
  Report card: amber circle icon
  Name bold 13px / Upload date grey
  Download icon amber right

Empty: "No documents uploaded" grey

SECTION 5 — QUICK ACCESS
2 column grid (4 cards):
  Hostel: amber bg → hostel_screen
  Notices: near black bg → notices_screen
  ID Card: green bg → id_card_screen
  Settings: grey bg → settings

SECTION 6 — ACCOUNT
List rows with chevron:
  🔔 Notification Preferences
  🔒 Change Password
  🌐 Language
  ℹ️ About App
  Logout: red text, no chevron

Logout tap:
  Bottom confirmation sheet
  "Are you sure?" 
  Red "Logout" / Grey "Cancel"
  On confirm: clear all storage → /login

─────────────────────────────
EDIT MODE
─────────────────────────────
On edit icon tap:
  Fields become editable inputs
  Save button appears top right
  Cancel reverts changes

─────────────────────────────
SECURITY
─────────────────────────────
- On logout: clear flutter_secure_storage
  + clear Hive userBox
  + navigate /login
  + no back navigation possible
```

---

### Prompt 11 — Parent Hostel Screen (View Only)

```
Create Flutter Parent Hostel Screen.
This is VIEW ONLY — no forms, no apply buttons.

LOCATION:
lib/features/parent/hostel/parent_hostel_screen.dart

UI REFERENCE:
assets/uiux/parent_hostel.png
Reuse shared widgets.

─────────────────────────────
LAYOUT
─────────────────────────────

TOP BAR (dark)
- "Child's Hostel" bold white centered
- No right icon (view only)

IDENTITY CARD (dark bg)
- Same as student hostel identity card

WARM WHITE SHEET

SECTION 1 — ROOM DETAILS
Exact same as student hostel room info grid
Warden contact amber tappable (parent can call)

SECTION 2 — TODAY'S ATTENDANCE
Exact same card as student
Status circle + check-in slots
READ ONLY — no interaction

SECTION 3 — ATTENDANCE SUMMARY
Exact same 3 column card

SECTION 4 — LEAVE STATUS (VIEW ONLY)
SectionHeader "Leave Requests" + count pill

Info note:
  Amber icon + "Leave requests are submitted by your child"

Filter chips: All | Pending | Approved | Rejected

Leave cards — read only list:
  Same card styling as student
  NO apply form
  NO date pickers
  NO submit button
  Only status list visible

Empty: "No leave requests yet" grey

─────────────────────────────
KEY DIFFERENCE FROM STUDENT
─────────────────────────────
REMOVED:
  ❌ Apply Hostel Leave form
  ❌ Leave type chips
  ❌ Date pickers
  ❌ Submit button
  ❌ Exit Pass section entirely

KEPT:
  ✅ Room Details
  ✅ Today's Attendance
  ✅ Attendance Summary
  ✅ Leave Status (view only)
  ✅ Warden contact (tappable)
```

---

## 9. Phase 4 — Role Logic & Security

### Prompt 12 — Institution & Role Logic

```
Create institution and role detection logic
for RiseAcademy signup flow.

LOCATION:
lib/data/services/institution_service.dart

─────────────────────────────
INSTITUTION SERVICE
─────────────────────────────

Future<InstitutionResult> detectInstitution(String input) {
  
  // Check against Hive institutionBox
  
  // Try school name match (case insensitive)
  School found → return InstitutionResult(
    type: "school",
    institution: institution,
    showRoleToggle: true
  )

  // Try institution code match (exact)
  College found → return InstitutionResult(
    type: "college", 
    institution: institution,
    showRoleToggle: false
  )

  // No match
  return InstitutionResult(
    type: null,
    error: "Institution not found"
  )
}

─────────────────────────────
SIGNUP FLOW CONTROLLER
─────────────────────────────
SignupController manages state:

  String? institutionType (school/college)
  String? selectedRole (student/parent)
  bool showRoleToggle
  bool isSection2Visible
  bool isSection3Visible

  onInstitutionSubmit(String input):
    result = detectInstitution(input)
    if result.type == "school":
      institutionType = "school"
      showRoleToggle = true
      isSection2Visible = true
    if result.type == "college":
      institutionType = "college"
      showRoleToggle = false
      selectedRole = "student" (auto set)
      isSection2Visible = true (shows pill only)
    if error:
      show error state

  onRoleSelected(String role):
    selectedRole = role
    isSection3Visible = true

─────────────────────────────
POST LOGIN ROLE ROUTING
─────────────────────────────
After AuthService.login() succeeds:

  Store in flutter_secure_storage:
    "user_role" = student or parent
    "institution_type" = school or college
    "session_token" = UUID v4
    "session_expiry" = DateTime.now() + 30 days

  Navigate based on role:
    student → /student-dashboard
    parent  → /parent-dashboard

─────────────────────────────
FEATURE FLAGS BY ROLE+TYPE
─────────────────────────────
Map<String, bool> getFeatureFlags(
  String role, String institutionType
) {
  if role == "student":
    showHostel: true
    showLeave: true
    showAcademics: true
    showFees: true
    showParentSection: false

  if role == "parent" AND institutionType == "school":
    showHostelViewOnly: true
    showChildSelector: true
    showLeaveOnBehalf: true
    showFees: true

  if institutionType == "college":
    showParentLogin: false (hide toggle on login)
    showParentSignup: false (hide toggle on signup)
}
```

---

## 10. Navigation Structure

### Student Navigation
```
Bottom Nav:
Home (0) → StudentDashboardScreen
  Academics (1) → StudentAcademicsScreen
    Timetable section
    Homework section
    Study Materials section
    Exam Schedule section
    Results section
Fees (2) → StudentFeesScreen
  Due Payments
  Fee Structure
  Online Payment
  Payment History
Leave (3) → StudentLeaveScreen
  Apply Leave
  Leave Status
Profile (4) → StudentProfileScreen
  Personal Info
  Academic Info
  Parent Details
  Documents
  Quick Access:
    → AttendanceScreen
    → HostelScreen
    → NoticesScreen
    → SettingsScreen
```

### Parent Navigation
```
Bottom Nav:
Home (0) → ParentDashboardScreen
  Child Selector (if multiple children)
Academics (1) → ParentAcademicsScreen
  Homework + Submission Status
  Exam Schedule
  Results
  Study Materials
Fees (2) → ParentFeesScreen
  (same as student)
Leave (3) → ParentLeaveScreen
  Apply Leave for Child
  Leave Status
Profile (4) → ParentProfileScreen
  Child Profile
  Documents
  Quick Access:
    → AttendanceScreen (view)
    → HostelScreen (view only)
    → NoticesScreen
    → SettingsScreen
```

---

## 11. Security Rules

### Non-Negotiable Rules
```
1. NEVER store plain text passwords
   → Always bcrypt hash before saving

2. NEVER use SharedPreferences for sensitive data
   → flutter_secure_storage ONLY for tokens

3. NEVER expose raw DB objects to UI
   → Always use model layer

4. NEVER allow back navigation after logout
   → Clear navigation stack completely

5. Session token regenerated on every login
   → Old tokens invalidated immediately

6. Rate limit login attempts
   → 5 failed = 30 second lockout

7. All inputs sanitized before processing
   → Strip HTML, special characters where not needed

8. Email and phone format validated
   → Before any DB write

9. Parent can ONLY access their linked children
   → Verify childId belongs to parentId on every fetch

10. Session expiry enforced
    → 30 days if rememberMe true
    → Single session if rememberMe false
```

### Dependencies Required
```yaml
dependencies:
  flutter:
    sdk: flutter
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  flutter_secure_storage: ^9.0.0
  flutter_bcrypt: ^1.0.0
  go_router: ^13.0.0
  riverpod: ^2.4.0
  flutter_riverpod: ^2.4.0
  google_fonts: ^6.1.0
  uuid: ^4.2.1

dev_dependencies:
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
```

---

## Prompt Paste Order for Antigravity

```
Phase 1:
  1. Project Setup
  2. Login Screen
  3. Signup Screen

Phase 2:
  4. Shared Widgets
  5. Student Dashboard
  6. Parent Dashboard
  7. Dashboard Role Router

Phase 3:
  8. Student Academics
  9. Student Fees
  10. Student Attendance
  11. Student Leave
  12. Student Hostel
  13. Student Profile
  14. Parent Hostel (only unique screen)
  (All other parent screens reuse student UI with label changes)

Phase 4:
  15. Institution & Role Logic
  16. Test full flow end to end
```

---

*RiseAcademy PRD v1.0 — Confidential*
