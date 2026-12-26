// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DisasterMesh';

  @override
  String get tagline => 'Offline emergency messaging between nearby phones';

  @override
  String get navHome => 'Home';

  @override
  String get navMessages => 'Messages';

  @override
  String get navEmergency => 'Emergency';

  @override
  String get navNetwork => 'Network';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionBack => 'Back';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSend => 'Send';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionClose => 'Close';

  @override
  String get actionDone => 'Done';

  @override
  String get actionOpenSettings => 'Open system settings';

  @override
  String get actionSkip => 'Not now';

  @override
  String get copied => 'Copied';

  @override
  String get unavailable => 'Not available';

  @override
  String get unknownName => 'Unknown';

  @override
  String get you => 'You';

  @override
  String get experimentalBanner =>
      'Experimental software. Delivery is not guaranteed and official emergency services are not notified.';

  @override
  String get onboardingWelcomeTitle => 'Communicate when networks are down';

  @override
  String get onboardingWelcomeBody =>
      'DisasterMesh passes messages directly between nearby phones over Bluetooth and Wi-Fi. No internet, SIM card or account is needed.';

  @override
  String get onboardingHowTitle => 'How it works';

  @override
  String get onboardingHow1 => 'Phones that run DisasterMesh find each other when they are close.';

  @override
  String get onboardingHow2 =>
      'A message can travel through several phones to reach someone further away.';

  @override
  String get onboardingHow3 => 'If nobody is in range, the message waits and is passed on later.';

  @override
  String get onboardingLimitsTitle => 'Know the limits';

  @override
  String get onboardingLimitsBody =>
      'It only works where other people nearby also use the app. Range between two phones is short. It does not contact police, fire service or ambulance.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get identityTitle => 'Create your identity';

  @override
  String get identityBody =>
      'Choose the name others will see. A cryptographic identity is generated on this phone. No phone number, email or password is needed.';

  @override
  String get identityNameLabel => 'Display name';

  @override
  String get identityNameHint => 'For example: Rahim, Mirpur 10';

  @override
  String get identityNameEmpty => 'Enter a name';

  @override
  String get identityCreate => 'Create identity';

  @override
  String get identityCreating => 'Generating keys…';

  @override
  String get identityCreatedTitle => 'Identity created';

  @override
  String get identityCreatedBody =>
      'Your keys are stored only on this phone. If you uninstall the app or lose the phone, this identity cannot be recovered.';

  @override
  String get identityDeviceId => 'Device ID';

  @override
  String get identityFingerprint => 'Key fingerprint';

  @override
  String get identityError => 'Could not create the identity. Try again.';

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String get permissionsBody =>
      'DisasterMesh needs these to find and connect to nearby phones. Nothing is sent to any server.';

  @override
  String get permissionNearbyTitle => 'Nearby devices';

  @override
  String get permissionNearbyBody =>
      'Bluetooth and Wi-Fi are used to discover other phones and exchange messages with them.';

  @override
  String get permissionLocationTitle => 'Location';

  @override
  String get permissionLocationBody =>
      'On this Android version, scanning for nearby devices requires the location permission. Your position is shared only when you choose to share it.';

  @override
  String get permissionNotificationTitle => 'Notifications';

  @override
  String get permissionNotificationBody =>
      'Android shows a permanent notification while mesh mode runs in the background.';

  @override
  String get permissionGranted => 'Granted';

  @override
  String get permissionMissing => 'Not granted';

  @override
  String get permissionGrant => 'Grant permissions';

  @override
  String get permissionDeniedHelp =>
      'Some permissions were denied. Mesh mode cannot start without them. You can grant them in system settings.';

  @override
  String get permissionPlayServices =>
      'Google Play services is missing or out of date. The current transport (Nearby Connections) cannot run on this phone.';

  @override
  String get permissionBattery =>
      'Some phone makers stop background apps to save battery. If mesh mode stops by itself, exempt DisasterMesh from battery optimisation in system settings.';

  @override
  String get activateMesh => 'Start mesh communication';

  @override
  String get meshOn => 'Mesh is on';

  @override
  String get meshOff => 'Mesh is off';

  @override
  String get meshStart => 'Start mesh';

  @override
  String get meshStop => 'Stop mesh';

  @override
  String get meshSearching => 'Searching for nearby phones';

  @override
  String get meshIdle => 'On, scan paused to save battery';

  @override
  String get meshScanFailed => 'Scanning for nearby phones failed. See Diagnostics in Settings.';

  @override
  String get meshUnavailable => 'Mesh cannot run right now';

  @override
  String get problemBluetoothOff =>
      'Bluetooth is turned off. Turn it on to connect to nearby phones.';

  @override
  String get problemWifiOff =>
      'Wi-Fi is turned off. Connections still work over Bluetooth but are slower.';

  @override
  String get problemLocationOff =>
      'Location is turned off. This Android version needs it to scan for nearby phones.';

  @override
  String get problemPermissions => 'Required permissions are missing.';

  @override
  String get problemPlayServices => 'Google Play services is not available.';

  @override
  String get problemServiceRefused =>
      'Android did not allow the background service to start. Open the app and try again.';

  @override
  String get problemNoIdentity => 'Create your identity first.';

  @override
  String get fixPermissions => 'Review permissions';

  @override
  String get dashboardPeers => 'Connected peers';

  @override
  String get dashboardPending => 'Pending messages';

  @override
  String get dashboardInternet => 'Internet';

  @override
  String get internetNone => 'No network interface';

  @override
  String get internetWifi => 'Wi-Fi attached (reachability not checked)';

  @override
  String get internetMobile => 'Mobile data attached (reachability not checked)';

  @override
  String get internetOther => 'Other network attached (reachability not checked)';

  @override
  String get internetNotNeeded => 'DisasterMesh does not use the internet.';

  @override
  String get dashboardRecentAlerts => 'Recent emergency alerts';

  @override
  String get dashboardNoAlerts => 'No emergency alerts received.';

  @override
  String get dashboardSafetyAction => 'Share your safety status';

  @override
  String get dashboardSeeAll => 'See all';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosButtonHint => 'Send an emergency alert';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'No conversations yet.';

  @override
  String get messagesEmptyHint =>
      'Add a contact by scanning their code, or write to everyone nearby.';

  @override
  String get messagesSearch => 'Search conversations';

  @override
  String get messagesNoResults => 'Nothing found.';

  @override
  String get messagesNew => 'New message';

  @override
  String get publicChannel => 'Nearby broadcast';

  @override
  String get publicChannelSubtitle => 'Readable by everyone the message reaches';

  @override
  String get publicWarning =>
      'Public: not encrypted. Anyone running DisasterMesh who receives this can read it.';

  @override
  String get privateNotice =>
      'Private: encrypted so that only the recipient can read it. Relays see who it is for, not what it says.';

  @override
  String get chatHint => 'Write a message';

  @override
  String get chatEmpty => 'No messages yet.';

  @override
  String get chatTooLong => 'The message is too long.';

  @override
  String get chatKeyUnknown =>
      'This person\'s encryption key is not known yet. Scan their contact code, or wait until their phone has been seen on the mesh.';

  @override
  String get chatRateLimited => 'Too many messages in a short time. Wait a few minutes.';

  @override
  String get chatBlocked => 'You blocked this contact.';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatDeleteConversation => 'Delete conversation';

  @override
  String get chatDeleteConfirm =>
      'Delete this conversation from this phone? Copies on other phones are not affected.';

  @override
  String get chatShareLocation => 'Share my location';

  @override
  String get chatLocationMessage => 'Location';

  @override
  String chatHops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'via $count relays',
      one: 'via 1 relay',
      zero: 'direct',
    );
    return '$_temp0';
  }

  @override
  String get stateCreated => 'Created';

  @override
  String get stateQueued => 'Waiting for a peer';

  @override
  String get stateForwarded => 'Handed to a peer';

  @override
  String get stateDelivered => 'Delivered';

  @override
  String get stateRead => 'Read';

  @override
  String get stateExpired => 'Expired undelivered';

  @override
  String get stateFailed => 'Failed';

  @override
  String get stateForwardedHelp =>
      'A nearby phone accepted the message. This does not mean the recipient has it.';

  @override
  String get stateBroadcastSent => 'Passed to a peer';

  @override
  String get unverified => 'Unverified';

  @override
  String get verified => 'Verified';

  @override
  String get unverifiedHelp => 'This name was sent by the device itself and has not been checked.';

  @override
  String get emergencyTitle => 'Emergency';

  @override
  String get emergencyFeedTitle => 'Emergency alerts';

  @override
  String get emergencyFeedEmpty => 'No emergency alerts.';

  @override
  String get emergencyFeedEmptyHint => 'Alerts from phones on the mesh appear here.';

  @override
  String get emergencyActive => 'Active';

  @override
  String get emergencyPast => 'Ended';

  @override
  String get emergencyMine => 'Your alert';

  @override
  String get sosTitle => 'Send SOS';

  @override
  String get sosCategory => 'What is the emergency?';

  @override
  String get sosDescription => 'Details (optional)';

  @override
  String get sosDescriptionHint => 'Where exactly, what is needed';

  @override
  String get sosPeople => 'People needing help';

  @override
  String get sosIncludeLocation => 'Include my location';

  @override
  String get sosLocationPending => 'Getting position…';

  @override
  String get sosLocationNone =>
      'No position available. The alert will be sent without coordinates.';

  @override
  String get sosHoldToSend => 'Hold to send SOS';

  @override
  String get sosHoldHint => 'Keep holding for 2 seconds';

  @override
  String get sosAccessibleConfirm => 'Send without holding';

  @override
  String get sosConfirmTitle => 'Send this SOS?';

  @override
  String get sosConfirmBody => 'It is broadcast publicly to nearby phones and passed on by them.';

  @override
  String get sosDisclaimer =>
      'An SOS is passed from phone to phone. Delivery is not guaranteed, and police, fire service and ambulance are not notified. If you can reach them another way, do that too.';

  @override
  String get sosSent => 'SOS created. It is passed on whenever a phone is in range.';

  @override
  String get sosSentNoPeers =>
      'SOS created, but no phone is connected right now. It will be sent when one comes into range.';

  @override
  String get sosMeshOff => 'Mesh is off, so the SOS cannot leave this phone. Start mesh first.';

  @override
  String get sosRateLimited =>
      'You sent several alerts recently. Update your existing alert instead, or wait a few minutes.';

  @override
  String get sosCatMedical => 'Medical emergency';

  @override
  String get sosCatFlood => 'Flood rescue';

  @override
  String get sosCatTrapped => 'Trapped person';

  @override
  String get sosCatFire => 'Fire';

  @override
  String get sosCatFood => 'Food shortage';

  @override
  String get sosCatWater => 'Drinking water shortage';

  @override
  String get sosCatShelter => 'Shelter needed';

  @override
  String get sosCatMissing => 'Missing person';

  @override
  String get sosCatOther => 'Other emergency';

  @override
  String get sosStatusActive => 'Active';

  @override
  String get sosStatusOffered => 'Sender reports help was offered';

  @override
  String get sosStatusReported => 'Sender reports help arrived';

  @override
  String get sosStatusResolved => 'Resolved by sender';

  @override
  String get sosStatusCancelled => 'Cancelled by sender';

  @override
  String get sosStatusExpired => 'Expired';

  @override
  String get sosDetailTitle => 'Emergency alert';

  @override
  String get sosFrom => 'From';

  @override
  String sosPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get sosReceivedVia => 'Received';

  @override
  String get sosCreatedAt => 'Sent';

  @override
  String get sosExpiresAt => 'Expires';

  @override
  String get sosNoLocation => 'No location included';

  @override
  String get sosResponses => 'Responses from others';

  @override
  String get sosResponsesNote =>
      'These are unconfirmed messages from other users. They do not prove that help is on the way.';

  @override
  String get sosNoResponses => 'No responses received.';

  @override
  String get sosRespondOffer => 'I can help';

  @override
  String get sosRespondReport => 'I reached them';

  @override
  String get sosResponseOffered => 'offers to help';

  @override
  String get sosResponseReported => 'reports reaching the sender';

  @override
  String get sosResponseNote => 'Note (optional)';

  @override
  String get sosResponseSent => 'Your response was queued.';

  @override
  String get sosOwnerActions => 'Update your alert';

  @override
  String get sosMarkResolved => 'Mark as resolved';

  @override
  String get sosMarkHelpArrived => 'Help has arrived';

  @override
  String get sosCancel => 'Cancel alert';

  @override
  String get sosCancelConfirm =>
      'Cancel this alert? Phones that received it will be told it was cancelled, once the cancellation reaches them.';

  @override
  String get sosUpdated => 'Update queued.';

  @override
  String get locationTitle => 'Location';

  @override
  String get locationGet => 'Get GPS position';

  @override
  String get locationGetting => 'Waiting for a GPS fix…';

  @override
  String get locationGettingHint =>
      'Without internet a first fix can take several minutes. Stay under open sky.';

  @override
  String get locationNone => 'No position yet.';

  @override
  String get locationLatitude => 'Latitude';

  @override
  String get locationLongitude => 'Longitude';

  @override
  String get locationAccuracy => 'Accuracy';

  @override
  String locationAccuracyValue(String meters) {
    return '± $meters m';
  }

  @override
  String get locationAccuracyUnknown => 'Accuracy unknown';

  @override
  String get locationCaptured => 'Captured';

  @override
  String get locationSourceGnss => 'GPS';

  @override
  String get locationSourceManual => 'Entered manually';

  @override
  String locationStale(String age) {
    return 'Old position — captured $age ago';
  }

  @override
  String get locationLowAccuracy => 'Low accuracy';

  @override
  String get locationManual => 'Enter coordinates manually';

  @override
  String get locationManualInvalid =>
      'Enter a latitude between -90 and 90 and a longitude between -180 and 180.';

  @override
  String get locationUseManual => 'Use these coordinates';

  @override
  String get locationCopy => 'Copy coordinates';

  @override
  String get locationSharePublic => 'Broadcast to nearby';

  @override
  String get locationShareContact => 'Send to a contact';

  @override
  String get locationShareNote => 'Note (optional)';

  @override
  String get locationShared => 'Location queued for sending.';

  @override
  String get locationNotContinuous =>
      'Your location is sent only when you press share. It is never broadcast continuously.';

  @override
  String get locationFailService => 'Location is turned off on this phone.';

  @override
  String get locationFailPermission => 'Location permission was not granted.';

  @override
  String get locationFailTimeout => 'No GPS fix within the time limit. Try again under open sky.';

  @override
  String get locationFailUnavailable => 'The position could not be determined.';

  @override
  String get locationNoMap =>
      'Map tiles are not included. Coordinates are shown as numbers and on a simple grid.';

  @override
  String locationDistance(String distance, String bearing) {
    return '$distance from your last position, bearing $bearing°';
  }

  @override
  String get safetyTitle => 'Safety status';

  @override
  String get safetyChoose => 'Your status';

  @override
  String get safetySafe => 'I am safe';

  @override
  String get safetyNeedHelp => 'I need assistance';

  @override
  String get safetyInjured => 'I am injured';

  @override
  String get safetyShelter => 'I am at a shelter';

  @override
  String get safetyFamily => 'I am looking for family';

  @override
  String get safetyNote => 'Note (optional)';

  @override
  String get safetyExpiry => 'Valid for';

  @override
  String safetyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get safetyIncludeLocation => 'Include my location';

  @override
  String get safetyPublicNotice =>
      'A safety status is public: everyone the message reaches can read your name, status and note.';

  @override
  String get safetyBroadcast => 'Broadcast status';

  @override
  String get safetySent => 'Status queued for sending.';

  @override
  String get safetyFeed => 'Received statuses';

  @override
  String get safetyFeedEmpty => 'No safety statuses received.';

  @override
  String get safetyMine => 'Your current status';

  @override
  String get networkTitle => 'Network';

  @override
  String get networkTransport => 'Transport';

  @override
  String get networkAdvertising => 'Advertising';

  @override
  String get networkDiscovering => 'Scanning';

  @override
  String get networkYes => 'Yes';

  @override
  String get networkNo => 'No';

  @override
  String get networkDirectPeers => 'Directly connected';

  @override
  String get networkDiscovered => 'Recently discovered';

  @override
  String get networkRemotePeers => 'Known remote peers';

  @override
  String get networkLastSync => 'Last synchronisation';

  @override
  String get networkNever => 'Never';

  @override
  String get networkQueued => 'Queued';

  @override
  String get networkForwarded => 'Forwarded';

  @override
  String get networkDelivered => 'Delivered';

  @override
  String get networkExpired => 'Expired';

  @override
  String get networkRelayStore => 'Relay store';

  @override
  String networkRelayStoreValue(int count, String size) {
    return '$count messages, $size';
  }

  @override
  String get networkActiveEmergencies => 'Active emergencies';

  @override
  String get networkTopology => 'Topology';

  @override
  String get networkTopologyNote =>
      'Solid lines are links this phone has right now. Dashed lines are inferred from announcements relayed by a peer and may be out of date. Positions in this diagram are not physical locations.';

  @override
  String get networkLegendDirect => 'Direct link (observed)';

  @override
  String get networkLegendInferred => 'Reported by a peer (inferred)';

  @override
  String get networkLegendThis => 'This phone';

  @override
  String networkHops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count relays away',
      one: 'about 1 relay away',
    );
    return '$_temp0';
  }

  @override
  String get networkHopsUnknown => 'Distance unknown';

  @override
  String get networkSignal => 'Signal strength';

  @override
  String get networkSignalUnavailable => 'Not provided by this transport';

  @override
  String get networkScanNow => 'Scan now';

  @override
  String get networkPeersTitle => 'Nearby peers';

  @override
  String get networkPeersEmpty => 'No peers yet.';

  @override
  String get networkPeersEmptyHint =>
      'Start mesh and keep another phone with DisasterMesh within a few metres.';

  @override
  String get networkNoTopology => 'No peers to show.';

  @override
  String get peerConnected => 'Connected';

  @override
  String get peerHandshaking => 'Authenticating…';

  @override
  String peerSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String peerVia(String name) {
    return 'via $name';
  }

  @override
  String peerProtocol(int version) {
    return 'Protocol v$version';
  }

  @override
  String get peerMessage => 'Message';

  @override
  String get peerAdvertised => 'Advertised name (not authenticated)';

  @override
  String get contactsTitle => 'Contacts';

  @override
  String get contactsEmpty => 'No contacts yet.';

  @override
  String get contactsEmptyHint =>
      'Scan someone\'s code in person to add them as a verified contact.';

  @override
  String get contactsScan => 'Scan a contact code';

  @override
  String get contactsMyCode => 'My contact code';

  @override
  String get contactsMyCodeHint =>
      'Let the other person scan this code from your screen. Verification only counts when you are sure whose phone you are scanning.';

  @override
  String get contactsPaste => 'Paste a contact code';

  @override
  String get contactsPasteHint => 'dmesh:1:…';

  @override
  String get contactsInvalidCode => 'This is not a valid DisasterMesh contact code.';

  @override
  String get contactsOwnCode => 'This is your own code.';

  @override
  String get contactsScanned => 'Code read';

  @override
  String get contactsConfirmVerified => 'I scanned this directly from their phone';

  @override
  String get contactsAddVerified => 'Add as verified';

  @override
  String get contactsAddUnverified => 'Add as unverified';

  @override
  String get contactsAdded => 'Contact saved.';

  @override
  String get contactsCompareFingerprint =>
      'You can also verify by comparing this fingerprint with the one shown on their phone.';

  @override
  String get contactsMarkVerified => 'Fingerprints match — mark verified';

  @override
  String get contactsBlock => 'Block';

  @override
  String get contactsUnblock => 'Unblock';

  @override
  String get contactsMute => 'Mute';

  @override
  String get contactsUnmute => 'Unmute';

  @override
  String get contactsBlockedLabel => 'Blocked';

  @override
  String get contactsMutedLabel => 'Muted';

  @override
  String get contactsRemove => 'Remove contact';

  @override
  String get contactsBlockHelp =>
      'Messages from a blocked identity are dropped and not relayed by this phone, and it cannot connect directly.';

  @override
  String get contactsCameraDenied =>
      'Camera permission is needed to scan. You can paste the code as text instead.';

  @override
  String get contactsSaveFromPeer => 'Save as contact (unverified)';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsDisplayName => 'Display name';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'Follow system';

  @override
  String get settingsMesh => 'Mesh';

  @override
  String get settingsRelay => 'Relay messages for others';

  @override
  String get settingsRelayHelp =>
      'Store and forward other people\'s messages. Turning this off saves storage and battery but weakens the network.';

  @override
  String get settingsMaxHops => 'Maximum relays for your messages';

  @override
  String get settingsRelayLimit => 'Relay storage limit';

  @override
  String settingsRelayLimitValue(int count) {
    return '$count messages';
  }

  @override
  String get settingsMessageLifetime => 'Private message lifetime';

  @override
  String get settingsReadReceipts => 'Send read receipts';

  @override
  String get settingsReadReceiptsHelp =>
      'Tells the sender when you opened their message. The receipt itself is visible to relays.';

  @override
  String get settingsPrivacy => 'Privacy and data';

  @override
  String get settingsContacts => 'Contacts';

  @override
  String get settingsPermissions => 'Permissions';

  @override
  String get settingsDiagnostics => 'Diagnostics';

  @override
  String get settingsAbout => 'About and limitations';

  @override
  String get settingsClearHistory => 'Delete all conversations';

  @override
  String get settingsClearHistoryConfirm => 'Delete all conversations stored on this phone?';

  @override
  String get settingsCleared => 'Conversations deleted.';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsNoContent => 'Diagnostics never include message content.';

  @override
  String get diagnosticsCounters => 'Since mesh was started';

  @override
  String get diagnosticsFramesIn => 'Frames received';

  @override
  String get diagnosticsFramesOut => 'Frames sent';

  @override
  String get diagnosticsBytesIn => 'Bytes received';

  @override
  String get diagnosticsBytesOut => 'Bytes sent';

  @override
  String get diagnosticsAccepted => 'Messages accepted';

  @override
  String get diagnosticsDuplicates => 'Duplicates rejected';

  @override
  String get diagnosticsRejected => 'Rejected';

  @override
  String get diagnosticsEvents => 'Network events';

  @override
  String get diagnosticsNoEvents => 'No events recorded.';

  @override
  String get diagnosticsDevice => 'Device';

  @override
  String get diagnosticsAndroid => 'Android API level';

  @override
  String get diagnosticsLastError => 'Last transport error';

  @override
  String get diagnosticsNone => 'None';

  @override
  String get diagnosticsCopy => 'Copy report';

  @override
  String get diagnosticsDatabase => 'Local database';

  @override
  String get diagnosticsInventory => 'Known message ids';

  @override
  String get aboutTitle => 'About and limitations';

  @override
  String aboutVersion(String version, int protocol) {
    return 'Version $version · protocol DMP v$protocol';
  }

  @override
  String get aboutWhat =>
      'DisasterMesh is open-source, experimental software for passing messages between nearby phones when ordinary networks are unavailable.';

  @override
  String get aboutLimitsTitle => 'Limitations';

  @override
  String get aboutLimit1 =>
      'It is not a rescue service and does not contact official emergency services.';

  @override
  String get aboutLimit2 =>
      'Delivery is never guaranteed. A message only moves when phones running the app come within radio range of each other.';

  @override
  String get aboutLimit3 =>
      'Range between two phones is short and depends on walls, weather and the phones themselves.';

  @override
  String get aboutLimit4 => 'Android and some phone makers may stop the app in the background.';

  @override
  String get aboutLimit5 => 'The current transport requires Google Play services.';

  @override
  String get aboutLimit6 =>
      'Communication between physical devices has not yet been verified by the project\'s acceptance tests.';

  @override
  String get aboutSecurityTitle => 'Security';

  @override
  String get aboutSecurity1 =>
      'Private messages are end-to-end encrypted. Relays can see sender, recipient, size and time, but not content.';

  @override
  String get aboutSecurity2 => 'Broadcasts, SOS alerts and safety statuses are signed but public.';

  @override
  String get aboutSecurity3 =>
      'There is no anonymity and no forward secrecy. The software has not had an independent security audit.';

  @override
  String get aboutSecurity4 =>
      'Anyone can create an identity, so an SOS can be fake. Treat unverified senders with care.';

  @override
  String get aboutSecurity5 =>
      'Messages on this phone are stored unencrypted in the app\'s private storage.';

  @override
  String get aboutLicense => 'License: Apache 2.0';

  @override
  String get notificationTitle => 'DisasterMesh is active';

  @override
  String notificationText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peers connected',
      one: '1 peer connected',
      zero: 'No peers connected',
    );
    return '$_temp0';
  }

  @override
  String get notificationStop => 'Stop';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutes(int count) {
    return '$count min';
  }

  @override
  String timeHours(int count) {
    return '$count h';
  }

  @override
  String timeDays(int count) {
    return '$count d';
  }

  @override
  String timeAgo(String duration) {
    return '$duration ago';
  }

  @override
  String get errorGeneric => 'Something went wrong. Nothing was sent.';
}
