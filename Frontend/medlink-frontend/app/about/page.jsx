import Link from 'next/link';

const SUPPORT_EMAIL = 'sinacola58@gmail.com';

const stats = [
  { value: '10K+', label: 'Patients Helped' },
  { value: '500+', label: 'Verified Providers' },
  { value: '24/7', label: 'AI Assistant' },
  { value: '20+', label: 'Cities Covered' },
];

const values = [
  {
    title: 'Patient first',
    body: 'Every feature we build starts with one question: does this make it easier for a patient to get the right care, faster?',
  },
  {
    title: 'Trusted providers',
    body: 'Doctors, clinics, hospitals and labs on MedLink go through a verification process, so you always know who you are booking with.',
  },
  {
    title: 'AI, responsibly',
    body: 'Our AI Health Assistant helps you find the right specialty and next steps — it supports your care, it never replaces a doctor.',
  },
  {
    title: 'Privacy by design',
    body: 'Your medical records and personal data stay protected and under your control at every step.',
  },
];

const steps = [
  { title: 'Search', desc: 'Use AI or filters to find the right doctor, clinic, hospital or lab near you.' },
  { title: 'Book', desc: 'Pick a provider and a convenient appointment time in a couple of taps.' },
  { title: 'Get Care', desc: 'Attend your appointment and keep your medical history organized in one place.' },
];

export default function AboutPage() {
  return (
    <div className="min-h-screen bg-sky-50">
      <div className="bg-gradient-to-br from-blue-600 to-sky-500 px-6 pb-20 pt-10 text-white">
        <div className="mx-auto max-w-3xl">
          <Link href="/landing" className="text-sm font-semibold text-white/80 hover:text-white">
            ← Back Home
          </Link>
          <span className="mt-6 inline-block rounded-full bg-white/15 px-3 py-1 text-[11px] font-semibold uppercase tracking-wide">
            About MedLink
          </span>
          <h1 className="mt-4 text-4xl font-extrabold">Your Health, Connected</h1>
          <p className="mt-3 max-w-xl text-sm leading-relaxed text-white/90">
            MedLink is a smart healthcare platform that helps you find trusted doctors, hospitals, clinics and
            laboratories, book appointments, and keep your medical records in one secure place — powered by AI.
          </p>
        </div>
      </div>

      <div className="mx-auto max-w-3xl px-6 pb-16">
        {/* Stats */}
        <div className="-mt-12 grid grid-cols-2 gap-4 sm:grid-cols-4">
          {stats.map((s) => (
            <div key={s.label} className="rounded-2xl bg-white p-5 text-center shadow-lg">
              <p className="text-2xl font-extrabold text-blue-600">{s.value}</p>
              <p className="mt-1 text-xs font-semibold text-slate-500">{s.label}</p>
            </div>
          ))}
        </div>

        {/* Mission */}
        <div className="mt-8 rounded-2xl bg-white p-6 shadow-sm">
          <h2 className="text-lg font-bold text-slate-900">Our Mission</h2>
          <p className="mt-2 text-sm leading-relaxed text-slate-600">
            Healthcare should be simple to access and easy to understand. MedLink brings patients and providers
            together on one platform — so finding the right specialist, booking a visit, and tracking your health
            history never feels complicated.
          </p>
        </div>

        {/* How it works */}
        <div className="mt-6 rounded-2xl bg-white p-6 shadow-sm">
          <h2 className="text-lg font-bold text-slate-900">How MedLink Works</h2>
          <div className="mt-4 grid gap-4 sm:grid-cols-3">
            {steps.map((s, i) => (
              <div key={s.title} className="rounded-xl bg-sky-50/70 p-4">
                <span className="flex h-7 w-7 items-center justify-center rounded-full bg-blue-600 text-xs font-extrabold text-white">
                  {i + 1}
                </span>
                <p className="mt-2.5 text-sm font-bold text-slate-900">{s.title}</p>
                <p className="mt-1 text-xs leading-relaxed text-slate-500">{s.desc}</p>
              </div>
            ))}
          </div>
        </div>

        {/* Values */}
        <div className="mt-6 space-y-3">
          {values.map((v, i) => (
            <div key={v.title} className="flex gap-4 rounded-2xl bg-white p-5 shadow-sm">
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-blue-50 text-sm font-extrabold text-blue-600">
                {i + 1}
              </span>
              <div>
                <h3 className="text-sm font-bold text-slate-900">{v.title}</h3>
                <p className="mt-1.5 text-sm leading-relaxed text-slate-600">{v.body}</p>
              </div>
            </div>
          ))}
        </div>

        {/* CTA */}
        <div className="mt-6 rounded-2xl bg-gradient-to-r from-blue-600 to-sky-500 p-6 text-center text-white shadow-lg">
          <h2 className="text-lg font-bold">Join thousands who trust MedLink</h2>
          <p className="mt-1.5 text-sm text-white/90">Create a free account and find the right care, today.</p>
          <div className="mt-4 flex flex-wrap justify-center gap-3">
            <Link
              href="/register"
              className="rounded-full bg-white px-6 py-2.5 text-sm font-bold text-blue-700 transition hover:bg-blue-50"
            >
              Get Started
            </Link>
            <a
              href={`mailto:${SUPPORT_EMAIL}`}
              className="rounded-full border border-white/50 px-6 py-2.5 text-sm font-bold text-white transition hover:bg-white/10"
            >
              Contact us
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
