### Text TX68
- Key: aboutTitle
- Text: "About"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist."
- Shown: About: the title in the bar of the About tab of a list, opened by a touch on the row of the list among the checklists of the application on the home screen (decision D86 (c)).
- Arnaud:

### Text TX69
- Key: aboutLoading
- Text: "Opening the list…"
  - Origin: PROPOSED
- Shown: About: under a spinner on the About tab of a list while it is first read.
- Arnaud:

### Text TX70
- Key: aboutReadFailed
- Text: "This list could not be read."
  - Origin: PROPOSED
- Shown: About: on the About tab of a list when the data opened but the list could not be read, with the button commonTryAgain.
- Arnaud:

### Text TX71
- Key: aboutGone
- Text: "This list is no longer in the application."
  - Origin: PROPOSED
- Shown: About: on the About tab of a list that the installed application no longer ships; nothing else is shown and nothing can be tried again (decision D48 (d)).
- Arnaud:

### Text TX72
- Key: aboutVersion
- Text: "Version {version}"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist."
- Shown: About: on the About tab of a list, under its kind and the draft notice when it is shown; the only screen that shows the version of a list.
- Placeholder {version}: our own version of the list, the whole number of the key version of the list in its file, written as plain digits
- Arnaud:

### Text TX73
- Key: aboutMadeFromHeader
- Text: "Made from these documents"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, the heading under its version, above the documents that the list was made from.
- Arnaud:

### Text TX74
- Key: aboutRevision
- Text: "Revision: {revision}"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of each document that the list was made from, when its file gives a revision; the screen reader reads it with the name.
- Placeholder {revision}: the revision of the document, as the file of the list gives it
- Arnaud:

### Text TX75
- Key: aboutNoRevision
- Text: "This document prints no revision."
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of a document that the list was made from, when its file says that the document prints no revision.
- Arnaud:

### Text TX76
- Key: aboutRevisionNotDecided
- Text: "Revision not decided yet"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of a document that the list was made from, when its content sheet leaves the revision undecided.
- Arnaud:

### Text TX77
- Key: aboutDocumentNotDecided
- Text: "Document not decided yet"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, in place of the name of a document that the list was made from, when its content sheet leaves that name undecided.
- Arnaud:

### Text TX78
- Key: aboutNoDocument
- Text: "This list names no document it was made from."
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under aboutMadeFromHeader, when the file of the list names no document that it was made from.
- Arnaud:

### Text TX79
- Key: aboutOpenHint
- Text: "Show its version and the documents it was made from"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist. That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: not on the About tab itself: on the home screen, not drawn, what the screen reader says that a touch on the row of a list among the checklists of the application does (it opens the About tab of the list).
- Arnaud:

### Text TX80
- Key: aboutApplicationTitle
- Text: "About"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL U11
- Shown: About: the title in the bar of the About screen of the application, opened from the last row of the settings (settingsAboutLink); not the About tab of a list.
- Arnaud:

### Text TX81
- Key: aboutApplicationVersion
- Text: "Application version {version}"
  - Origin: PROPOSED
- Shown: About: on the About screen of the application, under its name (applicationName); the line is left out when the build gives no version name.
- Placeholder {version}: the version name of the package, as the build of the application gives it, written as it is
- Arnaud:

### Text TX82
- Key: aboutApplicationLicence
- Text: "Licensed under the Apache License, Version 2.0"
  - Origin: PROPOSED
  - Origin: REQ "Apache 2.0. The copyright owner is Arnaud Dupuis."
  - Origin: ANSWER GENERAL U11
- Shown: About: on the About screen of the application, under the copyright notice (one constant line, not a text of lib/l10n), above the text of the disclaimer (disclaimerText).
- Arnaud:
