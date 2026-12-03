# MedLink - Application Overview

## What MedLink is
MedLink is a healthcare discovery and appointment platform for Egypt, on a **website** and a **mobile app** (Android and iOS). Patients find verified clinics, hospitals and laboratories, book an in-person visit, and get AI guidance to the right specialty.

- Graduation project of Team 58, El Shorouk Academy, academic year 2026/2027, supervised by Dr. Hany Maher.
- Interface language: English (some screens also have Arabic text). The AI understands Egyptian street Arabic, Franco-Arabic, standard Arabic and English.
- Currency: Egyptian Pound (EGP). Phone numbers: Egyptian (+20). Ambulance: 123.

## What MedLink offers now
| Feature | Where | Short description |
|---|---|---|
| Search | Web: Search page. Mobile: Home search bar | Type a word (for example "Cardiology", "عظام", "Al-Noor Lab"), choose the city, see verified MedLink providers and outside places from Google Maps. |
| AI Search | Home search bar with the **AI** switch on | Describe your need in your own words; MedLink understands the specialty, area and day/time and shows matching verified providers. |
| AI Health Assistant | Web: floating assistant button and the AI Health Assistant page. Mobile: AI Navigator card | Health and MedLink questions; suggests the right specialty and urgency. Text, or speak and the app converts speech to text. |
| Recommended for you | Patient Home | Providers suggested from the patient's own medical records. |
| Provider profile | Opens from a search result | Services, locations on the map, reviews, member since, number of bookings. |
| Appointment booking | Mobile app | Pick a day and a free time inside the provider's working hours, add notes, confirm. |
| My Appointments | Mobile Appts tab | Upcoming, Past Visits, Cancelled; cancel, edit notes, add to calendar. |
| Provider dashboard | Website | Booking statistics, approve or cancel requests, weekly availability, services and locations. |
| Admin provider requests | Website | Admin accepts or rejects new providers after checking their license. |

## Who uses MedLink (roles)
| Role | What they do |
|---|---|
| **Patient (User)** | Searches, uses AI search and the assistant, books, cancels, edits booking notes, manages their profile. |
| **Provider** | A **Clinic**, **Hospital** or **Lab** (Lab also covers radiology / imaging centers). Registers with a medical license, adds services and branch locations, sets weekly working hours, approves or cancels booking requests. |
| **Admin** | Reviews provider applications and accepts or rejects them. |

## Provider types (exactly three)
**Clinic**, **Hospital**, **Lab**. A doctor joins as a Clinic. Radiology and imaging centers join as a Lab. Only providers approved by the admin appear to patients (marked **Verified Partner**).

## Specialties and services
Providers write their **own service names and descriptions** (free text, English or Arabic, for example "Cardiology Clinic", "عيادة عظام", "Complete blood count"). There is no fixed category column in the database. MedLink's search finds providers by these words. The AI uses one official list of 21 specialty names for its answers (see specialty-guide.md).

## Main data kept
Users (patients, providers, admin), provider profiles (type, bio, license file, verification status), provider services (name, description, active), provider locations (branch name, address, map position, postal code, phone, active), provider weekly availability (day, start, end), bookings (date and time, status, notes), reviews (rating and comment), medical records (title, description, diagnosis, notes, date), notifications.

## How the AI works (short)
- The apps never call the AI model directly; every AI request goes through the MedLink backend, which checks the login.
- The AI never invents providers. Providers come from the MedLink database; outside places come from a separate search and are marked as not registered on MedLink.
- The AI gives guidance only. It does not diagnose and never names medicines or doses. Emergencies show "Call 123 or go to the nearest emergency room".

## Security
Passwords are hashed, login uses JWT access tokens and refresh tokens, role-based access (User / Provider / Admin), HTTPS, email confirmation before the first login.

## Not available (say this honestly)
- Online payment: none. The patient pays the provider directly at the visit.
- Medical insurance: not part of MedLink.
- Video / online consultation, pharmacies and medicine orders: not available.
- Coming later in the apps: medical records screen, notifications page, writing reviews, rescheduling, forgot password page, booking from the website, Search and Records tabs on mobile.
