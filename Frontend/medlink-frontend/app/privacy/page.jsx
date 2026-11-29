import Link from 'next/link';

const SUPPORT_EMAIL = 'sinacola58@gmail.com';
const SUPPORT_PHONE = '01156070307';

const sections = [
  {
    title: 'Information we collect',
    body: 'We collect the information you provide when creating an account (such as your name, email, and phone number) and the health-related information you choose to share while using the platform, such as appointments and medical history entries.',
  },
  {
    title: 'How we use your information',
    body: "Your information is used to provide and improve MedLink's services, including matching you with providers, managing bookings, and personalizing recommendations.",
  },
  {
    title: 'Sharing your information',
    body: 'We only share your information with healthcare providers involved in your care, and do not sell your personal data to third parties.',
  },
  {
    title: 'Data security',
    body: 'We use industry-standard security measures to protect your data against unauthorized access, loss, or misuse.',
  },
  {
    title: 'Your rights',
    body: 'You can view, update, or request deletion of your personal information at any time from your profile, or by contacting our support team.',
  },
];

export default function PrivacyPolicyPage() {
  return (
    <div className="min-h-screen bg-sky-50">
      <div className="bg-gradient-to-br from-blue-600 to-sky-500 px-6 pb-16 pt-10 text-white">
        <div className="mx-auto max-w-3xl">
          <Link href="/landing" className="text-sm font-semibold text-white/80 hover:text-white">
            ← Back Home
          </Link>
          <h1 className="mt-6 text-4xl font-extrabold">Privacy Policy</h1>
          <p className="mt-2 text-sm text-white/90">Last updated: 2026</p>
        </div>
      </div>

      <div className="mx-auto max-w-3xl px-6 pb-16">
        <div className="-mt-10 space-y-3">
          {sections.map((s, i) => (
            <div key={s.title} className="flex gap-4 rounded-2xl bg-white p-5 shadow-lg">
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-blue-50 text-sm font-extrabold text-blue-600">
                {i + 1}
              </span>
              <div>
                <h2 className="text-sm font-bold text-slate-900">{s.title}</h2>
                <p className="mt-1.5 text-sm leading-relaxed text-slate-600">{s.body}</p>
              </div>
            </div>
          ))}
        </div>

        <div className="mt-6 rounded-2xl bg-white p-6 text-center shadow-sm">
          <p className="text-sm text-slate-500">Questions about this policy? We're happy to help.</p>
          <div className="mt-3 flex flex-wrap justify-center gap-3">
            <a href={`mailto:${SUPPORT_EMAIL}`} className="text-sm font-semibold text-blue-600 hover:underline">
              {SUPPORT_EMAIL}
            </a>
            <span className="text-slate-300">·</span>
            <a href={`tel:${SUPPORT_PHONE}`} className="text-sm font-semibold text-blue-600 hover:underline">
              {SUPPORT_PHONE}
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
