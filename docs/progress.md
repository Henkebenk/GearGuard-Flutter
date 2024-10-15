<!-- Ctrl+shift+V to preview -->
## Grades
- 3: 7 points total, (3 technical, 2 entrepreneurial)
- 4: 12 points total (5 technical, 4 entrepreneurial)
- 5: 17 points total (6 technical, 6 entrepreneurial)


## Technical Requirements

- [X] Modular code, following a chosen principle. Reference best practices, e.g., provide links to sources in comments or README file. Consider the Model View ViewModel (MVVM) design pattern recommended by Google for app development. For example, use the Repository design pattern for handling data and network calls. (2 points)
- [ ] Handle large and small screens, or screen rotation, using different layouts. Users should be able to switch from mobile to tablet without losing experience. Ensure information entered by the user is preserved and the layout looks good in both orientations. (2 points)
- [ ] All pages (widgets) are self-sufficient, with no cross-links in the widget tree. Each widget manages its own content and state as much as possible, rather than relying on global app state. (1 point)
- [X] Use Provider for app state management. (1 point)
- [ ] Use a sensor, e.g., camera or GPS (1 point per sensor)
- [X] Use forms and validate user input for correct type and accuracy. For example, ensure passwords are sufficiently strong. (2 points)
- [X] Use routes (go-routes library) for navigation instead of Navigator.push. (1 point)
- [X] Handle deep links, allowing users to enter the correct screen in the app when clicking a link, with the ability to exit the app (requires routes). (1 point)
- [X] Simple user login with Firebase (1 point)
- [X] Account management, e.g., store scores, friend lists, or similar data that persists over time for different users. (1 point)
- [X] Third-party login with Google or Facebook. Note that Firebase can be used to implement these authentication methods, but points are awarded only once for each type. (1 point)
- [X] Show real-time updates of screen content from Firestore or similar backend, allowing users to see in real-time what another user has written or done. (1 point)
- [ ] Use widget testing for at least two screens, with 50% line coverage (1 point)
- [ ] Use unit testing to test at least two functions in the app, with 50% line coverage. (1 point)
- [ ] Your own proposal for a technical feature, an elegant solution, or particularly elegant code. (Contact your supervisor and course coordinator before implementing to ensure the proposal is worth points.)

`12/17`

## Entrepreneurial Requirements

- [X] Use Cloud Firestore or Realtime Database as a database. Both are Google's storage services for mobile and web apps offering database and authentication. Firebase Cloud Storage is also available for more general database solutions. (2 points)
- [ ] Implement and test notifications, even when the app is not running. (1 point)
- [ ] Use some form of AI via a public interface (API) (2 points)
- [X] Multi-language support. Use Flutter's method to identify at least 2 languages, using English as default and Swedish for users with Swedish language settings. (1 point)
- [ ] Implement a search function in the app, allowing users to enter a keyword and get relevant information. Usually requires backend-side searching. (2 points)
- [X] Some type of UX setting, e.g., the ability to switch to dark mode (1 point)
- [ ] Some form of accessibility support, e.g., increase font size. (1 point)
- [ ] Use Google Maps meaningfully in the app. Registration with a bank card is required, but usage should be free for moderate use. OpenStreetMap solutions are also accepted. (2 points)
- [ ] Implement Geofencing using Google's location support. Create regions that affect the app, e.g., changing the app's color scheme or functionality based on location. (2 points)
- [ ] Use Analytics to log user events. Log at least 5 "custom events" at relevant places in the code. Test the app with at least 3 users and review the data in the Firebase console. (2 points)
- [ ] Implement Performance monitoring, e.g., use Firebase Performance Monitoring to measure start-up time. (1 point)
- [ ] Your own proposal for an entrepreneurial aspect that can be naturally incorporated into your app. Contact course staff to ensure your proposal will be eligible for points.

`4/17`