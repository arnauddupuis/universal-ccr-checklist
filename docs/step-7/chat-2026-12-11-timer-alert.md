# The chat of 2026-12-10 and 2026-12-11 on the alert at the end of a timer

Arnaud is on his dive trip and tests the trip build on his phone (a Pixel 8a, Android 16). On 2026-12-10 a device run found that Android 16 silenced the end of a timer when another notification of the application was in the shade (decisions D102 (c) to D112 of [decisions.md](decisions.md)). This file keeps what he wrote in the chat about it, whole, because a chat answer exists in no other file.

## What he was asked

On 2026-12-10 at 13:48 and again at 15:44 (the clock of this machine, US Pacific time), with the packages `…-ffbd3da.apk` and `…-6c70fbd.apk`, the main session asked him one thing, because the cloud device has no sound: on his phone, with the notification of the first timed step LEFT in the shade, does the end of the next timed step sound and vibrate; and had he met a silent end before.

## His messages

2026-12-10, about 07:20:

```
can you give me the location of the latest build please?
```

2026-12-10, about 07:45:

```
the application has an icon, did you created it?
```

2026-12-11, about 01:20:

```
what is the current status of the project?
```

2026-12-11, about 01:35:

```
push to github
```

2026-12-11, about 04:30:

```
what is the latest build's path?
```

2026-12-11, about 04:43:

```
the timer for negative check (the 60 secondes one) and positive check (3 min one) each send a notification.
```

2026-12-11, about 05:24 (his answer to the two questions asked at 04:45: "When the positive check ended, did the phone make its sound and vibrate, with the notification of the negative check still in the shade?" and "Which build was it: `6c70fbd` or `e231f67`?"):

```
1. The notification ring and vibrate the phone depending on the setting (sound in an emulator, vibration on my phone)
2. it was e231f67
```

## What his message of 04:43 says, and what it does not

- It says: on his phone the timer of the negative check (60 seconds) and the timer of the positive check (3 minutes) each sent a notification.
- It does not say: whether the notification of the positive check SOUNDED and VIBRATED (in the fault, the notification is posted and shown, and only its sound and vibration are missing: [k14-device-probe.md](k14-device-probe.md)); whether the notification of the negative check was still in the shade when the positive check ended; which package was on his phone (at 04:30 he was given the paths of `…-e231f67.apk`, versionCode 1041, and of `…-6c70fbd.apk`); whether he had met a silent end before.
- It may also be a remark and not an answer (that he does not want one notification per timer): he did not say so. The main session read it as an answer and said so to him, so that he can correct it.

## What his answer of 05:24 says, and what it does not

- It says: with the package `e231f67` (versionCode 1041), the notification at the end of a timer rings and vibrates the phone, as the setting of the device has it: he heard the sound in an emulator and felt the vibration on his phone.
- It answers the question as it was asked (the end of the positive check, the notification of the negative check still in the shade); it does not repeat that condition in his own words.
- It does not say whether he had met a silent end before with an older package: whether his Pixel 8a had the fault is not known, and is not asked again.

## What was done with it

- Nothing was changed in the application.
- He was asked, in two short lines, the two things that the message leaves open: whether the second one made its sound and vibration, and which package he installed (decision D113).
- After his answer of 05:24 (decision D114): the alert at the end of a timer is recorded as heard in an emulator and felt on his phone with `e231f67`; that package is the one on his phone, so the older packages on this disk were deleted and it was moved to `build/trip/`.
