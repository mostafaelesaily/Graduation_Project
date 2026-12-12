'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import API from '@/api/axios';
import { decodeToken, getRoles, getUserName } from '@/lib/auth';
import { clearSession } from '@/lib/session';
import { BookingStatus, bookingStatusLabel } from '@/lib/enums';
import SiteFooter from '@/components/landing/site-footer';

const PAGE_SIZE = 5;
const TABS = ['All', 'To complete', 'Completed', 'Cancelled'];

const STATUS_STYLES = {
  [BookingStatus.Pending]: 'bg-amber-50 text-amber-700',
  [BookingStatus.Confirmed]: 'bg-emerald-50 text-emerald-700',
  [BookingStatus.Cancelled]: 'bg-red-50 text-red-600',
  [BookingStatus.Completed]: 'bg-sky-50 text-sky-700',
  [BookingStatus.Rejected]: 'bg-red-50 text-red-600',
  [BookingStatus.Expired]: 'bg-slate-100 text-slate-500',
};

/* ---------- Helpers ---------- */

const isSameDay = (a, b) => a.toDateString() === b.toDateString();

const timeLabel = (d) =>
  d.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });

function dayLabel(date) {
  const now = new Date();
  const tomorrow = new Date(now);
  tomorrow.setDate(now.getDate() + 1);

  if (isSameDay(date, now)) return 'Today';
  if (isSameDay(date, tomorrow)) return 'Tomorrow';

  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
}

const isActive = (b) =>
  b.status === BookingStatus.Pending || b.status === BookingStatus.Confirmed;

function matchesTab(b, tab) {
  if (tab === 'All') return true;
  if (tab === 'To complete') return isActive(b);
  if (tab === 'Completed') return b.status === BookingStatus.Completed;
  if (tab === 'Cancelled') return b.status === BookingStatus.Cancelled;
  return true;
}

const patientName = (b) =>
  b.patientName ?? `Patient #${String(b.userId).slice(0, 4)}`;

function CheckIcon({ className = 'h-4 w-4' }) {
  return (
    <svg
      className={className}
      viewBox="0 0 20 20"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.5"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M4 10.5l4 4 8-9" />
    </svg>
  );
}

/* ---------- Page ---------- */

export default function CompleteBookingsPage() {
  const router = useRouter();

  const [name, setName] = useState('');
  const [bookings, setBookings] = useState([]);

  const [tab, setTab] = useState('All');
  const [page, setPage] = useState(1);
  const [selected, setSelected] = useState([]);

  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const apiError = (err, fallback) =>
    err.response
      ? err.response.data?.Message ||
        err.response.data?.message ||
        `${fallback} (error ${err.response.status}).`
      : 'Cannot reach the server. Is the backend running?';

  /* ---------- Load bookings ---------- */

  const loadData = useCallback(async () => {
    setError('');

    try {
      const { data } = await API.get('/Provider/bookings/my', {
        params: { pageNum: 1, pageSize: 100 },
      });

      setBookings(data?.data ?? []);
    } catch (err) {
      setError(apiError(err, 'Could not load your bookings'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const token = localStorage.getItem('token');
    const claims = token ? decodeToken(token) : null;

    if (!claims) {
      router.replace('/login');
      return;
    }

    if (!getRoles(claims).includes('Provider')) {
      router.replace('/home');
      return;
    }

    setName(getUserName(claims));
    loadData();
  }, [router, loadData]);

  /* ---------- Bookings ---------- */

  const filtered = useMemo(() => {
    const list = bookings.filter((b) => matchesTab(b, tab));

    // Actionable rows (pending/confirmed) first, soonest first; everything
    // else after them, most recent first.
    return list.sort((x, y) => {
      const activeX = isActive(x);
      const activeY = isActive(y);

      if (activeX !== activeY) return activeX ? -1 : 1;

      return activeX
        ? new Date(x.bookingDate) - new Date(y.bookingDate)
        : new Date(y.bookingDate) - new Date(x.bookingDate);
    });
  }, [bookings, tab]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));

  const pageItems = filtered.slice(
    (page - 1) * PAGE_SIZE,
    page * PAGE_SIZE
  );

  const changeTab = (t) => {
    setTab(t);
    setPage(1);
    setSelected([]);
  };

  const toggleOne = (id) =>
    setSelected((prev) =>
      prev.includes(id)
        ? prev.filter((x) => x !== id)
        : [...prev, id]
    );

  const allOnPageSelected =
    pageItems.length > 0 && pageItems.every((b) => selected.includes(b.id));

  const toggleAll = () =>
    setSelected(allOnPageSelected ? [] : pageItems.map((b) => b.id));

  const runAction = async (request, failMsg) => {
    setBusy(true);
    setError('');

    try {
      await request();
      setSelected([]);
      await loadData();
    } catch (err) {
      setError(apiError(err, failMsg));
    } finally {
      setBusy(false);
    }
  };

  // Only confirmed bookings can be completed (backend rule); pending ones
  // must be accepted first.
  const complete = (id) =>
    runAction(
      () => API.patch(`/Provider/bookings/${id}/complete`),
      'Could not mark the booking as completed'
    );

  const accept = (id) =>
    runAction(
      () => API.patch(`/Provider/bookings/${id}/approve`),
      'Could not accept the booking'
    );

  const confirmedSelected = selected.filter((id) => {
    const b = bookings.find((x) => x.id === id);
    return b && b.status === BookingStatus.Confirmed;
  });

  const completeSelected = () => {
    if (confirmedSelected.length === 0) return;

    if (
      !window.confirm(
        `Mark ${confirmedSelected.length} booking(s) as completed?`
      )
    ) {
      return;
    }

    runAction(
      () =>
        Promise.all(
          confirmedSelected.map((id) =>
            API.patch(`/Provider/bookings/${id}/complete`)
          )
        ),
      'Could not mark the selected bookings as completed'
    );
  };

  /* ---------- Logout ---------- */

  const logout = async () => {
    try {
      await API.post('/Account/Logout');
    } catch {}

    clearSession();

    router.replace('/login');
  };

  /* ---------- UI ---------- */

  return (
    <div className="min-h-screen bg-sky-50 font-sans text-slate-900">
      {/* Header */}
      <header className="border-b border-slate-100 bg-white">
        <div className="mx-auto flex max-w-6xl items-center justify-between px-6 py-3">
          <img
            src="/WhatsApp Image .jpeg"
            alt="MedLink Logo"
            className="h-10 w-auto object-contain"
          />

          <div className="flex items-center gap-3">
            <Link
              href="/provider/profile"
              className="flex items-center gap-3 rounded-full px-1 py-1 transition hover:bg-slate-50"
            >
              <div className="text-end leading-tight">
                <p className="text-sm font-bold text-slate-900">{name}</p>
                <p className="text-xs text-slate-500">Provider</p>
              </div>

              <span className="flex h-10 w-10 items-center justify-center rounded-full bg-blue-600 text-sm font-bold text-white">
                {name.charAt(0).toUpperCase()}
              </span>
            </Link>

            <button
              type="button"
              onClick={logout}
              className="cursor-pointer rounded-full border border-red-200 px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-50"
            >
              Log out
            </button>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-6xl px-6 py-8">
        {/* Back link */}
        <Link
          href="/provider/dashboard"
          className="inline-flex items-center gap-1.5 text-sm font-bold text-blue-600 hover:text-blue-700"
        >
          <span aria-hidden="true">&larr;</span> Back to My Bookings
        </Link>

        {/* Page heading */}
        <div className="mt-3">
          <h1 className="text-3xl font-extrabold text-[#0b2545]">
            Complete Bookings
          </h1>

          <p className="mt-1 text-sm text-slate-500">
            Mark finished appointments as completed.
          </p>
        </div>

        {/* Rule note */}
        <div className="mt-5 rounded-xl border border-blue-100 bg-blue-50 px-5 py-4 text-sm text-slate-700">
          <span className="font-bold text-slate-900">Note:</span> only
          confirmed bookings can be <span className="font-semibold">marked</span>{' '}
          as completed. Pending bookings must be accepted first.
        </div>

        {error && (
          <p
            role="alert"
            className="mt-4 rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700"
          >
            {error}
          </p>
        )}

        {/* Tabs + bulk complete */}
        <div className="mt-6 flex flex-wrap items-center justify-between gap-3">
          <div className="flex gap-1">
            {TABS.map((t) => (
              <button
                key={t}
                type="button"
                onClick={() => changeTab(t)}
                className={`rounded-full px-4 py-2 text-sm font-semibold transition ${
                  tab === t
                    ? 'bg-blue-600 text-white'
                    : 'text-slate-500 hover:text-blue-600'
                }`}
              >
                {t}
              </button>
            ))}
          </div>

          {selected.length > 0 && (
            <div className="flex items-center overflow-hidden rounded-full bg-[#0b2545] text-sm font-semibold text-white">
              <span className="px-4 py-2">{selected.length} selected</span>

              <button
                type="button"
                onClick={completeSelected}
                disabled={busy || confirmedSelected.length === 0}
                className="bg-blue-600 px-4 py-2 hover:bg-blue-700 disabled:opacity-60"
              >
                Mark completed
              </button>
            </div>
          )}
        </div>

        {/* Bookings table */}
        <div className="mt-4 overflow-x-auto rounded-2xl bg-white shadow-sm">
          <table className="w-full min-w-[720px] text-sm">
            <thead>
              <tr className="bg-sky-50/60 text-xs font-semibold uppercase tracking-wide text-slate-500">
                <th className="w-10 px-4 py-3">
                  <input
                    type="checkbox"
                    checked={allOnPageSelected}
                    onChange={toggleAll}
                    aria-label="Select all"
                  />
                </th>

                <th className="px-2 py-3 text-start">Patient</th>
                <th className="px-2 py-3 text-start">Date &amp; time</th>
                <th className="px-2 py-3 text-start">Status</th>
                <th className="px-2 py-3 text-start">Notes</th>
                <th className="px-4 py-3 text-end">Action</th>
              </tr>
            </thead>

            <tbody>
              {loading && (
                <tr>
                  <td
                    colSpan={6}
                    className="px-4 py-10 text-center text-slate-400"
                  >
                    Loading...
                  </td>
                </tr>
              )}

              {!loading && pageItems.length === 0 && (
                <tr>
                  <td
                    colSpan={6}
                    className="px-4 py-10 text-center text-slate-400"
                  >
                    No bookings here.
                  </td>
                </tr>
              )}

              {pageItems.map((b) => {
                const date = new Date(b.bookingDate);
                const pname = patientName(b);

                return (
                  <tr key={b.id} className="border-t border-slate-100">
                    <td className="px-4 py-3">
                      <input
                        type="checkbox"
                        checked={selected.includes(b.id)}
                        onChange={() => toggleOne(b.id)}
                        aria-label={`Select ${pname}`}
                      />
                    </td>

                    <td className="px-2 py-3">
                      <div className="flex items-center gap-3">
                        <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-blue-600 text-xs font-bold text-white">
                          {pname
                            .replace('Patient #', '')
                            .slice(0, 2)
                            .toUpperCase()}
                        </span>

                        <span className="font-semibold">{pname}</span>
                      </div>
                    </td>

                    <td className="px-2 py-3">
                      <p className="font-semibold">{dayLabel(date)}</p>
                      <p className="text-xs text-slate-500">
                        {timeLabel(date)}
                      </p>
                    </td>

                    <td className="px-2 py-3">
                      <span
                        className={`rounded-full px-3 py-1 text-xs font-semibold ${
                          STATUS_STYLES[b.status] ??
                          'bg-slate-100 text-slate-500'
                        }`}
                      >
                        {bookingStatusLabel(b.status)}
                      </span>
                    </td>

                    <td className="px-2 py-3 text-slate-600">
                      {b.notes || '–'}
                    </td>

                    <td className="px-4 py-3">
                      <div className="flex justify-end">
                        {b.status === BookingStatus.Confirmed && (
                          <button
                            type="button"
                            onClick={() => complete(b.id)}
                            disabled={busy}
                            className="rounded-full bg-blue-600 px-4 py-1.5 text-xs font-bold text-white hover:bg-blue-700 disabled:opacity-60"
                          >
                            Mark completed
                          </button>
                        )}

                        {b.status === BookingStatus.Pending && (
                          <button
                            type="button"
                            onClick={() => accept(b.id)}
                            disabled={busy}
                            title="Accept this booking first"
                            className="rounded-full bg-slate-100 px-4 py-1.5 text-xs font-bold text-slate-600 hover:bg-slate-200 disabled:opacity-60"
                          >
                            Accept first
                          </button>
                        )}

                        {b.status === BookingStatus.Completed && (
                          <span className="inline-flex items-center gap-1.5 text-sm font-bold text-blue-600">
                            <CheckIcon className="h-4 w-4" />
                            Completed
                          </span>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="mt-4 flex flex-wrap items-center justify-between gap-3 text-sm text-slate-500">
          <span>
            Showing {filtered.length === 0 ? 0 : (page - 1) * PAGE_SIZE + 1}–
            {Math.min(page * PAGE_SIZE, filtered.length)} of {filtered.length}
          </span>

          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              disabled={page === 1}
              className="rounded-full border border-slate-200 bg-white px-4 py-1.5 font-semibold disabled:opacity-40"
            >
              Previous
            </button>

            {Array.from({ length: totalPages }, (_, i) => i + 1).map((n) => (
              <button
                key={n}
                type="button"
                onClick={() => setPage(n)}
                className={`h-8 w-8 rounded-full text-xs font-bold ${
                  n === page
                    ? 'bg-blue-600 text-white'
                    : 'border border-slate-200 bg-white text-slate-700'
                }`}
              >
                {n}
              </button>
            ))}

            <button
              type="button"
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              disabled={page === totalPages}
              className="rounded-full border border-slate-200 bg-white px-4 py-1.5 font-semibold disabled:opacity-40"
            >
              Next
            </button>
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
