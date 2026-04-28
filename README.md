# StayEase Unified

StayEase Unified is a comprehensive hotel management application that bridges the gap between guests and hotel staff. It provides a real-time, interactive platform for managing room occupancy, processing food orders, and handling emergency situations instantly.

## Features

### 👤 Customer App (Guest Interface)
* **Seamless Login**: Guests can securely log into their profile linked directly to their room.
* **Room Service & Food Ordering**: Browse the hotel menu and place food orders directly from the app.
* **Custom Requests**: Guests can write special needs or requests (e.g., extra towels, housekeeping) which are instantly visible to the staff.
* **Emergency SOS**: A dedicated emergency button that allows guests to record a voice message, call an emergency number, and instantly push high-priority alerts to all staff devices.

### 👔 Staff App (Management Interface)
* **Staff Dashboard**: Secure login for hotel personnel to monitor hotel operations in real-time.
* **Live Notifications**: Instantly receive and process guest food orders and custom requests without refreshing the page.
* **Room Management**: View real-time room occupancy, including details on who is checked in, who is checking out, and current room statuses.
* **Emergency Response System**: Receive immediate, high-priority push notifications and access recorded audio when a guest triggers an SOS alert.

## Backend Architecture

The backend of this project is built to handle secure data management and real-time communication between guests and hotel staff. It features a robust **authentication system** that manages distinct roles for customer and staff access. At its core, a dynamic **database** tracks real-time room occupancy, manages guest check-in and check-out logs, and securely links user profiles to their specific room details. 

To support instant interactions, the backend utilizes a **real-time event-driven architecture** (Firebase/WebSockets), ensuring that food orders and custom guest requests are immediately broadcasted to the staff dashboard. Furthermore, it includes a critical **emergency response module** designed to securely process and store audio recordings, while instantly pushing high-priority alerts and notifications to all staff devices to ensure rapid response during urgent situations.

## Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/stayease_unified.git
   cd stayease_unified/stayease_unified
   ```
2. **Install Flutter Dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the App:**
   ```bash
   flutter run
   ```
4. **Build APK (Android):**
   ```bash
   flutter build apk --release
   ```


## Team Members

Abhijith Pillai
Kiran R Nair
Pavithra Thambi
Joannah Santosh
