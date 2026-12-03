'use client';

import React, { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import API from '@/api/axios';
import SiteFooter from '@/components/landing/site-footer';

function PencilIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 20h9" />
      <path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4 12.5-12.5z" />
    </svg>
  );
}

function MailIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4 5h16a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z" />
      <path d="m3.5 6.5 8.5 6 8.5-6" />
    </svg>
  );
}

function PhoneIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2z" />
    </svg>
  );
}

function GlobeIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="12" cy="12" r="9" />
      <path d="M3 12h18M12 3c2.5 2.5 3.8 5.7 3.8 9s-1.3 6.5-3.8 9c-2.5-2.5-3.8-5.7-3.8-9S9.5 5.5 12 3z" />
    </svg>
  );
}

const LANGUAGE_OPTIONS = ['English', 'Arabic'];

/**
 * Patient's own profile. Shows the saved info as a normal page first;
 * clicking "Edit" opens a separate modal dialog with the editable form,
 * mirroring the provider profile page's view/edit pattern.
 */
export default function PatientProfilePage() {
  const router = useRouter();

  const [profile, setProfile] = useState(null);
  const [form, setForm] = useState({ userName: '', phoneNumber: '', preferredLanguage: '' });
  const [editModal, setEditModal] = useState(false);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [modalError, setModalError] = useState('');
  const [success, setSuccess] = useState('');

  const apiError = (err, fallback) =>
    err.response
      ? err.response.data?.Message || err.response.data?.message || `${fallback} (error ${err.response.status}).`
      : 'Cannot reach the server. Is the backend running?';

  useEffect(() => {
    if (!localStorage.getItem('token')) {
      router.replace('/landing');
      return;
    }

    (async () => {
      try {
        const { data } = await API.get('/PatientProfile/me');
        setProfile(data);
      } catch (err) {
        setError(apiError(err, 'Could not load your profile'));
      } finally {
        setLoading(false);
      }
    })();
  }, [router]);

  const openEdit = () => {
    setForm({
      userName: profile?.userName || '',
      phoneNumber: profile?.phoneNumber || '',
      preferredLanguage: profile?.preferredLanguage || 'English',
    });
    setModalError('');
    setEditModal(true);
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    setModalError('');

    try {
      const { data } = await API.put('/PatientProfile/me', form);
      setProfile(data);
      setSuccess('Profile updated.');
      setEditModal(false);
    } catch (err) {
      setModalError(apiError(err, 'Could not update your profile'));
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="min-h-screen bg-sky-50 font-sans text-slate-900">
      <header className="border-b border-slate-100 bg-white">
        <div className="mx-auto flex max-w-2xl items-center justify-between px-6 py-3.5">
          <Link href="/home" className="text-sm font-semibold text-slate-600 hover:text-blue-600">
            ← Back to Home
          </Link>
          <h1 className="text-base font-bold text-slate-900">My Profile</h1>
        </div>
      </header>

      <main className="mx-auto max-w-2xl space-y-5 px-6 py-8">
        {loading && <p className="text-center text-slate-400">Loading...</p>}

        {error && (
          <p role="alert" className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700">
            {error}
          </p>
        )}
        {success && (
          <p role="status" className="rounded-xl bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            {success}
          </p>
        )}

        {profile && (
          <>
            {/* Header */}
            <div className="rounded-2xl bg-white p-6 shadow-sm">
              <div className="flex flex-wrap items-start justify-between gap-4">
                <div className="flex items-start gap-4">
                  <span className="flex h-16 w-16 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-2xl font-bold text-white">
                    {(profile.userName || '?').charAt(0).toUpperCase()}
                  </span>
                  <div>
                    <h2 className="text-xl font-extrabold text-slate-900">{profile.userName}</h2>
                    <p className="text-sm font-semibold text-blue-600">Patient account</p>
                    <span
                      className={`mt-1.5 inline-block rounded-full px-2.5 py-0.5 text-xs font-semibold ${
                        profile.isActive ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      {profile.isActive ? 'Active' : 'Inactive'}
                    </span>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={openEdit}
                  className="flex items-center gap-1.5 rounded-full border border-slate-200 px-4 py-2 text-sm font-semibold text-slate-600 transition hover:bg-slate-50"
                >
                  <PencilIcon className="h-4 w-4" />
                  Edit Profile
                </button>
              </div>
            </div>

            {/* Contact info */}
            <div className="rounded-2xl bg-white p-6 shadow-sm">
              <h2 className="text-lg font-bold text-slate-900">Contact Info</h2>
              <div className="mt-3 space-y-3">
                <div className="flex items-center gap-3 text-sm text-slate-700">
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-sky-50 text-blue-600">
                    <MailIcon />
                  </span>
                  <div className="min-w-0">
                    <p className="text-xs text-slate-400">Email address</p>
                    <p className="truncate font-semibold">{profile.email || '-'}</p>
                  </div>
                </div>
                <div className="flex items-center gap-3 text-sm text-slate-700">
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-sky-50 text-blue-600">
                    <PhoneIcon />
                  </span>
                  <div className="min-w-0">
                    <p className="text-xs text-slate-400">Phone number</p>
                    <p className="font-semibold">{profile.phoneNumber || '-'}</p>
                  </div>
                </div>
              </div>
            </div>

            {/* Preferences */}
            <div className="rounded-2xl bg-white p-6 shadow-sm">
              <h2 className="text-lg font-bold text-slate-900">Preferences</h2>
              <div className="mt-3 flex items-center gap-3 text-sm text-slate-700">
                <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-sky-50 text-blue-600">
                  <GlobeIcon />
                </span>
                <div>
                  <p className="text-xs text-slate-400">Preferred language</p>
                  <p className="font-semibold">{profile.preferredLanguage || '-'}</p>
                </div>
              </div>
            </div>
          </>
        )}
      </main>

      <SiteFooter />

      {editModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4"
          onMouseDown={(e) => {
            if (e.target === e.currentTarget && !saving) setEditModal(false);
          }}
        >
          <div role="dialog" aria-modal="true" className="w-full max-w-md rounded-2xl bg-white p-6 shadow-2xl">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-[#0b2545]">Edit Profile</h2>
              <button
                type="button"
                onClick={() => !saving && setEditModal(false)}
                aria-label="Close"
                className="rounded-full px-3 py-1 text-xl text-slate-400 hover:bg-slate-100"
              >
                ×
              </button>
            </div>

            <form onSubmit={handleSave} className="mt-4 space-y-4">
              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Full name</span>
                <input
                  type="text"
                  value={form.userName}
                  onChange={(e) => setForm((f) => ({ ...f, userName: e.target.value }))}
                  className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
                />
              </label>

              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Email address</span>
                <input
                  type="email"
                  value={profile?.email || ''}
                  disabled
                  className="w-full rounded-xl border border-slate-200 bg-slate-50 px-4 py-2.5 text-sm text-slate-400 outline-none"
                />
              </label>

              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Phone number</span>
                <input
                  type="tel"
                  value={form.phoneNumber}
                  onChange={(e) => setForm((f) => ({ ...f, phoneNumber: e.target.value }))}
                  className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
                />
              </label>

              <label className="block">
                <span className="mb-1 block text-sm font-semibold text-slate-700">Preferred language</span>
                <select
                  value={form.preferredLanguage}
                  onChange={(e) => setForm((f) => ({ ...f, preferredLanguage: e.target.value }))}
                  className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
                >
                  {LANGUAGE_OPTIONS.map((lang) => (
                    <option key={lang} value={lang}>
                      {lang}
                    </option>
                  ))}
                </select>
              </label>

              {modalError && (
                <p role="alert" className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700">
                  {modalError}
                </p>
              )}

              <div className="flex justify-end gap-3 border-t border-slate-100 pt-4">
                <button
                  type="button"
                  onClick={() => setEditModal(false)}
                  disabled={saving}
                  className="rounded-full border border-slate-200 px-5 py-2 text-sm font-semibold text-slate-600 hover:bg-slate-50 disabled:opacity-50"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={saving}
                  className="rounded-full bg-blue-600 px-6 py-2 text-sm font-bold text-white hover:bg-blue-700 disabled:opacity-60"
                >
                  {saving ? 'Saving...' : 'Save changes'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
