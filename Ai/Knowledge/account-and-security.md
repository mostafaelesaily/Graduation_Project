# MedLink - Accounts, Login and Security

## Account types
- **Patient (User)**: searches, books, uses the AI.
- **Provider**: Clinic, Hospital or Lab (needs admin approval).
- **Admin**: MedLink staff (not created by sign-up).

## Sign up
- Patient: full name, email, phone number and password, or Continue with Google.
- Provider: the same plus service information, national ID, tax number and the medical license (see provider-registration.md).
- One email = one account.

## Confirm email
A confirmation link is sent after sign-up. Log in fails until the email is confirmed. Did not arrive? Check the spam folder. Google sign-in accounts are confirmed automatically.

## Log in
- Email and password, or Google.
- Errors: wrong email or password, email not confirmed, or account not active.
- Forgot password: the link is on the login page but the reset page is coming later; contact support from the Help Center.

## Sessions
After login the backend gives an access token (JWT) and a refresh token; the app refreshes the session automatically. *Log out* ends the session.

## Security
- Passwords are stored hashed.
- HTTPS for all traffic.
- Role-based access: each role sees only its own pages.
- MedLink and its assistant will **never** ask for your password, a code sent to you or your bank card.

## Help with account problems
- Can't log in -> check the email and password, confirm the email from the link, or use Google sign-in.
- Change name, phone or preferred language -> My Profile -> Edit Profile.
- Other problems -> Help Center (support email and phone) or Contact Us.
