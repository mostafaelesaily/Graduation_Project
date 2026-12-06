# MedLink - Patient (User) Features

What a patient can do today, on the website and the mobile app. If something is "coming later", say so; never describe it as working.

## 1. Account
- **Create account**: on Create Account choose *Patient*, then full name, email, phone number and password, or **Continue with Google**.
- **Confirm email**: a confirmation link is sent to the email. Log in works only after the email is confirmed (Google accounts are confirmed automatically).
- **Log in**: email and password, or Google. The session stays active with a refresh token.
- **My Profile** (web: avatar icon at the top; mobile: Profile tab): full name, email, phone number, preferred language; *Edit Profile* to change them; *Log out*.
- Forgot password: the link is on the login page, but the reset page is coming later. Contact support from the Help Center for now.

## 2. Home page
- Greeting with your name and your location (allow location or press *Enable location*).
- One **search bar** with a **mic button** (speak instead of typing) and an **AI switch**:
  - AI off: normal search by a word.
  - AI on: describe what you feel or need; it opens the AI answer.
- **Our Services** shortcuts: Doctors, Hospitals, Clinics, Laboratories, Radiology, Nearby.
- **Recommended for you**: providers suggested from your own medical records. If you have no records yet it shows "No recommendations available yet".
- Mobile bottom tabs: **Home, Search, Appts, Records, Profile** (Search and Records show "coming soon" for now).

## 3. Search
- Type a word (specialty, service or provider name, Arabic or English), choose the city (**Cairo, Giza or Alexandria** on the website), press Search.
- Results: **MedLink partners** (Verified Partner, with address, phone and *View full profile*) and **outside places from Google Maps** (with *Get Directions*; they are not registered on MedLink and cannot be booked here).

## 4. AI Search
- Turn the AI switch on and write (or say) your need in your own words, for example "ركبتي بتوجعني وعايز دكتور قريب من مدينة نصر" or "blood test near me on Friday".
- MedLink understands the specialty, the type (clinic, hospital, lab), the area, the day and time, and the urgency, then searches only verified MedLink providers (plus outside places marked as not on MedLink).
- Non-medical requests (football, restaurants, pharmacies) are politely refused. Emergencies show the 123 warning first, then the nearest hospitals.

## 5. AI Health Assistant
- Web: the round assistant button at the bottom right of patient pages, or the AI Health Assistant page. Mobile: the AI Navigator card on Home.
- Ask health questions or how to use MedLink. It suggests the suitable specialty and urgency and one button to the next step. It never diagnoses or names medicines.
- Speak instead of typing with the mic: the app turns your voice into text and sends the text.

## 6. Provider profile
- Opens from a search result (*View full profile*): services, locations on the map, patient reviews, member since and number of bookings.

## 7. Booking (mobile app)
- From the provider profile press Book, choose the day and a free time (only times inside the provider's working hours are offered), add optional notes for the provider, then *Confirm & Schedule Appointment*.
- The request is **Pending** until the provider approves it. Details: booking-workflow.md.
- Booking from the website is coming later.

## 8. My Appointments (mobile Appts tab)
- Tabs: **Upcoming, Past Visits, Cancelled**.
- Cancel a booking, edit the notes, add the appointment to your calendar, open the location on the map.

## Coming later (not available now)
Medical records screen, notifications page, writing reviews, rescheduling, booking on the website, forgot password page.

## Never available
Online payment, medical insurance, video consultation, ordering medicines.
