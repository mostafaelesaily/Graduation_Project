'use client';

import React, { useState, useEffect, useCallback, useRef } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import API from '@/api/axios';
import { clearSession, getSessionRoles, getToken } from '@/lib/session';
import SiteFooter from '@/components/landing/site-footer';
import VoiceInputModal from '@/components/voice-input-modal';

/* ---------- Icons ---------- */

function LogoIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" />
      <path d="M5.5 9.2h2.6l1.2-2.1 1.9 4 1.3-1.9h4" fill="none" stroke="#ffffff" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function SearchIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="11" cy="11" r="7" />
      <path d="M21 21l-4.3-4.3" strokeLinecap="round" />
    </svg>
  );
}

function BellIcon({ className = 'h-5 w-5' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M18 8a6 6 0 1 0-12 0c0 7-3 9-3 9h18s-3-2-3-9" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M13.7 21a2 2 0 0 1-3.4 0" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function SparkleIcon({ className = 'h-3 w-3' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12 2.5l1.8 5.2 5.2 1.8-5.2 1.8L12 16.5l-1.8-5.2L5 9.5l5.2-1.8L12 2.5z" />
      <path d="M18.5 15l.9 2.6 2.6.9-2.6.9-.9 2.6-.9-2.6-2.6-.9 2.6-.9.9-2.6z" />
    </svg>
  );
}

function StarIcon({ className = 'h-3.5 w-3.5' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z" />
    </svg>
  );
}

function StethoscopeIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M5 3v5a4 4 0 0 0 8 0V3" />
      <path d="M4 3h2M12 3h2" />
      <path d="M9 12v2a5 5 0 0 0 10 0v-1.2" />
      <circle cx="19" cy="10" r="2.2" />
    </svg>
  );
}

function HospitalIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4 21V9l8-5 8 5v12" />
      <path d="M9 21v-5h6v5" />
      <path d="M12 7.5v3M10.5 9h3" />
      <path d="M2 21h20" />
    </svg>
  );
}

function ClinicIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M3 10.5L12 4l9 6.5" />
      <path d="M5 10v10h14V10" />
      <path d="M12 13v4M10 15h4" />
      <path d="M9 20v-3.5h6V20" />
    </svg>
  );
}

function LabIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M9 3h6" />
      <path d="M10 3v6l-5 9a2 2 0 0 0 1.7 3h10.6a2 2 0 0 0 1.7-3l-5-9V3" />
      <path d="M7.2 15h9.6" />
    </svg>
  );
}

function RadiologyIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2" />
      <circle cx="12" cy="12" r="3.2" />
    </svg>
  );
}

function MicIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="9" y="3" width="6" height="11" rx="3" />
      <path d="M5 11a7 7 0 0 0 14 0" />
      <path d="M12 18v3" />
    </svg>
  );
}

function PinIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 21s-7-5.5-7-11a7 7 0 1 1 14 0c0 5.5-7 11-7 11z" />
      <circle cx="12" cy="10" r="2.5" />
    </svg>
  );
}

/* Right-pointing chevron used by the recommendation carousel arrows. */
function ChevronIcon({ className = 'h-4 w-4' }) {
  return (
    <svg
      className={className}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="m9 18 6-6-6-6" />
    </svg>
  );
}

/* ---------- Data ---------- */

const navLinks = [
  { label: 'Home', href: '#home', active: true },
  { label: 'Services', href: '#services' },
  { label: 'Appointments', href: '#appointments' },
  { label: 'Records', href: '#records' },
];

const services = [
  { icon: StethoscopeIcon, title: 'Doctors', desc: 'Find specialists' },
  { icon: HospitalIcon, title: 'Hospitals', desc: 'Explore hospitals' },
  { icon: ClinicIcon, title: 'Clinics', desc: 'Nearby clinics' },
  { icon: LabIcon, title: 'Laboratories', desc: 'Book lab tests' },
  { icon: RadiologyIcon, title: 'Radiology', desc: 'Imaging centers' },
  { icon: PinIcon, title: 'Nearby', desc: 'Around your location' },
];

/* ---------- Recommendations (backed by POST /api/Recommendation/GetRecommendations) ---------- */

/* Fallback location used for personalized provider recommendations. */
const HOME_LOCATION = { lat: 30.0444, lng: 31.2357 };
const RECOMMENDATION_RADIUS_METERS = 20000;
const RECOMMENDATION_PAGE_SIZE = 6;

const RECOMMENDATION_AVATAR_GRADIENTS = [
  'from-rose-400 to-pink-600',
  'from-sky-400 to-blue-600',
  'from-teal-400 to-emerald-600',
  'from-amber-400 to-orange-600',
  'from-violet-400 to-purple-600',
];

function getInitials(name) {
  const cleaned = String(name || '')
    .replace(/^dr\.?\s+/i, '')
    .trim();
  const parts = cleaned.split(/[\s._-]+/).filter(Boolean);
  if (!parts.length) return 'P';
  return `${parts[0][0] || ''}${parts[1]?.[0] || ''}`.toUpperCase();
}

function avatarGradient(name) {
  const value = String(name || '');
  let hash = 0;
  for (let i = 0; i < value.length; i += 1) {
    hash = (hash * 31 + value.charCodeAt(i)) >>> 0;
  }
  return RECOMMENDATION_AVATAR_GRADIENTS[hash % RECOMMENDATION_AVATAR_GRADIENTS.length];
}

/**
 * Maps the recommendation API response into display cards.
 * Internal results come from the database (approved MedLink providers);
 * external results come from the backend's external provider search.
 */
function buildRecommendedCards(data) {
  const internal = data?.results?.medlinkProviders?.items ?? [];
  const external = data?.results?.externalProviders?.items ?? [];
  const cards = [];

  internal.forEach((provider) => {
    cards.push({
      key: `medlink-${provider.providerId}`,
      source: 'medlink',
      providerId: provider.providerId,
      name: provider.serviceName,
      address: provider.address,
      phoneNumber: provider.phoneNumber,
      verified: true,
      rating: null,
      reviews: 0,
      distance: null,
      price: null,
    });
  });

  external.forEach((provider) => {
    cards.push({
      key: `external-${provider.name}-${provider.address}`,
      source: provider.source || 'external',
      name: provider.name,
      specialty: [provider.category, provider.type].filter(Boolean).join(' • '),
      address: provider.address,
      phoneNumber: provider.phone,
      workingHours: provider.workingHours,
      googleMapsUrl: provider.googleMapsUrl,
      verified: false,
      rating: null,
      reviews: 0,
      distance: null,
      price: null,
    });
  });

  return cards;
}

/* One recommendation card — shows only the fields the API really provides. */
function RecommendedProviderCard({ rec }) {
  const router = useRouter();
  const name = rec.name || 'Provider';
  const hasRating = typeof rec.rating === 'number' && Number.isFinite(rec.rating) && rec.rating > 0;

  /* Gemini results show a directions link built from the URL the API returns;
     database (MedLink) results open that provider's public, read-only profile
     (same page /search uses). */
  const isGemini = String(rec.source || '').toLowerCase() === 'gemini';
  const directionsUrl = isGemini ? rec.googleMapsUrl || null : null;
  const canOpenProfile = !isGemini && Boolean(rec.providerId);

  return (
    <div
      role={canOpenProfile ? 'button' : undefined}
      tabIndex={canOpenProfile ? 0 : undefined}
      onClick={canOpenProfile ? () => router.push(`/provider/${rec.providerId}`) : undefined}
      onKeyDown={
        canOpenProfile
          ? (e) => {
              if (e.key === 'Enter' || e.key === ' ') router.push(`/provider/${rec.providerId}`);
            }
          : undefined
      }
      className={`h-full w-full rounded-2xl border border-slate-200 bg-white p-4 shadow-sm transition hover:shadow-md ${
        canOpenProfile ? 'cursor-pointer' : ''
      }`}
    >
      <div className="flex items-center gap-3">
        <span
          className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-gradient-to-br ${avatarGradient(name)} text-sm font-bold text-white`}
        >
          {getInitials(name)}
        </span>
        <div className="min-w-0">
          <p className="truncate text-sm font-bold text-slate-900">{name}</p>
          {rec.specialty ? <p className="truncate text-xs text-slate-500">{rec.specialty}</p> : null}
        </div>
        {rec.verified ? (
          <span className="ms-auto inline-flex shrink-0 items-center gap-1 rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700">
            <svg className="h-3 w-3" fill="currentColor" viewBox="0 0 20 20" aria-hidden="true">
              <path
                fillRule="evenodd"
                d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z"
                clipRule="evenodd"
              />
            </svg>
            Verified
          </span>
        ) : null}
      </div>

      <div className="mt-3 flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-slate-500">
        {hasRating ? (
          <>
            <StarIcon className="h-3.5 w-3.5 text-amber-400" />
            <span>
              <span className="font-bold text-slate-800">{rec.rating.toFixed(1)}</span> ({rec.reviews ?? 0} reviews)
            </span>
            {rec.distance ? (
              <>
                <span className="text-slate-300">•</span>
                <span>{rec.distance}</span>
              </>
            ) : null}
          </>
        ) : (
          <>
            {rec.address ? (
              <span className="flex min-w-0 items-center gap-1.5">
                <PinIcon className="h-3.5 w-3.5 shrink-0 text-blue-600" />
                <span className="truncate">{rec.address}</span>
              </span>
            ) : null}
            {rec.phoneNumber ? (
              <a
                href={`tel:${rec.phoneNumber}`}
                className="whitespace-nowrap font-semibold text-blue-600 hover:underline"
              >
                {rec.phoneNumber}
              </a>
            ) : null}
          </>
        )}
      </div>

      <div className="mt-4 flex items-center justify-between">
        <span className="text-sm font-extrabold text-blue-600">
          {typeof rec.price === 'number' ? `${rec.price} EGP` : ''}
        </span>
        {isGemini ? (
          directionsUrl ? (
            <a
              href={directionsUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="rounded-full bg-blue-600 px-4 py-1.5 text-xs font-bold text-white shadow-md shadow-blue-500/20 transition hover:bg-blue-700"
            >
              Go to Direction
            </a>
          ) : (
            <button
              type="button"
              disabled
              className="cursor-not-allowed rounded-full bg-blue-600 px-4 py-1.5 text-xs font-bold text-white shadow-md shadow-blue-500/20 opacity-60"
            >
              Go to Direction
            </button>
          )
        ) : (
          <button
            type="button"
            className="rounded-full bg-blue-600 px-4 py-1.5 text-xs font-bold text-white shadow-md shadow-blue-500/20 transition hover:bg-blue-700"
          >
            Book Now
          </button>
        )}
      </div>
    </div>
  );
}

const searchCopy = {
  en: {
    greeting: { morning: 'Good morning', afternoon: 'Good afternoon', evening: 'Good evening' },
    subtitle: 'How can we help you today?',
    searchPlaceholder: 'Search doctors, services, or symptoms, or ask AI Health Assistant...',
    aiPlaceholder: 'Ask the AI Health Assistant about your symptoms...',
    searchLabel: 'Search doctors, services, or symptoms',
    searchShort: 'Search...',
    toggleAi: 'Toggle AI',
    search: 'Search',
    searchStatus: (term) => `Searching for “${term}”...`,
    aiStatus: (term) => `Asking the AI Health Assistant about “${term}”...`,
    locating: 'Detecting your current location...',
    locatedAt: (place) => `You're currently at ${place}`,
    locationUnavailable: "Location unavailable — showing results near Cairo",
    updateLocation: 'Update',
    enableLocation: 'Enable location',
  },
  ar: {
    greeting: { morning: 'صباح الخير', afternoon: 'مساء الخير', evening: 'مساء الخير' },
    subtitle: 'كيف يمكننا مساعدتك اليوم؟',
    searchPlaceholder: 'ابحث عن الأطباء أو الخدمات أو الأعراض، أو اسأل المساعد الصحي الذكي...',
    aiPlaceholder: 'اسأل المساعد الصحي الذكي عن الأعراض التي تشعر بها...',
    searchLabel: 'البحث عن الأطباء أو الخدمات أو الأعراض',
    searchShort: 'بحث...',
    toggleAi: 'تفعيل الذكاء الاصطناعي',
    search: 'بحث',
    searchStatus: (term) => `جارٍ البحث عن «${term}»...`,
    aiStatus: (term) => `جارٍ سؤال المساعد الصحي الذكي عن «${term}»...`,
    locating: 'جارٍ تحديد موقعك الحالي...',
    locatedAt: (place) => `أنت حاليًا في ${place}`,
    locationUnavailable: 'الموقع غير متاح — بنعرض نتائج بالقرب من القاهرة',
    updateLocation: 'تحديث',
    enableLocation: 'تفعيل الموقع',
  },
};

/* ---------- Page ---------- */

export default function Home() {
  const router = useRouter();
  const [period, setPeriod] = useState('morning');
  const [userName, setUserName] = useState('Mona');
  const [lang, setLang] = useState('en');
  const [searchTerm, setSearchTerm] = useState('');
  const [aiEnabled, setAiEnabled] = useState(false);
  const [submittedSearch, setSubmittedSearch] = useState(null);

  /* "Recommended for you" — null while loading, array once resolved. */
  const [recommended, setRecommended] = useState(null);
  const [recommendedError, setRecommendedError] = useState('');

  /* Real device location — requested from the browser (asks permission),
     with the Cairo fallback only used if the user denies/lacks support. */
  const [location, setLocation] = useState(null);
  const [locationLabel, setLocationLabel] = useState('');
  const [locationStatus, setLocationStatus] = useState('idle');

  /* Voice search — Web Speech API, same pattern as the AI assistant page. */
  const [speechSupported, setSpeechSupported] = useState(false);
  const [listening, setListening] = useState(false);
  const [micError, setMicError] = useState('');
  const [voiceModalOpen, setVoiceModalOpen] = useState(false);
  const [liveTranscript, setLiveTranscript] = useState('');
  const recognitionRef = useRef(null);

  /* Horizontal recommendation carousel — track ref plus arrow enablement. */
  const recTrackRef = useRef(null);
  const [recCanPrev, setRecCanPrev] = useState(false);
  const [recCanNext, setRecCanNext] = useState(false);

  /* Keep the arrows' disabled state in sync with the track's scroll position. */
  const syncRecArrows = useCallback(() => {
    const track = recTrackRef.current;
    if (!track) return;
    const maxScroll = track.scrollWidth - track.clientWidth;
    const position = Math.abs(track.scrollLeft);
    setRecCanPrev(position > 1);
    setRecCanNext(position < maxScroll - 1);
  }, []);

  /* Page through the carousel one visible width per arrow press. */
  const scrollRecommendations = (direction) => {
    const track = recTrackRef.current;
    if (!track) return;
    const rtlSign = window.getComputedStyle(track).direction === 'rtl' ? -1 : 1;
    track.scrollBy({ left: direction * rtlSign * track.clientWidth, behavior: 'smooth' });
  };

  const t = searchCopy[lang];

  useEffect(() => {
    // Route access is enforced by the AuthGuard in app/home/layout.jsx.
    const hour = new Date().getHours();
    setPeriod(hour < 12 ? 'morning' : hour < 18 ? 'afternoon' : 'evening');
    const savedName = localStorage.getItem('userName');
    if (savedName) setUserName(savedName);
  }, []);

  useEffect(() => {
    const syncLanguage = () => {
      setLang(document.documentElement.lang?.toLowerCase().startsWith('ar') ? 'ar' : 'en');
    };

    syncLanguage();
    const observer = new MutationObserver(syncLanguage);
    observer.observe(document.documentElement, { attributes: true, attributeFilter: ['lang', 'dir'] });

    return () => observer.disconnect();
  }, []);

  /* Asks the browser for the device's real GPS location (this triggers the
     native permission prompt). Reverse-geocodes the coordinates into a
     readable place name via OpenStreetMap's Nominatim (no API key needed,
     same approach used for the provider location maps). Falls back to the
     fixed Cairo coordinates if the user denies permission or it's
     unsupported, so recommendations still work. */
  const requestLocation = useCallback(() => {
    if (!navigator.geolocation) {
      setLocationStatus('unsupported');
      return;
    }
    setLocationStatus('loading');
    navigator.geolocation.getCurrentPosition(
      async (position) => {
        const lat = position.coords.latitude;
        const lng = position.coords.longitude;
        setLocation({ lat, lng });
        setLocationStatus('granted');
        try {
          const res = await fetch(
            `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lng}`
          );
          const data = await res.json();
          const addr = data?.address || {};
          const place = [
            addr.suburb || addr.neighbourhood || addr.city_district,
            addr.city || addr.town || addr.village,
          ]
            .filter(Boolean)
            .join(', ');
          setLocationLabel(place || data?.display_name || `${lat.toFixed(3)}, ${lng.toFixed(3)}`);
        } catch {
          setLocationLabel(`${lat.toFixed(3)}, ${lng.toFixed(3)}`);
        }
      },
      () => {
        setLocation(null);
        setLocationStatus('denied');
      },
      { enableHighAccuracy: false, timeout: 15000, maximumAge: 300000 }
    );
  }, []);

  useEffect(() => {
    queueMicrotask(requestLocation);
  }, [requestLocation]);

  /* Voice input support is browser-only; resolve after mount. */
  useEffect(() => {
    queueMicrotask(() => {
      setSpeechSupported(Boolean(window.SpeechRecognition || window.webkitSpeechRecognition));
    });
  }, []);

  const toggleMic = () => {
    if (!speechSupported) return;
    if (listening) {
      recognitionRef.current?.stop();
      return;
    }
    setMicError('');
    setLiveTranscript('');
    setVoiceModalOpen(true);
    const Ctor = window.SpeechRecognition || window.webkitSpeechRecognition;
    const recognition = new Ctor();
    recognition.lang = lang === 'ar' ? 'ar-EG' : 'en-US';
    recognition.interimResults = true;
    recognition.maxAlternatives = 1;
    recognition.onresult = (event) => {
      let transcript = '';
      for (let i = event.resultIndex; i < event.results.length; i += 1) {
        transcript += event.results[i][0].transcript;
      }
      setLiveTranscript(transcript);
    };
    recognition.onerror = (event) => {
      const reason = event?.error;
      if (reason === 'not-allowed' || reason === 'service-not-allowed') {
        setMicError('Microphone access is blocked — allow it from the browser address bar, then try again.');
        setListening(false);
      } else if (reason === 'no-speech') {
        setMicError("Didn't catch that — try again.");
      } else if (reason === 'network') {
        setMicError('Voice search needs an internet connection.');
        setListening(false);
      } else if (reason && reason !== 'audio-capture') {
        setMicError('Voice search is unavailable right now.');
        setListening(false);
      }
    };
    recognition.onend = () => {
      // If modal is still open and listening, restart recognition
      // This keeps listening even during pauses/silence
      if (voiceModalOpen && recognitionRef.current === recognition) {
        try {
          recognition.start();
        } catch {
          // Recognition already stopping
        }
      }
    };
    try {
      recognition.start();
      recognitionRef.current = recognition;
      setListening(true);
    } catch {
      setMicError('Voice search is unavailable right now.');
    }
  };

  const handleVoiceDone = () => {
    recognitionRef.current?.stop();
    setListening(false);
    setVoiceModalOpen(false);
    if (liveTranscript.trim()) {
      setSearchTerm((prev) => (prev ? `${prev} ${liveTranscript}` : liveTranscript));
    }
    setLiveTranscript('');
    setMicError('');
  };

  const handleVoiceCancel = () => {
    recognitionRef.current?.stop();
    setListening(false);
    setVoiceModalOpen(false);
    setLiveTranscript('');
    setMicError('');
  };

  /* Load personalized provider recommendations from the backend, using the
     device's real location once resolved (falls back to Cairo otherwise).
     Deferred to a microtask so state updates never run synchronously
     inside the effect body. */
  useEffect(() => {
    if (locationStatus === 'idle' || locationStatus === 'loading') return undefined;
    let cancelled = false;

    queueMicrotask(async () => {
      const token = getToken();
      const isPatient =
        Boolean(token) && getSessionRoles().some((role) => String(role).toLowerCase() === 'user');

      /* The recommendation API requires the User (patient) role. */
      if (!isPatient) {
        if (!cancelled) setRecommended([]);
        return;
      }

      try {
        const response = await API.post('/Recommendation/GetRecommendations', {
          latitude: location?.lat ?? HOME_LOCATION.lat,
          longitude: location?.lng ?? HOME_LOCATION.lng,
          radiusInMeters: RECOMMENDATION_RADIUS_METERS,
          pageNumber: 1,
          pageSize: RECOMMENDATION_PAGE_SIZE,
        });
        if (cancelled) return;
        setRecommended(buildRecommendedCards(response?.data));
        setRecommendedError('');
      } catch (requestError) {
        if (cancelled) return;
        const status = requestError?.response?.status;
        if (status === 401 || status === 403) {
          /* Signed in, but not a patient account — nothing to recommend. */
          setRecommended([]);
          return;
        }
        setRecommended([]);
        setRecommendedError(
          'We could not load recommendations right now. Please try again shortly.'
        );
      }
    });

    return () => {
      cancelled = true;
    };
  }, [locationStatus, location]);

  /* Re-measure the recommendation carousel when cards appear or the
     viewport resizes so the arrows enable/disable correctly. The
     initial measurement is deferred to a microtask. */
  useEffect(() => {
    const track = recTrackRef.current;
    if (!track) return undefined;

    track.addEventListener('scroll', syncRecArrows, { passive: true });
    window.addEventListener('resize', syncRecArrows);
    queueMicrotask(syncRecArrows);

    return () => {
      track.removeEventListener('scroll', syncRecArrows);
      window.removeEventListener('resize', syncRecArrows);
    };
  }, [syncRecArrows, recommended]);

  // const handleSearch = (e) => {
  //   e.preventDefault();
  //   const term = searchTerm.trim();
  //   setSubmittedSearch(term ? { term, ai: aiEnabled } : null);
  // };
  const handleSearch = (e) => {
  e.preventDefault();

  const term = searchTerm.trim();

  if (!term) return;

  /* AI mode asks the assistant; plain search goes to the provider search. */
  if (aiEnabled) {
    router.push(`/ai-assistant?q=${encodeURIComponent(term)}`);
    return;
  }

  router.push(`/search?q=${encodeURIComponent(term)}`);
};

  const toggleAi = () => {
    setAiEnabled((enabled) => !enabled);
    setSubmittedSearch(null);
  };

  const handleLogout = () => {
    clearSession();
    router.replace('/login');
  };

  return (
    <div id="home" className="min-h-screen bg-white font-sans text-slate-900">
      {/* ---------- Header ---------- */}
      <header className="sticky top-0 z-20 border-b border-slate-100 bg-white/90 backdrop-blur">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-6 py-3.5">
          <div className="flex items-center gap-10">
            <span className="flex items-center gap-2 text-xl font-extrabold text-slate-900">
              <LogoIcon className="h-7 w-7 text-blue-600" />
              Med<span className="text-blue-600">Link</span>
            </span>
            <nav className="hidden items-center gap-7 text-sm font-medium md:flex">
              {navLinks.map((l) => (
                <a
                  key={l.label}
                  href={l.href}
                  className={`transition hover:text-blue-600 ${l.active ? 'font-semibold text-blue-600' : 'text-slate-500'}`}
                >
                  {l.label}
                </a>
              ))}
            </nav>
          </div>

          <div className="flex min-w-0 flex-1 items-center justify-end gap-3 sm:gap-4">
            <button type="button" className="relative shrink-0 text-slate-500 transition hover:text-blue-600">
              <BellIcon />
              <span className="absolute -right-0.5 -top-0.5 h-2 w-2 rounded-full bg-blue-600 ring-2 ring-white" />
            </button>
            <Link
              href="/patient/profile"
              aria-label="My profile"
              className="flex h-9 w-9 items-center justify-center rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-sm font-bold text-white ring-2 ring-blue-100 transition hover:opacity-90"
            >
              {userName.charAt(0).toUpperCase()}
            </Link>
            <button
              type="button"
              onClick={handleLogout}
              className="shrink-0 cursor-pointer rounded-full border border-red-200 px-3 py-1.5 text-xs font-semibold text-red-600 transition hover:bg-red-50"
            >
              Log out
            </button>
          </div>
        </div>
      </header>

      <main>
        {/* ---------- Greeting + Search ---------- */}
        <section className="bg-[radial-gradient(125%_145%_at_88%_-10%,#c7dfff_0%,#dcecff_32%,#edf5ff_62%,#ffffff_100%)]">
          <div className="mx-auto max-w-6xl px-6 pt-9 pb-10 text-start">
            <h1 className="text-3xl font-extrabold tracking-tight text-[#0b2545] sm:text-[2.6rem] sm:leading-tight">
              {t.greeting[period]}, {userName} <span className="align-middle">👋</span>
            </h1>
            <p className="mt-2 text-lg text-[#173a63] sm:text-[1.35rem]">{t.subtitle}</p>

            <div className="mt-3 inline-flex max-w-full items-center gap-2 rounded-full bg-white/80 px-3.5 py-1.5 text-xs font-semibold text-[#173a63] shadow-sm ring-1 ring-blue-100">
              <PinIcon className="h-3.5 w-3.5 shrink-0 text-blue-600" />
              <span className="truncate">
                {locationStatus === 'loading' && t.locating}
                {locationStatus === 'granted' && t.locatedAt(locationLabel || '…')}
                {(locationStatus === 'denied' ||
                  locationStatus === 'unsupported' ||
                  locationStatus === 'error') &&
                  t.locationUnavailable}
              </span>
              {locationStatus !== 'loading' && (
                <button
                  type="button"
                  onClick={requestLocation}
                  className="shrink-0 font-bold text-blue-600 hover:underline"
                >
                  {locationStatus === 'granted' ? t.updateLocation : t.enableLocation}
                </button>
              )}
            </div>

            <form
              id="home-search"
              onSubmit={handleSearch}
              role="search"
              className="mt-7 flex w-full scroll-mt-24 flex-col rounded-3xl border border-white/70 bg-white/95 p-4 shadow-[0_10px_35px_-12px_rgba(37,99,235,0.45)] backdrop-blur transition focus-within:border-blue-200 focus-within:shadow-[0_14px_40px_-12px_rgba(37,99,235,0.55)] sm:flex-row sm:items-center sm:gap-3 sm:rounded-full sm:py-3 sm:ps-6 sm:pe-3"
            >
              {/* Input Section */}
              <div className="flex min-w-0 flex-1 items-center gap-3">
                <SearchIcon className="h-5 w-5 shrink-0 text-slate-400" />
                <input
                  type="text"
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  placeholder={aiEnabled ? t.aiPlaceholder : t.searchPlaceholder}
                  aria-label={t.searchLabel}
                  className="min-w-0 flex-1 bg-transparent py-2 text-sm text-slate-700 placeholder:text-slate-500 focus:outline-none sm:py-0 sm:text-[15px]"
                />
              </div>

              {/* Divider */}
              <span aria-hidden="true" className="hidden h-7 w-px shrink-0 bg-slate-200 sm:block" />

              {/* Action Buttons Container */}
              <div className="flex items-center gap-3 sm:gap-2">
                {/* Microphone Button */}
                {speechSupported && (
                  <button
                    type="button"
                    onClick={toggleMic}
                    aria-pressed={listening}
                    aria-label={listening ? 'Stop voice input' : 'Search by voice'}
                    title={listening ? 'Stop voice input' : 'Search by voice'}
                    className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-full transition ${
                      listening
                        ? 'animate-pulse bg-red-50 text-red-600 ring-2 ring-red-200'
                        : 'text-slate-500 ring-1.5 ring-slate-200/70 hover:bg-slate-50 hover:text-blue-600'
                    }`}
                  >
                    <MicIcon className="h-5.5 w-5.5" />
                  </button>
                )}

                {/* AI Toggle Button */}
                <button
                  type="button"
                  onClick={toggleAi}
                  aria-pressed={aiEnabled}
                  aria-label={t.toggleAi}
                  title={t.toggleAi}
                  className={`flex shrink-0 items-center gap-2 rounded-full px-3 py-2 text-xs font-semibold transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 focus-visible:ring-offset-2 sm:px-3.5 sm:py-2.5 sm:text-[13px] ${
                    aiEnabled
                      ? 'bg-blue-50 text-blue-700 ring-1.5 ring-blue-200'
                      : 'text-slate-800 shadow-sm ring-1.5 ring-slate-200/70 hover:bg-slate-50'
                  }`}
                >
                  <span className="relative flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-white to-sky-100 shadow-sm ring-1 ring-blue-200">
                    <span className="text-[9px] font-extrabold tracking-tight text-blue-600">AI</span>
                    <SparkleIcon className="absolute -end-0.5 -top-0.5 h-2.5 w-2.5 text-sky-500" />
                  </span>
                  <span className="hidden whitespace-nowrap sm:inline">{t.toggleAi}</span>
                </button>

                {/* Search Button */}
                <button
                  type="submit"
                  className="shrink-0 rounded-full bg-[#1f6bff] px-6 py-2 text-xs font-semibold text-white shadow-[0_8px_20px_-6px_rgba(37,99,235,0.65)] transition hover:bg-blue-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 focus-visible:ring-offset-2 sm:px-7 sm:py-2.5 sm:text-[15px]"
                >
                  {t.search}
                </button>
              </div>
            </form>

            {micError && (
              <p role="status" aria-live="polite" className="mt-3 px-4 py-2 rounded-lg bg-amber-50 text-xs text-amber-800 border border-amber-200">
                🎤 {micError}
              </p>
            )}

            {submittedSearch && (
              <p role="status" aria-live="polite" className="mt-2 px-4 text-xs text-[#31527a]">
                {submittedSearch.ai ? t.aiStatus(submittedSearch.term) : t.searchStatus(submittedSearch.term)}
              </p>
            )}
          </div>
        </section>

        <div className="mx-auto max-w-6xl px-6 pb-8">
        {/* ---------- Our Services ---------- */}
        <section id="services" className="mt-10">
          <div className="flex items-center justify-between">
            <h2 className="text-lg font-bold text-slate-900">Our Services</h2>
            <a href="#services" className="text-xs font-semibold text-blue-600 hover:underline">
              View all →
            </a>
          </div>
          <div className="mt-4 grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-6">
            {services.map((s) => (
              <button
                key={s.title}
                type="button"
                className="rounded-2xl border border-slate-200 bg-white p-4 text-left shadow-sm transition hover:-translate-y-0.5 hover:border-blue-200 hover:shadow-md"
              >
                <s.icon className="h-6 w-6 text-blue-600" />
                <p className="mt-3 text-sm font-bold text-slate-900">{s.title}</p>
                <p className="mt-0.5 text-[11px] text-slate-500">{s.desc}</p>
              </button>
            ))}
          </div>
        </section>

        {/* ---------- Recommended ---------- */}
        <section className="mt-10">
          <div className="flex items-center justify-between">
            <h2 className="text-lg font-bold text-slate-900">Recommended for you</h2>
            <a href="#home" className="text-xs font-semibold text-blue-600 hover:underline">
              View all →
            </a>
          </div>
          <div className="mt-4">
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {/* Loading skeleton */}
                {recommended === null && !recommendedError && (
                  <>
                    {[0, 1, 2].map((index) => (
                      <div
                        key={`recommended-skeleton-${index}`}
                        className="animate-pulse rounded-2xl border border-slate-200 bg-white p-4 shadow-sm"
                      >
                        <div className="flex items-center gap-3">
                          <span className="h-12 w-12 shrink-0 rounded-full bg-slate-100" />
                          <div className="w-full space-y-2">
                            <div className="h-3.5 w-3/4 rounded bg-slate-100" />
                            <div className="h-3 w-1/2 rounded bg-slate-100" />
                          </div>
                        </div>
                        <div className="mt-3 h-3 w-2/3 rounded bg-slate-100" />
                        <div className="mt-4 flex items-center justify-between">
                          <div className="h-4 w-16 rounded bg-slate-100" />
                          <div className="h-8 w-24 rounded-full bg-slate-100" />
                        </div>
                      </div>
                    ))}
                  </>
                )}

                {/* API error */}
                {!recommendedError && recommended !== null && recommended.length === 0 && (
                  <div className="col-span-full rounded-2xl border border-dashed border-slate-200 bg-white p-8 text-center sm:p-10">
                    <p className="text-sm font-semibold text-slate-700">
                      No recommendations available yet.
                    </p>
                    <p className="mt-1 text-xs leading-5 text-slate-500">
                      Recommendations are built from your medical records — add a record and we will
                      suggest providers that fit your needs.
                    </p>
                  </div>
                )}

                {recommendedError && (
                  <div className="col-span-full rounded-2xl border border-dashed border-amber-200 bg-amber-50/60 p-8 text-center sm:p-10">
                    <p className="text-sm font-semibold text-amber-800">
                      We could not load your recommendations.
                    </p>
                    <p className="mt-1 text-xs leading-5 text-amber-700">{recommendedError}</p>
                  </div>
                )}
              </div>

              {/* Real recommendations — a horizontal carousel. Every card stays in the
                  DOM; only the visible window changes with the available width. */}
              {Array.isArray(recommended) && recommended.length > 0 && (
                <div className="relative mt-4">
                  <div
                    ref={recTrackRef}
                    className="flex snap-x snap-mandatory gap-4 overflow-x-auto pb-1 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden"
                  >
                    {recommended.map((rec) => (
                      <div
                        key={rec.key}
                        className="flex w-full shrink-0 snap-start md:w-[calc((100%_-_32px)/3)] xl:w-[calc((100%_-_48px)/4)]"
                      >
                        <RecommendedProviderCard rec={rec} />
                      </div>
                    ))}
                  </div>

                  {/* Left/right arrows page through the remaining recommendations. */}
                  <button
                    type="button"
                    aria-label="Show previous recommendations"
                    onClick={() => scrollRecommendations(-1)}
                    disabled={!recCanPrev}
                    className="absolute left-1 top-1/2 z-10 flex h-9 w-9 -translate-y-1/2 items-center justify-center rounded-full border border-slate-200 bg-white text-blue-600 shadow-md transition hover:bg-blue-600 hover:text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 disabled:pointer-events-none disabled:opacity-40"
                  >
                    <ChevronIcon className="h-4 w-4 rotate-180" />
                  </button>
                  <button
                    type="button"
                    aria-label="Show next recommendations"
                    onClick={() => scrollRecommendations(1)}
                    disabled={!recCanNext}
                    className="absolute right-1 top-1/2 z-10 flex h-9 w-9 -translate-y-1/2 items-center justify-center rounded-full border border-slate-200 bg-white text-blue-600 shadow-md transition hover:bg-blue-600 hover:text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 disabled:pointer-events-none disabled:opacity-40"
                  >
                    <ChevronIcon className="h-4 w-4" />
                  </button>
                </div>
              )}
          </div>
        </section>

        {/* Placeholder anchor for the Appointments nav item */}
        <span id="appointments" className="block h-0 scroll-mt-24" />

        {/* Placeholder anchor for the Records nav item */}
        <span id="records" className="block h-0 scroll-mt-24" />
        </div>
      </main>

      <VoiceInputModal
        isOpen={voiceModalOpen}
        isListening={listening}
        transcript={liveTranscript}
        error={micError}
        onDone={handleVoiceDone}
        onCancel={handleVoiceCancel}
        language={lang}
      />

      <SiteFooter />
    </div>
  );
}
