![alt text](https://i.imgur.com/bGKrcYN.png "GearGuard") 
## Description
GearGuard is an app designed to help cyclists manage their bikes and stay ahead of maintenance tasks. The core functionality revolves around keeping track of bike components, scheduling maintenance and offering step-by-step guidance for DIY repairs. Users can register their bikes, receive notifications for regular upkeep, and follow step-by-step maintenance guides to ensure their bikes remain in good condition.

## Functionality
* 🚲 **Bike registration**: Users can add and manage multiple bikes, tracking key components like tires, brakes, and chains.
* ⏰ ~~**Customizable reminders**: Notifies the user when maintenance and part replacement is due based on usage and mileage.~~ (To be implemented)
* 🔧 **Step-by-step maintenance guides**: Clear and simple instructions for common bike components such as tires, brakes and chains, to help users perform maintenance task with confidence.
* 💬 **Community forum**: A platform where cyclists can connect, share tips and ask questions to more experienced riders.
* 👤 **User profiles**: Personalized settings and history for each user, including a log of completed maintenance tasks and upcoming reminders.

---

## Project requirements and ambitions
My abition with this project is to achieve grade 5, below are the requirements that i have worked on:

### Techical requirements (13 points)
1. **Modular Code(MVVM) - 2p**
    - Implemented Model-View-ViewModel architecture in the app
    - Used repository pattern for managing data
    - Each screen (view) has its own viewmodel for business logic
    - Used flutters own [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide) for reference

2. **Self-sufficient pages - 1p**
    - All views has their separate viewmodel for state managment
    - No viewmodel is dependent of another viewmodel

3. **State Management with Provider - 1p**
    - Used Provider package for state management
    - Used dependency injection in main
    - Viewmodels use ChangeNotifier to reactively update data on the view

4. **Forms and Input Validation - 2p**
    - Used validation for authentication flow and creation of new data
    - Used regex in validation to ensure a strong user password

5. **Go Router Navigation - 1p**
    - Implemented a navigator in app_router.dart
    - Uses shellroutes to get a persistent navigation bar
    - Used nested routes on shellBranches to be able to keep the current subpage when switching main branches. (Also allows for handling of deep links)

6. **Handle deep links - 1p**
    - Added necessary intent-filter in AndroidManifest.xml to handle deepLinks
    - Thanks to the Go Router package and nested routes, a user could navigate to a specific part of the app with a link

7. **Firebase Authentication - 1p**
    - Email and password authentication is implemented
    - authentication state is persistent thanks to the app_router.dart and shell routes

8. **Third-party Authentication - 2p**
    - Google sign in integration
    - Facebook sign in integration

9. **Real-time Firestore Updates - 1p**
    - Realtime updates via the use of streams and providers
    - Everything in the app should follow this

### Entrepreneurial Requirements (7 points)
1. **Firestore integration - 2p**
    - Uses firestore database to store and retrieve user data
    - Uses Models that gets converted to a map to store data
    - Uses a helper function in those mdoels to convert firestore data bac kto model objects
    - Uses firebase storage to store a users profile image, bike images, along with respective component images
    - ImageUrls are store in firestore database to easily retreive them from firebase storage

2. **Multilanguage Support - 1p**
    - English and Swedish language support
    - Localized strings using Flutter's intl package
    - Persistant localization settings using SharedPrefs package

3. **Search functionality - 2p**
    - Users can search for posts in the forum tab
    - Substring-search, any part of a posts title or content can be matched
    - Uses firebase search-querise

4. **UX Setting (dark-mode) - 1p**
    - User can change between light and dark mode
    - The default setting will be based on the users system settings
    - Persintant theme mode using SharedPrefs package

5. **Strava API Integration (Own suggestion)- 1p**
    - Users can connect their account to Strava via authentication flow from strava_client package
    - Automatic bike mileage updates when a strava user logs onto, or starts the app
    - Users can also manually sync their bike data on the bike view page
    - When creating a new bike, users connected to strava can directly import bike data from their strava gear list

## Screencast
![alt text](https://i.imgur.com/fOTFkoQ.png "GearGuard video") 
Can be seen [Here](https://youtu.be/oyGUr4v_bQA)


