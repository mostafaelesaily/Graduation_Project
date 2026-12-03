# MedLink - Booking Workflow

Booking is an **in-person visit**. Booking is done from the **mobile app** now; booking on the website is coming later.

## Booking statuses
| Status | Meaning |
|---|---|
| **Pending** | The patient sent the request; waiting for the provider to approve. |
| **Confirmed** | The provider approved it. |
| **Rejected** | The provider declined the request. |
| **Cancelled** | Cancelled by the patient or by the provider. |
| **Expired** | The provider did not answer within about 8 hours, so the request expired. |
| **Completed** | The visit happened. |

## Steps to book (patient, mobile)
1. Find the provider (search or AI search) and open the profile.
2. Press Book and choose the **day** and a free **time**. Only times inside the provider's weekly working hours that nobody else booked are offered.
3. Add optional **notes for the provider** (for example the main symptoms, up to 1000 characters).
4. Press **Confirm & Schedule Appointment**. The time must be in the future.
5. The booking is **Pending** and the provider gets a notification. The patient sees "Booking request sent. Waiting for provider approval."
6. The provider **approves** (Confirmed) or **rejects** (Rejected); the patient is notified.

## Cancel
- Patient: Appts tab -> choose the booking -> Cancel. The provider is notified. Completed, rejected, expired or already cancelled bookings cannot be cancelled.
- Provider: Provider Dashboard -> Cancel (one booking or several selected). The patient is notified.

## Edit notes
The patient can edit the booking notes from the Appts tab.

## Rules the system enforces
- Only approved (verified) providers can be booked.
- The same time cannot be booked twice for the same provider.
- The time must be inside the provider's working hours.

## Payment
MedLink has **no online payment** and no insurance. The patient pays the provider directly at the visit.

## Coming later
Rescheduling, reminders before the visit, reviews after a completed visit, booking from the website.
