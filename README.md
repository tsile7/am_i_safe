# AmISafe

A Flutter app for looking up and submitting community reports about
rideshare drivers (Uber/Bolt/etc.), searchable by first name, surname,
and/or number plate.

## Features
- **Search** a driver by name, surname, and/or plate number (any combination).
- **View** all reports tied to that driver, grouped by identity (surname + plate),
  with category, date, description, and platform.
- **Submit** a new report with a fixed set of categories (reckless driving,
  harassment, rude behavior, overcharging, unsafe vehicle, route deviation,
  suspected impairment, other), a factual description, and optional
  reporter contact.
- Data is persisted **locally on-device** using SQLite (`sqflite`).

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.x. Tested against the dependency versions pinned in
`pubspec.yaml`.

## Project structure

```
lib/
  main.dart                     # App entry + bottom nav shell
  theme.dart                    # Colors, ThemeData, category color mapping
  models/
    report.dart                 # Report + ReportCategory + DriverSummary
  services/
    database_service.dart       # SQLite CRUD + search + grouping
  screens/
    search_screen.dart          # Search form + results list
    driver_reports_screen.dart  # All reports for one driver
    add_report_screen.dart      # Submission form
```

## Important — read before deploying this beyond a personal prototype

This app, as built, stores everything **locally on one device**. It is a
working prototype/demo, not a production multi-user system. Before putting
something like this in front of real users publishing accusations about
real, named people, you should seriously consider:

1. **Legal exposure (defamation/privacy law).** Publishing unverified
   negative claims tied to a real person's name and vehicle plate can
   constitute defamation if false, and may implicate privacy/data
   protection law (e.g. POPIA in South Africa, GDPR in the EU) since
   plate numbers and names are personal data. Get legal advice before
   any public launch.
2. **Moderation.** You'll want a review/flagging pipeline, rate limiting
   per user, and a way for a driver to respond to or dispute a report —
   not just one-way accusations.
3. **Verification.** Consider requiring some proof of an actual trip
   (e.g. a trip ID/receipt) before a report can be filed, to cut down
   on fabricated or retaliatory reports.
4. **Backend, not local DB.** For multi-user, you'd need a real backend
   (auth, a shared database, abuse reporting, takedown process) rather
   than this on-device SQLite store — this prototype is single-device only.
5. **Official channels first.** In-app reports don't replace reporting
   safety incidents directly to Uber/Bolt support or the police, and the
   UI should make that clear to users.

None of this is a reason not to build the tool — rider-safety reporting
tools like this are common and useful — just don't skip these steps
before real people start relying on it.
