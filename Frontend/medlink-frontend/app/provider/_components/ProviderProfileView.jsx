'use client';

import React, { useState } from 'react';

const PROVIDER_TYPE_LABELS = { 0: 'Laboratory', 1: 'Hospital', 2: 'Clinic' };
const DAY_NAMES = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

function initials(name) {
  return (name || '?').trim().charAt(0).toUpperCase();
}

function timeLabel(ts) {
  if (!ts) return '';
  const [hStr, mStr] = ts.split(':');
  const h = Number(hStr);
  const period = h >= 12 ? 'PM' : 'AM';
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${h12}:${mStr} ${period}`;
}

/** Groups availability rows into readable "Sun - Thu: 9:00 AM - 5:00 PM" blocks. */
function formatAvailability(availability) {
  if (!availability || availability.length === 0) return [];

  const sorted = [...availability].sort((a, b) => a.dayOfWeek - b.dayOfWeek);
  const groups = [];
  let current = null;

  for (const slot of sorted) {
    const key = `${slot.startTime}-${slot.endTime}`;
    if (current && current.key === key && slot.dayOfWeek === current.lastDay + 1) {
      current.lastDay = slot.dayOfWeek;
    } else {
      if (current) groups.push(current);
      current = { key, firstDay: slot.dayOfWeek, lastDay: slot.dayOfWeek, startTime: slot.startTime, endTime: slot.endTime };
    }
  }
  if (current) groups.push(current);

  return groups.map((g) => {
    const days = g.firstDay === g.lastDay ? DAY_NAMES[g.firstDay] : `${DAY_NAMES[g.firstDay]} - ${DAY_NAMES[g.lastDay]}`;
    return `${days}: ${timeLabel(g.startTime)} - ${timeLabel(g.endTime)}`;
  });
}

function isOpenToday(availability) {
  const today = new Date().getDay();
  return (availability || []).some((a) => a.dayOfWeek === today);
}

function timeAgo(dateString) {
  const diffMs = Date.now() - new Date(dateString).getTime();
  const days = Math.floor(diffMs / (1000 * 60 * 60 * 24));
  if (days <= 0) return 'Today';
  if (days === 1) return '1 day ago';
  if (days < 30) return `${days} days ago`;
  const months = Math.floor(days / 30);
  if (months < 12) return `${months} month${months === 1 ? '' : 's'} ago`;
  const years = Math.floor(months / 12);
  return `${years} year${years === 1 ? '' : 's'} ago`;
}

/** Converts a local Egyptian number (leading 0) to the international format WhatsApp links need. */
function toWhatsAppNumber(phone) {
  const digits = (phone || '').replace(/[^0-9]/g, '');
  if (!digits) return '';
  return digits.startsWith('0') ? `20${digits.slice(1)}` : digits;
}

function ratingBreakdown(reviews) {
  const counts = { 5: 0, 4: 0, 3: 0, 2: 0, 1: 0 };
  reviews.forEach((r) => {
    const bucket = Math.min(5, Math.max(1, Math.round(r.rating)));
    counts[bucket] += 1;
  });
  const total = reviews.length || 1;
  return [5, 4, 3, 2, 1].map((star) => ({ star, pct: Math.round((counts[star] / total) * 100) }));
}

function StarIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z" />
    </svg>
  );
}

function PinIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 21s-7-5.5-7-11a7 7 0 1 1 14 0c0 5.5-7 11-7 11z" />
      <circle cx="12" cy="10" r="2.5" />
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

function PencilIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 20h9" />
      <path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4 12.5-12.5z" />
    </svg>
  );
}

function TrashIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M3 6h18" />
      <path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2m3 0-1 14a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2L6 6h12Z" />
      <path d="M10 11v6M14 11v6" />
    </svg>
  );
}

function WhatsAppIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12.04 2c-5.52 0-10 4.48-10 10 0 1.77.46 3.45 1.26 4.9L2 22l5.27-1.38a9.96 9.96 0 0 0 4.77 1.22h.01c5.52 0 10-4.48 10-10s-4.48-10-10.01-10zm0 18.17h-.01a8.3 8.3 0 0 1-4.24-1.16l-.3-.18-3.13.82.84-3.05-.2-.32a8.18 8.18 0 0 1-1.26-4.36c0-4.54 3.7-8.24 8.26-8.24 2.2 0 4.27.86 5.83 2.42a8.17 8.17 0 0 1 2.41 5.83c0 4.55-3.7 8.24-8.2 8.24zm4.52-6.17c-.25-.12-1.47-.72-1.7-.81-.23-.08-.39-.12-.56.13-.17.24-.64.81-.78.97-.14.17-.29.18-.53.06-.25-.12-1.05-.39-2-1.23-.74-.66-1.24-1.47-1.38-1.72-.14-.25-.02-.38.11-.5.12-.12.27-.3.4-.46.13-.15.17-.26.26-.43.08-.17.04-.31-.04-.43-.08-.12-.6-1.44-.82-1.97-.21-.52-.43-.44-.6-.45-.15 0-.33 0-.5 0-.17 0-.45.06-.69.31-.23.25-.9.88-.9 2.13s.92 2.46 1.05 2.63c.13.17 1.76 2.68 4.27 3.66 2.5.97 2.5.65 2.96.61.45-.04 1.47-.6 1.68-1.18.2-.57.2-1.07.14-1.17-.06-.11-.25-.17-.5-.3z" />
    </svg>
  );
}

function ShareIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="18" cy="5" r="2.6" />
      <circle cx="6" cy="12" r="2.6" />
      <circle cx="18" cy="19" r="2.6" />
      <path d="M8.3 10.7 15.7 6.6M8.3 13.3l7.4 4.1" />
    </svg>
  );
}

function ShieldCheckIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 3 4.5 6v5.5c0 5 3.2 8.7 7.5 9.5 4.3-.8 7.5-4.5 7.5-9.5V6L12 3Z" />
      <path d="m8.8 12.2 2.2 2.2 4.2-4.4" />
    </svg>
  );
}

/**
 * Shared, read-only-by-default display for a provider's profile.
 * - editable=false (used from /search results): no pencil/add buttons at all.
 * - editable=true (provider viewing their own profile): shows pencil/add
 *   buttons which call the on* callbacks supplied by the parent page.
 */
export default function ProviderProfileView({
  data,
  editable = false,
  onEditProfile,
  onAddService,
  onEditService,
  onDeleteService,
  onAddLocation,
  onEditLocation,
  onDeleteLocation,
}) {
  const [copied, setCopied] = useState(false);
  const services = editable ? data.services : data.services.filter((s) => s.isActive);
  const locations = editable ? data.locations : data.locations.filter((l) => l.isActive);
  const typeLabel = PROVIDER_TYPE_LABELS[data.providerType] ?? 'Provider';
  const primaryLocation = locations[0];
  const callNumber = primaryLocation?.servicePhoneNumber || data.phoneNumber;
  const hours = formatAvailability(data.availability);
  const openToday = isOpenToday(data.availability);
  const breakdown = ratingBreakdown(data.reviews);

  const handleShare = async () => {
    const url = typeof window !== 'undefined' ? window.location.href : '';
    if (navigator.share) {
      try {
        await navigator.share({ title: data.userName, url });
        return;
      } catch {
        /* user cancelled share sheet, fall through to clipboard copy */
      }
    }
    try {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch {
      /* clipboard unavailable, nothing more we can do */
    }
  };

  return (
    <div className="mx-auto max-w-2xl space-y-5">
      {/* Header */}
      <div className="rounded-2xl bg-white p-6 shadow-sm">
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div className="flex items-start gap-4">
            <span className="relative flex h-16 w-16 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-2xl font-bold text-white">
              {initials(data.userName)}
              {data.verificationStatus === 0 && (
                <span className="absolute -bottom-0.5 -right-0.5 flex h-5 w-5 items-center justify-center rounded-full bg-emerald-500 ring-2 ring-white">
                  <svg className="h-3 w-3 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                    <path d="m5 12.6 4.4 4.4L19 6.6" />
                  </svg>
                </span>
              )}
            </span>
            <div>
              <h1 className="text-xl font-extrabold text-slate-900">{data.userName}</h1>
              <p className="text-sm font-semibold text-blue-600">{typeLabel}</p>
              {primaryLocation?.branchName && (
                <p className="text-sm text-slate-500">{primaryLocation.branchName}</p>
              )}

              <div className="mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-slate-500">
                <span className="flex items-center gap-1 font-bold text-slate-800">
                  <StarIcon className="h-4 w-4 text-amber-400" /> {data.averageRating.toFixed(1)}
                  <span className="font-normal text-slate-500">
                    ({data.totalReviews} review{data.totalReviews === 1 ? '' : 's'})
                  </span>
                </span>
                {data.verificationStatus === 0 && (
                  <span className="flex items-center gap-1 font-semibold text-emerald-600">
                    <ShieldCheckIcon className="h-3.5 w-3.5" /> Verified
                  </span>
                )}
              </div>
            </div>
          </div>

          {editable && (
            <button
              type="button"
              onClick={onEditProfile}
              className="flex items-center gap-1.5 rounded-full border border-slate-200 px-4 py-2 text-sm font-semibold text-slate-600 transition hover:bg-slate-50"
            >
              <PencilIcon className="h-4 w-4" />
              Edit Profile
            </button>
          )}
        </div>

        <div className="mt-4 flex flex-wrap gap-3">
          {callNumber && (
            <a
              href={`https://wa.me/${toWhatsAppNumber(callNumber)}`}
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-2 rounded-full bg-blue-600 px-4 py-2 text-sm font-bold text-white transition hover:bg-blue-700"
            >
              <WhatsAppIcon className="h-4 w-4" /> Call Clinic
            </a>
          )}
          <button
            type="button"
            onClick={handleShare}
            className="flex items-center gap-2 rounded-full border border-slate-200 px-4 py-2 text-sm font-semibold text-slate-600 transition hover:bg-slate-50"
          >
            <ShareIcon className="h-4 w-4" /> {copied ? 'Link copied!' : 'Share'}
          </button>
        </div>

        <div className="mt-5 grid grid-cols-3 gap-3">
          <div className="rounded-xl bg-sky-50 p-3 text-center">
            <p className="text-lg font-extrabold text-blue-600">{data.totalBookings}</p>
            <p className="text-xs text-slate-500">Bookings</p>
          </div>
          <div className="rounded-xl bg-sky-50 p-3 text-center">
            <p className="text-lg font-extrabold text-blue-600">{data.totalReviews}</p>
            <p className="text-xs text-slate-500">Reviews</p>
          </div>
          <div className="rounded-xl bg-sky-50 p-3 text-center">
            <p className="text-lg font-extrabold text-blue-600">{new Date(data.createdAt).getFullYear()}</p>
            <p className="text-xs text-slate-500">Member since</p>
          </div>
        </div>
      </div>

      {/* About */}
      {data.bio && (
        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <h2 className="text-lg font-bold text-slate-900">About {data.userName}</h2>
          <p className="mt-2 whitespace-pre-line text-sm leading-relaxed text-slate-600">{data.bio}</p>
        </div>
      )}

      {/* Services */}
      <div className="rounded-2xl bg-white p-6 shadow-sm">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-slate-900">Services</h2>
          {editable && (
            <button
              type="button"
              onClick={onAddService}
              className="rounded-full border border-blue-200 px-3 py-1.5 text-xs font-semibold text-blue-600 hover:bg-blue-50"
            >
              + Add service
            </button>
          )}
        </div>

        {services.length === 0 ? (
          <p className="mt-3 text-sm text-slate-400">No services listed.</p>
        ) : (
          <div className="mt-3">
            <div className="flex items-center justify-between border-b border-slate-100 pb-2 text-xs font-semibold uppercase tracking-wide text-slate-400">
              <span>Service</span>
              <span>Status</span>
            </div>
            <div className="divide-y divide-slate-100">
              {services.map((s) => (
                <div key={s.id} className="flex items-center justify-between gap-3 py-3">
                  <div className="min-w-0">
                    <p className="truncate text-sm font-semibold text-slate-800">{s.serviceName}</p>
                    {s.description && <p className="text-xs text-slate-500">{s.description}</p>}
                  </div>
                  <div className="flex shrink-0 items-center gap-2">
                    <span
                      className={`flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${
                        s.isActive ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      <span className={`h-1.5 w-1.5 rounded-full ${s.isActive ? 'bg-emerald-500' : 'bg-slate-400'}`} />
                      {s.isActive ? 'Active' : 'Inactive'}
                    </span>
                    {editable && (
                      <button
                        type="button"
                        onClick={() => onEditService(s)}
                        aria-label={`Edit ${s.serviceName}`}
                        className="rounded-full p-1.5 text-slate-400 hover:bg-slate-100 hover:text-blue-600"
                      >
                        <PencilIcon className="h-4 w-4" />
                      </button>
                    )}
                    {editable && (
                      <button
                        type="button"
                        onClick={() => onDeleteService(s)}
                        aria-label={`Delete ${s.serviceName}`}
                        className="rounded-full p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600"
                      >
                        <TrashIcon className="h-4 w-4" />
                      </button>
                    )}
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Locations */}
      <div className="rounded-2xl bg-white p-6 shadow-sm">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-slate-900">Practice Location{locations.length === 1 ? '' : 's'}</h2>
          {editable && (
            <button
              type="button"
              onClick={onAddLocation}
              className="rounded-full border border-blue-200 px-3 py-1.5 text-xs font-semibold text-blue-600 hover:bg-blue-50"
            >
              + Add location
            </button>
          )}
        </div>

        {locations.length === 0 ? (
          <p className="mt-3 text-sm text-slate-400">No locations listed.</p>
        ) : (
          <div className="mt-3 space-y-4">
            {locations.map((l) => {
              const mapsUrl = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(l.address)}`;
              const hasCoords = l.latitude != null && l.longitude != null;
              const d = 0.01;
              const mapSrc = hasCoords
                ? `https://www.openstreetmap.org/export/embed.html?bbox=${l.longitude - d}%2C${l.latitude - d}%2C${l.longitude + d}%2C${l.latitude + d}&layer=mapnik&marker=${l.latitude}%2C${l.longitude}`
                : null;

              return (
                <div key={l.id} className="overflow-hidden rounded-xl border border-slate-100">
                  <div className="flex items-start justify-between gap-3 p-4">
                    <div className="min-w-0">
                      {l.branchName && <p className="text-sm font-bold text-slate-800">{l.branchName}</p>}
                      <p className="mt-1 flex items-center gap-2 text-sm text-slate-600">
                        <PinIcon className="h-4 w-4 shrink-0 text-blue-600" /> {l.address}
                        {l.postalCode && <span className="text-slate-400">· {l.postalCode}</span>}
                      </p>
                      {l.servicePhoneNumber && (
                        <a href={`tel:${l.servicePhoneNumber}`} className="mt-1 flex items-center gap-2 text-sm text-slate-600 hover:text-blue-600">
                          <PhoneIcon className="h-4 w-4 shrink-0 text-blue-600" /> {l.servicePhoneNumber}
                        </a>
                      )}
                    </div>
                    <div className="flex shrink-0 items-center gap-2">
                      {editable && (
                        <span
                          className={`rounded-full px-2 py-0.5 text-[11px] font-semibold ${
                            l.isActive ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'
                          }`}
                        >
                          {l.isActive ? 'Active' : 'Inactive'}
                        </span>
                      )}
                      {editable && (
                        <button
                          type="button"
                          onClick={() => onEditLocation(l)}
                          aria-label="Edit location"
                          className="rounded-full p-1.5 text-slate-400 hover:bg-slate-100 hover:text-blue-600"
                        >
                          <PencilIcon className="h-4 w-4" />
                        </button>
                      )}
                      {editable && (
                        <button
                          type="button"
                          onClick={() => onDeleteLocation(l)}
                          aria-label="Delete location"
                          className="rounded-full p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600"
                        >
                          <TrashIcon className="h-4 w-4" />
                        </button>
                      )}
                    </div>
                  </div>

                  <div className="relative h-36 w-full bg-slate-100">
                    {mapSrc ? (
                      <iframe
                        title={`Map - ${l.branchName || l.address}`}
                        src={mapSrc}
                        className="h-full w-full border-0"
                        loading="lazy"
                      />
                    ) : (
                      <div className="flex h-full items-center justify-center text-sm text-slate-400">Map unavailable</div>
                    )}
                    <a
                      href={mapsUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="absolute bottom-2 right-2 rounded-lg bg-white/95 px-3 py-1.5 text-xs font-bold text-blue-600 shadow hover:bg-white"
                    >
                      Map →
                    </a>
                  </div>

                  {hours.length > 0 && (
                    <div className="flex flex-wrap items-center justify-between gap-2 border-t border-slate-100 px-4 py-2.5 text-xs text-slate-500">
                      <span>{hours.join(' · ')}</span>
                      <span className={`font-semibold ${openToday ? 'text-emerald-600' : 'text-slate-400'}`}>
                        {openToday ? 'Open Today' : 'Closed Today'}
                      </span>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Reviews */}
      <div className="rounded-2xl bg-white p-6 shadow-sm">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-slate-900">Patient Reviews</h2>
          <span className="flex items-center gap-1 text-xl font-extrabold text-slate-800">
            {data.averageRating.toFixed(1)} <StarIcon className="h-5 w-5 text-amber-400" />
          </span>
        </div>

        {data.reviews.length === 0 ? (
          <p className="mt-3 text-sm text-slate-400">No reviews yet.</p>
        ) : (
          <>
            <p className="text-xs text-slate-400">{data.totalReviews} rating{data.totalReviews === 1 ? '' : 's'}</p>
            <div className="mt-3 space-y-1.5">
              {breakdown.map(({ star, pct }) => (
                <div key={star} className="flex items-center gap-2 text-xs text-slate-500">
                  <span className="w-8 shrink-0">{star} ★</span>
                  <div className="h-1.5 flex-1 overflow-hidden rounded-full bg-slate-100">
                    <div className="h-full rounded-full bg-amber-400" style={{ width: `${pct}%` }} />
                  </div>
                  <span className="w-9 shrink-0 text-right">{pct}%</span>
                </div>
              ))}
            </div>

            <div className="mt-5 space-y-4">
              {data.reviews.map((r) => (
                <div key={r.id} className="border-t border-slate-100 pt-3 first:border-0 first:pt-0">
                  <div className="flex items-start gap-3">
                    <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-slate-100 text-xs font-bold text-slate-600">
                      {initials(r.patientUserName)}
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <p className="text-sm font-bold text-slate-800">{r.patientUserName}</p>
                        <span className="flex items-center gap-1 text-xs font-semibold text-amber-500">
                          <StarIcon className="h-3.5 w-3.5" /> {r.rating}
                        </span>
                      </div>
                      <p className="text-xs text-slate-400">{timeAgo(r.createdAt)}</p>
                    </div>
                  </div>
                  {r.comment && (
                    <div className="mt-2.5 ml-12 rounded-xl bg-slate-50 p-3 text-sm text-slate-600">
                      {r.comment}
                    </div>
                  )}
                </div>
              ))}
            </div>
          </>
        )}
      </div>
    </div>
  );
}
