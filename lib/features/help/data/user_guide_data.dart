import '../domain/user_guide_model.dart';

class UserGuideData {
  static const List<UserGuideModel> allGuides = [
    // --- DASHBOARD ---
    UserGuideModel(
      id: "dash_overview",
      title: "Dashboard Overview",
      category: "Dashboard",
      purpose: "To understand the main screen of Fuelmate Pro 360 and monitor pump performance at a glance.",
      steps: [
        "Top Header: Shows Petrol Pump Name, Current User, and Active Tabs.",
        "Alert Icon: Top-right bell icon shows notifications for Low Stock or Pending Actions.",
        "Sales Trend: The bar chart displays sales performance for the last 30 days.",
        "Stock Levels: Visual tanks show current fuel quantity (Blue = OK, Red = Low).",
        "Sticky Note: Use the bottom-left note area to write temporary shift instructions.",
      ],
      relatedTopicIds: ["alert_system", "working_note"],
    ),
    UserGuideModel(
      id: "alert_system",
      title: "Alerts & Notifications",
      category: "Dashboard",
      purpose: "To stay informed about critical events like Low Stock or Unsettled Shifts.",
      steps: [
        "Click the Bell Icon in the top-right header.",
        "A drawer will open from the right side.",
        "Red Badges indicate unread critical alerts.",
        "Click 'Mark All Read' to clear the badges.",
        "Swipe an alert to dismiss or delete it.",
      ],
      warnings: ["Low Stock alerts trigger automatically when tank level is below 20%."],
    ),
    UserGuideModel(
      id: "working_note",
      title: "Using Sticky Notes",
      category: "Dashboard",
      purpose: "To leave quick instructions or reminders for the next shift manager.",
      steps: [
        "Locate the 'Working Note' widget on the Dashboard (bottom left).",
        "Click the 'Edit' (Pencil) icon.",
        "Type your message (e.g., 'Check N2 pipe leakage').",
        "Click 'Save'. The note is now visible to all users.",
      ],
    ),

    // --- MASTER DATA ---
    UserGuideModel(
      id: "add_mpd",
      title: "How to Add Dispenser (MPD)",
      category: "Master Data",
      purpose: "To register a new Fuel Dispensing Machine in the system.",
      steps: [
        "Go to 'Master Data' tab -> Select 'Asset Master'.",
        "Or use 'MPD Master' if available in sub-menu.",
        "Click the '+' (Add) button.",
        "Enter MPD Name (e.g., MPD-1) and Serial Code.",
        "Click 'Save'.",
      ],
      warnings: ["MPDs once used in sales cannot be deleted, only Disabled."],
      relatedTopicIds: ["disable_mpd", "add_nozzle"],
    ),
    UserGuideModel(
      id: "disable_mpd",
      title: "Disable / Remove MPD",
      category: "Master Data",
      purpose: "To remove an old or faulty machine from daily operations without deleting history.",
      steps: [
        "Go to 'Master Data' -> 'MPD Master'.",
        "Locate the MPD you want to remove.",
        "Click the 'Delete/Disable' (Trash) icon.",
        "Read the confirmation warning carefully.",
        "Click 'DISABLE' to confirm.",
      ],
      warnings: [
        "This action disables ALL linked Nozzles instantly.",
        "Historical data is preserved for audit.",
      ],
    ),
    UserGuideModel(
      id: "add_nozzle",
      title: "How to Add Nozzle",
      category: "Master Data",
      purpose: "To attach a nozzle to a specific Tank and MPD.",
      steps: [
        "Go to 'Master Data' -> 'Asset Master'.",
        "Find the relevant Tank card.",
        "Click 'Add Nozzle' button on that card.",
        "Select the MPD (Machine) this nozzle belongs to.",
        "Enter Nozzle Name (e.g., N1) and Current Reading.",
        "Click 'Save Nozzle'.",
      ],
      relatedTopicIds: ["add_mpd"],
    ),
    UserGuideModel(
      id: "ro_profile",
      title: "Setup Pump Profile",
      category: "Master Data",
      purpose: "To configure your Petrol Pump's identity for reports and bills.",
      steps: [
        "Go to 'Profile' tab -> Select 'RO Settings'.",
        "Enter 'RO Name' (Pump Name) and 'Company Name'.",
        "Enter Address, GSTIN, and VAT details.",
        "New: Add 'Latitude', 'Longitude', and 'Oil Company'.",
        "Click 'SAVE SETTINGS'.",
      ],
    ),

    // --- DAY BUSINESS ---
    UserGuideModel(
      id: "nozzle_sale",
      title: "Entering Nozzle Sales",
      category: "Operations",
      purpose: "To record daily sales reading from each nozzle.",
      steps: [
        "Go to 'Day Business' -> 'Shift Management' -> 'Fuel Sale'.",
        "Select Nozzle and Attendant.",
        "Opening Reading is AUTO-FILLED from previous closing.",
        "Enter Closing Reading and Testing Qty (if any).",
        "Click 'SAVE READING'.",
      ],
      warnings: [
        "Opening Reading is locked by default for safety.",
        "Use 'Edit / Override' only if the reading is physically incorrect.",
      ],
    ),
    UserGuideModel(
      id: "expense_entry",
      title: "Adding Expenses",
      category: "Operations",
      purpose: "To log daily operational expenses (Tea, Electricity, Salary).",
      steps: [
        "Go to 'Day Business' -> 'Expenses'.",
        "Select Category (Create new if needed).",
        "Enter Amount and Description.",
        "Select Employee (if expense is related to staff).",
        "Click 'Add Expense'.",
      ],
    ),
    UserGuideModel(
      id: "credit_entry",
      title: "Credit Sale Entry",
      category: "Operations",
      purpose: "To record fuel given on credit to registered parties.",
      steps: [
        "Go to 'Day Business' -> 'Credit Sale'.",
        "Select Party (Customer).",
        "Enter Amount, Diagram/Vehicle No, and Slip No.",
        "Click 'Save Credit Entry'.",
        "Party balance updates automatically.",
      ],
    ),
    
    // --- LICENSE ---
    UserGuideModel(
      id: "license_trial",
      title: "License & Trial Mode",
      category: "System",
      purpose: "Understanding software activation.",
      steps: [
        "The software starts with a 7-Day Free Trial.",
        "A banner at the top shows remaining days.",
        "After 7 days, the software enters 'Restricted Mode'.",
        "Contact Support to purchase and activate the full license.",
      ],
    ),
  ];
}
