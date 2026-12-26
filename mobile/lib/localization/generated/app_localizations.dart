import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('bn'), Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Offline emergency messaging between nearby phones'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get navEmergency;

  /// No description provided for @navNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get navNetwork;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get actionOpenSettings;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionSkip;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get unavailable;

  /// No description provided for @unknownName.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownName;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @experimentalBanner.
  ///
  /// In en, this message translates to:
  /// **'Experimental software. Delivery is not guaranteed and official emergency services are not notified.'**
  String get experimentalBanner;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Communicate when networks are down'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh passes messages directly between nearby phones over Bluetooth and Wi-Fi. No internet, SIM card or account is needed.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get onboardingHowTitle;

  /// No description provided for @onboardingHow1.
  ///
  /// In en, this message translates to:
  /// **'Phones that run DisasterMesh find each other when they are close.'**
  String get onboardingHow1;

  /// No description provided for @onboardingHow2.
  ///
  /// In en, this message translates to:
  /// **'A message can travel through several phones to reach someone further away.'**
  String get onboardingHow2;

  /// No description provided for @onboardingHow3.
  ///
  /// In en, this message translates to:
  /// **'If nobody is in range, the message waits and is passed on later.'**
  String get onboardingHow3;

  /// No description provided for @onboardingLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Know the limits'**
  String get onboardingLimitsTitle;

  /// No description provided for @onboardingLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'It only works where other people nearby also use the app. Range between two phones is short. It does not contact police, fire service or ambulance.'**
  String get onboardingLimitsBody;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageBengali.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBengali;

  /// No description provided for @identityTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your identity'**
  String get identityTitle;

  /// No description provided for @identityBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the name others will see. A cryptographic identity is generated on this phone. No phone number, email or password is needed.'**
  String get identityBody;

  /// No description provided for @identityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get identityNameLabel;

  /// No description provided for @identityNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Rahim, Mirpur 10'**
  String get identityNameHint;

  /// No description provided for @identityNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get identityNameEmpty;

  /// No description provided for @identityCreate.
  ///
  /// In en, this message translates to:
  /// **'Create identity'**
  String get identityCreate;

  /// No description provided for @identityCreating.
  ///
  /// In en, this message translates to:
  /// **'Generating keys…'**
  String get identityCreating;

  /// No description provided for @identityCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity created'**
  String get identityCreatedTitle;

  /// No description provided for @identityCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Your keys are stored only on this phone. If you uninstall the app or lose the phone, this identity cannot be recovered.'**
  String get identityCreatedBody;

  /// No description provided for @identityDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get identityDeviceId;

  /// No description provided for @identityFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Key fingerprint'**
  String get identityFingerprint;

  /// No description provided for @identityError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the identity. Try again.'**
  String get identityError;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsBody.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh needs these to find and connect to nearby phones. Nothing is sent to any server.'**
  String get permissionsBody;

  /// No description provided for @permissionNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices'**
  String get permissionNearbyTitle;

  /// No description provided for @permissionNearbyBody.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth and Wi-Fi are used to discover other phones and exchange messages with them.'**
  String get permissionNearbyBody;

  /// No description provided for @permissionLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permissionLocationTitle;

  /// No description provided for @permissionLocationBody.
  ///
  /// In en, this message translates to:
  /// **'On this Android version, scanning for nearby devices requires the location permission. Your position is shared only when you choose to share it.'**
  String get permissionLocationBody;

  /// No description provided for @permissionNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotificationTitle;

  /// No description provided for @permissionNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Android shows a permanent notification while mesh mode runs in the background.'**
  String get permissionNotificationBody;

  /// No description provided for @permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permissionGranted;

  /// No description provided for @permissionMissing.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get permissionMissing;

  /// No description provided for @permissionGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant permissions'**
  String get permissionGrant;

  /// No description provided for @permissionDeniedHelp.
  ///
  /// In en, this message translates to:
  /// **'Some permissions were denied. Mesh mode cannot start without them. You can grant them in system settings.'**
  String get permissionDeniedHelp;

  /// No description provided for @permissionPlayServices.
  ///
  /// In en, this message translates to:
  /// **'Google Play services is missing or out of date. The current transport (Nearby Connections) cannot run on this phone.'**
  String get permissionPlayServices;

  /// No description provided for @permissionBattery.
  ///
  /// In en, this message translates to:
  /// **'Some phone makers stop background apps to save battery. If mesh mode stops by itself, exempt DisasterMesh from battery optimisation in system settings.'**
  String get permissionBattery;

  /// No description provided for @activateMesh.
  ///
  /// In en, this message translates to:
  /// **'Start mesh communication'**
  String get activateMesh;

  /// No description provided for @meshOn.
  ///
  /// In en, this message translates to:
  /// **'Mesh is on'**
  String get meshOn;

  /// No description provided for @meshOff.
  ///
  /// In en, this message translates to:
  /// **'Mesh is off'**
  String get meshOff;

  /// No description provided for @meshStart.
  ///
  /// In en, this message translates to:
  /// **'Start mesh'**
  String get meshStart;

  /// No description provided for @meshStop.
  ///
  /// In en, this message translates to:
  /// **'Stop mesh'**
  String get meshStop;

  /// No description provided for @meshSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for nearby phones'**
  String get meshSearching;

  /// No description provided for @meshIdle.
  ///
  /// In en, this message translates to:
  /// **'On, scan paused to save battery'**
  String get meshIdle;

  /// No description provided for @meshScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scanning for nearby phones failed. See Diagnostics in Settings.'**
  String get meshScanFailed;

  /// No description provided for @meshUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mesh cannot run right now'**
  String get meshUnavailable;

  /// No description provided for @problemBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is turned off. Turn it on to connect to nearby phones.'**
  String get problemBluetoothOff;

  /// No description provided for @problemWifiOff.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi is turned off. Connections still work over Bluetooth but are slower.'**
  String get problemWifiOff;

  /// No description provided for @problemLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. This Android version needs it to scan for nearby phones.'**
  String get problemLocationOff;

  /// No description provided for @problemPermissions.
  ///
  /// In en, this message translates to:
  /// **'Required permissions are missing.'**
  String get problemPermissions;

  /// No description provided for @problemPlayServices.
  ///
  /// In en, this message translates to:
  /// **'Google Play services is not available.'**
  String get problemPlayServices;

  /// No description provided for @problemServiceRefused.
  ///
  /// In en, this message translates to:
  /// **'Android did not allow the background service to start. Open the app and try again.'**
  String get problemServiceRefused;

  /// No description provided for @problemNoIdentity.
  ///
  /// In en, this message translates to:
  /// **'Create your identity first.'**
  String get problemNoIdentity;

  /// No description provided for @fixPermissions.
  ///
  /// In en, this message translates to:
  /// **'Review permissions'**
  String get fixPermissions;

  /// No description provided for @dashboardPeers.
  ///
  /// In en, this message translates to:
  /// **'Connected peers'**
  String get dashboardPeers;

  /// No description provided for @dashboardPending.
  ///
  /// In en, this message translates to:
  /// **'Pending messages'**
  String get dashboardPending;

  /// No description provided for @dashboardInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get dashboardInternet;

  /// No description provided for @internetNone.
  ///
  /// In en, this message translates to:
  /// **'No network interface'**
  String get internetNone;

  /// No description provided for @internetWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi attached (reachability not checked)'**
  String get internetWifi;

  /// No description provided for @internetMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile data attached (reachability not checked)'**
  String get internetMobile;

  /// No description provided for @internetOther.
  ///
  /// In en, this message translates to:
  /// **'Other network attached (reachability not checked)'**
  String get internetOther;

  /// No description provided for @internetNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh does not use the internet.'**
  String get internetNotNeeded;

  /// No description provided for @dashboardRecentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Recent emergency alerts'**
  String get dashboardRecentAlerts;

  /// No description provided for @dashboardNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No emergency alerts received.'**
  String get dashboardNoAlerts;

  /// No description provided for @dashboardSafetyAction.
  ///
  /// In en, this message translates to:
  /// **'Share your safety status'**
  String get dashboardSafetyAction;

  /// No description provided for @dashboardSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardSeeAll;

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;

  /// No description provided for @sosButtonHint.
  ///
  /// In en, this message translates to:
  /// **'Send an emergency alert'**
  String get sosButtonHint;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get messagesEmpty;

  /// No description provided for @messagesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add a contact by scanning their code, or write to everyone nearby.'**
  String get messagesEmptyHint;

  /// No description provided for @messagesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get messagesSearch;

  /// No description provided for @messagesNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get messagesNoResults;

  /// No description provided for @messagesNew.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get messagesNew;

  /// No description provided for @publicChannel.
  ///
  /// In en, this message translates to:
  /// **'Nearby broadcast'**
  String get publicChannel;

  /// No description provided for @publicChannelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Readable by everyone the message reaches'**
  String get publicChannelSubtitle;

  /// No description provided for @publicWarning.
  ///
  /// In en, this message translates to:
  /// **'Public: not encrypted. Anyone running DisasterMesh who receives this can read it.'**
  String get publicWarning;

  /// No description provided for @privateNotice.
  ///
  /// In en, this message translates to:
  /// **'Private: encrypted so that only the recipient can read it. Relays see who it is for, not what it says.'**
  String get privateNotice;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatHint;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get chatEmpty;

  /// No description provided for @chatTooLong.
  ///
  /// In en, this message translates to:
  /// **'The message is too long.'**
  String get chatTooLong;

  /// No description provided for @chatKeyUnknown.
  ///
  /// In en, this message translates to:
  /// **'This person\'s encryption key is not known yet. Scan their contact code, or wait until their phone has been seen on the mesh.'**
  String get chatKeyUnknown;

  /// No description provided for @chatRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many messages in a short time. Wait a few minutes.'**
  String get chatRateLimited;

  /// No description provided for @chatBlocked.
  ///
  /// In en, this message translates to:
  /// **'You blocked this contact.'**
  String get chatBlocked;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The message could not be sent.'**
  String get chatSendFailed;

  /// No description provided for @chatDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get chatDeleteConversation;

  /// No description provided for @chatDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation from this phone? Copies on other phones are not affected.'**
  String get chatDeleteConfirm;

  /// No description provided for @chatShareLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get chatShareLocation;

  /// No description provided for @chatLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chatLocationMessage;

  /// No description provided for @chatHops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{direct} =1{via 1 relay} other{via {count} relays}}'**
  String chatHops(int count);

  /// No description provided for @stateCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get stateCreated;

  /// No description provided for @stateQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a peer'**
  String get stateQueued;

  /// No description provided for @stateForwarded.
  ///
  /// In en, this message translates to:
  /// **'Handed to a peer'**
  String get stateForwarded;

  /// No description provided for @stateDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stateDelivered;

  /// No description provided for @stateRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get stateRead;

  /// No description provided for @stateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired undelivered'**
  String get stateExpired;

  /// No description provided for @stateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get stateFailed;

  /// No description provided for @stateForwardedHelp.
  ///
  /// In en, this message translates to:
  /// **'A nearby phone accepted the message. This does not mean the recipient has it.'**
  String get stateForwardedHelp;

  /// No description provided for @stateBroadcastSent.
  ///
  /// In en, this message translates to:
  /// **'Passed to a peer'**
  String get stateBroadcastSent;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get unverified;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @unverifiedHelp.
  ///
  /// In en, this message translates to:
  /// **'This name was sent by the device itself and has not been checked.'**
  String get unverifiedHelp;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergencyTitle;

  /// No description provided for @emergencyFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency alerts'**
  String get emergencyFeedTitle;

  /// No description provided for @emergencyFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No emergency alerts.'**
  String get emergencyFeedEmpty;

  /// No description provided for @emergencyFeedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts from phones on the mesh appear here.'**
  String get emergencyFeedEmptyHint;

  /// No description provided for @emergencyActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get emergencyActive;

  /// No description provided for @emergencyPast.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get emergencyPast;

  /// No description provided for @emergencyMine.
  ///
  /// In en, this message translates to:
  /// **'Your alert'**
  String get emergencyMine;

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Send SOS'**
  String get sosTitle;

  /// No description provided for @sosCategory.
  ///
  /// In en, this message translates to:
  /// **'What is the emergency?'**
  String get sosCategory;

  /// No description provided for @sosDescription.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get sosDescription;

  /// No description provided for @sosDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Where exactly, what is needed'**
  String get sosDescriptionHint;

  /// No description provided for @sosPeople.
  ///
  /// In en, this message translates to:
  /// **'People needing help'**
  String get sosPeople;

  /// No description provided for @sosIncludeLocation.
  ///
  /// In en, this message translates to:
  /// **'Include my location'**
  String get sosIncludeLocation;

  /// No description provided for @sosLocationPending.
  ///
  /// In en, this message translates to:
  /// **'Getting position…'**
  String get sosLocationPending;

  /// No description provided for @sosLocationNone.
  ///
  /// In en, this message translates to:
  /// **'No position available. The alert will be sent without coordinates.'**
  String get sosLocationNone;

  /// No description provided for @sosHoldToSend.
  ///
  /// In en, this message translates to:
  /// **'Hold to send SOS'**
  String get sosHoldToSend;

  /// No description provided for @sosHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Keep holding for 2 seconds'**
  String get sosHoldHint;

  /// No description provided for @sosAccessibleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send without holding'**
  String get sosAccessibleConfirm;

  /// No description provided for @sosConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this SOS?'**
  String get sosConfirmTitle;

  /// No description provided for @sosConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It is broadcast publicly to nearby phones and passed on by them.'**
  String get sosConfirmBody;

  /// No description provided for @sosDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An SOS is passed from phone to phone. Delivery is not guaranteed, and police, fire service and ambulance are not notified. If you can reach them another way, do that too.'**
  String get sosDisclaimer;

  /// No description provided for @sosSent.
  ///
  /// In en, this message translates to:
  /// **'SOS created. It is passed on whenever a phone is in range.'**
  String get sosSent;

  /// No description provided for @sosSentNoPeers.
  ///
  /// In en, this message translates to:
  /// **'SOS created, but no phone is connected right now. It will be sent when one comes into range.'**
  String get sosSentNoPeers;

  /// No description provided for @sosMeshOff.
  ///
  /// In en, this message translates to:
  /// **'Mesh is off, so the SOS cannot leave this phone. Start mesh first.'**
  String get sosMeshOff;

  /// No description provided for @sosRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You sent several alerts recently. Update your existing alert instead, or wait a few minutes.'**
  String get sosRateLimited;

  /// No description provided for @sosCatMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical emergency'**
  String get sosCatMedical;

  /// No description provided for @sosCatFlood.
  ///
  /// In en, this message translates to:
  /// **'Flood rescue'**
  String get sosCatFlood;

  /// No description provided for @sosCatTrapped.
  ///
  /// In en, this message translates to:
  /// **'Trapped person'**
  String get sosCatTrapped;

  /// No description provided for @sosCatFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get sosCatFire;

  /// No description provided for @sosCatFood.
  ///
  /// In en, this message translates to:
  /// **'Food shortage'**
  String get sosCatFood;

  /// No description provided for @sosCatWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking water shortage'**
  String get sosCatWater;

  /// No description provided for @sosCatShelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter needed'**
  String get sosCatShelter;

  /// No description provided for @sosCatMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing person'**
  String get sosCatMissing;

  /// No description provided for @sosCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other emergency'**
  String get sosCatOther;

  /// No description provided for @sosStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sosStatusActive;

  /// No description provided for @sosStatusOffered.
  ///
  /// In en, this message translates to:
  /// **'Sender reports help was offered'**
  String get sosStatusOffered;

  /// No description provided for @sosStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Sender reports help arrived'**
  String get sosStatusReported;

  /// No description provided for @sosStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved by sender'**
  String get sosStatusResolved;

  /// No description provided for @sosStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by sender'**
  String get sosStatusCancelled;

  /// No description provided for @sosStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get sosStatusExpired;

  /// No description provided for @sosDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert'**
  String get sosDetailTitle;

  /// No description provided for @sosFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get sosFrom;

  /// No description provided for @sosPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String sosPeopleCount(int count);

  /// No description provided for @sosReceivedVia.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get sosReceivedVia;

  /// No description provided for @sosCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sosCreatedAt;

  /// No description provided for @sosExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get sosExpiresAt;

  /// No description provided for @sosNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location included'**
  String get sosNoLocation;

  /// No description provided for @sosResponses.
  ///
  /// In en, this message translates to:
  /// **'Responses from others'**
  String get sosResponses;

  /// No description provided for @sosResponsesNote.
  ///
  /// In en, this message translates to:
  /// **'These are unconfirmed messages from other users. They do not prove that help is on the way.'**
  String get sosResponsesNote;

  /// No description provided for @sosNoResponses.
  ///
  /// In en, this message translates to:
  /// **'No responses received.'**
  String get sosNoResponses;

  /// No description provided for @sosRespondOffer.
  ///
  /// In en, this message translates to:
  /// **'I can help'**
  String get sosRespondOffer;

  /// No description provided for @sosRespondReport.
  ///
  /// In en, this message translates to:
  /// **'I reached them'**
  String get sosRespondReport;

  /// No description provided for @sosResponseOffered.
  ///
  /// In en, this message translates to:
  /// **'offers to help'**
  String get sosResponseOffered;

  /// No description provided for @sosResponseReported.
  ///
  /// In en, this message translates to:
  /// **'reports reaching the sender'**
  String get sosResponseReported;

  /// No description provided for @sosResponseNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get sosResponseNote;

  /// No description provided for @sosResponseSent.
  ///
  /// In en, this message translates to:
  /// **'Your response was queued.'**
  String get sosResponseSent;

  /// No description provided for @sosOwnerActions.
  ///
  /// In en, this message translates to:
  /// **'Update your alert'**
  String get sosOwnerActions;

  /// No description provided for @sosMarkResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark as resolved'**
  String get sosMarkResolved;

  /// No description provided for @sosMarkHelpArrived.
  ///
  /// In en, this message translates to:
  /// **'Help has arrived'**
  String get sosMarkHelpArrived;

  /// No description provided for @sosCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel alert'**
  String get sosCancel;

  /// No description provided for @sosCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this alert? Phones that received it will be told it was cancelled, once the cancellation reaches them.'**
  String get sosCancelConfirm;

  /// No description provided for @sosUpdated.
  ///
  /// In en, this message translates to:
  /// **'Update queued.'**
  String get sosUpdated;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @locationGet.
  ///
  /// In en, this message translates to:
  /// **'Get GPS position'**
  String get locationGet;

  /// No description provided for @locationGetting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a GPS fix…'**
  String get locationGetting;

  /// No description provided for @locationGettingHint.
  ///
  /// In en, this message translates to:
  /// **'Without internet a first fix can take several minutes. Stay under open sky.'**
  String get locationGettingHint;

  /// No description provided for @locationNone.
  ///
  /// In en, this message translates to:
  /// **'No position yet.'**
  String get locationNone;

  /// No description provided for @locationLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get locationLatitude;

  /// No description provided for @locationLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get locationLongitude;

  /// No description provided for @locationAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get locationAccuracy;

  /// No description provided for @locationAccuracyValue.
  ///
  /// In en, this message translates to:
  /// **'± {meters} m'**
  String locationAccuracyValue(String meters);

  /// No description provided for @locationAccuracyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Accuracy unknown'**
  String get locationAccuracyUnknown;

  /// No description provided for @locationCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get locationCaptured;

  /// No description provided for @locationSourceGnss.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get locationSourceGnss;

  /// No description provided for @locationSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Entered manually'**
  String get locationSourceManual;

  /// No description provided for @locationStale.
  ///
  /// In en, this message translates to:
  /// **'Old position — captured {age} ago'**
  String locationStale(String age);

  /// No description provided for @locationLowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Low accuracy'**
  String get locationLowAccuracy;

  /// No description provided for @locationManual.
  ///
  /// In en, this message translates to:
  /// **'Enter coordinates manually'**
  String get locationManual;

  /// No description provided for @locationManualInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a latitude between -90 and 90 and a longitude between -180 and 180.'**
  String get locationManualInvalid;

  /// No description provided for @locationUseManual.
  ///
  /// In en, this message translates to:
  /// **'Use these coordinates'**
  String get locationUseManual;

  /// No description provided for @locationCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy coordinates'**
  String get locationCopy;

  /// No description provided for @locationSharePublic.
  ///
  /// In en, this message translates to:
  /// **'Broadcast to nearby'**
  String get locationSharePublic;

  /// No description provided for @locationShareContact.
  ///
  /// In en, this message translates to:
  /// **'Send to a contact'**
  String get locationShareContact;

  /// No description provided for @locationShareNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get locationShareNote;

  /// No description provided for @locationShared.
  ///
  /// In en, this message translates to:
  /// **'Location queued for sending.'**
  String get locationShared;

  /// No description provided for @locationNotContinuous.
  ///
  /// In en, this message translates to:
  /// **'Your location is sent only when you press share. It is never broadcast continuously.'**
  String get locationNotContinuous;

  /// No description provided for @locationFailService.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone.'**
  String get locationFailService;

  /// No description provided for @locationFailPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted.'**
  String get locationFailPermission;

  /// No description provided for @locationFailTimeout.
  ///
  /// In en, this message translates to:
  /// **'No GPS fix within the time limit. Try again under open sky.'**
  String get locationFailTimeout;

  /// No description provided for @locationFailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The position could not be determined.'**
  String get locationFailUnavailable;

  /// No description provided for @locationNoMap.
  ///
  /// In en, this message translates to:
  /// **'Map tiles are not included. Coordinates are shown as numbers and on a simple grid.'**
  String get locationNoMap;

  /// No description provided for @locationDistance.
  ///
  /// In en, this message translates to:
  /// **'{distance} from your last position, bearing {bearing}°'**
  String locationDistance(String distance, String bearing);

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety status'**
  String get safetyTitle;

  /// No description provided for @safetyChoose.
  ///
  /// In en, this message translates to:
  /// **'Your status'**
  String get safetyChoose;

  /// No description provided for @safetySafe.
  ///
  /// In en, this message translates to:
  /// **'I am safe'**
  String get safetySafe;

  /// No description provided for @safetyNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'I need assistance'**
  String get safetyNeedHelp;

  /// No description provided for @safetyInjured.
  ///
  /// In en, this message translates to:
  /// **'I am injured'**
  String get safetyInjured;

  /// No description provided for @safetyShelter.
  ///
  /// In en, this message translates to:
  /// **'I am at a shelter'**
  String get safetyShelter;

  /// No description provided for @safetyFamily.
  ///
  /// In en, this message translates to:
  /// **'I am looking for family'**
  String get safetyFamily;

  /// No description provided for @safetyNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get safetyNote;

  /// No description provided for @safetyExpiry.
  ///
  /// In en, this message translates to:
  /// **'Valid for'**
  String get safetyExpiry;

  /// No description provided for @safetyHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String safetyHours(int count);

  /// No description provided for @safetyIncludeLocation.
  ///
  /// In en, this message translates to:
  /// **'Include my location'**
  String get safetyIncludeLocation;

  /// No description provided for @safetyPublicNotice.
  ///
  /// In en, this message translates to:
  /// **'A safety status is public: everyone the message reaches can read your name, status and note.'**
  String get safetyPublicNotice;

  /// No description provided for @safetyBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast status'**
  String get safetyBroadcast;

  /// No description provided for @safetySent.
  ///
  /// In en, this message translates to:
  /// **'Status queued for sending.'**
  String get safetySent;

  /// No description provided for @safetyFeed.
  ///
  /// In en, this message translates to:
  /// **'Received statuses'**
  String get safetyFeed;

  /// No description provided for @safetyFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No safety statuses received.'**
  String get safetyFeedEmpty;

  /// No description provided for @safetyMine.
  ///
  /// In en, this message translates to:
  /// **'Your current status'**
  String get safetyMine;

  /// No description provided for @networkTitle.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkTitle;

  /// No description provided for @networkTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get networkTransport;

  /// No description provided for @networkAdvertising.
  ///
  /// In en, this message translates to:
  /// **'Advertising'**
  String get networkAdvertising;

  /// No description provided for @networkDiscovering.
  ///
  /// In en, this message translates to:
  /// **'Scanning'**
  String get networkDiscovering;

  /// No description provided for @networkYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get networkYes;

  /// No description provided for @networkNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get networkNo;

  /// No description provided for @networkDirectPeers.
  ///
  /// In en, this message translates to:
  /// **'Directly connected'**
  String get networkDirectPeers;

  /// No description provided for @networkDiscovered.
  ///
  /// In en, this message translates to:
  /// **'Recently discovered'**
  String get networkDiscovered;

  /// No description provided for @networkRemotePeers.
  ///
  /// In en, this message translates to:
  /// **'Known remote peers'**
  String get networkRemotePeers;

  /// No description provided for @networkLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last synchronisation'**
  String get networkLastSync;

  /// No description provided for @networkNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get networkNever;

  /// No description provided for @networkQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get networkQueued;

  /// No description provided for @networkForwarded.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get networkForwarded;

  /// No description provided for @networkDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get networkDelivered;

  /// No description provided for @networkExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get networkExpired;

  /// No description provided for @networkRelayStore.
  ///
  /// In en, this message translates to:
  /// **'Relay store'**
  String get networkRelayStore;

  /// No description provided for @networkRelayStoreValue.
  ///
  /// In en, this message translates to:
  /// **'{count} messages, {size}'**
  String networkRelayStoreValue(int count, String size);

  /// No description provided for @networkActiveEmergencies.
  ///
  /// In en, this message translates to:
  /// **'Active emergencies'**
  String get networkActiveEmergencies;

  /// No description provided for @networkTopology.
  ///
  /// In en, this message translates to:
  /// **'Topology'**
  String get networkTopology;

  /// No description provided for @networkTopologyNote.
  ///
  /// In en, this message translates to:
  /// **'Solid lines are links this phone has right now. Dashed lines are inferred from announcements relayed by a peer and may be out of date. Positions in this diagram are not physical locations.'**
  String get networkTopologyNote;

  /// No description provided for @networkLegendDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct link (observed)'**
  String get networkLegendDirect;

  /// No description provided for @networkLegendInferred.
  ///
  /// In en, this message translates to:
  /// **'Reported by a peer (inferred)'**
  String get networkLegendInferred;

  /// No description provided for @networkLegendThis.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get networkLegendThis;

  /// No description provided for @networkHops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{about 1 relay away} other{about {count} relays away}}'**
  String networkHops(int count);

  /// No description provided for @networkHopsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Distance unknown'**
  String get networkHopsUnknown;

  /// No description provided for @networkSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal strength'**
  String get networkSignal;

  /// No description provided for @networkSignalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not provided by this transport'**
  String get networkSignalUnavailable;

  /// No description provided for @networkScanNow.
  ///
  /// In en, this message translates to:
  /// **'Scan now'**
  String get networkScanNow;

  /// No description provided for @networkPeersTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby peers'**
  String get networkPeersTitle;

  /// No description provided for @networkPeersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No peers yet.'**
  String get networkPeersEmpty;

  /// No description provided for @networkPeersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Start mesh and keep another phone with DisasterMesh within a few metres.'**
  String get networkPeersEmptyHint;

  /// No description provided for @networkNoTopology.
  ///
  /// In en, this message translates to:
  /// **'No peers to show.'**
  String get networkNoTopology;

  /// No description provided for @peerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get peerConnected;

  /// No description provided for @peerHandshaking.
  ///
  /// In en, this message translates to:
  /// **'Authenticating…'**
  String get peerHandshaking;

  /// No description provided for @peerSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String peerSeen(String time);

  /// No description provided for @peerVia.
  ///
  /// In en, this message translates to:
  /// **'via {name}'**
  String peerVia(String name);

  /// No description provided for @peerProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol v{version}'**
  String peerProtocol(int version);

  /// No description provided for @peerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get peerMessage;

  /// No description provided for @peerAdvertised.
  ///
  /// In en, this message translates to:
  /// **'Advertised name (not authenticated)'**
  String get peerAdvertised;

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contactsTitle;

  /// No description provided for @contactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet.'**
  String get contactsEmpty;

  /// No description provided for @contactsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Scan someone\'s code in person to add them as a verified contact.'**
  String get contactsEmptyHint;

  /// No description provided for @contactsScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a contact code'**
  String get contactsScan;

  /// No description provided for @contactsMyCode.
  ///
  /// In en, this message translates to:
  /// **'My contact code'**
  String get contactsMyCode;

  /// No description provided for @contactsMyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Let the other person scan this code from your screen. Verification only counts when you are sure whose phone you are scanning.'**
  String get contactsMyCodeHint;

  /// No description provided for @contactsPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste a contact code'**
  String get contactsPaste;

  /// No description provided for @contactsPasteHint.
  ///
  /// In en, this message translates to:
  /// **'dmesh:1:…'**
  String get contactsPasteHint;

  /// No description provided for @contactsInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid DisasterMesh contact code.'**
  String get contactsInvalidCode;

  /// No description provided for @contactsOwnCode.
  ///
  /// In en, this message translates to:
  /// **'This is your own code.'**
  String get contactsOwnCode;

  /// No description provided for @contactsScanned.
  ///
  /// In en, this message translates to:
  /// **'Code read'**
  String get contactsScanned;

  /// No description provided for @contactsConfirmVerified.
  ///
  /// In en, this message translates to:
  /// **'I scanned this directly from their phone'**
  String get contactsConfirmVerified;

  /// No description provided for @contactsAddVerified.
  ///
  /// In en, this message translates to:
  /// **'Add as verified'**
  String get contactsAddVerified;

  /// No description provided for @contactsAddUnverified.
  ///
  /// In en, this message translates to:
  /// **'Add as unverified'**
  String get contactsAddUnverified;

  /// No description provided for @contactsAdded.
  ///
  /// In en, this message translates to:
  /// **'Contact saved.'**
  String get contactsAdded;

  /// No description provided for @contactsCompareFingerprint.
  ///
  /// In en, this message translates to:
  /// **'You can also verify by comparing this fingerprint with the one shown on their phone.'**
  String get contactsCompareFingerprint;

  /// No description provided for @contactsMarkVerified.
  ///
  /// In en, this message translates to:
  /// **'Fingerprints match — mark verified'**
  String get contactsMarkVerified;

  /// No description provided for @contactsBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get contactsBlock;

  /// No description provided for @contactsUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get contactsUnblock;

  /// No description provided for @contactsMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get contactsMute;

  /// No description provided for @contactsUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get contactsUnmute;

  /// No description provided for @contactsBlockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get contactsBlockedLabel;

  /// No description provided for @contactsMutedLabel.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get contactsMutedLabel;

  /// No description provided for @contactsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get contactsRemove;

  /// No description provided for @contactsBlockHelp.
  ///
  /// In en, this message translates to:
  /// **'Messages from a blocked identity are dropped and not relayed by this phone, and it cannot connect directly.'**
  String get contactsBlockHelp;

  /// No description provided for @contactsCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is needed to scan. You can paste the code as text instead.'**
  String get contactsCameraDenied;

  /// No description provided for @contactsSaveFromPeer.
  ///
  /// In en, this message translates to:
  /// **'Save as contact (unverified)'**
  String get contactsSaveFromPeer;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get settingsDisplayName;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get settingsThemeSystem;

  /// No description provided for @settingsMesh.
  ///
  /// In en, this message translates to:
  /// **'Mesh'**
  String get settingsMesh;

  /// No description provided for @settingsRelay.
  ///
  /// In en, this message translates to:
  /// **'Relay messages for others'**
  String get settingsRelay;

  /// No description provided for @settingsRelayHelp.
  ///
  /// In en, this message translates to:
  /// **'Store and forward other people\'s messages. Turning this off saves storage and battery but weakens the network.'**
  String get settingsRelayHelp;

  /// No description provided for @settingsMaxHops.
  ///
  /// In en, this message translates to:
  /// **'Maximum relays for your messages'**
  String get settingsMaxHops;

  /// No description provided for @settingsRelayLimit.
  ///
  /// In en, this message translates to:
  /// **'Relay storage limit'**
  String get settingsRelayLimit;

  /// No description provided for @settingsRelayLimitValue.
  ///
  /// In en, this message translates to:
  /// **'{count} messages'**
  String settingsRelayLimitValue(int count);

  /// No description provided for @settingsMessageLifetime.
  ///
  /// In en, this message translates to:
  /// **'Private message lifetime'**
  String get settingsMessageLifetime;

  /// No description provided for @settingsReadReceipts.
  ///
  /// In en, this message translates to:
  /// **'Send read receipts'**
  String get settingsReadReceipts;

  /// No description provided for @settingsReadReceiptsHelp.
  ///
  /// In en, this message translates to:
  /// **'Tells the sender when you opened their message. The receipt itself is visible to relays.'**
  String get settingsReadReceiptsHelp;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get settingsPrivacy;

  /// No description provided for @settingsContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get settingsContacts;

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get settingsPermissions;

  /// No description provided for @settingsDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnostics;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About and limitations'**
  String get settingsAbout;

  /// No description provided for @settingsClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete all conversations'**
  String get settingsClearHistory;

  /// No description provided for @settingsClearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all conversations stored on this phone?'**
  String get settingsClearHistoryConfirm;

  /// No description provided for @settingsCleared.
  ///
  /// In en, this message translates to:
  /// **'Conversations deleted.'**
  String get settingsCleared;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnosticsTitle;

  /// No description provided for @diagnosticsNoContent.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics never include message content.'**
  String get diagnosticsNoContent;

  /// No description provided for @diagnosticsCounters.
  ///
  /// In en, this message translates to:
  /// **'Since mesh was started'**
  String get diagnosticsCounters;

  /// No description provided for @diagnosticsFramesIn.
  ///
  /// In en, this message translates to:
  /// **'Frames received'**
  String get diagnosticsFramesIn;

  /// No description provided for @diagnosticsFramesOut.
  ///
  /// In en, this message translates to:
  /// **'Frames sent'**
  String get diagnosticsFramesOut;

  /// No description provided for @diagnosticsBytesIn.
  ///
  /// In en, this message translates to:
  /// **'Bytes received'**
  String get diagnosticsBytesIn;

  /// No description provided for @diagnosticsBytesOut.
  ///
  /// In en, this message translates to:
  /// **'Bytes sent'**
  String get diagnosticsBytesOut;

  /// No description provided for @diagnosticsAccepted.
  ///
  /// In en, this message translates to:
  /// **'Messages accepted'**
  String get diagnosticsAccepted;

  /// No description provided for @diagnosticsDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates rejected'**
  String get diagnosticsDuplicates;

  /// No description provided for @diagnosticsRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get diagnosticsRejected;

  /// No description provided for @diagnosticsEvents.
  ///
  /// In en, this message translates to:
  /// **'Network events'**
  String get diagnosticsEvents;

  /// No description provided for @diagnosticsNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events recorded.'**
  String get diagnosticsNoEvents;

  /// No description provided for @diagnosticsDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get diagnosticsDevice;

  /// No description provided for @diagnosticsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android API level'**
  String get diagnosticsAndroid;

  /// No description provided for @diagnosticsLastError.
  ///
  /// In en, this message translates to:
  /// **'Last transport error'**
  String get diagnosticsLastError;

  /// No description provided for @diagnosticsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get diagnosticsNone;

  /// No description provided for @diagnosticsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get diagnosticsCopy;

  /// No description provided for @diagnosticsDatabase.
  ///
  /// In en, this message translates to:
  /// **'Local database'**
  String get diagnosticsDatabase;

  /// No description provided for @diagnosticsInventory.
  ///
  /// In en, this message translates to:
  /// **'Known message ids'**
  String get diagnosticsInventory;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About and limitations'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · protocol DMP v{protocol}'**
  String aboutVersion(String version, int protocol);

  /// No description provided for @aboutWhat.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh is open-source, experimental software for passing messages between nearby phones when ordinary networks are unavailable.'**
  String get aboutWhat;

  /// No description provided for @aboutLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limitations'**
  String get aboutLimitsTitle;

  /// No description provided for @aboutLimit1.
  ///
  /// In en, this message translates to:
  /// **'It is not a rescue service and does not contact official emergency services.'**
  String get aboutLimit1;

  /// No description provided for @aboutLimit2.
  ///
  /// In en, this message translates to:
  /// **'Delivery is never guaranteed. A message only moves when phones running the app come within radio range of each other.'**
  String get aboutLimit2;

  /// No description provided for @aboutLimit3.
  ///
  /// In en, this message translates to:
  /// **'Range between two phones is short and depends on walls, weather and the phones themselves.'**
  String get aboutLimit3;

  /// No description provided for @aboutLimit4.
  ///
  /// In en, this message translates to:
  /// **'Android and some phone makers may stop the app in the background.'**
  String get aboutLimit4;

  /// No description provided for @aboutLimit5.
  ///
  /// In en, this message translates to:
  /// **'The current transport requires Google Play services.'**
  String get aboutLimit5;

  /// No description provided for @aboutLimit6.
  ///
  /// In en, this message translates to:
  /// **'Communication between physical devices has not yet been verified by the project\'s acceptance tests.'**
  String get aboutLimit6;

  /// No description provided for @aboutSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get aboutSecurityTitle;

  /// No description provided for @aboutSecurity1.
  ///
  /// In en, this message translates to:
  /// **'Private messages are end-to-end encrypted. Relays can see sender, recipient, size and time, but not content.'**
  String get aboutSecurity1;

  /// No description provided for @aboutSecurity2.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts, SOS alerts and safety statuses are signed but public.'**
  String get aboutSecurity2;

  /// No description provided for @aboutSecurity3.
  ///
  /// In en, this message translates to:
  /// **'There is no anonymity and no forward secrecy. The software has not had an independent security audit.'**
  String get aboutSecurity3;

  /// No description provided for @aboutSecurity4.
  ///
  /// In en, this message translates to:
  /// **'Anyone can create an identity, so an SOS can be fake. Treat unverified senders with care.'**
  String get aboutSecurity4;

  /// No description provided for @aboutSecurity5.
  ///
  /// In en, this message translates to:
  /// **'Messages on this phone are stored unencrypted in the app\'s private storage.'**
  String get aboutSecurity5;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'License: Apache 2.0'**
  String get aboutLicense;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'DisasterMesh is active'**
  String get notificationTitle;

  /// No description provided for @notificationText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No peers connected} =1{1 peer connected} other{{count} peers connected}}'**
  String notificationText(int count);

  /// No description provided for @notificationStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get notificationStop;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String timeMinutes(int count);

  /// No description provided for @timeHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String timeHours(int count);

  /// No description provided for @timeDays.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String timeDays(int count);

  /// No description provided for @timeAgo.
  ///
  /// In en, this message translates to:
  /// **'{duration} ago'**
  String timeAgo(String duration);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Nothing was sent.'**
  String get errorGeneric;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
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
