import 'package:flutter/material.dart';

import 'fr_translations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const supportedLocales = [
    Locale('en'),
    Locale('rw'),
    Locale('fr'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isKinyarwanda => locale.languageCode == 'rw';
  bool get isFrench => locale.languageCode == 'fr';

  String _t(String en, String rw) {
    if (isKinyarwanda) return rw;
    if (isFrench) return frenchTranslations[en] ?? en;
    return en;
  }

  String get appName => _t('JobLink', 'JobLink');
  String get tagline =>
      _t('Daily work, nearby', 'Akazi k\'umunsi, hafi yawe');
  String get login => _t('Login', 'Injira');
  String get register => _t('Register', 'Iyandikishe');
  String get email => _t('Email', 'Imeyili');
  String get password => _t('Password', 'Ijambo ry\'ibanga');
  String get confirmPassword => _t('Confirm password', 'Emeza ijambo ry\'ibanga');
  String get fullName => _t('Full name', 'Amazina yuzuye');
  String get phone => _t('Phone number', 'Telefoni');
  String get iAmClient => _t('I need help (Client)', 'Nkeneye ubufasha (Umukiriya)');
  String get iAmWorker =>
      _t('I offer services (Worker)', 'Natanga serivisi (Umukozi)');
  String get noAccount => _t('No account?', 'Nta konti ufite?');
  String get haveAccount => _t('Already have an account?', 'Usanzwe ufite konti?');
  String get verifyEmail => _t('Verify your email', 'Emeza imeyili yawe');
  String get verifyEmailHint => _t(
        'Enter the 6-digit code sent to your email',
        'Andika kode y\'imibare 6 yoherejwe kuri imeyili yawe',
      );
  String get verify => _t('Verify', 'Emeza');
  String get resendCode => _t('Resend code', 'Ongera wohereze kode');
  String get checkInbox => _t(
        'Check your email inbox for the 6-digit code',
        'Reba imeyili yawe urebe kode y\'imibare 6',
      );
  String get codeSent => _t(
        'New code sent! Check your email.',
        'Kode nshya yoherejwe! Reba imeyili yawe.',
      );
  String get devCodeHint => _t(
        'Development mode — use this code (email not configured yet):',
        'Uburyo bwo gutegura — koresha iyi kode (imeyili ntirashyirwaho):',
      );
  String get verifySuccess => _t(
        'Email verified! You can now log in.',
        'Imeyili yemejwe! Ubu ushobora kwinjira.',
      );
  String get useDifferentAccount => _t(
        'Use a different account',
        'Koresha indi konti',
      );
  String get home => _t('Home', 'Ahabanza');
  String get myJobs => _t('My Jobs', 'Akazi kanjye');
  String get profile => _t('Profile', 'Umwirondoro');
  String get settings => _t('Settings', 'Igenamiterere');
  String get sector => _t('Sector', 'Umurenge');
  String get editProfile => _t('Edit profile', 'Hindura umwirondoro');
  String get updateYourDetails => _t('Update your name, phone & location', 'Hindura amazina, telefoni n\'aho uri');
  String get viewAlerts => _t('Job updates and alerts', 'Amakuru y\'akazi n\'amatangazo');
  String get workerProfileHint => _t('Skill, rates & availability', 'Ubuhanga, ibiciro n\' kuboneka');
  String get account => _t('Account', 'Konti');
  String get preferences => _t('Preferences', 'Ibyifuzo');
  String get support => _t('Support', 'Ubufasha');
  String get helpCenter => _t('Help center', 'Ikigo cy\'ubufasha');
  String get helpCenterHint => _t('How to use JobLink', 'Uko ukoresha JobLink');
  String get helpCenterBody => _t(
        'Need help? Email support@joblink.rw or call +250 788 000 000. '
        'Clients post jobs; workers apply and get paid daily.',
        'Ukeneye ubufasha? Ohereza imeyili kuri support@joblink.rw cyangwa hamagara +250 788 000 000. '
        'Abakiriya batanga akazi; abakozi basaba kandi bakishyurwa ku munsi.',
      );
  String get aboutApp => _t('About JobLink', 'Ibyerekeye JobLink');
  String get aboutAppHint => _t('Version 1.0.0', 'Verisiyo 1.0.0');
  String get aboutAppBody => _t(
        'JobLink Rwanda connects clients with trusted daily workers nearby — '
        'drivers, electricians, plumbers, cleaners and more.',
        'JobLink Rwanda ihuza abakiriya n\'abakozi b\'umunsi b\'icyizere bari hafi — '
        'abashoferi, abanyabugeni, abapima amazi, abasukura n\'abandi.',
      );
  String get profileUpdated => _t('Profile updated', 'Umwirondoro wavuguruye');
  String get jobPosted => _t('Job posted successfully!', 'Akazi katanzwe neza!');
  String get selectCategory => _t('Please select a category', 'Hitamo icyiciro');
  String get noCategories => _t(
        'No categories found. Run: python manage.py seed_categories',
        'Nta byiciro bibonetse. Kora: python manage.py seed_categories',
      );
  String get clientsOnlyPost => _t(
        'Only client accounts can post jobs. Register or log in as a client.',
        'Abakiriya gusa ni bo batanga akazi. Iyandikishe cyangwa winjire nk\'umukiriya.',
      );
  String get noJobsPosted => _t(
        'You have not posted any jobs yet',
        'Ntabwo watanze akazi',
      );
  String get findWorkers => _t('Find workers nearby', 'Shaka abakozi hafi yawe');
  String get categories => _t('Categories', 'Ibyiciro');
  String get nearbyWorkers => _t('Nearby workers', 'Abakozi bari hafi');
  String get noWorkersFound => _t(
        'No workers found in this area. Try another category.',
        'Nta bakozi babonetse muri aka gace. Gerageza ikindi cyiciro.',
      );
  String get kmAway => _t('km away', 'km hafi');
  String get available => _t('Available', 'Aboneka');
  String get unavailable => _t('Unavailable', 'Ntiboneka');
  String get verified => _t('Verified', 'Byemejwe');
  String get pendingVerification => _t('Pending verification', 'Bitegereje kwemezwa');
  String get dailyRate => _t('Daily rate', 'Igiciro cy\'umunsi');
  String get rating => _t('Rating', 'Amanota');
  String get jobsDone => _t('Jobs done', 'Akazi gukorwa');
  String get postJob => _t('Post a job', 'Tanga akazi');
  String get browseJobs => _t('Browse jobs', 'Reba akazi');
  String get jobTitle => _t('Job title', 'Umutwe w\'akazi');
  String get description => _t('Description', 'Ibisobanuro');
  String get budget => _t('Budget (RWF)', 'Ingengo y\'imari (RWF)');
  String get district => _t('District', 'Akarere');
  String get paymentMethod => _t('Payment method', 'Uburyo bwo kwishyura');
  String get cash => _t('Cash', 'Amafaranga');
  String get momo => _t('Mobile Money', 'Mobile Money');
  String get emergency => _t('Emergency job', 'Akazi k\'ihutirwa');
  String get submit => _t('Submit', 'Ohereza');
  String get logout => _t('Logout', 'Sohoka');
  String get language => _t('Language', 'Ururimi');
  String get english => _t('English', 'Icyongereza');
  String get kinyarwanda => _t('Kinyarwanda', 'Ikinyarwanda');
  String get french => _t('French', 'Igifaransa');
  String get forgotPassword => _t('Forgot password?', 'Wibagiwe ijambo ry\'ibanga?');
  String get resetPassword => _t('Reset password', 'Hindura ijambo ry\'ibanga');
  String get sendResetCode => _t('Send reset code', 'Ohereza kode yo guhindura');
  String get newPassword => _t('New password', 'Ijambo ry\'ibanga rishya');
  String get passwordResetSent => _t(
        'Password reset sent',
        'Kode yo guhindura yoherejwe',
      );
  String get passwordResetSuccess => _t(
        'Password reset success',
        'Ijambo ry\'ibanga rihinduwe! Ubu ushobora kwinjira.',
      );
  String get workCompletionProof => _t('Work completion proof', 'Icyemezo cy\'akazi');
  String get verifyId => _t('Verify ID', 'Emeza indangamuntu');
  String get uploadIdPhoto => _t('Upload ID photo', 'Shyiraho ifoto y\'indangamuntu');
  String get uploadSelfie => _t('Upload selfie', 'Shyiraho ifoto yawe n\'indangamuntu');
  String get idNumber => _t('ID number', 'Nomero y\'indangamuntu');
  String get verificationSubmitted => _t(
        'Verification submitted',
        'Ibyemezo byoherejwe — bizarebwa mu masaha 24',
      );
  String get users => _t('Users', 'Abakoresha');
  String get banUser => _t('Ban user', 'Funga konti');
  String get activateUser => _t('Activate user', 'Fungura konti');
  String get searchUsers => _t('Search users...', 'Shakisha abakoresha...');
  String get disputeEvidence => _t('Dispute evidence', 'Icyemezo cy\'impaka');
  String get addEvidencePhoto => _t('Add evidence photo', 'Ongeraho ifoto y\'icyemezo');
  String get ok => _t('OK', 'OK');
  String get welcomeClient => _t(
        'What do you need help with today?',
        'Ukeneye ubufasha ku ki uyu munsi?',
      );
  String get welcomeWorker => _t(
        'Find daily jobs near you',
        'Shaka akazi k\'umunsi hafi yawe',
      );
  String get setSkill => _t('Set your skill', 'Shyiraho ubuhanga bwawe');
  String get skillCategory => _t('Skill category', 'Icyiciro cy\'ubuhanga');
  String get bio => _t('Bio', 'Ibisobanuro byawe');
  String get save => _t('Save', 'Bika');
  String get apply => _t('Apply', 'Saba akazi');
  String get applications => _t('Applications', 'Abasabye');
  String get myApplications => _t('My applications', 'Gusaba kwange');
  String get status => _t('Status', 'Imiterere');
  String get notifications => _t('Notifications', 'Amakuru');
  String get chat => _t('Chat', 'Ubutumwa');
  String get explore => _t('Explore', 'Shakisha');
  String get jobs => _t('Jobs', 'Akazi');
  String get searchJobs => _t('Search jobs...', 'Shakisha akazi...');
  String get quickActions => _t('Quick actions', 'Ibikorwa vuba');
  String get manageYourJobs => _t(
        'View and manage posted jobs',
        'Reba kandi ucunge akazi watanze',
      );
  String get messageWorkers => _t(
        'Talk to workers you contacted',
        'Vugana n\'abakozi wabajyanyeho',
      );
  String get popularServices => _t('Popular services', 'Serivisi zizwi');
  String get tapToBrowse => _t('Tap to browse workers', 'Kanda urebe abakozi');
  String get seeAll => _t('See all', 'Reba byose');
  String get browse => _t('Browse', 'Reba');
  String get all => _t('All', 'Byose');
  String get openJobs => _t('Open jobs', 'Akazi gafunguye');
  String get trackApplications => _t(
        'Track jobs you applied for',
        'Kurikirana akazi wasabye',
      );
  String get messageClients => _t(
        'Talk to clients who contacted you',
        'Vugana n\'abakiriya bakuvugishije',
      );
  String get recentJobs => _t('Recent jobs', 'Akazi ka vuba');
  String get searchServices => _t('Search services...', 'Shakisha serivisi...');
  String get allServices => _t('All services', 'Serivisi zose');
  String get browseCategory => _t(
        'Browse workers in this category',
        'Reba abakozi bari muri iki cyiciro',
      );
  String get noResults => _t(
        'No services match your search',
        'Nta serivisi ihura n\'ibyo ushakisha',
      );
  String get noConversations => _t(
        'No conversations yet. Message a worker from their profile.',
        'Nta butumwa buhari. Ohereza ubutumwa ku mukozi uhereye ku mwirondoro we.',
      );
  String get noMessagesYet => _t('No messages yet', 'Nta butumwa buhari');
  String get typeMessage => _t('Type a message...', 'Andika ubutumwa...');
  String get noNotifications => _t(
        'No notifications yet',
        'Nta makuru ariho',
      );
  String get markAllRead => _t('Mark all read', 'Byose bisomwe');
  String get loading => _t('Loading...', 'Birimo gupakira...');
  String get errorGeneric => _t('Something went wrong', 'Hari ikintu kitagenze neza');
  String get locationPermission => _t(
        'Location permission is needed to find nearby workers',
        'Uburenganzira bwo kumenya aho uri bukenewe kugira ngo ubone abakozi hafi',
      );
  String get enableLocation => _t('Enable location', 'Emera gukoresha aho uri');
  String get yourLocation => _t('Your location', 'Aho uri');
  String get useMyLocation => _t('Use my location', 'Koresha aho ndi');
  String get confirmLocation => _t('Confirm location', 'Emeza aho uri');
  String get dragMapToAdjust => _t(
        'Drag the map to adjust your pin',
        'Kurura ikarita urebe aho uri',
      );
  String get openFullMap => _t('Full map', 'Ikarita yose');
  String get jobLocation => _t('Job location', 'Aho akazi gakorwa');
  String get locationSaved => _t('Location saved', 'Aho uri habitswe');
  String get setLocation => _t('Set location', 'Shyiraho aho uri');
  String get completeProfile => _t(
        'Complete your worker profile to get jobs',
        'Uzuza umwirondoro wawe kugira ngo ubone akazi',
      );
  String get getVerified => _t('Get verified', 'Emeza konti yawe');
  String get reviews => _t('reviews', 'ibitekerezo');
  String get perDay => _t('/day', '/umunsi');
  String get hire => _t('Contact', 'Vugana');
  String get skip => _t('Skip', 'Simbuka');
  String get next => _t('Next', 'Ibikurikira');
  String get getStarted => _t('Get Started', 'Tangira');
  String get onboardingTitle1 =>
      _t('Find workers near you', 'Shaka abakozi hafi yawe');
  String get onboardingBody1 => _t(
        'Drivers, electricians, plumbers, cleaners and more — see who is available in your area.',
        'Abashoferi, abanyabugeni, abapima amazi, abasukura n\'abandi — reba aboneka mu karere kawe.',
      );
  String get onboardingTitle2 =>
      _t('Daily jobs, daily pay', 'Akazi k\'umunsi, umushahara w\'umunsi');
  String get onboardingBody2 => _t(
        'Post a job as a client or browse work as a worker. Cash or Mobile Money.',
        'Tanga akazi nk\'umukiriya cyangwa ushake akazi nk\'umukozi. Amafaranga cyangwa Mobile Money.',
      );
  String get onboardingTitle3 =>
      _t('Trusted & verified', 'Byizewe kandi byemejwe');
  String get onboardingBody3 => _t(
        'Verified workers, ratings, and reviews help you hire with confidence.',
        'Abakozi bemewe, amanota n\'ibitekerezo bifasha guha akazi n\'icyizere.',
      );
  String get posted => _t('Posted', 'Byatanzwe');
  String get accepted => _t('Accepted', 'Byemewe');
  String get inProgress => _t('In progress', 'Birakorwa');
  String get completed => _t('Completed', 'Byarangiye');
  String get cancelled => _t('Cancelled', 'Byahagaritswe');
  String get accept => _t('Accept', 'Emera');
  String get reject => _t('Reject', 'Wanga');
  String get startJob => _t('Start job', 'Tangira akazi');
  String get markComplete => _t('Mark complete', 'Menya ko byarangiye');
  String get rateWorker => _t('Rate worker', 'Tanga amanota');
  String get rateEmployer => _t('Rate employer', 'Tanga amanota ku mukiriya');
  String get newJobNearby => _t('New job near you', 'Akazi gashya hafi yawe');
  String get hiredWorker => _t('Hired worker', 'Umukozi wahawe akazi');
  String get manageApplications => _t(
        'Review and hire applicants',
        'Reba abasabye kandi ubahe akazi',
      );
  String get noApplicationsYet => _t(
        'No applications yet',
        'Nta gusaba kwari guhari',
      );
  String get cancelJob => _t('Cancel job', 'Hagarika akazi');
  String get cancel => _t('Cancel', 'Hagarika');
  String get reviewComment => _t('Comment (optional)', 'Igitekerezo (ntibisabwa)');
  String get reviewCommentHint => _t(
        'How was the work?',
        'Akazi kagenze gute?',
      );
  String get reviewSubmitted => _t(
        'Thank you for your review!',
        'Urakoze ku bitekerezo byawe!',
      );
  String get applicationSent => _t(
        'Application sent successfully',
        'Gusaba byoherejwe neza',
      );
  String get applicationPending => _t(
        'Application pending — waiting for client review',
        'Gusaba kwawe gutegereje — umukiriya aracyareba',
      );
  String get applicationRejected => _t(
        'Application was not selected',
        'Gusaba kwawe nticyemewe',
      );
  String get youGotHired => _t(
        'You got hired for this job!',
        'Wahawe iri akazi!',
      );
  String get coverNote => _t('Message to client', 'Ubutumwa ku mukiriya');
  String get coverNoteHint => _t(
        'Why are you a good fit for this job?',
        'Ni ukubera iki ujyanye n\'iri akazi?',
      );
  String get proposedRateOptional => _t(
        'Your rate (RWF, optional)',
        'Igiciro cyawe (RWF, ntibisabwa)',
      );
  String get applicationStatus => _t('Application status', 'Imiterere y\'ubusabe');
  String get contact => _t('Contact', 'Vugana');
  String get messageWorker => _t('Message worker', 'Ohereza ubutumwa ku mukozi');
  String get hireViaJobHint => _t(
        'To hire this worker, post a job and accept their application.',
        'Kugira ngo umuhe akazi, tangaza akazi hanyuma wemere gusaba kwabo.',
      );
  String get workStartDate => _t('Work start date', 'Itariki akazi gitangiriraho');
  String get workEndDate => _t('Work end date', 'Itariki akazi girangiriraho');
  String get selectDate => _t('Select date', 'Hitamo itariki');
  String get endDateBeforeStart => _t(
        'End date must be after start date',
        'Itariki yo kurangiza igomba kuba nyuma y\'iyo yo gutangira',
      );
  String get jobTimeline => _t('Job timeline', 'Inkuru y\'akazi');
  String get noTimelineYet => _t('No activity yet', 'Nta bikorwa biriho');
  String get paymentHeld => _t('Payment in escrow', 'Amafaranga arindwi');
  String get paymentReleased => _t('Payment released', 'Amafaranga yoherejwe');
  String get paymentDisputed => _t('Payment disputed', 'Amafaranga arimo impaka');
  String get paymentUnpaid => _t('Unpaid', 'Ntacyishyuwe');
  String get releasePayment => _t('Release payment to worker', 'Ohereza amafaranga ku mukozi');
  String get paymentReleasedSuccess => _t('Payment released successfully', 'Amafaranga yoherejwe neza');
  String get openDispute => _t('Open dispute', 'Fungura impaka');
  String get disputesCenter => _t('Disputes & reports', 'Impaka n\'amatangazo');
  String get disputes => _t('Disputes', 'Impaka');
  String get disputesCenterHint => _t(
        'Track disputes and safety reports',
        'Kurikirana impaka n\'amatangazo y\'umutekano',
      );
  String get noDisputesYet => _t('No disputes yet', 'Nta mpaka ziriho');
  String get disputeReason => _t('Reason', 'Impamvu');
  String get disputeDetails => _t('Details', 'Ibisobanuro');
  String get disputeDetailsHint => _t(
        'Describe what happened...',
        'Sobanura ibyabaye...',
      );
  String get disputeSubmitted => _t(
        'Dispute submitted. Our team will review it.',
        'Impaka yoherejwe. Itsinda ryacu rizayisuzuma.',
      );
  String get reportedUser => _t('Reported user', 'Uwarebwe');
  String get reportFraud => _t('Fraud', 'Uburiganya');
  String get reportNoShow => _t('No show', 'Ntiyaje');
  String get reportBadBehavior => _t('Bad behavior', 'Imyitwarire mibi');
  String get reportPoorWork => _t('Poor work quality', 'Akazi kabi');
  String get reportFakeProfile => _t('Fake profile', 'Umwirondoro w\'ibinyoma');
  String get reportOther => _t('Other', 'Ibindi');
  String get submitCompletionProof => _t('Submit work proof', 'Ohereza icyemezo cy\'akazi');
  String get completionNote => _t('What did you complete?', 'Warangije iki?');
  String get completionProofSent => _t('Work proof submitted', 'Icyemezo cyoherejwe');
  String get escrowInfo => _t(
        'Payment is held safely until you release it after the job is done.',
        'Amafaranga arindwa neza kugeza ubihereye umukozi akazi rarangiye.',
      );
  String get adminDashboard => _t('Admin dashboard', 'Ikibaho cy\'ubuyobozi');
  String get adminDashboardHint => _t(
        'Manage disputes and verifications',
        'Genzura impaka n\'ibyemezo',
      );
  String get overview => _t('Overview', 'Incamake');
  String get verifications => _t('Verifications', 'Ibyemezo');
  String get platformOverview => _t('Platform overview', 'Incamake y\'urubuga');
  String get needsAttention => _t('Needs attention', 'Bikeneye ubwitonzi');
  String get totalUsers => _t('Total users', 'Abakoresha bose');
  String get workers => _t('Workers', 'Abakozi');
  String get clients => _t('Clients', 'Abakiriya');
  String get client => _t('Client', 'Umukiriya');
  String get activeJobs => _t('Active jobs', 'Akazi gakora');
  String get pendingDisputes => _t('pending disputes', 'impaka zitegereje');
  String get pendingVerifications => _t(
        'pending verifications',
        'ibyemezo bitegereje',
      );
  String get noPendingDisputes => _t(
        'No pending disputes',
        'Nta mpaka zitegereje',
      );
  String get noPendingVerifications => _t(
        'No pending verifications',
        'Nta byemezo bitegereje',
      );
  String get resolveDispute => _t('Resolve dispute', 'Gusoza impaka');
  String get dismissDispute => _t('Dismiss dispute', 'Kuraguza impaka');
  String get resolve => _t('Resolve', 'Soza');
  String get dismiss => _t('Dismiss', 'Kuraguza');
  String get confirm => _t('Confirm', 'Emeza');
  String get adminNote => _t('Admin note', 'Inyandiko y\'ubuyobozi');
  String get adminNoteHint => _t(
        'Explain your decision...',
        'Sobanura icyemezo cyawe...',
      );
  String get paymentDecision => _t('Payment decision', 'Icyemezo ku mishahara');
  String get noPaymentChange => _t('No payment change', 'Nta mpinduka ku mfashanyo');
  String get releaseToWorker => _t('Release to worker', 'Ohereza ku mukozi');
  String get refundClient => _t('Refund client', 'Garura umukiriya');
  String get disputeUpdated => _t('Dispute updated', 'Impaka ivuguruye');
  String get approveVerification => _t('Approve verification', 'Emeza kwemezwa');
  String get rejectVerification => _t('Reject verification', 'Wanga kwemezwa');
  String get approve => _t('Approve', 'Emeza');
  String get verificationUpdated => _t('Verification updated', 'Ibyemezo byavuguruye');
  String get verificationPending => _t('Verification pending', 'Ibyemezo birategereje');
  String get reporter => _t('Reporter', 'Uwarebye');
  String get profilePhotoHint => _t(
        'Required — helps clients and workers recognize you',
        'Bisabwa — bifasha abakiriya n\'abakozi kukumenya',
      );
  String get profilePhotoRequiredTitle => _t(
        'Add your profile photo',
        'Shyiraho ifoto y\'umwirondoro',
      );
  String get profilePhotoRequiredBody => _t(
        'A clear photo of your face is required to use JobLink.',
        'Ifoto y\'isura yawe irakenewe kugira ngo ukoreshe JobLink.',
      );
  String get profilePhotoRequiredError => _t(
        'Please upload a profile photo to continue',
        'Nyamuneka shyiraho ifoto y\'umwirondoro kugira ngo ukomeze',
      );
  String get photoUploaded => _t('Profile photo updated', 'Ifoto y\'umwirondoro ivuguruye');
  String get addPhotoOptional => _t('Add photo (optional)', 'Ongeraho ifoto (ntibisabwa)');
  String get photoSelected => _t('Photo selected', 'Ifoto yatoranijwe');
  String get completionPhotoOptional => _t(
        'Photo is optional — add one if it helps show the finished work.',
        'Ifoto ntibisabwa — shyiraho niba ifasha kwerekana akazi warangije.',
      );
  String get completionNoteHint => _t(
        'Describe what you finished (optional if you add a photo)',
        'Sobanura ibyo warangije (ntibisabwa niba ushyizeho ifoto)',
      );
  String get completionProofRequired => _t(
        'Add a short note or an optional photo',
        'Andika inyandiko igufi cyangwa ongeraho ifoto',
      );
  String get filters => _t('Filters', 'Amashyushyo');
  String get clearFilters => _t('Clear', 'Siba');
  String get applyFilters => _t('Apply', 'Shyira mu bikorwa');
  String get minBudget => _t('Min budget (RWF)', 'Ingengo nkeya (RWF)');
  String get maxBudget => _t('Max budget (RWF)', 'Ingengo nini (RWF)');
  String get emergencyOnly => _t('Emergency jobs only', 'Akazi gato gusa');
  String get allCategories => _t('All categories', 'Ibyiciro byose');
  String get category => _t('Category', 'Icyiciro');
  String get minRating => _t('Minimum rating', 'Amanota ntarengwa');
  String get verifiedOnly => _t('Verified workers only', 'Abakozi bemewe gusa');
  String get noReviewsYet => _t('No reviews yet', 'Nta gitekerezo birahari');
  String get myReviews => _t('My reviews', 'Ibitekerezo byanjye');
  String get reviewsReceived => _t('Received', 'Byakiriwe');
  String get reviewsGiven => _t('Given', 'Byatanzwe');
  String get portfolio => _t('Portfolio', 'Imirimo yakoze');
  String get addPortfolioPhoto => _t('Add work photo', 'Ongeraho ifoto y\'akazi');
  String get phoneVerification => _t('Verify phone', 'Emeza telefoni');
  String get verifyPhone => _t('Verify code', 'Emeza kode');
  String get smsSentCheckPhone => _t(
        'Code sent! Check your SMS messages.',
        'Kode yoherejwe! Reba ubutumwa bwa SMS.',
      );
  String get devOtpHint => _t(
        'SMS not configured — use this code (dev mode):',
        'SMS ntirashyirwaho — koresha iyi kode (dev):',
      );
  String get emailSentCheckInbox => _t(
        'Verification email sent! Check your inbox (and spam folder).',
        'Imeri yoherejwe! Reba inbox (n\' spam).',
      );
  String get verifyPhoneHint => _t(
        'We send a 6-digit code to your phone number.',
        'Twohereza kode y\'imibare 6 kuri telefoni yawe.',
      );
  String get enterOtp => _t('Enter verification code', 'Andika kode y\'igenzura');
  String get resendOtp => _t('Resend code', 'Ongera wohereze kode');
  String get phoneVerified => _t('Phone verified', 'Telefoni yemejwe');
  String get employerRating => _t('Employer rating', 'Amanota y\'umukiriya');
  String get recentReviews => _t('Recent reviews', 'Ibitekerezo biheruka');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'rw', 'fr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
