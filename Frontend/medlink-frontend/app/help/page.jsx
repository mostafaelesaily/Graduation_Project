'use client';

import { useState } from 'react';
import Link from 'next/link';

const SUPPORT_EMAIL = 'sinacola58@gmail.com';
const SUPPORT_PHONE = '01156070307';

const faqs = [
  {
    q: 'How do I book an appointment?',
    a: 'Search for a doctor, clinic, hospital or lab from the Search page, open their profile, and pick an available time slot to book.',
  },
  {
    q: 'How do I update my profile information?',
    a: 'Open your profile from the avatar icon in the top navigation bar, edit your details, then save your changes.',
  },
  {
    q: 'I am a provider, how do I manage my services and locations?',
    a: 'Go to your Provider Dashboard, open your profile, and use the "Add service" / "Add location" buttons to manage what patients see on your public profile.',
  },
  {
    q: 'I forgot my password, what should I do?',
    a: 'Use the "Forgot Password?" link on the login page to reset your password via email.',
  },
  {
    q: 'Who can I contact for further help?',
    a: 'Reach out to our support team by email or phone below, or visit the Contact Us page, and we will get back to you as soon as possible.',
  },
];

function ChevronIcon({ open }) {
  return (
    <svg
      className={`h-5 w-5 shrink-0 text-slate-400 transition-transform ${open ? 'rotate-180' : ''}`}
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      viewBox="0 0 24 24"
      aria-hidden="true"
    >
      <path d="m6 9 6 6 6-6" />
    </svg>
  );
}

export default function HelpCenterPage() {
  const [openIndex, setOpenIndex] = useState(0);

  return (
    <div className="min-h-screen bg-sky-50">
      <div className="bg-gradient-to-br from-blue-600 to-sky-500 px-6 pb-16 pt-10 text-white">
        <div className="mx-auto max-w-3xl">
          <Link href="/landing" className="text-sm font-semibold text-white/80 hover:text-white">
            ← Back Home
          </Link>
          <h1 className="mt-6 text-4xl font-extrabold">Help Center</h1>
          <p className="mt-2 max-w-xl text-sm text-white/90">Answers to common questions about using MedLink.</p>
        </div>
      </div>

      <div className="mx-auto max-w-3xl px-6 pb-16">
        <div className="-mt-10 space-y-3">
          {faqs.map((item, i) => {
            const open = openIndex === i;
            return (
              <div key={item.q} className="overflow-hidden rounded-2xl bg-white shadow-lg">
                <button
                  type="button"
                  onClick={() => setOpenIndex(open ? -1 : i)}
                  className="flex w-full items-center justify-between gap-4 px-5 py-4 text-left"
                >
                  <span className="text-sm font-bold text-slate-900">{item.q}</span>
                  <ChevronIcon open={open} />
                </button>
                {open && <p className="border-t border-slate-100 px-5 py-4 text-sm leading-relaxed text-slate-600">{item.a}</p>}
              </div>
            );
          })}
        </div>

        <div className="mt-8 rounded-2xl bg-white p-6 text-center shadow-sm">
          <h2 className="text-lg font-bold text-slate-900">Still need help?</h2>
          <p className="mt-1.5 text-sm text-slate-500">Reach us directly and our team will get back to you.</p>
          <div className="mt-4 flex flex-wrap justify-center gap-3">
            <a
              href={`mailto:${SUPPORT_EMAIL}`}
              className="rounded-full bg-blue-600 px-6 py-2.5 text-sm font-bold text-white hover:bg-blue-700"
            >
              {SUPPORT_EMAIL}
            </a>
            <a
              href={`tel:${SUPPORT_PHONE}`}
              className="rounded-full border border-slate-200 px-6 py-2.5 text-sm font-bold text-slate-700 hover:bg-slate-50"
            >
              {SUPPORT_PHONE}
            </a>
          </div>
          <Link href="/contact" className="mt-4 inline-block text-sm font-semibold text-blue-600 hover:underline">
            Or open the Contact Us page →
          </Link>
        </div>
      </div>
    </div>
  );
}
