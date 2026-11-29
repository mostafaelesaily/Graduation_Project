'use client';

import { useState } from 'react';
import Link from 'next/link';
import { FacebookIcon, TwitterIcon, LinkedInIcon, YouTubeIcon } from '@/components/landing/icons';

const SUPPORT_EMAIL = 'sinacola58@gmail.com';
const SUPPORT_PHONE = '01156070307';

const socials = [
  { label: 'Facebook', href: '#', Icon: FacebookIcon },
  { label: 'Twitter', href: '#', Icon: TwitterIcon },
  { label: 'LinkedIn', href: '#', Icon: LinkedInIcon },
  { label: 'YouTube', href: '#', Icon: YouTubeIcon },
];

function MailIcon({ className = 'h-5 w-5' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <rect x="3" y="5" width="18" height="14" rx="2.5" />
      <path d="m3.5 6 8.5 7 8.5-7" />
    </svg>
  );
}

function PhoneIcon({ className = 'h-5 w-5' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2z" />
    </svg>
  );
}

export default function ContactPage() {
  const [form, setForm] = useState({ name: '', email: '', message: '' });

  const sendEmail = (e) => {
    e.preventDefault();
    const subject = encodeURIComponent(`Message from ${form.name || 'a MedLink user'}`);
    const body = encodeURIComponent(`${form.message}\n\n— ${form.name}${form.email ? ` (${form.email})` : ''}`);
    window.location.href = `mailto:${SUPPORT_EMAIL}?subject=${subject}&body=${body}`;
  };

  return (
    <div className="min-h-screen bg-sky-50">
      <div className="bg-gradient-to-br from-blue-600 to-sky-500 px-6 pb-16 pt-10 text-white">
        <div className="mx-auto max-w-3xl">
          <Link href="/landing" className="text-sm font-semibold text-white/80 hover:text-white">
            ← Back Home
          </Link>
          <h1 className="mt-6 text-4xl font-extrabold">Get in Touch</h1>
          <p className="mt-2 max-w-xl text-sm text-white/90">
            Questions, feedback, or need a hand with your account? Our team is happy to help.
          </p>
        </div>
      </div>

      <div className="mx-auto max-w-3xl px-6 pb-16">
        <div className="-mt-10 grid gap-4 sm:grid-cols-2">
          <a
            href={`mailto:${SUPPORT_EMAIL}`}
            className="flex items-center gap-4 rounded-2xl bg-white p-5 shadow-lg transition hover:-translate-y-0.5 hover:shadow-xl"
          >
            <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-blue-600">
              <MailIcon />
            </span>
            <div className="min-w-0">
              <p className="text-sm font-bold text-slate-900">Email us</p>
              <p className="truncate text-sm text-slate-500">{SUPPORT_EMAIL}</p>
            </div>
          </a>

          <a
            href={`tel:${SUPPORT_PHONE}`}
            className="flex items-center gap-4 rounded-2xl bg-white p-5 shadow-lg transition hover:-translate-y-0.5 hover:shadow-xl"
          >
            <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600">
              <PhoneIcon />
            </span>
            <div className="min-w-0">
              <p className="text-sm font-bold text-slate-900">Call us</p>
              <p className="text-sm text-slate-500">{SUPPORT_PHONE}</p>
            </div>
          </a>
        </div>

        <div className="mt-8 rounded-2xl bg-white p-6 shadow-sm">
          <h2 className="text-lg font-bold text-slate-900">Send us a message</h2>
          <p className="mt-1 text-sm text-slate-500">We'll open your email app with this pre-filled — just hit send.</p>

          <form onSubmit={sendEmail} className="mt-5 space-y-4">
            <div className="grid gap-4 sm:grid-cols-2">
              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Your name</span>
                <input
                  type="text"
                  required
                  value={form.name}
                  onChange={(e) => setForm((f) => ({ ...f, name: e.target.value }))}
                  className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
                />
              </label>
              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Your email</span>
                <input
                  type="email"
                  value={form.email}
                  onChange={(e) => setForm((f) => ({ ...f, email: e.target.value }))}
                  className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
                />
              </label>
            </div>
            <label className="block">
              <span className="mb-1 block text-sm font-semibold text-slate-700">Message</span>
              <textarea
                rows={4}
                required
                value={form.message}
                onChange={(e) => setForm((f) => ({ ...f, message: e.target.value }))}
                className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
              />
            </label>
            <button
              type="submit"
              className="flex items-center gap-2 rounded-full bg-blue-600 px-6 py-2.5 text-sm font-bold text-white hover:bg-blue-700"
            >
              <MailIcon className="h-4 w-4" /> Send Email
            </button>
          </form>
        </div>

        <div className="mt-6 rounded-2xl bg-white p-6 shadow-sm">
          <h2 className="text-sm font-bold text-slate-900">Follow us</h2>
          <p className="mt-1.5 text-sm text-slate-500">Stay in touch on social media.</p>
          <div className="mt-4 flex gap-3">
            {socials.map(({ label, href, Icon }) => (
              <a
                key={label}
                href={href}
                aria-label={label}
                className="flex h-10 w-10 items-center justify-center rounded-full bg-slate-100 text-slate-600 transition hover:bg-blue-50 hover:text-blue-600"
              >
                <Icon className="h-4 w-4" />
              </a>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
